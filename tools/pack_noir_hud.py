#!/usr/bin/env python3
"""Pack generated dark-noir Egyptian archaeological HUD frames and icons."""
from __future__ import annotations

import json
import shutil
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ARTIFACT_DIR = Path(
    r"C:\Users\4N0NYM0U5\.gemini\antigravity\brain\fb4f8f89-a525-4d2e-8870-e424be3711ae"
)
RAW_DEST = ROOT / "raw_art" / "noir_hud"
OUT_DIR = ROOT / "assets" / "sprites" / "ui" / "noir_hud"
AUDIT_DIR = ROOT / "raw_art" / "_audit_sheets"

SOURCES = {
    "vitals": ARTIFACT_DIR / "player_vitals_hud_frame_1797998822266.jpg",
    "plaques": ARTIFACT_DIR / "egyptian_hud_plaques_sheet_1797998821060.jpg",
    "dialogue": ARTIFACT_DIR / "dialogue_panel_frame_1797998814990.jpg",
    "icons": ARTIFACT_DIR / "jahu_hud_micro_icons_sheet_1797998814910.jpg",
}


def is_neon_green(rgb: np.ndarray) -> np.ndarray:
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    return (g >= 115) & ((g - np.maximum(r, b)) >= 42)


def is_soft_green_fringe(rgb: np.ndarray) -> np.ndarray:
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    return (g >= 90) & ((g - np.maximum(r, b)) >= 20)


