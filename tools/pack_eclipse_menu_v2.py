#!/usr/bin/env python3
"""Packs the reference-matched Eclipse Parallax Title Screen plates into
assets/textures/title_menu/ without modifying any raw_art/ originals.
Outputs a dark-navy audit contact sheet to raw_art/_audit_sheets/eclipse_parallax_check.png.
"""

from __future__ import annotations

from collections import deque
from pathlib import Path
import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "raw_art"
OUT_DIR = ROOT / "assets" / "textures" / "title_menu"
AUDIT_DIR = RAW / "_audit_sheets"

BG_SRC = Path(
    r"C:\Users\4N0NYM0U5\.gemini\antigravity\brain\fb4f8f89-a525-4d2e-8870-e424be3711ae\egyptian_horror_menu_background_1798104175918.jpg"
)
ASSET_04 = RAW / "Asset 04 — Jashu, the explorer.png"
ASSET_05 = RAW / "Asset 05 — The Pharaoh's final guardian.png"
ASSET_06 = RAW / "Asset 06 — Foreground architecture and ruined statues.png"
ASSET_07 = RAW / "Asset 07 — The cursed treasure collection.png"
LOGO_SRC = ROOT / "assets" / "sprites" / "ui" / "title_logo.png"


def _clear_corner_green(rgb: np.ndarray, frac_w: float = 0.14, frac_h: float = 0.14) -> np.ndarray:
    out = rgb.copy()
    h, w = out.shape[:2]
    x0 = int(w * (1.0 - frac_w))
    y0 = int(h * (1.0 - frac_h))
    out[y0:, x0:] = (0, 255, 0)
    return out


def _chroma_key_flood(
    rgb: np.ndarray,
    g_min: int = 160,
    diff_min: int = 65,
    interior_g_min: int = 175,
    interior_diff_min: int = 85,
) -> np.ndarray:
    """Removes neon #00FF00 background via border flood-fill plus interior vivid-green
    clearing (preserving turquoise/emerald collars and bronze patina), then despills edges."""
    h, w = rgb.shape[:2]
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    diff = g - np.maximum(r, b)

    is_green_soft = (g >= g_min) & (diff >= diff_min)
    # Flood fill from all 4 outer borders.
    visited = np.zeros((h, w), dtype=bool)
    bg = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_green_soft[y, x] and not visited[y, x]:
                visited[y, x] = True
                bg[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if is_green_soft[y, x] and not visited[y, x]:
                visited[y, x] = True
                bg[y, x] = True
                q.append((y, x))
    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx]:
                visited[ny, nx] = True
                if is_green_soft[ny, nx]:
                    bg[ny, nx] = True
                    q.append((ny, nx))

    # Clear enclosed neon-green pockets (armpit gaps, khopesh staff holes, rope loops).
    is_green_vivid = (g >= interior_g_min) & (diff >= interior_diff_min)
    bg = bg | is_green_vivid

    # Remove tiny isolated alpha specks outside the main silhouette via connected components.
    fg = (~bg).astype(np.uint8)
    alpha = fg * 255

    # Soften 1-px outer green fringe & apply despill within 4 px of transparency.
    dist = cv2.distanceTransform(fg, cv2.DIST_L2, 3)
    edge_zone = (dist > 0.0) & (dist <= 3.5)
    out = rgb.copy().astype(np.float32)

    # Clear pure green halo pixels sitting right on the outer boundary.
    halo = (dist > 0.0) & (dist <= 1.8) & (diff >= 28) & (g >= 115)
    alpha[halo] = 0
    fg = (alpha > 0).astype(np.uint8)
    dist = cv2.distanceTransform(fg, cv2.DIST_L2, 3)
    edge_zone = (dist > 0.0) & (dist <= 4.0)

    # Despill green bias gently on edge zone (clamp G toward max(R, B)).
    max_rb = np.maximum(out[:, :, 0], out[:, :, 2])
    spill = np.clip(out[:, :, 1] - max_rb, 0.0, 255.0)
    despill_mask = edge_zone & (spill > 4.0)
    out[:, :, 1] = np.where(despill_mask, max_rb + spill * 0.12, out[:, :, 1])

    # Crisp 1-px anti-alias feather on outer alpha contour.
    alpha_f = alpha.astype(np.float32)
    alpha_f = np.where((dist > 0.0) & (dist < 1.2), np.minimum(alpha_f, 185.0), alpha_f)

    rgba = np.dstack([np.clip(out, 0, 255).astype(np.uint8), np.clip(alpha_f, 0, 255).astype(np.uint8)])
    return rgba


