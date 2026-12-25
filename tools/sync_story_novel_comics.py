"""Process all illustrated Season 1 comic panels from raw_art/STORY NOVELS/ into
watermark-free 1280x720 WebP files under assets/comics/season_1/, and wire them
into data/season_1_reboot/comics/s1_l02..s1_l16_*.json.

Never deletes or modifies raw_art/ originals.
Never touches data/levels/s1_l02.json (D08).
"""

from __future__ import annotations

import json
import pathlib
import re
from typing import Dict, List, Optional, Tuple

import cv2
import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "raw_art" / "STORY NOVELS"
OUT_BASE = ROOT / "assets" / "comics" / "season_1"
COMICS_DIR = ROOT / "data" / "season_1_reboot" / "comics"

OUT_SIZE = (1280, 720)
WEBP_QUALITY = 86


def find_file(predicate) -> Optional[pathlib.Path]:
    for p in sorted(SRC_DIR.iterdir()):
        if p.is_file() and p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp"):
            if "(1)" in p.name:
                continue
            if predicate(p.name):
                return p
    return None


def build_mapping() -> Dict[Tuple[int, str, int], pathlib.Path]:
    """Return {(level_num, kind, idx_1based): source_path}."""
    m: Dict[Tuple[int, str, int], pathlib.Path] = {}
    for p in sorted(SRC_DIR.iterdir()):
        if not p.is_file() or p.suffix.lower() not in (".png", ".jpg", ".jpeg", ".webp"):
            continue
        if "(1)" in p.name:
            continue
        name = p.name
        # Prologue panels
        mp = re.search(r"Prologue[\s_—\-]+Panel[\s_]+0?(\d+)", name, re.I)
        if mp:
            m[(0, "panel", int(mp.group(1)))] = p
            continue
        # Special explicit matches
        if name.startswith("Panel_01_(L02_ENDING_01)"):
            m[(2, "ending", 1)] = p
            continue
        if name.startswith("Jashu_exploring_dark_pyramid_cor"):
            m[(5, "ending", 2)] = p
            continue
        if name.startswith("L15_ENDING_01_3dd6e701"):
            m[(15, "ending", 1)] = p
            continue
        if name.startswith("L15_ENDING_01_ded51fd2"):
            m[(15, "ending", 2)] = p
            continue
        # Standard Lxx_OPENING_yy / Lxx_ENDING_yy / Lxx_STONE_RECALL_MID_yy
        ml = re.match(r"L(\d{2})_(OPENING|ENDING|STONE_RECALL_MID)_(\d{2})", name, re.I)
        if ml:
            lvl = int(ml.group(1))
            kind = ml.group(2).lower()
            idx = int(ml.group(3))
            m[(lvl, kind, idx)] = p
            continue
        print(f"WARN unmapped source file: {name}")
    return m


def compute_gemini_star_template(sample_paths: List[pathlib.Path]) -> Tuple[np.ndarray, np.ndarray]:
    """Build exact 4-point Gemini sparkle template + binary inpaint mask (96x96)."""
    # Anchor template from known clear dark-corner Gemini sparkle on L16_ENDING_06 (x=2564..2656, y=1372..1465).
    anchor = ROOT / "raw_art" / "STORY NOVELS" / "L16_ENDING_06_bedf7315.png"
    arr = np.array(Image.open(anchor).convert("RGB"))
    gray = cv2.cvtColor(arr, cv2.COLOR_RGB2GRAY).astype(np.float32)
    roi = gray[1350:1490, 2540:2680]
    blur = cv2.GaussianBlur(roi, (0, 0), 22)
    hp = np.maximum(0.0, roi - blur)
    ys, xs = np.where(hp > 22.0)
    cy = int((ys.min() + ys.max()) * 0.5)
    cx = int((xs.min() + xs.max()) * 0.5)
    half = 52
    y0 = max(0, cy - half)
    y1 = min(hp.shape[0], cy + half)
    x0 = max(0, cx - half)
    x1 = min(hp.shape[1], cx + half)
    tmpl = hp[y0:y1, x0:x1].copy()
    mask = (tmpl > 18.0).astype(np.uint8) * 255
    num, labels, stats, _ = cv2.connectedComponentsWithStats(mask)
    best_lbl = max(range(1, num), key=lambda i: int(stats[i, cv2.CC_STAT_AREA])) if num > 1 else 0
    clean_mask = np.zeros_like(mask)
    if best_lbl > 0:
        clean_mask[labels == best_lbl] = 255
        kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))
        clean_mask = cv2.dilate(clean_mask, kernel, iterations=1)
    # Build synthetic symmetric 4-point star template zero-mean for TM_CCOEFF_NORMED.
    tmpl_norm = tmpl - float(tmpl.mean())
    print(f"Star template ready: shape={tmpl_norm.shape} mask_px={(clean_mask > 0).sum()}")
    return tmpl_norm, clean_mask


