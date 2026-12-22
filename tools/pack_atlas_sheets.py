#!/usr/bin/env python3
"""Slice and clean the 4 credit-saving prop & VFX atlas sheets inside raw_art/.

Solid prop sheets (#00FF00):
  - sheet_props_tombs.png     (1x5): wall_relief, museum_statue, stone_pillar, oath_stone, lane_portal_arch
  - sheet_props_dock_camp.png (2x2): shipping_barrels, ancient_crate, workbench, wood_support
  - sheet_props_fixtures.png  (1x5): brazier, checkpoint_lamp, mooring_bollard, padlock, cell_switch

Black VFX sheet (#000000):
  - sheet_vfx_black.png       (3x2): dust_cloud, poison_gas, explosion_burst, alert_flare, laser_beam, sand_wave

Generates audit proof sheets in raw_art/_audit_sheets/:
  - props_batch_check.png
  - vfx_batch_check.png
"""

from __future__ import annotations

from collections import deque
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

from remove_gemini_wm import remove_gemini_watermark

ROOT = Path(__file__).resolve().parent.parent
RAW_ROOT = ROOT / "raw_art"
OUT_PROPS = ROOT / "assets" / "sprites" / "props"
OUT_VFX = ROOT / "assets" / "sprites" / "vfx"
PROOF_DIR = RAW_ROOT / "_audit_sheets"

SHEET_TOMBS = "sheet_props_tombs.png"
SHEET_DOCK = "sheet_props_dock_camp.png"
SHEET_FIXTURES = "sheet_props_fixtures.png"
SHEET_VFX = "sheet_vfx_black.png"

TOMBS_NAMES = [
    "prop_wall_relief.png",
    "prop_museum_statue.png",
    "prop_stone_pillar.png",
    "prop_oath_stone.png",
    "prop_lane_portal_arch.png",
]
DOCK_NAMES = [
    ["prop_shipping_barrels.png", "prop_ancient_crate.png"],
    ["prop_workbench.png", "prop_wood_support.png"],
]
FIXTURES_NAMES = [
    "prop_brazier.png",
    "prop_checkpoint_lamp.png",
    "prop_mooring_bollard.png",
    "prop_padlock.png",
    "prop_cell_switch.png",
]
VFX_NAMES = [
    ["vfx_dust_cloud.png", "vfx_poison_gas.png", "vfx_explosion_burst.png"],
    ["vfx_alert_flare.png", "vfx_laser_beam.png", "vfx_sand_wave.png"],
]


def _clear_corner_wm_green(rgb: np.ndarray) -> np.ndarray:
    out = rgb.copy()
    h, w, _ = out.shape
    out_img, _ = remove_gemini_watermark(out)
    # Also ensure extreme bottom-right sparkle pixel cluster is neutralized if predominantly green background.
    y0, x0 = int(h * 0.90), int(w * 0.93)
    patch = out_img[y0:h, x0:w]
    g_ratio = np.mean((patch[..., 1] >= 150) & ((patch[..., 1].astype(np.int16) - np.maximum(patch[..., 0], patch[..., 2]).astype(np.int16)) >= 50))
    if g_ratio >= 0.45:
        out_img[y0:h, x0:w] = np.array([0, 255, 0], dtype=np.uint8)
    return out_img


def _clear_corner_wm_black(rgb: np.ndarray) -> np.ndarray:
    out_img, _ = remove_gemini_watermark(rgb.copy())
    h, w, _ = out_img.shape
    y0, x0 = int(h * 0.91), int(w * 0.93)
    lum = 0.299 * out_img[y0:h, x0:w, 0] + 0.587 * out_img[y0:h, x0:w, 1] + 0.114 * out_img[y0:h, x0:w, 2]
    if float(np.mean(lum < 45.0)) >= 0.55:
        out_img[y0:h, x0:w] = 0
    return out_img