def _keep_largest_component(rgba: np.ndarray, min_area: int = 800) -> np.ndarray:
    alpha = (rgba[:, :, 3] > 20).astype(np.uint8)
    num, labels, stats, _ = cv2.connectedComponentsWithStats(alpha, connectivity=8)
    if num <= 1:
        return rgba
    keep = np.zeros_like(alpha, dtype=bool)
    for i in range(1, num):
        if int(stats[i, cv2.CC_STAT_AREA]) >= min_area:
            keep |= labels == i
    out = rgba.copy()
    out[~keep, 3] = 0
    return out


def _tight_crop(rgba: np.ndarray, pad: int = 12) -> np.ndarray:
    ys, xs = np.where(rgba[:, :, 3] > 16)
    if ys.size == 0:
        return rgba
    h, w = rgba.shape[:2]
    y0 = max(0, int(ys.min()) - pad)
    y1 = min(h, int(ys.max()) + pad + 1)
    x0 = max(0, int(xs.min()) - pad)
    x1 = min(w, int(xs.max()) + pad + 1)
    return rgba[y0:y1, x0:x1]


def _fit_max_height(rgba: np.ndarray, max_h: int) -> np.ndarray:
    h, w = rgba.shape[:2]
    if h <= max_h:
        return rgba
    nw = max(1, int(round(w * (max_h / float(h)))))
    return cv2.resize(rgba, (nw, max_h), interpolation=cv2.INTER_AREA)


def _strip_jashu_sand_slab(rgba: np.ndarray) -> np.ndarray:
    """Cleanly removes the stone slab beneath Jashu's dark brown boots using a sharp
    sole polygon traced in normalized raw-crop coordinates plus color safety check."""
    out = rgba.copy()
    h, w = out.shape[:2]
    # Trace strict bottom shadow/slab mask strictly below the two dark leather boot soles.
    # Anything below these lines in normalized coords of the raw crop is slab/cast shadow:
    # Left boot sits roughly x in [0.16..0.38], sole ends ~y=0.945 (right heel edge ~0.925).
    # Right boot sits roughly x in [0.54..0.85], sole ends ~y=0.972 (toe at ~0.958).
    ys = np.arange(h)[:, None].astype(np.float32) / max(1.0, float(h - 1))
    xs = np.arange(w)[None, :].astype(np.float32) / max(1.0, float(w - 1))
    arr = out.astype(np.float32)
    lum = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]

    # Erase flat light-tan slab pixels outside dark boot ink lines in the bottom 15%.
    in_band = ys >= 0.86
    # Outside left/right boot x-spans in the bottom slab band: always slab.
    far_left_slab = in_band & (xs < 0.155)
    mid_gap_slab = in_band & (xs > 0.385) & (xs < 0.525) & (ys > 0.885)
    right_heel_under = (xs >= 0.525) & (xs < 0.85) & (ys > 0.974)
    left_under = (xs >= 0.155) & (xs <= 0.385) & (ys > 0.942)
    # Also erase bright sandy cast-shadow wedge inside bottom strip.
    bright_tan = in_band & (ys > 0.895) & (lum > 118.0) & ((arr[:, :, 0] - arr[:, :, 2]) > 14.0)
    # Clear brownish cast shadow directly between the left boot toe and right boot heel.
    shadow_floor = (ys > 0.905) & (xs > 0.335) & (xs < 0.545) & (lum > 72.0)
    shadow_left_toe = (ys > 0.922) & (xs < 0.255) & (lum > 75.0)
    erase = far_left_slab | mid_gap_slab | right_heel_under | left_under | bright_tan | shadow_floor | shadow_left_toe

    keep = ((out[:, :, 3] > 16) & ~erase).astype(np.uint8)
    # Keep only pixels connected to Jashu's main body (removes floating slab shards).
    num, labels, stats, _ = cv2.connectedComponentsWithStats(keep, connectivity=8)
    if num > 1:
        main_lbl = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
        keep = (labels == main_lbl).astype(np.uint8)
    out[:, :, 3] = np.where(keep > 0, out[:, :, 3], 0)
    return _tight_crop(out, pad=10)


def _extract_x_segments(rgba: np.ndarray, expected: int) -> list[np.ndarray]:
    """Splits a horizontal chroma-keyed prop sheet into `expected` items by empty X columns."""
    col_has = (rgba[:, :, 3] > 24).any(axis=0)
    segs: list[tuple[int, int]] = []
    in_seg = False
    s0 = 0
    for x, v in enumerate(col_has):
        if v and not in_seg:
            in_seg = True
            s0 = x
        elif not v and in_seg:
            in_seg = False
            if x - s0 >= 30:
                segs.append((s0, x))
    if in_seg and len(col_has) - s0 >= 30:
        segs.append((s0, len(col_has)))
    if len(segs) != expected:
        print(f"WARNING: expected {expected} horizontal segments, found {len(segs)}: {segs}")
    return [_tight_crop(rgba[:, x0:x1], pad=10) for x0, x1 in segs]


