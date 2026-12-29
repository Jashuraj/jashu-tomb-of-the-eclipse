#!/usr/bin/env python3
"""Integrate raw_art/STORY NOVELS/new.zip (floor/wall/backdrop textures),
raw_art/STORY NOVELS/batch 1..4.zip (55 comic story novel panels), and the
generated industrial steel catwalk prop sprite.

Strict protections:
- Never reads or writes data/levels/s1_l02.json (D08).
- Never touches assets/sprites/player/jashu_sheet.png.
- Never restores T-034 audio pack.
- Never deletes raw_art originals.
"""
from __future__ import annotations

import json
import pathlib
from typing import Dict, Tuple

import cv2
import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
STAGE = ROOT / "raw_art" / "_extracted_story_batches"
OUT_COMICS = ROOT / "assets" / "comics" / "season_1"
CATWALK_JPG = pathlib.Path(
    r"C:\Users\4N0NYM0U5\.gemini\antigravity\brain\74e9dedc-133c-4014-8fc2-4fd95726fec2\harbor_catwalk_gantry_ledge_sprite_1798579403020.jpg"
)
CATWALK_PNG = ROOT / "assets" / "sprites" / "props" / "prop_ledge_platform_industrial.png"

NEW_TEX_MAP = [
    ("Ancient_Egyptian_temple_floor_stone_56f98ef5.png", "assets/textures/oath_stone/tex_oath_summit_floor.png", (1024, 1024)),
    ("Egyptian_mountain_sanctuary_clif…_df1759ef.png", "assets/textures/oath_stone/tex_oath_summit_wall.png", (1024, 1024)),
    ("Egyptian_mountain_sanctuary_duri…_b2240b68.png", "assets/textures/backgrounds/bg_l16_oath_eclipse.png", (1920, 1080)),
    ("Granite_prison_floor_texture_ec8167c5.png", "assets/textures/granite_prison/tex_prison_floor.png", (1024, 1024)),
    ("Limestone_sanctuary_flagstones_t…_920e0748.png", "assets/textures/turquoise_shrine/tex_shrine_floor.png", (1024, 1024)),
    ("Red_desert_dust_game_texture_2fd884ac.png", "assets/textures/red_camp/tex_red_camp_ground.png", (1024, 1024)),
    ("Seamless_Egyptian_cedar_game_tex…_f60460f6.png", "assets/textures/nile_barge_day/tex_barge_sun_timber.png", (1024, 1024)),
]

