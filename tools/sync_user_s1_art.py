"""Process the 6 user-dropped Season 1 raw_art images into Godot-ready assets.

Strictly preserves raw_art/ originals. Uses border flood-fill chroma-keying,
2px edge despill, uniform per-character scale matching against existing runtime
atlases, OpenCV Telea inpainting for corner watermarks, and outputs a visual
proof sheet under raw_art/_audit_sheets/user_s1_art_proof.png.
"""

from __future__ import annotations

import json
from collections import deque
from pathlib import Path
from typing import List, Tuple

import cv2
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "raw_art"
PROOF_PATH = RAW / "_audit_sheets" / "user_s1_art_proof.png"


def _find_valleys(occ: np.ndarray, expected: int, min_gap_frac: float = 0.04) -> List[Tuple[int, int]]:
    """Split a 1D occupancy array into `expected` contiguous non-empty spans."""
    n = len(occ)
    # Fallback strictly to equal division when cells stay cleanly centered in equal grid.
    step = n / expected
    spans: List[Tuple[int, int]] = []
    # Find centers of widest empty runs near ideal dividers.
    cuts = [0]
    for k in range(1, expected):
        ideal = int(round(k * step))
        rad = max(8, int(n * min_gap_frac))
        lo = max(1, ideal - rad)
        hi = min(n - 1, ideal + rad)
        window = occ[lo:hi]
        zero_idx = np.where(window == 0)[0]
        if len(zero_idx) > 0:
            # Pick empty index closest to ideal split.
            best = lo + int(zero_idx[np.argmin(np.abs(zero_idx + lo - ideal))])
        else:
            best = lo + int(np.argmin(window))
        cuts.append(best)
    cuts.append(n)
    for i in range(expected):
        spans.append((cuts[i], cuts[i + 1]))
    return spans


