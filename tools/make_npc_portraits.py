#!/usr/bin/env python3
"""Crop 128x128 head-and-shoulders portraits for Dr. Tariq and Old Khaled.

Uses outer-border flood-fill only (never global white removal) so Tariq's glasses,
eyes, and Khaled's white beard/hair stay completely intact, then composites onto
a subtle midnight-dock gradient with a warm amber rim glow matching Jashu's portrait.
"""

from __future__ import annotations

import pathlib

import cv2
import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFS_DIR = ROOT / "raw_art" / "batch_3_refs"
UI_DIR = ROOT / "assets" / "sprites" / "ui"
PROOF_OUT = ROOT / "raw_art" / "portraits_check.png"
OUT_SIZE: int = 128


def remove_outer_bg_safe(rgba: np.ndarray) -> np.ndarray:
    """Strip exterior white background connected to edges while preserving beard, eyes, glasses."""
    h, w, _ = rgba.shape
    rgb = rgba[:, :, :3].astype(np.int16)
    cmin = rgb.min(axis=2)
    cmax = rgb.max(axis=2)
    sat = cmax - cmin

    cand = ((cmin >= 220) & (sat <= 18)).astype(np.uint8)
    _num, labels = cv2.connectedComponents(cand, connectivity=4)
    edge_labels = set(np.unique(labels[0, :]).tolist())
    edge_labels.update(np.unique(labels[h - 1, :]).tolist())
    edge_labels.update(np.unique(labels[:, 0]).tolist())
    edge_labels.update(np.unique(labels[:, w - 1]).tolist())
    edge_labels.discard(0)

    is_bg = np.isin(labels, list(edge_labels))
    fg_mask = (~is_bg).astype(np.uint8)

    # Keep only the main character body component (drops any isolated watermark diamond).
    num_fg, fg_labels, fg_stats, _ = cv2.connectedComponentsWithStats(fg_mask, connectivity=8)
    best_lbl = max(range(1, num_fg), key=lambda i: int(fg_stats[i, cv2.CC_STAT_AREA]))
    clean_alpha = np.where(fg_labels == best_lbl, 255, 0).astype(np.uint8)

    # Trim 1 px pale neutral anti-alias fringe touching transparency (keeps silver hair/beard safe).
    kernel = np.ones((3, 3), dtype=np.uint8)
    near_bg = cv2.dilate((clean_alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
    fringe = (clean_alpha > 0) & near_bg & (cmin >= 205) & (sat <= 20)
    clean_alpha[fringe] = 0

    out = rgba.copy()
    out[:, :, 3] = clean_alpha
    return out


def make_midnight_dock_backdrop(size: int) -> np.ndarray:
    """Create a subtle dark midnight-dock radial gradient with faint amber rim glow."""
    ys, xs = np.mgrid[0:size, 0:size].astype(np.float32)
    cx, cy = size * 0.5, size * 0.44
    dist = np.sqrt((xs - cx) ** 2 + (ys - cy) ** 2) / (size * 0.72)
    vig = np.clip(1.0 - dist, 0.0, 1.0) ** 1.4

    # Base slate-navy midnight dock tones matching jashu_portrait_normal.png mood.
    r = 14.0 + 28.0 * vig
    g = 18.0 + 28.0 * vig
    b = 26.0 + 26.0 * vig

    # Subtle distant amber dock lamp glow lower-right.
    lx, ly = size * 0.78, size * 0.68
    ld = np.sqrt((xs - lx) ** 2 + (ys - ly) ** 2) / (size * 0.55)
    glow = np.exp(-(ld ** 2) * 2.2)
    r += 48.0 * glow
    g += 26.0 * glow
    b += 8.0 * glow

    # Soft vignette darkness toward left/right edges (no hard vertical step).
    edge_soft = np.clip((np.abs(xs - size * 0.5) / (size * 0.5) - 0.55) / 0.45, 0.0, 1.0) ** 1.5
    r -= 7.0 * edge_soft
    g -= 7.0 * edge_soft
    b -= 5.0 * edge_soft

    out = np.zeros((size, size, 4), dtype=np.uint8)
    out[:, :, 0] = np.clip(r, 0, 255).astype(np.uint8)
    out[:, :, 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[:, :, 2] = np.clip(b, 0, 255).astype(np.uint8)
    out[:, :, 3] = 255
    return out


def build_portrait(src_path: pathlib.Path, out_path: pathlib.Path, head_bias_x: float = 0.0) -> Image.Image:
    raw = np.array(Image.open(src_path).convert("RGBA"))
    cleaned = remove_outer_bg_safe(raw)

    alpha = cleaned[:, :, 3] > 0
    ys, xs = np.where(alpha)
    char_top = int(ys.min())
    char_bottom = int(ys.max())
    char_h = char_bottom - char_top

    # Locate head horizontal center from upper 14% of the character silhouette.
    head_band_y1 = char_top + int(char_h * 0.14)
    _hys, hxs = np.where(alpha[char_top:head_band_y1, :])
    head_cx = float(hxs.mean()) + head_bias_x

    # Head-and-shoulders square crop matching jashu_portrait_normal.png framing.
    crop_size = int(round(char_h * 0.305))
    top_pad = int(round(crop_size * 0.11))
    y0 = max(0, char_top - top_pad)
    y1 = min(cleaned.shape[0], y0 + crop_size)
    x0 = int(round(head_cx - crop_size * 0.5))
    x0 = max(0, min(cleaned.shape[1] - crop_size, x0))
    x1 = x0 + crop_size

    crop = cleaned[y0:y1, x0:x1]
    fg_img = Image.fromarray(crop, mode="RGBA").resize((OUT_SIZE, OUT_SIZE), Image.Resampling.LANCZOS)
    fg_arr = np.array(fg_img).astype(np.float32)

    bg_arr = make_midnight_dock_backdrop(OUT_SIZE).astype(np.float32)
    a = fg_arr[:, :, 3:4] / 255.0
    comp = fg_arr[:, :, :3] * a + bg_arr[:, :, :3] * (1.0 - a)

    out_rgba = np.zeros((OUT_SIZE, OUT_SIZE, 4), dtype=np.uint8)
    out_rgba[:, :, :3] = np.clip(comp, 0, 255).astype(np.uint8)
    out_rgba[:, :, 3] = 255

    result = Image.fromarray(out_rgba, mode="RGBA")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    result.save(out_path)
    print(f"Wrote {out_path.name} ({crop_size}px crop at x={x0}..{x1}, y={y0}..{y1})")
    return result


def main() -> None:
    tariq = build_portrait(REFS_DIR / "tariq_ref_right.png", UI_DIR / "tariq_portrait.png", head_bias_x=10.0)
    khaled = build_portrait(REFS_DIR / "khaled_ref_right.png", UI_DIR / "khaled_portrait.png", head_bias_x=12.0)
    jashu = Image.open(UI_DIR / "jashu_portrait_normal.png").convert("RGBA").resize((OUT_SIZE, OUT_SIZE), Image.Resampling.LANCZOS)

    proof = Image.new("RGBA", (OUT_SIZE * 3 + 24, OUT_SIZE + 16), (10, 12, 18, 255))
    proof.paste(jashu, (6, 8))
    proof.paste(tariq, (OUT_SIZE + 12, 8))
    proof.paste(khaled, (OUT_SIZE * 2 + 18, 8))
    proof.resize((proof.width * 2, proof.height * 2), Image.Resampling.NEAREST).save(PROOF_OUT)
    print(f"Wrote proof strip: {PROOF_OUT}")


if __name__ == "__main__":
    main()