# Verified 1-to-1 visual mapping from sheet_batch1..4.jpg contact sheets.
COMIC_MAP: Dict[str, Tuple[str, str]] = {
    # Prologue (8)
    "prologue/panel_01.webp": ("batch1", "Ancient_Egypt_solar_eclipse_bf6be3f4.png"),
    "prologue/panel_02.webp": ("batch1", "King_receiving_golden_crown_714ccf63.png"),
    "prologue/panel_03.webp": ("batch1", "King_addressing_crowd_from_balcony_1665d220.png"),
    "prologue/panel_04.webp": ("batch1", "Keepers_protecting_glowing_heart…_be318188.png"),
    "prologue/panel_05.webp": ("batch1", "King_awaiting_guards_during_eclipse_25e28b13.png"),
    "prologue/panel_06.webp": ("batch1", "Workers_destroying_statues_and_s…_15a76048.png"),
    "prologue/panel_07.webp": ("batch1", "Keepers_dividing_Heart_Scarab_fr…_006bc43f.png"),
    "prologue/panel_08.webp": ("batch1", "Lowering_sealed_iron_box_undergr…_e2c0694c.png"),
    # Level 01 (4)
    "level_01/opening_01.webp": ("batch1", "Barge_prepares_to_sail_a02c0763.png"),
    "level_01/opening_02.webp": ("batch1", "Man_speaking_on_radio_2760097f.png"),
    "level_01/opening_03.webp": ("batch1", "Iron_chest_in_rain_cb5dbd77.png"),
    "level_01/opening_04.webp": ("batch1", "Man_looking_at_harbor_barge_eba5e1e7.png"),
    # Level 02 (9)
    "level_02/opening_01.webp": ("batch2", "Man_adjusting_strap_on_truck_fa29d86d.png"),
    "level_02/opening_02.webp": ("batch2", "Man_and_woman_meeting_in_9a1d103d.png"),
    "level_02/opening_03.webp": ("batch2", "Man_and_woman_examining_crate_5dc103a9.png"),
    "level_02/opening_04.webp": ("batch2", "Flashlight_sweeping_across_grani…_7001d1c1.png"),
    "level_02/stone_recall_mid_01.webp": ("batch2", "Man_viewing_golden_stone_memory_468ff1fc.png"),
    "level_02/stone_recall_mid_02.webp": ("batch2", "Man_experiencing_memory_fracture…_b39f1fbc.png"),
    "level_02/ending_01.webp": ("batch2", "Man_examining_erased_pharaoh_statue_d03b57f8.png"),
    "level_02/ending_02.webp": ("batch2", "Man_and_woman_scanning_crate_52a2bbd2.png"),
    "level_02/ending_03.webp": ("batch2", "Man_and_woman_looking_down_e783e0a5.png"),
    # Level 03 (5)
    "level_03/opening_01.webp": ("batch2", "Car_chase_in_rainy_Cairo_7b256f1a.png"),
    "level_03/opening_02.webp": ("batch2", "Man_and_woman_on_rooftop_c4caed84.png"),
    "level_03/opening_03.webp": ("batch2", "Man_preparing_to_leap_train_ccfc7a96.png"),
    "level_03/ending_01.webp": ("batch2", "Man_reading_manifest_on_platform_2c24073f.png"),
    "level_03/ending_02.webp": ("batch2", "Red_signal_over_railway_tracks_99934b2c.png"),
    # Level 04 (5)
    "level_04/opening_01.webp": ("batch3", "Man_approaching_smuggling_vessel…_c58075cd.png"),
    "level_04/opening_02.webp": ("batch3", "Man_watching_smugglers_load_cargo_d16113e8.png"),
    "level_04/opening_03.webp": ("batch3", "Man_and_woman_boarding_boat_2b1cca0d.png"),
    "level_04/ending_01.webp": ("batch3", "Man_fleeing_dropping_map_b9da1322.png"),
    "level_04/ending_02.webp": ("batch3", "Man_holding_glowing_shard_in_4cd9ef3f.png"),
    # Level 05 (5)
    "level_05/opening_01.webp": ("batch3", "Man_and_woman_approaching_pyramid_32c82321.png"),
    "level_05/opening_02.webp": ("batch3", "Man_and_woman_entering_pyramid_d1d4c280.png"),
    "level_05/opening_03.webp": ("batch3", "Man_and_woman_testing_stone_cd7bafd1.png"),
    "level_05/ending_01.webp": ("batch3", "Man_discovering_secret_stone_door_f546e132.png"),
    "level_05/ending_02.webp": ("batch3", "Man_and_woman_exploring_doorway_9f281399.png"),
    # Level 06 (4)
    "level_06/opening_01.webp": ("batch3", "Sand_Warden_awakening_in_combat_68c2d763.png"),
    "level_06/opening_02.webp": ("batch3", "Man_fighting_stone_guardian_colo…_42e0f359.png"),
    "level_06/ending_01.webp": ("batch3", "People_examining_claw_marks_in_992c688b.png"),
    "level_06/ending_02.webp": ("batch3", "Man_holding_torch_looking_down_f81054d3.png"),
    # Level 07 (5)
    "level_07/opening_01.webp": ("batch4", "Group_examining_claw_mark_rubbings_09b5cf59.png"),
    "level_07/opening_02.webp": ("batch4", "Man_and_woman_investigating_arti…_e2a216cc.png"),
    "level_07/opening_03.webp": ("batch4", "Guide_warning_man_about_iron_0a94aae7.png"),
    "level_07/ending_01.webp": ("batch4", "Khaled_steps_back_from_iron_23dbf043.png"),
    "level_07/ending_02.webp": ("batch4", "Man_gazing_at_pyramid_231eb551.png"),
    # Level 08 (4)
    "level_08/opening_01.webp": ("batch4", "Man_and_woman_approaching_pyramid_5682f29b.png"),
    "level_08/opening_02.webp": ("batch4", "Man_and_woman_exploring_corridor_a06b17a3.png"),
    "level_08/ending_01.webp": ("batch4", "Fingertips_lifting_cyan_crystal_…_a9b0123c.png"),
    "level_08/ending_02.webp": ("batch4", "Man_holding_torch_in_tomb_8cba551b.png"),
    # Level 09 (4)
    "level_09/opening_01.webp": ("batch4", "Man_and_woman_overlooking_quarry_563a383d.png"),
    "level_09/opening_02.webp": ("batch4", "Man_and_woman_disabling_turret_84e97d7e.png"),
    "level_09/ending_01.webp": ("batch4", "Man_examining_granite_block_6a536e63.png"),
    "level_09/ending_02.webp": ("batch4", "Tracks_leading_into_fortress_tunnel_a91ca727.png"),
    # Level 10 opening (2)
    "level_10/opening_01.webp": ("batch4", "Cranes_operating_in_granite_quarry_02a35ed7.png"),
    "level_10/opening_02.webp": ("batch4", "Gunship_rig_boss_arriving_18faf536.png"),
}


