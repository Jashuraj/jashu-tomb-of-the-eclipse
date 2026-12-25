"""Process the user-uploaded 4x2 #00FF00 Jashu climbing sheet into
res://assets/sprites/player/jashu_ledge_addon_sheet.png (1024x512, 4x2, 256x256 cells)
and update jashu_ledge_addon_meta.json.

Preserves jashu_sheet.png (2048x2048) untouched.
"""
import json
from pathlib import Path
import cv2
import numpy as np
from PIL import Image

SRC = Path(r"C:\Users\4N0NYM0U5\.gemini\antigravity\brain\fb4f8f89-a525-4d2e-8870-e424be3711ae\.user_uploaded\media_1798207011296_89d35705.jpg")
ROOT = Path(r"d:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY")
OUT_PNG = ROOT / "assets" / "sprites" / "player" / "jashu_ledge_addon_sheet.png"
OUT_META = ROOT / "assets" / "sprites" / "player" / "jashu_ledge_addon_meta.json"
DEBUG_ZOOM = Path(r"C:\Users\4N0NYM0U5\.gemini\antigravity\brain\fb4f8f89-a525-4d2e-8870-e424be3711ae\scratch\ledge_cell_3_1_check.png")

CELL = 256
COLS, ROWS = 4, 2
# Hand-to-ledge alignment target Y inside 256x256 cell:
# With hang_drop_y=1.92, BASE_SPRITE_Y=0.96, BOOT_BASELINE_OFFSET_Y=0.064, pixel_size=0.008:
# top_y maps to pixel y = 256 - (1.92 / 0.008) = 16 px.
HAND_Y_TARGET = 16
DROP_BOT_Y = 248


def key_green_clean(rgb: np.ndarray) -> np.ndarray:
    """Clean border-connected #00FF00 chroma key + green spill suppression.

    Preserves olive-green cargo pants/backpack AND dark fingerless gloves completely!
    """
    r = rgb[:, :, 0].astype(np.float32)
    g = rgb[:, :, 1].astype(np.float32)
    b = rgb[:, :, 2].astype(np.float32)

    # Pure chroma-green screen detection: high green dominance and high green intensity.
    # Olive pants/backpack have much lower g-max(r,b) and lower g.
    g_dom = g - np.maximum(r, b)
    is_bright_green = (g > 115) & (g_dom > 38)
    # Soft matte band around edges for JPEG anti-aliasing on #00FF00 background.
    is_soft_green = (g > 85) & (g_dom > 20)

    # Flood-fill outer background starting from cell borders using OpenCV connectedComponents.
    n_cc, cc_labels = cv2.connectedComponents(is_soft_green.astype(np.uint8), connectivity=4)
    border_labels = set(np.unique(cc_labels[0, :])) | set(np.unique(cc_labels[-1, :])) | set(np.unique(cc_labels[:, 0])) | set(np.unique(cc_labels[:, -1]))
    border_labels.discard(0)
    bg_outer = np.isin(cc_labels, list(border_labels))
    # Also catch fully enclosed bright neon-green triangles (e.g., arm-head-ledge gaps).
    is_bg = bg_outer | ((g > 165) & (r < 95) & (b < 95))

    alpha = np.where(is_bg, 0.0, 255.0).astype(np.float32)

    # Smooth feather only on pixels strictly touching background with green dominance.
    k5 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
    near_bg = (cv2.dilate(is_bg.astype(np.uint8), k5) > 0) & (~is_bg)
    fringe = near_bg & (g_dom > 10)
    # Ramp alpha down smoothly where JPEG halo blends neon green into outline.
    fade = np.clip((38.0 - g_dom) / 28.0, 0.0, 1.0)
    alpha = np.where(fringe, np.minimum(alpha, fade * 255.0), alpha)

    # Despill RGB ONLY on pixels near background (never mutates olive clothing interior!).
    out_rgb = rgb.astype(np.float32).copy()
    spill_mask = near_bg & (g > np.maximum(r, b))
    max_rb = np.maximum(r, b)
    out_rgb[:, :, 1] = np.where(spill_mask, np.minimum(g, max_rb * 1.02 + 2.0), g)
    # Slightly darken very pale green-halos on outer dark outline.
    halo_dark = near_bg & (g_dom > 12) & (alpha < 210)
    for ch in range(3):
        out_rgb[:, :, ch] = np.where(halo_dark, out_rgb[:, :, ch] * 0.55, out_rgb[:, :, ch])

    # Remove tiny isolated dust specks (area < 25 px).
    fg = (alpha > 16).astype(np.uint8)
    ncomp, labeled, stats, _ = cv2.connectedComponentsWithStats(fg, connectivity=8)
    if ncomp > 2:
        keep = np.zeros_like(fg, dtype=bool)
        for idx in range(1, ncomp):
            if stats[idx, cv2.CC_STAT_AREA] >= 25:
                keep |= (labeled == idx)
        alpha = np.where(keep, alpha, 0.0)

    rgba = np.dstack([
        np.clip(out_rgb, 0, 255).astype(np.uint8),
        np.clip(alpha, 0, 255).astype(np.uint8),
    ])
    return rgba