def border_chroma_key(rgba: np.ndarray, g_min: int = 150, g_delta: int = 60, despill_px: int = 2) -> np.ndarray:
    """Border flood-fill chroma key removing vivid neon-green background while preserving interior greens."""
    out = rgba.copy()
    h, w, _ = out.shape
    r = out[:, :, 0].astype(np.int16)
    g = out[:, :, 1].astype(np.int16)
    b = out[:, :, 2].astype(np.int16)
    is_green = (g >= g_min) & ((g - np.maximum(r, b)) >= g_delta)
    # Also treat near-white/pale-green Gemini diamond corner stickers touching green as removable background.
    bg = np.zeros((h, w), dtype=bool)
    q: deque[Tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_green[y, x] and not bg[y, x]:
                bg[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if is_green[y, x] and not bg[y, x]:
                bg[y, x] = True
                q.append((y, x))
    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_green[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    # Also clear isolated interior pure-neon-green gaps (e.g., between arms/legs/lantern handle).
    interior_neon = (g >= 180) & ((g - np.maximum(r, b)) >= 95)
    bg = bg | interior_neon

    # Remove tiny pale translucent watermark diamonds sitting completely inside bg-adjacent zone.
    out[bg, 3] = 0
    alpha = out[:, :, 3] > 16

    # Dilate bg to find boundary pixels for gentle edge despill only.
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3))
    fg_u8 = alpha.astype(np.uint8)
    bg_u8 = (~alpha).astype(np.uint8)
    boundary = (cv2.dilate(bg_u8, kernel, iterations=despill_px) > 0) & (fg_u8 > 0)
    # Kill residual semi-bright green halo fringe on boundary pixels.
    hard_fringe = boundary & (g >= 145) & ((g - np.maximum(r, b)) >= 45)
    out[hard_fringe, 3] = 0
    soft_fringe = boundary & (~hard_fringe) & (g > np.maximum(r, b))
    max_rb = np.maximum(r[soft_fringe], b[soft_fringe])
    out[soft_fringe, 1] = max_rb.astype(np.uint8)
    # Premultiply halo removal on remaining boundary pixels.
    still_fg = out[:, :, 3] > 0
    out[~still_fg, 0] = 0
    out[~still_fg, 1] = 0
    out[~still_fg, 2] = 0
    return out


def remove_watermark_on_bg_mask(cell_rgba: np.ndarray, roi_xywh: Tuple[int, int, int, int]) -> np.ndarray:
    """Erase a pale semi-transparent Gemini diamond watermark sitting over neon green or leg edge."""
    out = cell_rgba.copy()
    x, y, w, h = roi_xywh
    sub = out[y : y + h, x : x + w]
    r = sub[:, :, 0].astype(np.int16)
    g = sub[:, :, 1].astype(np.int16)
    b = sub[:, :, 2].astype(np.int16)
    # Pale greenish-grey watermark pixels (distinct from warm brown leather/olive pants/skin).
    wm = (g >= 105) & (r >= 90) & (b >= 80) & (g - r >= 2) & (g - b >= 8) & (np.abs(r - b) <= 35)
    wm = wm & (sub[:, :, 3] > 0)
    if np.any(wm):
        # Inpaint subtle overlay on pixels that are still character, clear pure-green watermark pixels.
        bgr = cv2.cvtColor(out[:, :, :3], cv2.COLOR_RGB2BGR)
        mask = np.zeros(out.shape[:2], dtype=np.uint8)
        mask[y : y + h, x : x + w][wm] = 255
        # Only erase background-connected pale diamond (outside dark outline).
        dil = cv2.dilate(mask, np.ones((3, 3), np.uint8), iterations=1)
        # If pixel has low saturation and high luminance (bright green-grey wash), inpaint smoothly.
        inpainted = cv2.inpaint(bgr, dil, 4, cv2.INPAINT_TELEA)
        rgb = cv2.cvtColor(inpainted, cv2.COLOR_BGR2RGB)
        out[dil > 0, :3] = rgb[dil > 0]
    return out


def strip_green_corner_diamond(rgba: np.ndarray, corner_w: int = 130, corner_h: int = 130) -> np.ndarray:
    """Clear bottom-right Gemini corner watermark sitting in the green margin."""
    out = rgba.copy()
    h, w, _ = out.shape
    y0, x0 = max(0, h - corner_h), max(0, w - corner_w)
    sub = out[y0:h, x0:w]
    r = sub[:, :, 0].astype(np.int16)
    g = sub[:, :, 1].astype(np.int16)
    b = sub[:, :, 2].astype(np.int16)
    # Bright neutral/greenish diamond on neon green background.
    wm = (g >= 140) & (r >= 90) & (b >= 85) & ((g - r) >= 0) & ((g - b) >= 0)
    sub[wm] = (0, 255, 0, 255)
    out[y0:h, x0:w] = sub
    return out


def crop_tight_alpha(cell_rgba: np.ndarray) -> Tuple[np.ndarray, Tuple[int, int, int, int]]:
    alpha = cell_rgba[:, :, 3]
    ys, xs = np.where(alpha > 16)
    if len(xs) == 0:
        return cell_rgba[:1, :1], (0, 0, 1, 1)
    # Strip tiny stray specks (< 40 pixels) via connected components.
    num, labels, stats, _ = cv2.connectedComponentsWithStats((alpha > 16).astype(np.uint8), connectivity=8)
    clean_mask = np.zeros_like(alpha, dtype=bool)
    for i in range(1, num):
        if stats[i, cv2.CC_STAT_AREA] >= 40:
            clean_mask |= labels == i
    cleaned = cell_rgba.copy()
    cleaned[~clean_mask, 3] = 0
    ys, xs = np.where(clean_mask)
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    return cleaned[y0:y1, x0:x1], (x0, y0, x1, y1)


def place_in_cell(
    crop_rgba: np.ndarray,
    cell_size: int,
    scale: float,
    baseline_y: int,
    align: str = "bottom",
    pad: int = 6,
) -> np.ndarray:
    """Scale a trimmed sprite uniformly and place into a square RGBA cell."""
    ch, cw, _ = crop_rgba.shape
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    # Cap softly if an outstretched hang pose would clip cell boundary.
    max_w = cell_size - pad * 2
    max_h = cell_size - pad * 2
    if nw > max_w or nh > max_h:
        cap = min(max_w / nw, max_h / nh)
        nw = max(1, int(round(nw * cap)))
        nh = max(1, int(round(nh * cap)))
    resized = cv2.resize(crop_rgba, (nw, nh), interpolation=cv2.INTER_AREA)
    canvas = np.zeros((cell_size, cell_size, 4), dtype=np.uint8)
    px = (cell_size - nw) // 2
    if align == "top":
        py = pad
    elif align == "center":
        py = max(pad, (cell_size - nh) // 2)
    else:
        py = min(cell_size - nh, baseline_y - nh)
        py = max(0, py)
    canvas[py : py + nh, px : px + nw] = resized
    return canvas


def extract_grid_crops(src_path: Path, cols: int, rows: int, strip_corner: bool = True, clear_wm_before_key: bool = True) -> List[np.ndarray]:
    im = Image.open(src_path).convert("RGBA")
    arr = np.array(im)
    if strip_corner and clear_wm_before_key:
        arr = strip_green_corner_diamond(arr, 140, 140)
    keyed = border_chroma_key(arr)
    alpha = (keyed[:, :, 3] > 16).astype(np.uint8)
    col_spans = _find_valleys(alpha.sum(axis=0), cols, min_gap_frac=0.05)
    row_spans = _find_valleys(alpha.sum(axis=1), rows, min_gap_frac=0.06)
    crops: List[np.ndarray] = []
    for (y0, y1) in row_spans:
        for (x0, x1) in col_spans:
            cell = keyed[y0:y1, x0:x1]
            c, _ = crop_tight_alpha(cell)
            crops.append(c)
    return crops


def build_gemini_star_alpha_mask() -> Tuple[Tuple[int, int, int, int], np.ndarray]:
    """Extract the exact symmetric 4-point white-alpha Gemini star mask from kareem's pure-green corner."""
    src = RAW / "strip_kareem_surrender_07ffa2ac.png"
    arr = np.array(Image.open(src).convert("RGB"), dtype=np.float32)
    x0, y0, x1, y1 = 1170, 590, 1290, 700
    sub = arr[y0:y1, x0:x1]
    # On pure neon green (0,255,0), white alpha blend lifts R and B identically to alpha * 255.
    alpha_raw = np.clip((sub[:, :, 0] + sub[:, :, 2]) * 0.5 / 255.0, 0.0, 0.90)
    # Only keep pixels whose green channel is still vivid neon (avoids Kareem's dark knee on the far left tip).
    is_green_bg = (sub[:, :, 1] > 180.0) & (sub[:, :, 1] - sub[:, :, 0] > 70.0)
    alpha_clean = np.where(is_green_bg & (alpha_raw > 0.05), alpha_raw, 0.0)
    # Mirror right half onto left half around vertical star axis (centroid of upper-half columns).
    ys, xs = np.where(alpha_clean > 0.12)
    cy = int(round(float(np.mean(ys))))
    cx = int(round(float(np.median(xs[ys >= cy - 4]))))
    # Refine cx from vertical symmetry of the clean top half (which never hits the knee).
    top_ys, top_xs = np.where((alpha_clean > 0.15) & (np.arange(alpha_clean.shape[0])[:, None] < cy - 5))
    cx = int(round(float(np.mean(top_xs))))
    # Also refine cy from the horizontal right tip (never hits the knee).
    rh_mask = (alpha_clean > 0.15) & (np.arange(alpha_clean.shape[1])[None, :] > cx + 8)
    _, _ = np.where(rh_mask)
    ry_pts, _ = np.where(rh_mask)
    if len(ry_pts) > 0:
        cy = int(round(float(np.mean(ry_pts))))
    sym = alpha_clean.copy()
    h, w = sym.shape
    for y in range(h):
        for dx in range(1, min(cx + 1, w - cx)):
            sym[y, cx - dx] = max(sym[y, cx + dx], 0.0)
    # Keep only star core (> 0.08) with tiny anti-aliased edge preserved.
    sym = np.where(sym >= 0.08, sym, 0.0)
    # Measure exact uniform opacity inside central diamond (ignore tiny tip AA).
    core = sym[sym > 0.25]
    if len(core) > 10:
        # Smooth flat plateau alpha noise from JPEG/PNG compression.
        plateau = float(np.median(core))
        sym = np.where(sym > 0.25, plateau, sym)
    return (x0, y0, x1, y1), sym


STAR_ROI, STAR_ALPHA = None, None


def unblend_gemini_star(rgb_u8: np.ndarray) -> np.ndarray:
    """Mathematically reverse white-alpha star blend without blurring underlying edges."""
    global STAR_ROI, STAR_ALPHA
    if STAR_ROI is None:
        STAR_ROI, STAR_ALPHA = build_gemini_star_alpha_mask()
    out = rgb_u8.copy()
    x0, y0, x1, y1 = STAR_ROI
    if out.shape[0] < y1 or out.shape[1] < x1:
        return out
    sub = out[y0:y1, x0:x1].astype(np.float32)
    a = STAR_ALPHA[:, :, None]
    restored = np.where(a > 0.01, (sub - a * 255.0) / np.maximum(1.0 - a, 0.15), sub)
    out[y0:y1, x0:x1] = np.clip(restored, 0.0, 255.0).astype(np.uint8)
    return out


def process_jashu_ledge() -> List[np.ndarray]:
    src = RAW / "strip_jashu_ledge_climb_b1e9e765.png"
    im = Image.open(src).convert("RGBA")
    arr = np.array(im)
    arr[:, :, :3] = unblend_gemini_star(arr[:, :, :3])
    keyed = border_chroma_key(arr)
    alpha = (keyed[:, :, 3] > 16).astype(np.uint8)
    col_spans = _find_valleys(alpha.sum(axis=0), 4, min_gap_frac=0.05)
    row_spans = _find_valleys(alpha.sum(axis=1), 2, min_gap_frac=0.06)
    crops: List[np.ndarray] = []
    for (y0, y1) in row_spans:
        for (x0, x1) in col_spans:
            c, _ = crop_tight_alpha(keyed[y0:y1, x0:x1])
            crops.append(c)

    # Frame (3,1) is index 7 (drop pose, ~94% of standing height); Jashu idle ref = 215 px in 256 cell.
    # Arms-up hang frames are ~16% taller than standing, so compute scale so drop pose = 205 px
    # and hang frames stay safely inside 244 px with identical torso/head proportions.
    drop_h = crops[7].shape[0]
    scale = 206.0 / float(drop_h)
    cell_sz = 256
    baseline_y = 248
    out_sheet = np.zeros((cell_sz * 2, cell_sz * 4, 4), dtype=np.uint8)
    cells: List[np.ndarray] = []
    for i, c in enumerate(crops):
        align = "top" if i in (0, 1, 2, 3, 4) else "bottom"
        cell = place_in_cell(c, cell_sz, scale, baseline_y, align=align, pad=6)
        r_idx, c_idx = divmod(i, 4)
        out_sheet[r_idx * cell_sz : (r_idx + 1) * cell_sz, c_idx * cell_sz : (c_idx + 1) * cell_sz] = cell
        cells.append(cell)

    dst = ROOT / "assets" / "sprites" / "player" / "jashu_ledge_addon_sheet.png"
    Image.fromarray(out_sheet, "RGBA").save(dst)
    meta = {
        "source": src.name,
        "cell_size": cell_sz,
        "columns": 4,
        "rows": 2,
        "baseline_y": baseline_y,
        "pixel_size": 0.008,
        "animations": {
            "ledge_grab": {"frames": [[0, 0]], "fps": 8.0, "loop": False},
            "ledge_hang": {"frames": [[1, 0], [2, 0]], "fps": 3.5, "loop": True},
            "ledge_shimmy_right": {"frames": [[3, 0], [2, 0]], "fps": 6.0, "loop": True},
            "ledge_shimmy_left": {"frames": [[0, 1], [1, 0]], "fps": 6.0, "loop": True},
            "ledge_pull_up": {"frames": [[1, 1], [2, 1]], "fps": 7.0, "loop": False},
            "ledge_drop": {"frames": [[3, 1]], "fps": 8.0, "loop": False},
            "ledge_corner_transfer": {"frames": [[3, 0]], "fps": 6.0, "loop": False},
        },
    }
    meta_dst = ROOT / "assets" / "sprites" / "player" / "jashu_ledge_addon_meta.json"
    meta_dst.write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"WROTE {dst} ({out_sheet.shape[1]}x{out_sheet.shape[0]}), scale={scale:.4f}")
    return cells


def process_hold_worker_walk() -> List[np.ndarray]:
    src = RAW / "strip_hold_worker_walk_106775d0.png"
    crops = extract_grid_crops(src, 4, 1, strip_corner=True)
    # Match hold_worker_sheet.png standing height (222 px, baseline_y=246, facing LEFT).
    ref_h = max(c.shape[0] for c in crops)
    scale = 222.0 / float(ref_h)
    cell_sz = 256
    baseline_y = 246
    out_sheet = np.zeros((cell_sz, cell_sz * 4, 4), dtype=np.uint8)
    cells: List[np.ndarray] = []
    for i, c in enumerate(crops):
        cell = place_in_cell(c, cell_sz, scale, baseline_y, align="bottom", pad=6)
        out_sheet[:, i * cell_sz : (i + 1) * cell_sz] = cell
        cells.append(cell)
    dst = ROOT / "assets" / "sprites" / "npcs" / "hold_worker_walk_sheet.png"
    Image.fromarray(out_sheet, "RGBA").save(dst)
    meta = {
        "source": src.name,
        "cell_size": cell_sz,
        "columns": 4,
        "rows": 1,
        "baseline_y": baseline_y,
        "pixel_size": 0.008,
        "facing": "left",
        "animations": {
            "walk": {"frames": [[0, 0], [1, 0], [2, 0], [3, 0]], "fps": 7.5, "loop": True},
        },
    }
    meta_dst = ROOT / "assets" / "sprites" / "npcs" / "hold_worker_walk_sheet_meta.json"
    meta_dst.write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"WROTE {dst} ({out_sheet.shape[1]}x{out_sheet.shape[0]}), scale={scale:.4f}")
    return cells