def build_star_template() -> Tuple[np.ndarray, np.ndarray]:
    anchor = ROOT / "raw_art" / "STORY NOVELS" / "L16_ENDING_06_bedf7315.png"
    arr = np.array(Image.open(anchor).convert("RGB"))
    gray = cv2.cvtColor(arr, cv2.COLOR_RGB2GRAY).astype(np.float32)
    roi = gray[1350:1490, 2540:2680]
    hp = np.maximum(0.0, roi - cv2.GaussianBlur(roi, (0, 0), 22))
    ys, xs = np.where(hp > 22.0)
    cy, cx = int((ys.min() + ys.max()) * 0.5), int((xs.min() + xs.max()) * 0.5)
    half = 52
    tmpl = hp[max(0, cy - half):min(hp.shape[0], cy + half), max(0, cx - half):min(hp.shape[1], cx + half)].copy()
    mask = (tmpl > 18.0).astype(np.uint8) * 255
    num, labels, stats, _ = cv2.connectedComponentsWithStats(mask)
    best = max(range(1, num), key=lambda i: int(stats[i, cv2.CC_STAT_AREA])) if num > 1 else 0
    clean = np.zeros_like(mask)
    if best > 0:
        clean[labels == best] = 255
        clean = cv2.dilate(clean, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (11, 11)), iterations=1)
    return tmpl - float(tmpl.mean()), clean


def inpaint_gemini_stars(arr: np.ndarray, tmpl: np.ndarray, star_mask: np.ndarray) -> Tuple[np.ndarray, int]:
    h, w, _ = arr.shape
    th, tw = star_mask.shape
    full_mask = np.zeros((h, w), dtype=np.uint8)
    erased = 0

    # Universal Gemini sparkle in lower-right quadrant (handles both 2720x1530 and 2048x2048).
    sy0, sx0 = int(h * 0.78), int(w * 0.78)
    roi = cv2.cvtColor(arr[sy0:h, sx0:w], cv2.COLOR_RGB2GRAY).astype(np.float32)
    hp = np.maximum(0.0, roi - cv2.GaussianBlur(roi, (0, 0), 22))
    if hp.shape[0] >= th and hp.shape[1] >= tw:
        res = cv2.matchTemplate(hp, tmpl, cv2.TM_CCOEFF_NORMED)
        _, max_val, _, max_loc = cv2.minMaxLoc(res)
        if max_val >= 0.42:
            ex, ey = sx0 + int(max_loc[0]), sy0 + int(max_loc[1])
            full_mask[ey:ey + th, ex:ex + tw] |= star_mask
            erased += 1

    # Always cover standard 2720x1530 primary position too.
    if w == 2720 and h == 1530:
        px0, py0 = 2464 - tw // 2, 1274 - th // 2
        full_mask[py0:py0 + th, px0:px0 + tw] |= star_mask
        erased += 1
    elif w == 2048 and h == 2048:
        px0, py0 = int(w * 0.885) - tw // 2, int(h * 0.885) - th // 2
        if erased == 0:
            full_mask[py0:py0 + th, px0:px0 + tw] |= star_mask
            erased += 1

    if full_mask.any():
        bgr = cv2.cvtColor(arr, cv2.COLOR_RGB2BGR)
        arr = cv2.cvtColor(cv2.inpaint(bgr, full_mask, 9, cv2.INPAINT_TELEA), cv2.COLOR_BGR2RGB)
    return arr, erased


def process_new_textures(tmpl: np.ndarray, star_mask: np.ndarray) -> None:
    src_dir = STAGE / "new"
    for src_name, dst_rel, size in NEW_TEX_MAP:
        src = src_dir / src_name
        if not src.is_file():
            raise FileNotFoundError(f"Missing {src}")
        arr = np.array(Image.open(src).convert("RGB"))
        arr, n = inpaint_gemini_stars(arr, tmpl, star_mask)
        img = Image.fromarray(arr, mode="RGB").resize(size, Image.Resampling.LANCZOS)
        dst = ROOT / dst_rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        img.save(dst, "PNG", optimize=True)
        print(f"TEX_OK {dst_rel} size={size} stars_inpainted={n}")


def process_comics(tmpl: np.ndarray, star_mask: np.ndarray) -> None:
    count = 0
    for rel, (folder, fname) in sorted(COMIC_MAP.items()):
        src = STAGE / folder / fname
        if not src.is_file():
            raise FileNotFoundError(f"Missing comic source {src}")
        arr = np.array(Image.open(src).convert("RGB"))
        arr, n = inpaint_gemini_stars(arr, tmpl, star_mask)
        img = Image.fromarray(arr, mode="RGB").resize((1280, 720), Image.Resampling.LANCZOS)
        dst = OUT_COMICS / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        img.save(dst, "WEBP", quality=88, method=4)
        count += 1
    print(f"COMICS_OK replaced={count} panels in {OUT_COMICS}")