def patch_cell31_from_cell11(cell31_rgb: np.ndarray, cell11_rgb: np.ndarray) -> np.ndarray:
    """Replace ONLY the watermarked right-knee region of cell (3, 1) using the identical
    clean right leg from cell (1, 1), aligned automatically via template matching."""
    out = cell31_rgb.copy()
    # Template on the clean holster/upper-hip region just above the Gemini star.
    tpl = cell31_rgb[290:360, 210:340]
    res = cv2.matchTemplate(cell11_rgb[260:400, 170:380], tpl, cv2.TM_CCOEFF_NORMED)
    _, max_val, _, max_loc = cv2.minMaxLoc(res)
    dx = (170 + max_loc[0]) - 210
    dy = (260 + max_loc[1]) - 290
    print(f"  cell (3,1) <- (1,1) leg align: dx={dx}, dy={dy}, corr={max_val:.4f}")
    # Paste cleanly inside the star bounding box (x=240..365, y=350..465 in 500x563 cell).
    # Softly blend only over the watermarked star rectangle; surrounding pixels stay original (3,1).
    y0, y1 = 326, 468
    x0, x1 = 236, 376
    sy0, sy1 = y0 + dy, y1 + dy
    sx0, sx1 = x0 + dx, x1 + dx
    patch = cell11_rgb[sy0:sy1, sx0:sx1]
    # Hard feather 3px border to avoid visible seam against matching trouser/green background.
    ph, pw = patch.shape[:2]
    wy = np.minimum(np.arange(ph), np.arange(ph)[::-1])
    wx = np.minimum(np.arange(pw), np.arange(pw)[::-1])
    w_mask = np.clip(np.minimum(wy[:, None], wx[None, :]) / 4.0, 0.0, 1.0)[:, :, None]
    out[y0:y1, x0:x1] = np.clip(patch * w_mask + out[y0:y1, x0:x1] * (1.0 - w_mask), 0, 255).astype(np.uint8)
    return out


def find_hand_top_y(rgba: np.ndarray) -> int:
    ys = np.where(rgba[:, :, 3].max(axis=1) > 40)[0]
    return int(ys[0]) if len(ys) else 0