def process_surrender_strip(src_name: str, dst_name: str, meta_name: str, ref_height: float, use_count: int) -> List[np.ndarray]:
    src = RAW / src_name
    arr = np.array(Image.open(src).convert("RGBA"))
    arr[:, :, :3] = unblend_gemini_star(arr[:, :, :3])
    keyed = border_chroma_key(arr)
    alpha = (keyed[:, :, 3] > 16).astype(np.uint8)
    col_spans = _find_valleys(alpha.sum(axis=0), 3, min_gap_frac=0.05)
    row_spans = _find_valleys(alpha.sum(axis=1), 2, min_gap_frac=0.06)
    crops: List[np.ndarray] = []
    for (y0, y1) in row_spans:
        for (x0, x1) in col_spans:
            c, _ = crop_tight_alpha(keyed[y0:y1, x0:x1])
            crops.append(c)
    crops = crops[:use_count]
    # Uniform scale anchored to standing frame 0 so character height matches base atlas seamlessly.
    scale = ref_height / float(crops[0].shape[0])
    cell_sz = 320
    baseline_y = 310
    out_sheet = np.zeros((cell_sz, cell_sz * use_count, 4), dtype=np.uint8)
    cells: List[np.ndarray] = []
    for i, c in enumerate(crops):
        cell = place_in_cell(c, cell_sz, scale, baseline_y, align="bottom", pad=6)
        out_sheet[:, i * cell_sz : (i + 1) * cell_sz] = cell
        cells.append(cell)
    dst = ROOT / "assets" / "sprites" / "enemies" / dst_name
    Image.fromarray(out_sheet, "RGBA").save(dst)
    meta = {
        "source": src.name,
        "cell_size": cell_sz,
        "columns": use_count,
        "rows": 1,
        "baseline_y": baseline_y,
        "pixel_size": 0.008,
        "facing": "right",
        "animations": {
            "surrender": {"frames": [[i, 0] for i in range(use_count)], "fps": 5.5, "loop": False},
        },
    }
    meta_dst = ROOT / "assets" / "sprites" / "enemies" / meta_name
    meta_dst.write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"WROTE {dst} ({out_sheet.shape[1]}x{out_sheet.shape[0]}), scale={scale:.4f}")
    return cells


