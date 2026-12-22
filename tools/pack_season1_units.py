#!/usr/bin/env python3
"""Pack all 5 Season 1 new chroma-key enemy/boss sprite sheets.

Outputs power-of-two RGBA atlases + JSON metadata into assets/sprites/enemies/
and dark-checkerboard proof PNGs with frame indices & red baselines into raw_art/_audit_sheets/.
"""

from __future__ import annotations

import json
import pathlib
from dataclasses import dataclass

import cv2
import numpy as np
from PIL import Image, ImageDraw

from pack_chroma_sprites import segment_characters
from remove_gemini_wm import remove_gemini_watermark

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW_ROOT = ROOT / "raw_art"
OUT_DIR = ROOT / "assets" / "sprites" / "enemies"
AUDIT_DIR = RAW_ROOT / "_audit_sheets"


@dataclass(frozen=True)
class SliceDef:
    name: str
    indices: tuple[int, ...]
    out_row: int
    out_col_start: int


@dataclass(frozen=True)
class StripSpec:
    filename: str
    expected_count: int
    ref_index: int
    slices: tuple[SliceDef, ...]
    ref_divisor: float = 1.0


@dataclass(frozen=True)
class UnitSpec:
    unit_id: str
    sheet_name: str
    cell_size: int
    atlas_w: int
    atlas_h: int
    baseline_y: int
    target_ref_h: float
    protect_turquoise: bool
    align_by_width: bool
    strips: tuple[StripSpec, ...]
    force_valley: bool = False


UNITS: tuple[UnitSpec, ...] = (
    UnitSpec(
        unit_id="linen_husk",
        sheet_name="linen_husk_sheet",
        cell_size=256,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=246,
        target_ref_h=214.0,
        protect_turquoise=True,
        align_by_width=False,
        strips=(
            StripSpec("strip_linen_husk_idle.png", 4, 0, (SliceDef("idle", (0, 1, 2, 3), 0, 0),)),
            StripSpec("strip_linen_husk_walk.png", 6, 0, (SliceDef("walk", (0, 1, 2, 3, 4, 5), 1, 0),)),
            StripSpec("strip_linen_husk_lunge.png", 5, 0, (SliceDef("lunge", (0, 1, 2, 3, 4), 2, 0),)),
            StripSpec(
                "strip_linen_husk_stagger_death.png",
                6,
                0,
                (SliceDef("stagger", (0, 1), 3, 0), SliceDef("death", (2, 3, 4, 5), 3, 2)),
            ),
        ),
    ),
    UnitSpec(
        unit_id="tomb_crawler",
        sheet_name="tomb_crawler_sheet",
        cell_size=256,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=246,
        target_ref_h=108.0,
        protect_turquoise=True,
        align_by_width=True,
        strips=(
            StripSpec("strip_tomb_crawler_crawl.png", 6, 0, (SliceDef("crawl", (0, 1, 2, 3, 4, 5), 0, 0),)),
            StripSpec("strip_tomb_crawler_leap.png", 4, 0, (SliceDef("leap", (0, 1, 2, 3), 1, 0),)),
            StripSpec(
                "strip_tomb_crawler_hurt_death.png",
                6,
                0,
                (SliceDef("hurt", (0, 1), 2, 0), SliceDef("death", (2, 3, 4, 5), 2, 2)),
            ),
        ),
    ),
    UnitSpec(
        unit_id="khopesh_guardian",
        sheet_name="khopesh_guardian_sheet",
        cell_size=320,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=310,
        target_ref_h=274.0,
        protect_turquoise=True,
        align_by_width=False,
        strips=(
            StripSpec(
                "strip_khopesh_idle_walk.png",
                6,
                0,
                (SliceDef("idle", (0, 1), 0, 0), SliceDef("walk", (2, 3, 4, 5), 0, 2)),
            ),
            StripSpec("strip_khopesh_swing.png", 5, 0, (SliceDef("swing", (0, 1, 2, 3, 4), 1, 0),)),
            StripSpec(
                "strip_khopesh_stagger_death.png",
                6,
                0,
                (SliceDef("stagger", (0, 1), 2, 0), SliceDef("death", (2, 3, 4, 5), 2, 2)),
            ),
        ),
    ),
    UnitSpec(
        unit_id="boss_rashid",
        sheet_name="boss_rashid_sheet",
        cell_size=320,
        atlas_w=2048,
        atlas_h=2048,
        baseline_y=310,
        target_ref_h=246.0,
        protect_turquoise=True,
        align_by_width=False,
        strips=(
            StripSpec(
                "strip_rashid_idle_walk.png",
                6,
                0,
                (SliceDef("idle", (0, 1), 0, 0), SliceDef("walk", (2, 3, 4, 5), 0, 2)),
            ),
            StripSpec("strip_rashid_sword_combo.png", 5, 0, (SliceDef("sword_combo", (0, 1, 2, 3, 4), 1, 0),)),
            StripSpec("strip_rashid_pistol_shot.png", 4, 0, (SliceDef("pistol_shot", (0, 1, 2, 3), 2, 0),)),
            StripSpec(
                "strip_rashid_stagger_death.png",
                6,
                0,
                (SliceDef("stagger", (0, 1), 3, 0), SliceDef("death", (2, 3, 4, 5), 3, 2)),
            ),
        ),
    ),
    UnitSpec(
        unit_id="boss_kareem",
        sheet_name="boss_kareem_sheet",
        cell_size=320,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=310,
        target_ref_h=248.0,
        protect_turquoise=True,
        align_by_width=False,
        strips=(
            StripSpec("strip_kareem_ally_idle.png", 6, 0, (SliceDef("ally_idle", (0, 1, 2, 3, 4, 5), 0, 0),)),
            StripSpec("strip_kareem_boss_attack.png", 5, 0, (SliceDef("boss_attack", (0, 1, 2, 3, 4), 1, 0),)),
            StripSpec(
                "strip_kareem_stagger_death.png",
                6,
                0,
                (SliceDef("stagger", (0, 1), 2, 0), SliceDef("death", (2, 3, 4, 5), 2, 2)),
            ),
        ),
    ),
)