def main() -> None:
    src = Image.open(SRC).convert("RGB")
    sw, sh = src.size
    print(f"Loaded {SRC.name}: {sw}x{sh}")
    arr = np.array(src)

    # First pass: key all 8 raw cells and compute character bounding heights.
    cw_raw = sw // COLS
    rh_raw = sh // ROWS
    raw_cells = {}
    hang_ref_h = None

    cell11_raw = arr[rh_raw:sh, cw_raw:2 * cw_raw].copy()
    for row in range(ROWS):
        for col in range(COLS):
            x0 = col * cw_raw
            x1 = sw if col == COLS - 1 else (col + 1) * cw_raw
            y0 = row * rh_raw
            y1 = sh if row == ROWS - 1 else (row + 1) * rh_raw
            cell_rgb = arr[y0:y1, x0:x1].copy()
            if (col, row) == (3, 1):
                cell_rgb = patch_cell31_from_cell11(cell_rgb, cell11_raw)
            rgba = key_green_clean(cell_rgb)
            if (col, row) == (3, 1):
                Image.fromarray(rgba).save(DEBUG_ZOOM)
            ys = np.where(rgba[:, :, 3].max(axis=1) > 30)[0]
            xs = np.where(rgba[:, :, 3].max(axis=0) > 30)[0]
            top, bot = int(ys[0]), int(ys[-1])
            left, right = int(xs[0]), int(xs[-1])
            h_px = bot - top + 1
            w_px = right - left + 1
            raw_cells[(col, row)] = (rgba[top:bot+1, left:right+1], w_px, h_px)
            print(f"  cell ({col},{row}): crop={w_px}x{h_px} (raw top={top}, bot={bot})")

    # Compute ONE consistent scale factor using the full outstretched hang pose (1, 0):
    # From gripping fingertips to boot bottom -> 236 px inside 256 px cell (y=16..252),
    # matching Jashu's 215 px standing height with arms overhead (~10% arm extension)!
    _, _, ref_h = raw_cells[(1, 0)]
    scale = 232.0 / float(ref_h)
    print(f"Unified climbing scale: {scale:.4f} (from hang ref height {ref_h}px -> 232px)")

    atlas = Image.new("RGBA", (COLS * CELL, ROWS * CELL), (0, 0, 0, 0))
    for (col, row), (crop, w_px, h_px) in raw_cells.items():
        nw = max(1, int(round(w_px * scale)))
        nh = max(1, int(round(h_px * scale)))
        # Clamp safety if any single cell exceeds 240 px.
        if nw > CELL - 12 or nh > CELL - 12:
            clamp = min((CELL - 12) / float(nw), (CELL - 12) / float(nh))
            nw = int(round(nw * clamp))
            nh = int(round(nh * clamp))
        resized = Image.fromarray(crop).resize((nw, nh), Image.Resampling.LANCZOS)
        # Center horizontally; align hands/top flush to HAND_Y_TARGET=16 so hands grip the chalk ledge top!
        px = (CELL - nw) // 2
        if (col, row) == (0, 1):
            # Drop pose slightly lower visually for falling separation while staying inside 256px.
            py = min(DROP_BOT_Y - nh, HAND_Y_TARGET + 4)
        else:
            py = HAND_Y_TARGET
        if py + nh > CELL - 2:
            py = CELL - 2 - nh
        atlas.paste(resized, (col * CELL + px, row * CELL + py), resized)
        print(f"  packed ({col},{row}): {nw}x{nh} at local ({px},{py})..({px+nw},{py+nh})")

    atlas.save(OUT_PNG)
    print(f"SAVED ATLAS: {OUT_PNG} ({atlas.size}, {atlas.mode})")

    meta = {
        "source": "user_upload_rear_view_climb_4x2.jpg",
        "cell_size": CELL,
        "columns": COLS,
        "rows": ROWS,
        "hand_top_y": HAND_Y_TARGET,
        "baseline_y": DROP_BOT_Y,
        "pixel_size": 0.008,
        "animations": {
            "ledge_grab": {"frames": [[0, 0]], "fps": 8.0, "loop": False},
            "ledge_hang": {"frames": [[1, 0], [2, 0]], "fps": 2.5, "loop": True},
            "ledge_shimmy_right": {"frames": [[3, 0], [2, 0]], "fps": 6.0, "loop": True},
            "ledge_shimmy_left": {"frames": [[3, 0], [2, 0]], "fps": 6.0, "loop": True},
            "ledge_pull_up": {"frames": [[3, 1], [1, 1], [2, 1]], "fps": 11.5, "loop": False},
            "ledge_drop": {"frames": [[0, 1]], "fps": 8.0, "loop": False},
            "ledge_corner_transfer": {"frames": [[3, 1]], "fps": 6.0, "loop": False},
        },
    }
    OUT_META.write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    print(f"SAVED META: {OUT_META}")


if __name__ == "__main__":
    main()