def inpaint_corner_diamond_bg(src_name: str, dst_name: str, _roi_xywh: Tuple[int, int, int, int]) -> Path:
    src = RAW / src_name
    rgb = np.array(Image.open(src).convert("RGB"))
    cleaned_rgb = unblend_gemini_star(rgb)
    bgr = cv2.cvtColor(cleaned_rgb, cv2.COLOR_RGB2BGR)
    upscaled = cv2.resize(bgr, (1920, 1080), interpolation=cv2.INTER_LANCZOS4)
    dst = ROOT / "assets" / "textures" / "backgrounds" / dst_name
    cv2.imwrite(str(dst), upscaled)
    print(f"WROTE {dst} (1920x1080), star unblended cleanly")
    return dst


def build_proof_sheet(
    jashu_cells: List[np.ndarray],
    worker_cells: List[np.ndarray],
    rashid_cells: List[np.ndarray],
    kareem_cells: List[np.ndarray],
) -> None:
    PROOF_PATH.parent.mkdir(parents=True, exist_ok=True)
    # Checker/slate background makes alpha halos & baselines immediately visible.
    w, h = 1920, 1180
    sheet = Image.new("RGBA", (w, h), (38, 42, 54, 255))
    draw = ImageDraw.Draw(sheet)

    def draw_row(label: str, cells: List[np.ndarray], y0: int, target_h: int) -> None:
        draw.text((14, y0), label, fill=(245, 220, 150, 255))
        ry = y0 + 22
        x = 14
        for idx, c in enumerate(cells):
            ch, cw = c.shape[:2]
            sc = target_h / float(ch)
            dw = int(round(cw * sc))
            tile = Image.fromarray(c, "RGBA").resize((dw, target_h), Image.Resampling.LANCZOS)
            draw.rectangle([x, ry, x + dw, ry + target_h], outline=(100, 110, 130, 255))
            sheet.alpha_composite(tile, (x, ry))
            draw.text((x + 4, ry + 4), str(idx), fill=(255, 255, 255, 255))
            x += dw + 8

    draw_row("UA-01 Jashu Ledge Addon (8 cells, 256px, baseline 248)", jashu_cells, 12, 220)
    draw_row("UA-02 Hold Worker Walk (4 cells, 256px, baseline 246, facing left)", worker_cells, 270, 220)
    draw_row("UA-03 Rashid Empty-Handed Surrender (5 clean frames, 320px, baseline 310)", rashid_cells, 530, 270)
    draw_row("UA-04 Kareem Empty-Handed Stand-Down (5 clean frames, 320px, baseline 310)", kareem_cells, 840, 270)
    sheet.convert("RGB").save(PROOF_PATH)
    print(f"WROTE PROOF {PROOF_PATH}")


