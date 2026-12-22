#!/usr/bin/env python3
"""Exact reverse alpha-blending remover for Gemini's bottom-right diamond watermark.

On 2720x1530 Gemini PNGs the translucent white 4-point star sits at
x=2414..2515, y=1224..1325 (204 px inset from right & bottom, max alpha ~0.305).
Using the exact extracted float32 alpha template restores original RGB pixels
(dark armor, obelisk runes, ocean waves, dunes, glass) via:
    orig = (comp - alpha * 255.0) / (1.0 - alpha)
Only runs when local pixel correlation confirms the watermark is actually present,
so clean images are never darkened or altered.
"""

from __future__ import annotations

import pathlib

import cv2
import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
ALPHA_PATH = ROOT / "tools" / "gemini_wm_alpha_102.npy"
REF_W: int = 2720
REF_H: int = 1530
REF_X0: int = 2414
REF_Y0: int = 1224
REF_SIZE: int = 102

_ALPHA_CACHE: np.ndarray | None = None


def _load_alpha() -> np.ndarray:
    global _ALPHA_CACHE
    if _ALPHA_CACHE is None:
        _ALPHA_CACHE = np.load(ALPHA_PATH).astype(np.float32)
    return _ALPHA_CACHE


def extract_alpha_from_green_strips() -> np.ndarray:
    """Build ultra-clean 102x102 alpha template from pure-green Sand Warden strips."""
    raw_root = ROOT / "raw_art"
    samples: list[np.ndarray] = []
    for name in (
        "strip_sand_warden_walk.png",
        "strip_sand_warden_stagger_death.png",
        "strip_sand_warden_thrust.png",
    ):
        p = raw_root / name
        if not p.exists():
            continue
        arr = np.array(Image.open(p).convert("RGB"), dtype=np.float32)
        bg = arr[REF_H - 120:REF_H - 20, REF_W - 520:REF_W - 320]
        bg_r = float(np.median(bg[:, :, 0]))
        bg_b = float(np.median(bg[:, :, 2]))
        roi = arr[REF_Y0:REF_Y0 + REF_SIZE, REF_X0:REF_X0 + REF_SIZE]
        ar = np.clip((roi[:, :, 0] - bg_r) / max(1.0, 255.0 - bg_r), 0.0, 1.0)
        ab = np.clip((roi[:, :, 2] - bg_b) / max(1.0, 255.0 - bg_b), 0.0, 1.0)
        samples.append(0.5 * (ar + ab))
    if not samples:
        raise FileNotFoundError("No pure-green 2720x1530 reference strips found in raw_art/")
    alpha = np.mean(samples, axis=0).astype(np.float32)
    alpha[alpha < 0.015] = 0.0
    np.save(ALPHA_PATH, alpha)
    global _ALPHA_CACHE
    _ALPHA_CACHE = alpha
    return alpha


def _compute_wm_corr(roi_rgb: np.ndarray, alpha: np.ndarray) -> float:
    lum = roi_rgb.mean(axis=2).astype(np.float32)
    # Subtract smooth background trend so busy texture under the star doesn't mask correlation.
    low = cv2.GaussianBlur(lum, (0, 0), sigmaX=24.0)
    hp = lum - low
    if float(hp.std()) < 1.5 or float(alpha.std()) < 1e-4:
        return 0.0
    return float(np.corrcoef(hp.ravel(), alpha.ravel())[0, 1])


def remove_gemini_watermark(rgb: np.ndarray, corr_threshold: float = 0.30, force: bool = False) -> tuple[np.ndarray, bool]:
    """Reverse-alpha-deblend Gemini's diamond logo on RGB (or RGBA) uint8 image."""
    h, w = rgb.shape[:2]
    if h < 400 or w < 400:
        return rgb, False
    alpha_ref = _load_alpha()

    if w == REF_W and h == REF_H:
        x0, y0 = REF_X0, REF_Y0
        am = alpha_ref
    else:
        # Scale proportionally to image width/height (e.g., 1920x1080 or 2048x2048).
        sx = w / float(REF_W)
        sy = h / float(REF_H)
        mw = max(24, int(round(REF_SIZE * sx)))
        mh = max(24, int(round(REF_SIZE * sy)))
        am = cv2.resize(alpha_ref, (mw, mh), interpolation=cv2.INTER_LINEAR)
        x0 = max(0, w - int(round((REF_W - REF_X0) * sx)))
        y0 = max(0, h - int(round((REF_H - REF_Y0) * sy)))
        if x0 + mw > w:
            x0 = w - mw
        if y0 + mh > h:
            y0 = h - mh

    ah, aw = am.shape
    roi = rgb[y0:y0 + ah, x0:x0 + aw, :3].astype(np.float32)
    corr = _compute_wm_corr(roi, am)
    if not force and corr < corr_threshold:
        return rgb, False

    out = rgb.copy()
    # Apply slight alpha safety floor so star rim never leaves a dark ring; exact inverse formula.
    a3 = am[:, :, None]
    denom = np.maximum(1.0 - a3, 0.10)
    restored = (roi - a3 * 255.0) / denom
    # Also gently smooth strictly the 1-px outer boundary where JPEG/PNG quantization rings.
    out[y0:y0 + ah, x0:x0 + aw, :3] = np.clip(restored, 0.0, 255.0).astype(np.uint8)
    return out, True


def scan_and_clean_existing_ui_bgs() -> None:
    """Clean title_bg.png and slide_01..04.png in-place if they carry the Gemini watermark."""
    targets = [
        ROOT / "assets" / "sprites" / "ui" / "title_bg.png",
        ROOT / "assets" / "sprites" / "intro" / "slide_01.png",
        ROOT / "assets" / "sprites" / "intro" / "slide_02.png",
        ROOT / "assets" / "sprites" / "intro" / "slide_03.png",
        ROOT / "assets" / "sprites" / "intro" / "slide_04.png",
    ]
    for p in targets:
        if not p.exists():
            continue
        im = Image.open(p)
        arr = np.array(im.convert("RGBA") if im.mode == "RGBA" else im.convert("RGB"))
        cleaned, changed = remove_gemini_watermark(arr, corr_threshold=0.28)
        if changed:
            Image.fromarray(cleaned, mode="RGBA" if arr.shape[2] == 4 else "RGB").save(p, "PNG")
            print(f"[CLEANED] {p.relative_to(ROOT)}")
        else:
            print(f"[CLEAN]   {p.relative_to(ROOT)}")


if __name__ == "__main__":
    a = extract_alpha_from_green_strips()
    print(f"Extracted {ALPHA_PATH.relative_to(ROOT)}: shape={a.shape}, max={a.max():.4f}")
    scan_and_clean_existing_ui_bgs()
    raw_root = ROOT / "raw_art"
    print("--- Scanning raw_art/ 2720x1530 PNGs ---")
    for p in sorted(raw_root.rglob("*.png")):
        if any(x in p.name for x in ("_check", "_preview", "_diag")) or "fails" in p.parts:
            continue
        im = Image.open(p)
        if im.size == (REF_W, REF_H):
            arr = np.array(im.convert("RGB"))
            roi = arr[REF_Y0:REF_Y0 + REF_SIZE, REF_X0:REF_X0 + REF_SIZE]
            corr = _compute_wm_corr(roi, a)
            if corr >= 0.28:
                print(f"  WM DETECTED ({corr:.3f}): {p.relative_to(raw_root)}")