def _find_splits(profile: np.ndarray, count: int) -> list[int]:
    """Return [0, s1, ..., s_{count-1}, L] along projection valleys near ideal equal splits."""
    length = len(profile)
    splits = [0]
    for k in range(1, count):
        ideal = int(round(length * k / count))
        rad = max(12, int(length * 0.14 / count * 1.4))
        lo = max(splits[-1] + 32, ideal - rad)
        hi = min(length - 32, ideal + rad)
        if lo >= hi:
            splits.append(ideal)
            continue
        seg = profile[lo:hi]
        min_v = float(seg.min())
        # Prefer center of the widest flat near-minimum empty gap.
        near = np.where(seg <= min_v + max(1.0, min_v * 0.05))[0]
        if len(near) == 0:
            splits.append(ideal)
            continue
        best_run = (int(near[0]), int(near[0]))
        cur_s = int(near[0])
        prev = int(near[0])
        for idx in near[1:]:
            ii = int(idx)
            if ii == prev + 1:
                prev = ii
            else:
                if (prev - cur_s) > (best_run[1] - best_run[0]):
                    best_run = (cur_s, prev)
                cur_s = ii
                prev = ii
        if (prev - cur_s) > (best_run[1] - best_run[0]):
            best_run = (cur_s, prev)
        splits.append(lo + (best_run[0] + best_run[1]) // 2)
    splits.append(length)
    return splits


def _find_island_splits(fg: np.ndarray, expected: int, pad: int = 18) -> list[int] | None:
    """Split on actual empty vertical gaps between foreground islands (handles uneven widths)."""
    col_fg = fg.sum(axis=0) > 8
    segs: list[tuple[int, int]] = []
    in_s = False
    start = 0
    for x, val in enumerate(col_fg):
        if val and not in_s:
            in_s = True
            start = x
        elif not val and in_s:
            in_s = False
            if x - start > 24:
                segs.append((start, x))
    if in_s and len(col_fg) - start > 24:
        segs.append((start, len(col_fg)))
    if len(segs) != expected:
        return None
    w = fg.shape[1]
    splits = [max(0, segs[0][0] - pad)]
    for i in range(len(segs) - 1):
        splits.append((segs[i][1] + segs[i + 1][0]) // 2)
    splits.append(min(w, segs[-1][1] + pad))
    return splits


def _border_flood_chroma(cell_rgb: np.ndarray, clear_arch_cavity: bool = False) -> np.ndarray:
    """Outer-border + pure-neon-seed flood-fill removing #00FF00 cavities while keeping emerald lamps intact."""
    h, w, _ = cell_rgb.shape
    r = cell_rgb[..., 0].astype(np.int16)
    g = cell_rgb[..., 1].astype(np.int16)
    b = cell_rgb[..., 2].astype(np.int16)
    max_rb = np.maximum(r, b)
    # Only blaze-lime neon green (G-maxRB >= 105) seeds interior holes; cell_switch lamp peaks at G-maxRB == 62.
    is_pure_neon = (g >= 185) & ((g - max_rb) >= 105)
    is_bg_cand = (g >= 145) & ((g - max_rb) >= 58)

    bg = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        if is_bg_cand[0, x] and not bg[0, x]:
            bg[0, x] = True
            q.append((0, x))
        if is_bg_cand[h - 1, x] and not bg[h - 1, x]:
            bg[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_bg_cand[y, 0] and not bg[y, 0]:
            bg[y, 0] = True
            q.append((y, 0))
        if is_bg_cand[y, w - 1] and not bg[y, w - 1]:
            bg[y, w - 1] = True
            q.append((y, w - 1))
    # Seed interior enclosed neon-green cavities (brazier legs, padlock loop, chain links, workbench, lamp cage, statue armpits, arch).
    nys, nxs = np.where(is_pure_neon)
    for py, px in zip(nys.tolist(), nxs.tolist()):
        if not bg[py, px]:
            bg[py, px] = True
            q.append((py, px))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_bg_cand[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    _ = clear_arch_cavity

    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[..., :3] = cell_rgb
    rgba[..., 3] = np.where(bg, 0, 255).astype(np.uint8)

    # 2-pass boundary-only green despill + fringe trim (keeps interior cell-switch green lamp untouched!).
    for _pass in range(2):
        alpha_on = rgba[..., 3] > 0
        pad = np.pad(alpha_on, 1, mode="constant", constant_values=False)
        edge = alpha_on & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
        rf = rgba[..., 0].astype(np.int16)
        gf = rgba[..., 1].astype(np.int16)
        bf = rgba[..., 2].astype(np.int16)
        mrb = np.maximum(rf, bf)
        # Drop pure neon fringe pixels directly touching transparency.
        drop = edge & (gf >= 145) & ((gf - mrb) >= 52)
        rgba[drop, 3] = 0
        # Despill subtle green bounce strictly along remaining outer border pixels.
        spill = edge & (~drop) & (gf > mrb)
        rgba[spill, 1] = np.minimum(rgba[spill, 1], np.maximum(rgba[spill, 0], rgba[spill, 2]))

    # Remove tiny isolated dust specks (< 25 px).
    alpha_on = rgba[..., 3] > 0
    seen = ~alpha_on
    for sy in range(h):
        for sx in range(w):
            if seen[sy, sx]:
                continue
            comp = []
            cq = deque([(sy, sx)])
            seen[sy, sx] = True
            while cq:
                py, px = cq.popleft()
                comp.append((py, px))
                for ny, nx in ((py - 1, px), (py + 1, px), (py, px - 1), (py, px + 1)):
                    if 0 <= ny < h and 0 <= nx < w and not seen[ny, nx]:
                        seen[ny, nx] = True
                        cq.append((ny, nx))
            if len(comp) < 25:
                for py, px in comp:
                    rgba[py, px, 3] = 0
    return rgba


def _trim_and_save_prop(rgba: np.ndarray, dst_name: str, max_dim: int = 768) -> tuple[int, int]:
    ys, xs = np.where(rgba[..., 3] > 0)
    if len(ys) == 0:
        raise RuntimeError(f"Empty cutout produced for {dst_name}")
    h, w, _ = rgba.shape
    y0 = max(0, int(ys.min()) - 6)
    y1 = min(h, int(ys.max()) + 7)
    x0 = max(0, int(xs.min()) - 6)
    x1 = min(w, int(xs.max()) + 7)
    im = Image.fromarray(rgba[y0:y1, x0:x1], mode="RGBA")
    if max(im.size) > max_dim:
        sc = max_dim / float(max(im.size))
        im = im.resize((max(1, int(round(im.size[0] * sc))), max(1, int(round(im.size[1] * sc)))), Image.Resampling.LANCZOS)
    OUT_PROPS.mkdir(parents=True, exist_ok=True)
    im.save(OUT_PROPS / dst_name, "PNG")
    return im.size


def _process_vfx_cell(cell_rgb: np.ndarray, dst_name: str, max_dim: int = 512) -> tuple[int, int]:
    h, w, _ = cell_rgb.shape
    rgb_f = cell_rgb.astype(np.float32) / 255.0
    # Smooth 6% outer black feather so zero rectangular card edges appear under additive blend.
    fy = max(4, int(round(h * 0.06)))
    fx = max(4, int(round(w * 0.06)))
    wy = np.ones(h, dtype=np.float32)
    wx = np.ones(w, dtype=np.float32)
    ry = 0.5 - 0.5 * np.cos(np.linspace(0.0, 1.0, fy, dtype=np.float32) * np.pi)
    rx = 0.5 - 0.5 * np.cos(np.linspace(0.0, 1.0, fx, dtype=np.float32) * np.pi)
    wy[:fy] = ry
    wy[h - fy:] = ry[::-1]
    wx[:fx] = rx
    wx[w - fx:] = rx[::-1]
    mask = wy[:, None] * wx[None, :]
    rgb_f *= mask[:, :, None]

    # Luminance-to-alpha so every VFX works seamlessly in both alpha and additive blend.
    lum = 0.299 * rgb_f[..., 0] + 0.587 * rgb_f[..., 1] + 0.114 * rgb_f[..., 2]
    max_ch = np.max(rgb_f, axis=2)
    alpha = np.clip((np.maximum(lum, max_ch * 0.85) - 0.035) / 0.965, 0.0, 1.0)
    # Un-premultiply mildly to preserve vivid orange/green/white luminance without muddy fringes.
    safe_a = np.maximum(alpha, 0.28)[:, :, None]
    out_rgb = np.clip(rgb_f / safe_a, 0.0, 1.0)
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[..., :3] = (out_rgb * 255.0).astype(np.uint8)
    rgba[..., 3] = (alpha * 255.0).astype(np.uint8)

    im = Image.fromarray(rgba, mode="RGBA")
    if max(im.size) > max_dim:
        sc = max_dim / float(max(im.size))
        im = im.resize((max(1, int(round(im.size[0] * sc))), max(1, int(round(im.size[1] * sc)))), Image.Resampling.LANCZOS)
    OUT_VFX.mkdir(parents=True, exist_ok=True)
    im.save(OUT_VFX / dst_name, "PNG")
    return im.size


def _make_checker(w: int, h: int, tile: int = 16) -> Image.Image:
    yy, xx = np.mgrid[0:h, 0:w]
    odd = ((xx // tile) + (yy // tile)) % 2 == 1
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    arr[..., :3] = np.where(odd[..., None], np.array([34, 38, 48]), np.array([22, 26, 34]))
    arr[..., 3] = 255
    return Image.fromarray(arr, mode="RGBA")


def _write_proof_sheets(prop_items: list[tuple[str, tuple[int, int]]], vfx_items: list[tuple[str, tuple[int, int]]]) -> None:
    PROOF_DIR.mkdir(parents=True, exist_ok=True)
    # 1. Props proof sheet on dark checkerboard with red bottom baseline.
    cols, rows = 5, 3
    cw, ch = 260, 260
    pw, ph = cols * cw + 40, rows * ch + 60
    canvas = _make_checker(pw, ph, 16)
    draw = ImageDraw.Draw(canvas)
    for idx, (fname, sz) in enumerate(prop_items):
        p = OUT_PROPS / fname
        if not p.exists():
            continue
        r, c = idx // cols, idx % cols
        ox, oy = 20 + c * cw, 30 + r * ch
        base_y = oy + ch - 38
        draw.line([ox + 12, base_y, ox + cw - 12, base_y], fill=(230, 60, 60, 220), width=2)
        im = Image.open(p).convert("RGBA")
        sc = min((cw - 32) / max(1, im.width), (ch - 68) / max(1, im.height))
        thumb = im.resize((max(1, int(im.width * sc)), max(1, int(im.height * sc))), Image.Resampling.LANCZOS)
        canvas.paste(thumb, (ox + (cw - thumb.width) // 2, base_y - thumb.height), thumb)
        draw.text((ox + 10, oy + ch - 30), f"{fname.replace('prop_', '').replace('.png', '')}", fill=(240, 210, 130, 255))
        draw.text((ox + 10, oy + ch - 16), f"{sz[0]}x{sz[1]}", fill=(180, 195, 220, 255))
    canvas.save(PROOF_DIR / "props_batch_check.png", "PNG")

    # 2. VFX proof sheet on deep #080A0F slate.
    vw, vh = 3 * 300 + 40, 2 * 260 + 60
    vcanvas = Image.new("RGBA", (vw, vh), (8, 10, 15, 255))
    vdraw = ImageDraw.Draw(vcanvas)
    for idx, (fname, sz) in enumerate(vfx_items):
        p = OUT_VFX / fname
        if not p.exists():
            continue
        r, c = idx // 3, idx % 3
        ox, oy = 20 + c * 300, 30 + r * 260
        im = Image.open(p).convert("RGBA")
        sc = min(268 / max(1, im.width), 204 / max(1, im.height))
        thumb = im.resize((max(1, int(im.width * sc)), max(1, int(im.height * sc))), Image.Resampling.LANCZOS)
        vcanvas.paste(thumb, (ox + (280 - thumb.width) // 2, oy + (208 - thumb.height) // 2), thumb)
        vdraw.rectangle([ox, oy, ox + 280, oy + 208], outline=(60, 72, 92, 180), width=1)
        vdraw.text((ox + 6, oy + 214), f"{fname} ({sz[0]}x{sz[1]})", fill=(240, 210, 130, 255))
    vcanvas.save(PROOF_DIR / "vfx_batch_check.png", "PNG")
    print(f"[OK] PROOF: {(PROOF_DIR / 'props_batch_check.png').relative_to(ROOT)}")
    print(f"[OK] PROOF: {(PROOF_DIR / 'vfx_batch_check.png').relative_to(ROOT)}")


def _green_fg_mask(rgb: np.ndarray) -> np.ndarray:
    r = rgb[..., 0].astype(np.int16)
    g = rgb[..., 1].astype(np.int16)
    b = rgb[..., 2].astype(np.int16)
    return ~((g >= 165) & ((g - np.maximum(r, b)) >= 75))


def pack_all_sheets(images: dict[str, Path] | None = None, force: bool = False) -> dict[str, tuple[int, int]]:
    results: dict[str, tuple[int, int]] = {}
    if images is None:
        images = {p.name.lower(): p for p in RAW_ROOT.rglob("*.png") if "_audit_sheets" not in str(p)}

    prop_proof: list[tuple[str, tuple[int, int]]] = []
    vfx_proof: list[tuple[str, tuple[int, int]]] = []

    def _run_1x5(sheet_key: str, names: list[str]) -> None:
        src = images.get(sheet_key)
        if src is None:
            return
        all_fresh = (not force) and all((OUT_PROPS / n).exists() and (OUT_PROPS / n).stat().st_mtime >= src.stat().st_mtime for n in names)
        if all_fresh:
            for n in names:
                sz = Image.open(OUT_PROPS / n).size
                results[n] = sz
                prop_proof.append((n, sz))
            return
        rgb = _clear_corner_wm_green(np.array(Image.open(src).convert("RGB"), dtype=np.uint8))
        fg = _green_fg_mask(rgb)
        col_splits = _find_island_splits(fg, len(names))
        if col_splits is None:
            col_splits = _find_splits(fg.sum(axis=0), len(names))
        for i, dst_name in enumerate(names):
            cell = rgb[:, col_splits[i]:col_splits[i + 1]]
            rgba = _border_flood_chroma(cell, clear_arch_cavity=(dst_name == "prop_lane_portal_arch.png"))
            sz = _trim_and_save_prop(rgba, dst_name)
            results[dst_name] = sz
            prop_proof.append((dst_name, sz))
            print(f"[OK] PROP: {dst_name} {sz[0]}x{sz[1]}")

    _run_1x5(SHEET_TOMBS, TOMBS_NAMES)

    # 2x2 Dock & Camp sheet
    src_dock = images.get(SHEET_DOCK)
    if src_dock is not None:
        flat_dock = DOCK_NAMES[0] + DOCK_NAMES[1]
        all_fresh = (not force) and all((OUT_PROPS / n).exists() and (OUT_PROPS / n).stat().st_mtime >= src_dock.stat().st_mtime for n in flat_dock)
        if all_fresh:
            for n in flat_dock:
                sz = Image.open(OUT_PROPS / n).size
                results[n] = sz
                prop_proof.append((n, sz))
        else:
            rgb = _clear_corner_wm_green(np.array(Image.open(src_dock).convert("RGB"), dtype=np.uint8))
            fg = _green_fg_mask(rgb)
            row_splits = _find_splits(fg.sum(axis=1), 2)
            for ri in range(2):
                band = rgb[row_splits[ri]:row_splits[ri + 1], :]
                band_fg = fg[row_splits[ri]:row_splits[ri + 1], :]
                col_splits = _find_splits(band_fg.sum(axis=0), 2)
                for ci in range(2):
                    dst_name = DOCK_NAMES[ri][ci]
                    cell = band[:, col_splits[ci]:col_splits[ci + 1]]
                    rgba = _border_flood_chroma(cell, clear_arch_cavity=False)
                    sz = _trim_and_save_prop(rgba, dst_name)
                    results[dst_name] = sz
                    prop_proof.append((dst_name, sz))
                    print(f"[OK] PROP: {dst_name} {sz[0]}x{sz[1]}")

    _run_1x5(SHEET_FIXTURES, FIXTURES_NAMES)

    # 3x2 Black VFX sheet
    src_vfx = images.get(SHEET_VFX)
    if src_vfx is not None:
        flat_vfx = VFX_NAMES[0] + VFX_NAMES[1]
        all_fresh = (not force) and all((OUT_VFX / n).exists() and (OUT_VFX / n).stat().st_mtime >= src_vfx.stat().st_mtime for n in flat_vfx)
        if all_fresh:
            for n in flat_vfx:
                sz = Image.open(OUT_VFX / n).size
                results[n] = sz
                vfx_proof.append((n, sz))
        else:
            rgb = _clear_corner_wm_black(np.array(Image.open(src_vfx).convert("RGB"), dtype=np.uint8))
            lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
            row_splits = _find_splits(lum.mean(axis=1), 2)
            col_splits = _find_splits(lum.mean(axis=0), 3)
            for ri in range(2):
                for ci in range(3):
                    dst_name = VFX_NAMES[ri][ci]
                    cell = rgb[row_splits[ri]:row_splits[ri + 1], col_splits[ci]:col_splits[ci + 1]]
                    sz = _process_vfx_cell(cell, dst_name)
                    results[dst_name] = sz
                    vfx_proof.append((dst_name, sz))
                    print(f"[OK] VFX: {dst_name} {sz[0]}x{sz[1]}")

    if prop_proof or vfx_proof:
        _write_proof_sheets(prop_proof, vfx_proof)
    return results


if __name__ == "__main__":
    pack_all_sheets(force=True)