def clean_and_export(src: pathlib.Path, dst: pathlib.Path, tmpl: np.ndarray, star_mask: np.ndarray) -> Tuple[int, float]:
    arr = np.array(Image.open(src).convert("RGB"))
    h, w, _ = arr.shape
    erased_n = 0
    extra_score = 0.0
    if h == 1530 and w == 2720:
        th, tw = star_mask.shape
        full_mask = np.zeros((h, w), dtype=np.uint8)
        # 1. Always erase the universal primary Gemini star at (cx=2464, cy=1274).
        px0 = 2464 - tw // 2
        py0 = 1274 - th // 2
        full_mask[py0 : py0 + th, px0 : px0 + tw] |= star_mask
        erased_n += 1

        # 2. Also detect any secondary Gemini star in the lower-right corner (e.g. edited panels like L16_ENDING_06).
        sx0, sx1, sy0, sy1 = 2500, 2718, 1320, 1528
        gray = cv2.cvtColor(arr[sy0:sy1, sx0:sx1], cv2.COLOR_RGB2GRAY).astype(np.float32)
        blur = cv2.GaussianBlur(gray, (0, 0), 22)
        hp = np.maximum(0.0, gray - blur)
        res = cv2.matchTemplate(hp, tmpl, cv2.TM_CCOEFF_NORMED)
        _, max_val, _, max_loc = cv2.minMaxLoc(res)
        extra_score = float(max_val)
        if extra_score >= 0.48:
            ex = sx0 + int(max_loc[0])
            ey = sy0 + int(max_loc[1])
            full_mask[ey : ey + th, ex : ex + tw] |= star_mask
            erased_n += 1

        bgr = cv2.cvtColor(arr, cv2.COLOR_RGB2BGR)
        inpainted = cv2.inpaint(bgr, full_mask, 8, cv2.INPAINT_TELEA)
        arr = cv2.cvtColor(inpainted, cv2.COLOR_BGR2RGB)
    img = Image.fromarray(arr, mode="RGB").resize(OUT_SIZE, Image.Resampling.LANCZOS)
    dst.parent.mkdir(parents=True, exist_ok=True)
    img.save(dst, "WEBP", quality=WEBP_QUALITY, method=4)
    return erased_n, extra_score


def main() -> None:
    mapping = build_mapping()
    print(f"Mapped {len(mapping)} unique comic panels.")
    sample_paths = [p for k, p in sorted(mapping.items()) if k[0] >= 2]
    tmpl, star_mask = compute_gemini_star_template(sample_paths)

    exported = {}
    double_erased = []
    for (lvl, kind, idx), src in sorted(mapping.items()):
        if lvl == 0:
            dst = OUT_BASE / "prologue" / f"panel_{idx:02d}.webp"
        else:
            dst = OUT_BASE / f"level_{lvl:02d}" / f"{kind}_{idx:02d}.webp"
        erased_n, es = clean_and_export(src, dst, tmpl, star_mask)
        if erased_n >= 2:
            double_erased.append((src.name, round(es, 2)))
        exported[(lvl, kind, idx)] = f"res://assets/comics/season_1/{dst.relative_to(OUT_BASE).as_posix()}"

    print(f"Exported {len(exported)} clean 1280x720 WebP panels (all primary erased; double-star erased: {len(double_erased)}) -> {OUT_BASE}")
    if double_erased:
        print("Double-star panels cleaned:", double_erased)

    # Wire every comic JSON (s1_l02..s1_l16).
    missing_panels = []
    updated_jsons = 0
    for jp in sorted(COMICS_DIR.glob("s1_l*.json")):
        ml = re.match(r"s1_l(\d{2})_(opening|ending|stone_recall_mid)\.json$", jp.name)
        if not ml:
            continue
        lvl = int(ml.group(1))
        if lvl == 1:
            continue  # Keep existing L01 illustrated panels intact.
        kind = ml.group(2)
        data = json.loads(jp.read_text(encoding="utf-8"))
        scenes = data.get("scenes", data.get("panels", []))
        all_found = True
        for i, sc in enumerate(scenes, 1):
            key = (lvl, kind, i)
            if key in exported:
                sc["image"] = exported[key]
            else:
                all_found = False
                missing_panels.append(f"{jp.name} scene {i}")
        if all_found:
            data["art_status"] = "user_illustrated_panels"
            data.pop("provisional_story", None)
        else:
            data["art_status"] = "partially_illustrated_panels"
        jp.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        updated_jsons += 1

    print(f"Updated {updated_jsons} comic JSONs. Missing panels: {missing_panels}")


if __name__ == "__main__":
    main()