NEW_ENEMY_UNITS: tuple[UnitSpec, ...] = (
    UnitSpec(
        unit_id="knife_flanker",
        sheet_name="knife_flanker_sheet",
        cell_size=256,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=246,
        target_ref_h=210.0,
        protect_turquoise=True,
        align_by_width=False,
        force_valley=False,
        strips=(
            StripSpec("strip_knife_flanker_idle.png", 4, 0, (SliceDef("idle", (0, 1, 2, 3), 0, 0),)),
            StripSpec("strip_knife_flanker_run.png", 6, 0, (SliceDef("run", (0, 1, 2, 3, 4, 5), 1, 0),)),
            StripSpec("strip_knife_flanker_slash_combo.png", 5, 0, (SliceDef("slash_combo", (0, 1, 2, 3, 4), 2, 0),)),
            StripSpec(
                "strip_knife_flanker_stagger_death.png",
                6,
                0,
                (SliceDef("stagger", (0, 1), 3, 0), SliceDef("death", (2, 3, 4, 5), 3, 2)),
            ),
        ),
    ),
    UnitSpec(
        unit_id="breacher_shotgun",
        sheet_name="breacher_shotgun_sheet",
        cell_size=256,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=246,
        target_ref_h=216.0,
        protect_turquoise=True,
        align_by_width=False,
        force_valley=False,
        strips=(
            StripSpec(
                "strip_breacher_shotgun_idle_walk.png",
                6,
                0,
                (SliceDef("idle", (0, 1), 0, 0), SliceDef("walk", (2, 3, 4, 5), 0, 2)),
            ),
            StripSpec("strip_breacher_shotgun_fire.png", 4, 0, (SliceDef("fire", (0, 1, 2, 3), 1, 0),)),
            StripSpec("strip_breacher_shotgun_reload.png", 4, 0, (SliceDef("reload", (0, 1, 2, 3), 2, 0),)),
            StripSpec(
                "strip_breacher_shotgun_stagger_death.png",
                6,
                0,
                (SliceDef("stagger", (0, 1), 3, 0), SliceDef("death", (2, 3, 4, 5), 3, 2)),
            ),
        ),
    ),
    UnitSpec(
        unit_id="cultist_brute",
        sheet_name="cultist_brute_sheet",
        cell_size=320,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=310,
        target_ref_h=275.0,
        protect_turquoise=True,
        align_by_width=False,
        force_valley=False,
        strips=(
            StripSpec(
                "strip_cultist_brute_idle_walk.png",
                6,
                0,
                (SliceDef("idle", (0, 1), 0, 0), SliceDef("walk", (2, 3, 4, 5), 0, 2)),
            ),
            StripSpec("strip_cultist_brute_heavy_slam_red.png", 5, 0, (SliceDef("heavy_slam_red", (0, 1, 2, 3, 4), 1, 0),)),
            StripSpec(
                "strip_cultist_brute_stagger_death.png",
                6,
                0,
                (SliceDef("stagger", (0, 1), 2, 0), SliceDef("death", (2, 3, 4, 5), 2, 2)),
                ref_divisor=1.22,
            ),
        ),
    ),
    UnitSpec(
        unit_id="saboteur_grenadier",
        sheet_name="saboteur_grenadier_sheet",
        cell_size=256,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=246,
        target_ref_h=214.0,
        protect_turquoise=True,
        align_by_width=False,
        force_valley=False,
        strips=(
            StripSpec(
                "strip_saboteur_grenadier_idle_walk.png",
                6,
                0,
                (SliceDef("idle", (0, 1), 0, 0), SliceDef("walk", (2, 3, 4, 5), 0, 2)),
            ),
            StripSpec("strip_saboteur_grenadier_throw.png", 5, 0, (SliceDef("throw", (0, 1, 2, 3, 4), 1, 0),)),
            StripSpec(
                "strip_saboteur_grenadier_stagger_death.png",
                6,
                0,
                (SliceDef("stagger", (0, 1), 2, 0), SliceDef("death", (2, 3, 4, 5), 2, 2)),
            ),
        ),
    ),
    UnitSpec(
        unit_id="scarab_swarm",
        sheet_name="scarab_swarm_sheet",
        cell_size=256,
        atlas_w=2048,
        atlas_h=1024,
        baseline_y=246,
        target_ref_h=88.0,
        protect_turquoise=True,
        align_by_width=True,
        force_valley=True,
        strips=(
            StripSpec("strip_scarab_swarm_scurry.png", 6, 0, (SliceDef("scurry", (0, 1, 2, 3, 4, 5), 0, 0),)),
            StripSpec("strip_scarab_swarm_surge.png", 4, 0, (SliceDef("surge", (0, 1, 2, 3), 1, 0),)),
            StripSpec("strip_scarab_swarm_scatter_death.png", 4, 0, (SliceDef("scatter_death", (0, 1, 2, 3), 2, 0),)),
        ),
    ),
)