def flood_remove_green(img: Image.Image, extra_seeds: list[tuple[int, int]] | None = None, despill_passes: int = 2) -> Image.Image:
    rgba = np.array(img.convert("RGBA"), dtype=np.uint8)
    rgb = rgba[:, :, :3]
    h, w = rgb.shape[:2]
    green = is_neon_green(rgb)
    bg = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    def try_seed(y: int, x: int) -> None:
        if 0 <= y < h and 0 <= x < w and green[y, x] and not bg[y, x]:
            bg[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_seed(0, x)
        try_seed(h - 1, x)
    for y in range(h):
        try_seed(y, 0)
        try_seed(y, w - 1)
    if extra_seeds:
        for sx, sy in extra_seeds:
            try_seed(sy, sx)

    while q:
        y, x = q.popleft()
        if y > 0 and green[y - 1, x] and not bg[y - 1, x]:
            bg[y - 1, x] = True
            q.append((y - 1, x))
        if y + 1 < h and green[y + 1, x] and not bg[y + 1, x]:
            bg[y + 1, x] = True
            q.append((y + 1, x))
        if x > 0 and green[y, x - 1] and not bg[y, x - 1]:
            bg[y, x - 1] = True
            q.append((y, x - 1))
        if x + 1 < w and green[y, x + 1] and not bg[y, x + 1]:
            bg[y, x + 1] = True
            q.append((y, x + 1))

    rgba[bg, 3] = 0

    # Strip remaining green edge halo pixels touching transparency and despill 2 px ring.
    soft = is_soft_green_fringe(rgb)
    for _ in range(despill_passes):
        alpha = rgba[:, :, 3]
        trans = alpha == 0
        touch = np.zeros((h, w), dtype=bool)
        touch[:-1, :] |= trans[1:, :]
        touch[1:, :] |= trans[:-1, :]
        touch[:, :-1] |= trans[:, 1:]
        touch[:, 1:] |= trans[:, :-1]
        border_opaque = (~trans) & touch
        fringe = border_opaque & green
        rgba[fringe, 3] = 0
        # Despill remaining greenish border pixels gently.
        desp = border_opaque & (~fringe) & soft
        ys, xs = np.where(desp)
        for y, x in zip(ys, xs):
            r = int(rgba[y, x, 0])
            g = int(rgba[y, x, 1])
            b = int(rgba[y, x, 2])
            mx = max(r, b)
            if g > mx:
                # Pull green down smoothly toward max(R, B) and dim JPEG bleed.
                rgba[y, x, 1] = np.uint8(mx)
                alpha_scale = max(0.0, 1.0 - (g - mx) / 85.0)
                if (g - mx) >= 34:
                    rgba[y, x, 3] = np.uint8(int(rgba[y, x, 3]) * alpha_scale)

    # Extra 1px global clamp strictly on pixels within 3px of transparent background
    # so JPEG green chroma compression never rims bronze borders.
    alpha = rgba[:, :, 3]
    near = alpha == 0
    for _ in range(3):
        nxt = near.copy()
        nxt[:-1, :] |= near[1:, :]
        nxt[1:, :] |= near[:-1, :]
        nxt[:, :-1] |= near[:, 1:]
        nxt[:, 1:] |= near[:, :-1]
        near = nxt
    ring = near & (alpha > 0)
    r = rgba[:, :, 0].astype(np.int16)
    g = rgba[:, :, 1].astype(np.int16)
    b = rgba[:, :, 2].astype(np.int16)
    mx = np.maximum(r, b)
    clamp_mask = ring & (g > mx + 6)
    rgba[clamp_mask, 1] = mx[clamp_mask].astype(np.uint8)
    # Feather extreme edge alpha by luminance/green bleed on outermost 1px.
    return Image.fromarray(rgba, mode="RGBA")


def crop_alpha(img: Image.Image, pad: int = 2) -> tuple[Image.Image, tuple[int, int, int, int]]:
    arr = np.array(img)
    ys, xs = np.where(arr[:, :, 3] > 20)
    h, w = arr.shape[:2]
    x0 = max(0, int(xs.min()) - pad)
    y0 = max(0, int(ys.min()) - pad)
    x1 = min(w, int(xs.max()) + 1 + pad)
    y1 = min(h, int(ys.max()) + 1 + pad)
    return img.crop((x0, y0, x1, y1)), (x0, y0, x1, y1)


def split_by_projection(mask: np.ndarray, axis: int, expected: int) -> list[tuple[int, int]]:
    """Find expected opaque intervals separated by empty green valleys."""
    proj = mask.sum(axis=1 - axis)
    occupied = proj > max(2, int(mask.shape[1 - axis] * 0.005))
    segs: list[tuple[int, int]] = []
    start = None
    for i, val in enumerate(occupied):
        if val and start is None:
            start = i
        elif not val and start is not None:
            if i - start > 12:
                segs.append((start, i))
            start = None
    if start is not None and len(occupied) - start > 12:
        segs.append((start, len(occupied)))
    if len(segs) != expected:
        raise RuntimeError(f"Expected {expected} segments on axis {axis}, found {len(segs)}: {segs}")
    return segs


def fit_square(img: Image.Image, size: int = 128, margin: int = 8) -> Image.Image:
    cropped, _ = crop_alpha(img, pad=1)
    cw, ch = cropped.size
    inner = size - margin * 2
    scale = inner / max(cw, ch)
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.paste(resized, ((size - nw) // 2, (size - nh) // 2), resized)
    return canvas


def measure_vitals_slots(img: Image.Image) -> dict[str, dict[str, float]]:
    """Locate portrait hole and the two recessed dark bar tracks in normalized coordinates."""
    arr = np.array(img)
    h, w = arr.shape[:2]
    alpha = arr[:, :, 3]
    # Portrait hole = interior transparent region between x in [0.04*w, 0.27*w], y in [0.10*h, 0.90*h].
    p_x0, p_x1 = int(w * 0.04), int(w * 0.27)
    p_y0, p_y1 = int(h * 0.10), int(h * 0.90)
    hole = alpha[p_y0:p_y1, p_x0:p_x1] == 0
    # Largest empty cluster near ring center.
    cy, cx = (p_y1 - p_y0) // 2, (p_x1 - p_x0) // 2
    # Scan vertical/horizontal centerlines inside ring.
    mid_row = hole[cy, :]
    mid_col = hole[:, cx]
    hx = np.where(mid_row)[0]
    hy = np.where(mid_col)[0]
    px0 = p_x0 + int(hx.min())
    px1 = p_x0 + int(hx.max()) + 1
    py0 = p_y0 + int(hy.min())
    py1 = p_y0 + int(hy.max()) + 1

    # Dark recessed slots: scan x=0.45*w vertically to locate horizontal gold rails separating slots!
    gray = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]
    goldness = (arr[:, :, 0].astype(np.int16) + arr[:, :, 1].astype(np.int16)) // 2 - arr[:, :, 2].astype(np.int16)
    probe_x = int(w * 0.45)
    # Recessed bar interior is very dark (gray < 28) and NOT gold.
    # Measure horizontal extents along slot midlines.
    def find_dark_bands(x: int) -> list[tuple[int, int]]:
        col_dark = (gray[:, x] < 24) & (alpha[:, x] > 200) & (goldness[:, x] < 18)
        bands = []
        s = None
        for y in range(h):
            if col_dark[y] and s is None:
                s = y
            elif not col_dark[y] and s is not None:
                if y - s >= int(h * 0.06):
                    bands.append((s, y))
                s = None
        if s is not None and h - s >= int(h * 0.06):
            bands.append((s, h))
        return bands

    bands = find_dark_bands(probe_x)
    print(f"Vitals dark bands at x={probe_x}: {bands}")

    # Measure x extents at band midpoints (avoiding beveled tips conservatively).
    slots = {}
    names = ["hp", "lucidity", "counters"]
    for idx, (by0, by1) in enumerate(bands[:3]):
        ymid = (by0 + by1) // 2
        row_dark = (gray[ymid, :] < 34) & (alpha[ymid, :] > 200) & (goldness[ymid, :] < 24)
        start_x = int(w * 0.26)
        xs = np.where(row_dark[start_x:])[0]
        if len(xs) > 0:
            # Find the first contiguous dark span.
            gaps = np.where(np.diff(xs) > 6)[0]
            end_i = int(gaps[0]) + 1 if len(gaps) > 0 else len(xs)
            sx0 = start_x + int(xs[0])
            sx1 = start_x + int(xs[end_i - 1]) + 1
            # For slanted right bevel, check bottom edge x1 so bars never spill past diagonal.
            row_bot = (gray[by1 - 2, :] < 34) & (alpha[by1 - 2, :] > 200) & (goldness[by1 - 2, :] < 24)
            bxs = np.where(row_bot[sx0:sx1 + 4])[0]
            safe_x1 = sx0 + int(bxs.max()) if len(bxs) > 0 else sx1
            slots[names[idx]] = {
                "x": round(sx0 / w, 4),
                "y": round(by0 / h, 4),
                "w": round((safe_x1 - sx0) / w, 4),
                "h": round((by1 - by0) / h, 4),
            }

    slots["portrait"] = {
        "x": round(px0 / w, 4),
        "y": round(py0 / h, 4),
        "w": round((px1 - px0) / w, 4),
        "h": round((py1 - py0) / h, 4),
    }
    return slots


def main() -> None:
    RAW_DEST.mkdir(parents=True, exist_ok=True)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    AUDIT_DIR.mkdir(parents=True, exist_ok=True)

    # Archive originals into raw_art/noir_hud/
    local_src = {}
    for key, src in SOURCES.items():
        if not src.exists():
            raise FileNotFoundError(f"Missing generated HUD source: {src}")
        dst = RAW_DEST / src.name
        if not dst.exists():
            shutil.copy2(src, dst)
        local_src[key] = dst

    # 1. Vitals frame (seed flood-fill inside portrait ring center too!)
    vit_img = Image.open(local_src["vitals"]).convert("RGB")
    vw, vh = vit_img.size
    vit_arr = np.array(vit_img)
    vit_green = is_neon_green(vit_arr)
    # Find centroid of green inside left third to seed inner circle.
    left_g = np.where(vit_green[:, : vw // 3])
    seed_x, seed_y = int(left_g[1].mean()), int(left_g[0].mean())
    vit_rgba = flood_remove_green(vit_img, extra_seeds=[(seed_x, seed_y), (int(vw * 0.19), int(vh * 0.5))], despill_passes=2)
    vit_crop, _ = crop_alpha(vit_rgba, pad=2)
    # Resize crisply to 880 px wide (2x HiDPI for 440 px display).
    target_w = 880
    target_h = int(round(vit_crop.height * (target_w / vit_crop.width)))
    vit_out = vit_crop.resize((target_w, target_h), Image.Resampling.LANCZOS)
    vit_out.save(OUT_DIR / "noir_topleft_frame.png")
    vitals_slots = measure_vitals_slots(vit_out)
    print(f"Saved noir_topleft_frame.png ({vit_out.size}) slots={vitals_slots}")

    # 2. Plaques sheet (top = tactical ammo/power, bottom = wide boss/objective banner)
    plq_img = Image.open(local_src["plaques"]).convert("RGB")
    plq_rgba = flood_remove_green(plq_img, despill_passes=2)
    plq_arr = np.array(plq_rgba)
    y_segs = split_by_projection(plq_arr[:, :, 3] > 20, axis=0, expected=2)
    top_crop, _ = crop_alpha(plq_rgba.crop((0, y_segs[0][0], plq_rgba.width, y_segs[0][1])), pad=2)
    bot_crop, _ = crop_alpha(plq_rgba.crop((0, y_segs[1][0], plq_rgba.width, y_segs[1][1])), pad=2)
    top_w = 480
    top_h = int(round(top_crop.height * (top_w / top_crop.width)))
    top_out = top_crop.resize((top_w, top_h), Image.Resampling.LANCZOS)
    top_out.save(OUT_DIR / "noir_tactical_plaque.png")
    bot_w = 960
    bot_h = int(round(bot_crop.height * (bot_w / bot_crop.width)))
    bot_out = bot_crop.resize((bot_w, bot_h), Image.Resampling.LANCZOS)
    bot_out.save(OUT_DIR / "noir_banner_frame.png")
    print(f"Saved noir_tactical_plaque.png ({top_out.size}), noir_banner_frame.png ({bot_out.size})")

    # 3. Dialogue panel frame
    dlg_img = Image.open(local_src["dialogue"]).convert("RGB")
    dlg_rgba = flood_remove_green(dlg_img, despill_passes=2)
    dlg_crop, _ = crop_alpha(dlg_rgba, pad=2)
    dlg_w = 1040
    dlg_h = int(round(dlg_crop.height * (dlg_w / dlg_crop.width)))
    dlg_out = dlg_crop.resize((dlg_w, dlg_h), Image.Resampling.LANCZOS)
    dlg_out.save(OUT_DIR / "noir_dialogue_frame.png")
    print(f"Saved noir_dialogue_frame.png ({dlg_out.size})")

    # 4. 4 Micro-icons (hp, lucidity, gold, shard)
    ico_img = Image.open(local_src["icons"]).convert("RGB")
    ico_rgba = flood_remove_green(ico_img, despill_passes=2)
    ico_arr = np.array(ico_rgba)
    x_segs = split_by_projection(ico_arr[:, :, 3] > 20, axis=1, expected=4)
    icon_names = ["noir_icon_hp.png", "noir_icon_lucidity.png", "noir_icon_gold.png", "noir_icon_shard.png"]
    icon_outs = []
    for name, (x0, x1) in zip(icon_names, x_segs):
        cell = ico_rgba.crop((x0, 0, x1, ico_rgba.height))
        out = fit_square(cell, size=128, margin=8)
        out.save(OUT_DIR / name)
        icon_outs.append(out)
        print(f"Saved {name} ({out.size})")

    # Save exact normalized layout metrics JSON for Godot
    metrics = {
        "topleft_size": [target_w, target_h],
        "tactical_size": [top_w, top_h],
        "banner_size": [bot_w, bot_h],
        "dialogue_size": [dlg_w, dlg_h],
        "vitals_slots": vitals_slots,
    }
    (OUT_DIR / "noir_hud_metrics.json").write_text(json.dumps(metrics, indent=2), encoding="utf-8")

    # Build dark-navy proof contact sheet for visual verification of every cutout
    sheet = Image.new("RGBA", (1280, 760), (12, 17, 28, 255))
    vit_prev = vit_out.resize((600, int(round(vit_out.height * 600 / vit_out.width))), Image.Resampling.LANCZOS)
    sheet.paste(vit_prev, (40, 30), vit_prev)
    top_prev = top_out.resize((360, int(round(top_out.height * 360 / top_out.width))), Image.Resampling.LANCZOS)
    sheet.paste(top_prev, (720, 30), top_prev)
    bot_prev = bot_out.resize((900, int(round(bot_out.height * 900 / bot_out.width))), Image.Resampling.LANCZOS)
    sheet.paste(bot_prev, (40, 230), bot_prev)
    dlg_prev = dlg_out.resize((900, int(round(dlg_out.height * 900 / dlg_out.width))), Image.Resampling.LANCZOS)
    sheet.paste(dlg_prev, (40, 410), dlg_prev)
    for idx, ico in enumerate(icon_outs):
        sheet.paste(ico.resize((96, 96), Image.Resampling.LANCZOS), (40 + idx * 140, 620), ico.resize((96, 96), Image.Resampling.LANCZOS))
    sheet.convert("RGB").save(AUDIT_DIR / "noir_hud_check.png")
    print(f"Saved audit sheet: {AUDIT_DIR / 'noir_hud_check.png'}")


if __name__ == "__main__":
    main()