def process_catwalk_prop() -> None:
    rgb = np.array(Image.open(CATWALK_JPG).convert("RGB")).astype(np.float32)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    # Pure magenta #FF00FF detector with soft edge feather & green-less despilling.
    mag_dist = np.sqrt((r - 255.0) ** 2 + g ** 2 + (b - 255.0) ** 2)
    # Also catch bright pink-magenta JPEG fringe pixels where both R & B dwarf G.
    pink_score = np.minimum(r, b) - g
    alpha = np.clip((mag_dist - 42.0) / 55.0, 0.0, 1.0)
    alpha = np.where((pink_score > 95.0) & (g < 120.0), np.minimum(alpha, np.clip((145.0 - pink_score) / 50.0, 0.0, 1.0)), alpha)
    alpha_u8 = (alpha * 255.0).astype(np.uint8)

    # Despill residual magenta edge bleed on semi-transparent border pixels.
    edge = (pink_score > 30.0) & (alpha > 0.0)
    avg_rb = (r + b) * 0.5
    neutral = g
    rgb_out = rgb.copy()
    rgb_out[:, :, 0] = np.where(edge, np.minimum(r, np.maximum(g, neutral + 18.0)), r)
    rgb_out[:, :, 2] = np.where(edge, np.minimum(b, np.maximum(g, neutral + 22.0)), b)

    rgba = np.dstack([np.clip(rgb_out, 0, 255).astype(np.uint8), alpha_u8])
    # Tight-crop to visible catwalk pixels (zero floating top/bottom padding!).
    ys, xs = np.where(alpha_u8 > 24)
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    cropped = Image.fromarray(rgba[y0:y1, x0:x1], mode="RGBA")
    # Fit clean crisp sprite width 1024 keeping aspect ratio.
    cw, ch = cropped.size
    new_w = 1024
    new_h = max(1, int(round(ch * (new_w / float(cw)))))
    cropped = cropped.resize((new_w, new_h), Image.Resampling.LANCZOS)
    CATWALK_PNG.parent.mkdir(parents=True, exist_ok=True)
    cropped.save(CATWALK_PNG, "PNG", optimize=True)
    print(f"CATWALK_OK {CATWALK_PNG} size={cropped.size} src_crop=({x0},{y0})..({x1},{y1})")


def wire_level_textures() -> None:
    updates = {
        "s1r_l07.json": {
            "floor_texture": "res://assets/textures/red_camp/tex_red_camp_ground.png",
            "wall_texture": "res://assets/textures/red_camp/tex_red_camp_ground.png",
            "floor_tint": "#EDE2D6",
            "wall_tint": "#CFC2B4",
        },
        "s1r_l11.json": {
            "floor_texture": "res://assets/textures/nile_barge_day/tex_barge_sun_timber.png",
            "floor_tint": "#F2EAE0",
        },
        "s1r_l12.json": {
            "floor_texture": "res://assets/textures/granite_prison/tex_prison_floor.png",
            "wall_texture": "res://assets/textures/granite_prison/tex_prison_floor.png",
            "floor_tint": "#E4E8EC",
            "wall_tint": "#C4CBD2",
        },
        "s1r_l15.json": {
            "floor_texture": "res://assets/textures/turquoise_shrine/tex_shrine_floor.png",
            "floor_tint": "#E6F0F2",
        },
        "s1r_l16.json": {
            "floor_texture": "res://assets/textures/oath_stone/tex_oath_summit_floor.png",
            "wall_texture": "res://assets/textures/oath_stone/tex_oath_summit_wall.png",
            "backdrop_path": "res://assets/textures/backgrounds/bg_l16_oath_eclipse.png",
            "floor_tint": "#E6E4E2",
            "wall_tint": "#D8D6D4",
            "backdrop_tint": "#FFFFFF",
        },
    }
    for fname, cfg in updates.items():
        p = ROOT / "data" / "season_1_reboot" / "levels" / fname
        d = json.loads(p.read_text(encoding="utf-8"))
        m = d["meta"]
        vp = m.setdefault("visual_parity", {})
        for k in ("floor_texture", "wall_texture", "backdrop_path"):
            if k in cfg:
                m[k] = cfg[k]
        for k in ("floor_tint", "wall_tint", "backdrop_tint"):
            if k in cfg:
                vp[k] = cfg[k]
        p.write_text(json.dumps(d, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"LEVEL_TEX_OK {fname}: {cfg}")


def main() -> None:
    tmpl, star_mask = build_star_template()
    process_new_textures(tmpl, star_mask)
    process_comics(tmpl, star_mask)
    process_catwalk_prop()
    wire_level_textures()


if __name__ == "__main__":
    main()