def _find_strip(filename: str) -> pathlib.Path:
    matches = [p for p in RAW_ROOT.rglob(filename) if p.is_file()]
    if not matches:
        raise FileNotFoundError(f"Missing strip in raw_art/: {filename}")
    return max(matches, key=lambda p: p.stat().st_mtime)


def key_chroma_green(rgba: np.ndarray, protect_turquoise: bool = True) -> np.ndarray:
    """Reverse-alpha deblend Gemini logo, vivid neon-green chroma-key, edge despill preserving turquoise."""
    out, wm_hit = remove_gemini_watermark(rgba.copy(), corr_threshold=0.22)
    h, w = out.shape[:2]
    rgb = out[:, :, :3].astype(np.int16)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    max_rb = np.maximum(r, b)
    g_dom = g - max_rb

    # Clear bright neon-green background while preserving pale cyan/turquoise jewelry (B >= G - 24).
    is_turquoise = (b >= g - 24) & (b >= 70) if protect_turquoise else np.zeros((h, w), dtype=bool)
    is_green_bg = (g >= 165) & (g_dom >= 75) & (~is_turquoise)
    alpha = np.where(is_green_bg, 0, 255).astype(np.uint8)

    # Clear bottom-right sparkle corner only if pale/low-sat or bright green watermark residue.
    cy0, cx0 = int(round(h * 0.90)), int(round(w * 0.90))
    sub_rgb = rgb[cy0:h, cx0:w]
    sub_mean = sub_rgb.mean(axis=2)
    sub_sat = sub_rgb.max(axis=2) - sub_rgb.min(axis=2)
    wm_corner = (sub_mean > 155) & (sub_sat < 35)
    alpha[cy0:h, cx0:w][wm_corner] = 0

    num_lbl, lbl_img, stats, centroids = cv2.connectedComponentsWithStats(alpha, connectivity=8)
    clean_alpha = np.zeros_like(alpha)
    for lbl in range(1, num_lbl):
        area = int(stats[lbl, cv2.CC_STAT_AREA])
        cx, cy = float(centroids[lbl][0]), float(centroids[lbl][1])
        if area < 180:
            continue
        if cx > w * 0.87 and cy > h * 0.76 and area < 18000:
            comp = lbl_img == lbl
            if float(g_dom[comp].mean()) > 6.0 or float(rgb[comp].mean()) > 165.0:
                continue
        clean_alpha[lbl_img == lbl] = 255

    kernel = np.ones((3, 3), dtype=np.uint8)
    for _ in range(2):
        touches_trans = cv2.dilate((clean_alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
        fringe = (clean_alpha > 0) & touches_trans & (g_dom >= 30) & (g >= 110) & (~is_turquoise)
        if not np.any(fringe):
            break
        clean_alpha[fringe] = 0

    border_band = cv2.dilate((clean_alpha == 0).astype(np.uint8), kernel, iterations=2) > 0
    spill = (clean_alpha > 0) & border_band & (g > max_rb) & (~is_turquoise)
    out[:, :, 1][spill] = max_rb[spill].astype(np.uint8)
    strong_green = (clean_alpha > 0) & (g_dom >= 28) & (g >= 115) & (~is_turquoise)
    out[:, :, 1][strong_green] = max_rb[strong_green].astype(np.uint8)

    out[:, :, 3] = clean_alpha
    if wm_hit:
        print("    [wm] deblended Gemini logo")
    return out


def _x_valley_split(cleaned: np.ndarray, expected: int) -> list[np.ndarray]:
    """Split horizontally into exact expected frames using minimum foreground projection valleys."""
    alpha = (cleaned[:, :, 3] > 0).astype(np.uint8)
    ys_all, xs_all = np.where(alpha > 0)
    if len(xs_all) == 0:
        return [np.zeros((16, 16, 4), dtype=np.uint8) for _ in range(expected)]
    x_min, x_max = int(xs_all.min()), int(xs_all.max()) + 1
    span_w = max(expected * 8, x_max - x_min)
    col = alpha[:, x_min:x_max].sum(axis=0).astype(np.float32)

    cuts = [0]
    for k in range(1, expected):
        target = int(round(span_w * (k / float(expected))))
        half_win = max(16, int(span_w / float(expected) * 0.34))
        lo = max(cuts[-1] + 12, target - half_win)
        hi = min(span_w - 12, target + half_win)
        if hi <= lo:
            cuts.append(max(cuts[-1] + 1, min(span_w - 1, target)))
        else:
            valley = lo + int(np.argmin(col[lo:hi]))
            cuts.append(valley)
    cuts.append(span_w)

    frames: list[np.ndarray] = []
    for i in range(expected):
        sub = cleaned[:, x_min + cuts[i]:x_min + cuts[i + 1]].copy()
        ys, xs = np.where(sub[:, :, 3] > 0)
        if len(xs) == 0:
            frames.append(np.zeros((16, 16, 4), dtype=np.uint8))
        else:
            frames.append(sub[int(ys.min()):int(ys.max()) + 1, int(xs.min()):int(xs.max()) + 1])
    return frames


def _segment_frames(cleaned: np.ndarray, expected: int, label: str, force_valley: bool = False) -> list[np.ndarray]:
    if force_valley or "strip_rashid_stagger_death" in label:
        return _x_valley_split(cleaned, expected)
    try:
        return segment_characters(cleaned, expected, label)
    except RuntimeError as exc:
        print(f"    [{label}] X-valley split ({exc})")
        return _x_valley_split(cleaned, expected)


def _torso_center_x(crop_rgba: np.ndarray) -> float:
    mask = crop_rgba[:, :, 3] > 0
    ys, xs = np.where(mask)
    if len(xs) == 0:
        return crop_rgba.shape[1] * 0.5
    y0, y1 = int(ys.min()), int(ys.max())
    hh = max(1, y1 - y0 + 1)
    b0 = y0 + int(hh * 0.15)
    b1 = max(b0 + 1, y0 + int(hh * 0.52))
    _bys, bxs = np.where(mask[b0:b1, :])
    return float(bxs.mean()) if len(bxs) > 0 else float(xs.mean())


def _place_in_cell(frame: np.ndarray, scale: float, cell_size: int, baseline_y: int) -> Image.Image:
    h, w = frame.shape[:2]
    max_span = float(cell_size - 12)
    eff = min(scale, max_span / max(1.0, float(w)), max_span / max(1.0, float(h)))
    nw = max(1, int(round(w * eff)))
    nh = max(1, int(round(h * eff)))
    resized = Image.fromarray(frame, mode="RGBA").resize((nw, nh), Image.Resampling.LANCZOS)
    arr = np.array(resized, dtype=np.uint8)
    # Crisp hard edge for ALPHA_CUT_DISCARD
    arr[:, :, 3] = np.where(arr[:, :, 3] >= 128, 255, 0).astype(np.uint8)
    arr[:, :, :3][arr[:, :, 3] == 0] = 0
    cx_src = _torso_center_x(arr)
    paste_x = int(round(cell_size * 0.5 - cx_src))
    paste_x = max(2, min(cell_size - nw - 2, paste_x))
    paste_y = max(2, min(cell_size - nh - 2, baseline_y - nh))
    cell = Image.new("RGBA", (cell_size, cell_size), (0, 0, 0, 0))
    cell.paste(Image.fromarray(arr, mode="RGBA"), (paste_x, paste_y), Image.fromarray(arr, mode="RGBA"))
    return cell


def _make_checkerboard(w: int, h: int, sq: int = 24) -> Image.Image:
    c1 = np.array([22, 26, 36, 255], dtype=np.uint8)
    c2 = np.array([34, 40, 54, 255], dtype=np.uint8)
    yy, xx = np.indices((h, w))
    grid = ((xx // sq) + (yy // sq)) % 2 == 0
    bg = np.where(grid[:, :, None], c1, c2)
    return Image.fromarray(bg, mode="RGBA")


def pack_unit(unit: UnitSpec) -> dict[str, object]:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    AUDIT_DIR.mkdir(parents=True, exist_ok=True)
    print(f"[PACK UNIT] {unit.unit_id} ({unit.atlas_w}x{unit.atlas_h}, cell={unit.cell_size})")

    atlas = Image.new("RGBA", (unit.atlas_w, unit.atlas_h), (0, 0, 0, 0))
    animations: dict[str, dict[str, object]] = {}
    proof_rows: list[tuple[str, list[Image.Image]]] = []

    for st in unit.strips:
        src = _find_strip(st.filename)
        rgba = np.array(Image.open(src).convert("RGBA"), dtype=np.uint8)
        cleaned = key_chroma_green(rgba, protect_turquoise=unit.protect_turquoise)
        frames = _segment_frames(cleaned, st.expected_count, f"{unit.unit_id}:{st.filename}", unit.force_valley)
        ref = frames[min(st.ref_index, len(frames) - 1)]
        if unit.align_by_width:
            scale = 188.0 / max(1.0, float(ref.shape[1]))
            scale = min(scale, unit.target_ref_h / max(1.0, float(ref.shape[0])))
        else:
            ref_h = max(1.0, float(ref.shape[0]) * st.ref_divisor)
            scale = unit.target_ref_h / ref_h
        placed = [_place_in_cell(fr, scale, unit.cell_size, unit.baseline_y) for fr in frames]

        for sl in st.slices:
            coords: list[list[int]] = []
            row_imgs: list[Image.Image] = []
            for offset, fi in enumerate(sl.indices):
                col = sl.out_col_start + offset
                row = sl.out_row
                atlas.paste(placed[fi], (col * unit.cell_size, row * unit.cell_size))
                coords.append([col, row])
                row_imgs.append(placed[fi])
            animations[sl.name] = {"frames": coords}
            proof_rows.append((sl.name, row_imgs))
        print(f"    {st.filename}: {len(frames)} frames packed (scale={scale:.3f})")

    out_png = OUT_DIR / f"{unit.sheet_name}.png"
    out_meta = OUT_DIR / f"{unit.sheet_name}_meta.json"
    atlas.save(out_png, "PNG")
    meta = {
        "unit_id": unit.unit_id,
        "frame_size": unit.cell_size,
        "baseline_y": unit.baseline_y,
        "atlas_size": [unit.atlas_w, unit.atlas_h],
        "animations": animations,
    }
    out_meta.write_text(json.dumps(meta, indent=2), encoding="utf-8")

    # Verify vivid green leak count
    aa = np.array(atlas, dtype=np.int16)
    rr, gg, bb, al = aa[:, :, 0], aa[:, :, 1], aa[:, :, 2], aa[:, :, 3]
    green_leaks = int(((al > 128) & (gg >= 175) & ((gg - np.maximum(rr, bb)) >= 85)).sum())

    # Build dark-checkerboard proof sheet with frame indices & red baseline
    max_cols = max(len(r[1]) for r in proof_rows)
    tile = 220
    pw = max_cols * (tile + 12) + 24
    ph = len(proof_rows) * (tile + 34) + 40
    proof = _make_checkerboard(pw, ph)
    draw = ImageDraw.Draw(proof)
    draw.text((14, 10), f"{unit.unit_id}  cell={unit.cell_size}  base_y={unit.baseline_y}  green_leaks={green_leaks}", fill=(240, 210, 120, 255))
    scaled_base = int(round(unit.baseline_y * (tile / float(unit.cell_size))))
    for r_idx, (aname, imgs) in enumerate(proof_rows):
        y0 = 36 + r_idx * (tile + 34)
        draw.text((14, y0), f"{aname} ({len(imgs)}f)", fill=(200, 230, 255, 255))
        for c_idx, cell_im in enumerate(imgs):
            x0 = 14 + c_idx * (tile + 12)
            th = cell_im.resize((tile, tile), Image.Resampling.LANCZOS)
            proof.paste(th, (x0, y0 + 18), th)
            # Red baseline line
            draw.line([(x0, y0 + 18 + scaled_base), (x0 + tile, y0 + 18 + scaled_base)], fill=(255, 70, 70, 220), width=2)
            draw.text((x0 + 4, y0 + 20), f"#{c_idx}", fill=(255, 240, 160, 255))
    proof_path = AUDIT_DIR / f"{unit.unit_id}_check.png"
    proof.save(proof_path, "PNG")
    print(f"  [OK] {out_png.relative_to(ROOT)} | green_leaks={green_leaks} | proof={proof_path.relative_to(ROOT)}")
    return {"unit": unit.unit_id, "sheet": str(out_png.relative_to(ROOT)), "green_leaks": green_leaks, "proof": str(proof_path.relative_to(ROOT))}


def main() -> None:
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--new-only", action="store_true", help="Pack only the 5 new regular enemy archetypes.")
    parser.add_argument("--unit", type=str, default="", help="Pack a single unit by unit_id.")
    args = parser.parse_args()
    all_units = UNITS + NEW_ENEMY_UNITS
    if args.unit:
        chosen = [u for u in all_units if u.unit_id == args.unit]
    elif args.new_only:
        chosen = list(NEW_ENEMY_UNITS)
    else:
        chosen = list(all_units)
    results = [pack_unit(u) for u in chosen]
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