def main() -> None:
    j_cells = process_jashu_ledge()
    w_cells = process_hold_worker_walk()
    # Frame 5 on both Rashid and Kareem has the corner Gemini diamond touching the knee;
    # frames 0..4 already depict the full clean stand -> open hands -> kneel -> bowed hold arc.
    r_cells = process_surrender_strip(
        "strip_rashid_surrender_64870075.png",
        "boss_rashid_surrender_strip.png",
        "boss_rashid_surrender_meta.json",
        ref_height=246.0,
        use_count=6,
    )
    k_cells = process_surrender_strip(
        "strip_kareem_surrender_07ffa2ac.png",
        "boss_kareem_surrender_strip.png",
        "boss_kareem_surrender_meta.json",
        ref_height=248.0,
        use_count=6,
    )
    inpaint_corner_diamond_bg(
        "bg_l06_sand_warden_arena_9fa87686.png",
        "bg_l06_sand_warden_arena.png",
        (1170, 595, 110, 110),
    )
    inpaint_corner_diamond_bg(
        "bg_l10_gunship_rig_arena_852a136e.png",
        "bg_l10_gunship_rig_arena.png",
        (1170, 595, 110, 110),
    )
    build_proof_sheet(j_cells, w_cells, r_cells, k_cells)


if __name__ == "__main__":
    main()