def _despill_logo_corona(src: Path, dst: Path) -> None:
    im = Image.open(src).convert("RGBA")
    arr = np.array(im, dtype=np.float32)
    h = arr.shape[0]
    ys = np.arange(h)[:, None]
    r, g, b, a = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2], arr[:, :, 3]
    # Remove lingering neon lime/green corona tint around the black eclipse disc.
    green_excess = g - np.maximum(r, b)
    mask = (a > 10) & (green_excess > 3.0)
    arr[:, :, 0] = np.where(mask, np.minimum(255.0, r + green_excess * 0.30), r)
    arr[:, :, 1] = np.where(mask, np.maximum(r, b) * 0.90, g)
    # Warm upper corona yellow-lime bias softly toward antique amber-gold.
    corona = (ys < int(h * 0.56)) & (a > 10) & (b < 130.0) & (arr[:, :, 1] > arr[:, :, 0] * 0.84)
    arr[:, :, 1] = np.where(corona, arr[:, :, 0] * 0.82, arr[:, :, 1])
    fringe = (a > 0) & (a < 170) & (green_excess > 12.0)
    arr[:, :, 3] = np.where(fringe, 0.0, a)
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA").save(dst, "PNG")


def _make_audit_sheet(items: list[tuple[str, np.ndarray]]) -> None:
    AUDIT_DIR.mkdir(parents=True, exist_ok=True)
    cell_w, cell_h = 460, 420
    cols = 3
    rows = (len(items) + cols - 1) // cols
    canvas = np.full((rows * cell_h, cols * cell_w, 3), (16, 20, 31), dtype=np.uint8)
    for idx, (label, img) in enumerate(items):
        ry = (idx // cols) * cell_h
        rx = (idx % cols) * cell_w
        if img.shape[2] == 3:
            rgb = img
            a = np.full(img.shape[:2], 1.0, dtype=np.float32)
        else:
            rgb = img[:, :, :3]
            a = img[:, :, 3:4].astype(np.float32) / 255.0
        ih, iw = rgb.shape[:2]
        scale = min((cell_w - 28) / float(iw), (cell_h - 52) / float(ih))
        nw, nh = max(1, int(iw * scale)), max(1, int(ih * scale))
        rs = cv2.resize(rgb, (nw, nh), interpolation=cv2.INTER_AREA).astype(np.float32)
        ra = cv2.resize(a, (nw, nh), interpolation=cv2.INTER_AREA)
        if ra.ndim == 2:
            ra = ra[:, :, None]
        y0 = ry + 36 + (cell_h - 52 - nh) // 2
        x0 = rx + (cell_w - nw) // 2
        patch = canvas[y0:y0 + nh, x0:x0 + nw].astype(np.float32)
        canvas[y0:y0 + nh, x0:x0 + nw] = np.clip(rs * ra + patch * (1.0 - ra), 0, 255).astype(np.uint8)
        cv2.rectangle(canvas, (rx + 4, ry + 4), (rx + cell_w - 4, ry + cell_h - 4), (60, 52, 34), 1)
        cv2.putText(canvas, f"{label} ({iw}x{ih})", (rx + 14, ry + 24), cv2.FONT_HERSHEY_SIMPLEX, 0.56, (236, 205, 126), 1, cv2.LINE_AA)
    out_p = AUDIT_DIR / "eclipse_parallax_check.png"
    Image.fromarray(canvas, mode="RGB").save(out_p, "PNG")
    print(f"[AUDIT] {out_p} ({canvas.shape[1]}x{canvas.shape[0]})")


def main() -> int:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    audit_items: list[tuple[str, np.ndarray]] = []

    # 1. Master eclipse temple background (2112x1188 RGB PNG, 10% parallax overscan).
    bg = np.array(Image.open(BG_SRC).convert("RGB"))
    bg_2112 = cv2.resize(bg, (2112, 1188), interpolation=cv2.INTER_LANCZOS4)
    Image.fromarray(bg_2112, mode="RGB").save(OUT_DIR / "eclipse_menu_bg.png", "PNG", optimize=True)
    print(f"[BG]    eclipse_menu_bg.png {bg_2112.shape[1]}x{bg_2112.shape[0]}")
    audit_items.append(("eclipse_menu_bg", bg_2112))

    # 2. Royal Pharaoh Mummy Guardian (Asset 05) — keep full silhouette + khopesh staff!
    a5 = _clear_corner_green(np.array(Image.open(ASSET_05).convert("RGB")), 0.19, 0.19)
    mummy = _tight_crop(_keep_largest_component(_chroma_key_flood(a5, 155, 60, 172, 82), min_area=1200), pad=12)
    mummy = _fit_max_height(mummy, 1080)
    Image.fromarray(mummy, mode="RGBA").save(OUT_DIR / "eclipse_menu_mummy.png", "PNG", optimize=True)
    print(f"[MUMMY] eclipse_menu_mummy.png {mummy.shape[1]}x{mummy.shape[0]}")
    audit_items.append(("eclipse_menu_mummy", mummy))

    # 3. Jashu Explorer 3/4 rear view (Asset 04) — strip sandy base slab cleanly!
    a4 = _clear_corner_green(np.array(Image.open(ASSET_04).convert("RGB")), 0.20, 0.19)
    jashu_raw = _tight_crop(_keep_largest_component(_chroma_key_flood(a4, 155, 60, 172, 82), min_area=1200), pad=10)
    jashu = _strip_jashu_sand_slab(jashu_raw)
    jashu = _fit_max_height(jashu, 960)
    Image.fromarray(jashu, mode="RGBA").save(OUT_DIR / "eclipse_menu_jashu.png", "PNG", optimize=True)
    print(f"[JASHU] eclipse_menu_jashu.png {jashu.shape[1]}x{jashu.shape[0]}")
    audit_items.append(("eclipse_menu_jashu", jashu))

    # 4. Asset 06: column #2 (index 1) & fallen pharaoh head #7 (index 6).
    a6 = _clear_corner_green(np.array(Image.open(ASSET_06).convert("RGB")), 0.14, 0.22)
    a6_rgba = _chroma_key_flood(a6, 155, 62, 175, 85)
    segs = _extract_x_segments(a6_rgba, 7)
    pillar = _fit_max_height(segs[1], 920)
    pharaoh_head = _fit_max_height(segs[6], 480)
    Image.fromarray(pillar, mode="RGBA").save(OUT_DIR / "eclipse_fg_pillar.png", "PNG", optimize=True)
    Image.fromarray(pharaoh_head, mode="RGBA").save(OUT_DIR / "eclipse_fg_pharaoh_head.png", "PNG", optimize=True)
    print(f"[PROP]  eclipse_fg_pillar.png {pillar.shape[1]}x{pillar.shape[0]}")
    print(f"[PROP]  eclipse_fg_pharaoh_head.png {pharaoh_head.shape[1]}x{pharaoh_head.shape[0]}")
    audit_items.append(("eclipse_fg_pillar", pillar))
    audit_items.append(("eclipse_fg_pharaoh_head", pharaoh_head))

    # 5. Asset 07: top-right Anubis ornate bronze treasure chest ONLY (keep largest CC!).
    a7 = np.array(Image.open(ASSET_07).convert("RGB"))
    h7, w7 = a7.shape[:2]
    chest_crop = a7[0:int(h7 * 0.44), int(w7 * 0.74):w7]
    chest_rgba = _chroma_key_flood(chest_crop, 155, 62, 175, 85)
    alpha_c = (chest_rgba[:, :, 3] > 20).astype(np.uint8)
    num_c, labels_c, stats_c, _ = cv2.connectedComponentsWithStats(alpha_c, connectivity=8)
    if num_c > 1:
        best_c = 1 + int(np.argmax(stats_c[1:, cv2.CC_STAT_AREA]))
        chest_rgba[:, :, 3] = np.where(labels_c == best_c, chest_rgba[:, :, 3], 0)
    chest = _fit_max_height(_tight_crop(chest_rgba, pad=10), 420)
    Image.fromarray(chest, mode="RGBA").save(OUT_DIR / "eclipse_fg_chest.png", "PNG", optimize=True)
    print(f"[PROP]  eclipse_fg_chest.png {chest.shape[1]}x{chest.shape[0]}")
    audit_items.append(("eclipse_fg_chest", chest))

    # 6. Clean despilled copy of title logo (original assets/sprites/ui/title_logo.png untouched).
    _despill_logo_corona(LOGO_SRC, OUT_DIR / "eclipse_title_logo.png")
    logo_arr = np.array(Image.open(OUT_DIR / "eclipse_title_logo.png").convert("RGBA"))
    print(f"[LOGO]  eclipse_title_logo.png {logo_arr.shape[1]}x{logo_arr.shape[0]}")
    audit_items.append(("eclipse_title_logo", logo_arr))

    _make_audit_sheet(audit_items)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
