"""Pack all 18 newly generated Blueprint v2.0 + Level 01 assets from raw_art/ into res://assets/.
Never deletes or modifies raw_art/ originals. Saves proof sheet to raw_art/_audit_sheets/v2_raw_art_check.png.
"""
from __future__ import annotations

import json
import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "raw_art"
PROPS = ROOT / "assets" / "sprites" / "props"
NPCS = ROOT / "assets" / "sprites" / "npcs"
COMIC = ROOT / "assets" / "comics" / "season_1" / "level_01"
AUDIT = RAW / "_audit_sheets"

sys.path.insert(0, str(ROOT / "tools"))
from remove_gemini_wm import remove_gemini_watermark  # noqa: E402


def find_newest(prefix: str) -> Path:
    matches = sorted(RAW.glob(f"{prefix}*.*"), key=lambda p: p.stat().st_mtime, reverse=True)
    matches = [m for m in matches if m.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp"}]
    if not matches:
        raise FileNotFoundError(f"No raw_art file matching '{prefix}*.*'")
    return matches[0]


def is_neon_green(rgb: np.ndarray) -> np.ndarray:
    r = rgb[:, :, 0].astype(np.int16)
    g = rgb[:, :, 1].astype(np.int16)
    b = rgb[:, :, 2].astype(np.int16)
    return (g >= 155) & ((g - np.maximum(r, b)) >= 60)


def key_green_rgba(im: Image.Image, clear_interior_holes: bool = False, strip_br_wm: bool = True) -> Image.Image:
    rgb = np.array(im.convert("RGB"), dtype=np.uint8)
    # Try reverse-alpha watermark removal first (fixes overlapping Gemini sparkles cleanly!).
    try:
        cleaned, _removed = remove_gemini_watermark(rgb, corr_threshold=0.22, force=True)
        rgb = cleaned
    except Exception:
        pass
    h, w, _ = rgb.shape
    green = is_neon_green(rgb)
    # Also erase any faint residual sparkle in the far bottom-right background if surrounded by green.
    if strip_br_wm:
        bx0, by0 = int(w * 0.86), int(h * 0.78)
        corner_g = rgb[by0:, bx0:, 1].astype(np.int16)
        corner_rb = np.maximum(rgb[by0:, bx0:, 0], rgb[by0:, bx0:, 2]).astype(np.int16)
        # Only treat bright desaturated greenish corner pixels as watermark (never touch dark subject!).
        wm_mask = (corner_g >= 140) & ((corner_g - corner_rb) >= 22)
        green[by0:, bx0:] |= wm_mask

    if clear_interior_holes:
        bg_mask = green.copy()
    else:
        # Outer-border flood-fill preserves enclosed teal/emerald interior details.
        bg_mask = np.zeros((h, w), dtype=bool)
        q: deque[tuple[int, int]] = deque()
        for x in range(w):
            if green[0, x] and not bg_mask[0, x]:
                bg_mask[0, x] = True
                q.append((0, x))
            if green[h - 1, x] and not bg_mask[h - 1, x]:
                bg_mask[h - 1, x] = True
                q.append((h - 1, x))
        for y in range(h):
            if green[y, 0] and not bg_mask[y, 0]:
                bg_mask[y, 0] = True
                q.append((y, 0))
            if green[y, w - 1] and not bg_mask[y, w - 1]:
                bg_mask[y, w - 1] = True
                q.append((y, w - 1))
        while q:
            cy, cx = q.popleft()
            for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
                if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and green[ny, nx]:
                    bg_mask[ny, nx] = True
                    q.append((ny, nx))

    alpha = np.where(bg_mask, 0, 255).astype(np.uint8)
    out = rgb.copy()
    # Gentle 2-px edge despill on pixels touching transparent background.
    touch = np.zeros((h, w), dtype=bool)
    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        shifted = np.roll(np.roll(bg_mask, dy, axis=0), dx, axis=1)
        touch |= shifted
    edge = (~bg_mask) & touch
    r_f = out[:, :, 0].astype(np.int16)
    g_f = out[:, :, 1].astype(np.int16)
    b_f = out[:, :, 2].astype(np.int16)
    max_rb = np.maximum(r_f, b_f)
    spill = edge & (g_f > max_rb + 8)
    out[:, :, 1] = np.where(spill, np.minimum(g_f, max_rb + 8), g_f).astype(np.uint8)
    # Soft feather 1-px bright residual halo
    halo = edge & (g_f > max_rb + 35)
    alpha[halo] = 0

    return Image.fromarray(np.dstack([out, alpha]), mode="RGBA")


def trim_and_fit(im: Image.Image, max_w: int, max_h: int, pad: int = 8) -> Image.Image:
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    im.thumbnail((max_w - pad * 2, max_h - pad * 2), Image.Resampling.LANCZOS)
    if pad > 0:
        canvas = Image.new("RGBA", (im.width + pad * 2, im.height + pad * 2), (0, 0, 0, 0))
        canvas.alpha_composite(im, (pad, pad))
        return canvas
    return im


def pack_props() -> list[tuple[str, Image.Image]]:
    PROPS.mkdir(parents=True, exist_ok=True)
    results: list[tuple[str, Image.Image]] = []

    specs = [
        ("prop_iron_gate_side", "prop_iron_gate_side.png", True, 680, 560),
        ("prop_blast_shutter_side", "prop_blast_shutter_side.png", False, 680, 560),
        ("prop_tomb_door_side", "prop_tomb_door_side.png", False, 680, 560),
        ("prop_keeper_flame_statue", "prop_keeper_flame_statue.png", True, 720, 600),
        ("prop_signal_relay", "prop_signal_relay.png", True, 512, 540),
        ("prop_crusher_gate", "prop_crusher_gate.png", True, 520, 521),
        ("prop_mirror_plate", "prop_mirror_plate.png", True, 480, 540),
        ("prop_crate_09", "prop_crate_09.png", False, 640, 512),
        ("prop_steam_vent_pipe", "prop_steam_vent_pipe.png", True, 384, 384),
        ("prop_crane_container_load", "prop_crane_container_load.png", True, 640, 512),
    ]
    for prefix, out_name, clear_holes, mw, mh in specs:
        src = find_newest(prefix)
        rgba = key_green_rgba(Image.open(src), clear_interior_holes=clear_holes)
        final = trim_and_fit(rgba, mw, mh, pad=8)
        final.save(PROPS / out_name)
        results.append((out_name, final))
        print(f"PACKED {out_name:32s} <- {src.name}  size={final.size}")

    # prop_coin.png (square 256x256 icon centered)
    src_coin = find_newest("prop_coin")
    c_rgba = key_green_rgba(Image.open(src_coin), clear_interior_holes=False)
    cb = c_rgba.getbbox()
    if cb:
        c_rgba = c_rgba.crop(cb)
    c_rgba.thumbnail((224, 224), Image.Resampling.LANCZOS)
    c_sq = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    c_sq.alpha_composite(c_rgba, ((256 - c_rgba.width) // 2, (256 - c_rgba.height) // 2))
    c_sq.save(PROPS / "prop_coin.png")
    results.append(("prop_coin.png", c_sq))
    print(f"PACKED {'prop_coin.png':32s} <- {src_coin.name}  size={c_sq.size}")

    # prop_climb_chain.png (vertical tileable, clear inner link holes, full height edge-to-edge)
    src_ch = find_newest("prop_climb_chain")
    ch_rgba = key_green_rgba(Image.open(src_ch), clear_interior_holes=True)
    # Trim horizontally only so vertical tiling stays seamless edge-to-edge!
    arr_a = np.array(ch_rgba)[:, :, 3]
    cols = np.where(arr_a.max(axis=0) > 10)[0]
    if cols.size > 0:
        x0, x1 = max(0, int(cols[0]) - 6), min(ch_rgba.width, int(cols[-1]) + 7)
        ch_rgba = ch_rgba.crop((x0, 0, x1, ch_rgba.height))
    ch_fit = ch_rgba.resize((128, int(round(128 * ch_rgba.height / max(1, ch_rgba.width)))), Image.Resampling.LANCZOS)
    ch_tile = ch_fit.crop((0, 0, 128, min(512, ch_fit.height)))
    ch_tile.save(PROPS / "prop_climb_chain.png")
    results.append(("prop_climb_chain.png", ch_tile))
    print(f"PACKED {'prop_climb_chain.png':32s} <- {src_ch.name}  size={ch_tile.size}")

    # prop_lever.png (2-frame horizontal sheet -> split cleanly into prop_lever.png & prop_lever_pulled.png)
    src_lv = find_newest("prop_lever")
    lv_rgba = key_green_rgba(Image.open(src_lv), clear_interior_holes=True, strip_br_wm=True)
    mid = lv_rgba.width // 2
    left_im = trim_and_fit(lv_rgba.crop((0, 0, mid, lv_rgba.height)), 384, 384, pad=8)
    right_im = trim_and_fit(lv_rgba.crop((mid, 0, lv_rgba.width, lv_rgba.height)), 384, 384, pad=8)
    left_im.save(PROPS / "prop_lever.png")
    right_im.save(PROPS / "prop_lever_pulled.png")
    results.append(("prop_lever.png", left_im))
    results.append(("prop_lever_pulled.png", right_im))
    print(f"PACKED {'prop_lever.png + pulled':32s} <- {src_lv.name}  sizes={left_im.size}/{right_im.size}")

    return results


def pack_hold_worker() -> Image.Image:
    NPCS.mkdir(parents=True, exist_ok=True)
    src = find_newest("strip_hold_worker_idle")
    rgba = key_green_rgba(Image.open(src), clear_interior_holes=True, strip_br_wm=False)
    arr = np.array(rgba)
    col_sums = (arr[:, :, 3] > 20).sum(axis=0)
    # Find 4 evenly spaced connected segments via X-valley split
    w = rgba.width
    bounds = [0]
    for k in range(1, 4):
        center = int(w * k / 4)
        s0, s1 = max(0, center - w // 10), min(w, center + w // 10)
        valley = s0 + int(np.argmin(col_sums[s0:s1]))
        bounds.append(valley)
    bounds.append(w)

    cell = 256
    atlas = Image.new("RGBA", (cell * 4, cell), (0, 0, 0, 0))
    for i in range(4):
        crop = rgba.crop((bounds[i], 0, bounds[i + 1], rgba.height))
        bb = crop.getbbox()
        if bb:
            crop = crop.crop(bb)
        # Lock consistent character height (~222 px inside 256 px cell) & boot baseline y = 246.
        scale = 222.0 / max(1.0, float(crop.height))
        nw = max(1, int(round(crop.width * scale)))
        nh = max(1, int(round(crop.height * scale)))
        fr = crop.resize((nw, nh), Image.Resampling.LANCZOS)
        ox = i * cell + (cell - nw) // 2
        oy = 246 - nh
        atlas.alpha_composite(fr, (ox, oy))

    out_path = NPCS / "hold_worker_sheet.png"
    atlas.save(out_path)
    meta = {
        "cell_size": cell,
        "columns": 4,
        "rows": 1,
        "baseline_y": 246,
        "pixel_size": 0.008,
        "animations": {
            "idle": {"frames": [[0, 0], [1, 0], [2, 0], [3, 0]], "fps": 3.5, "loop": True},
            "warn": {"frames": [[2, 0], [3, 0]], "fps": 4.0, "loop": False},
        },
    }
    (NPCS / "hold_worker_sheet_meta.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"PACKED hold_worker_sheet.png <- {src.name}  bounds={bounds}")
    return atlas


def _crop_white_border(im: Image.Image) -> Image.Image:
    arr = np.array(im.convert("RGB"))
    non_white = (arr[:, :, 0] < 240) | (arr[:, :, 1] < 240) | (arr[:, :, 2] < 240)
    ys = np.where(non_white.mean(axis=1) > 0.15)[0]
    xs = np.where(non_white.mean(axis=0) > 0.15)[0]
    if ys.size > 0 and xs.size > 0:
        # Shave 2 extra pixels inward to eliminate anti-aliased white border line.
        y0 = min(im.height - 1, int(ys[0]) + 4)
        y1 = max(y0 + 1, int(ys[-1]) - 3)
        x0 = min(im.width - 1, int(xs[0]) + 4)
        x1 = max(x0 + 1, int(xs[-1]) - 3)
        return im.crop((x0, y0, x1, y1))
    return im


def pack_comics() -> list[tuple[str, Image.Image]]:
    COMIC.mkdir(parents=True, exist_ok=True)
    out: list[tuple[str, Image.Image]] = []
    for i in range(1, 5):
        src = find_newest(f"comic_l01_p0{i}")
        im = Image.open(src).convert("RGB")
        # Remove white border FIRST on p03 (or any panel that has one), then clean Gemini sparkle.
        im = _crop_white_border(im)
        arr = np.array(im, dtype=np.uint8)
        try:
            arr, _ = remove_gemini_watermark(arr, corr_threshold=0.22, force=True)
        except Exception:
            pass
        cleaned = Image.fromarray(arr, mode="RGB")
        # Crop tiny 2% edge margin to clean residual border + fit exact 1280x720 16:9.
        cw, ch = cleaned.size
        cleaned = cleaned.crop((int(cw * 0.015), int(ch * 0.015), int(cw * 0.985), int(ch * 0.985)))
        iw, ih = cleaned.size
        sc = max(1280 / iw, 720 / ih)
        rs = cleaned.resize((int(round(iw * sc)), int(round(ih * sc))), Image.Resampling.LANCZOS)
        ox, oy = (rs.width - 1280) // 2, (rs.height - 720) // 2
        final = rs.crop((ox, oy, ox + 1280, oy + 720))
        out_name = f"opening_0{i}.webp"
        final.save(COMIC / out_name, "WEBP", quality=82)
        out.append((out_name, final))
        print(f"PACKED {out_name:32s} <- {src.name}")
    # Update comic JSON art_status honestly to reflect final user-provided art.
    jpath = ROOT / "data" / "season_1_reboot" / "comics" / "s1_l01_opening.json"
    if jpath.exists():
        data = json.loads(jpath.read_text(encoding="utf-8"))
        data["art_status"] = "user_illustrated_panels"
        jpath.write_text(json.dumps(data, indent=2), encoding="utf-8")
    return out


def save_proof(props: list[tuple[str, Image.Image]], worker: Image.Image, comics: list[tuple[str, Image.Image]]) -> None:
    AUDIT.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGB", (1920, 1280), (14, 18, 28))
    d = ImageDraw.Draw(sheet)
    tw, th = 260, 210
    for idx, (label, im) in enumerate(props):
        col = idx % 7
        row = idx // 7
        x = 24 + col * (tw + 8)
        y = 24 + row * (th + 22)
        d.rectangle((x, y, x + tw, y + th), outline=(80, 96, 120))
        thumb = im.copy()
        thumb.thumbnail((tw - 16, th - 26), Image.Resampling.LANCZOS)
        sheet.paste(thumb, (x + (tw - thumb.width) // 2, y + (th - 18 - thumb.height) // 2), thumb)
        d.text((x + 6, y + th - 16), label, fill=(235, 220, 180))

    # Worker atlas strip row
    wy = 510
    d.rectangle((24, wy, 1080, wy + 270), outline=(80, 96, 120))
    sheet.paste(worker, (36, wy + 7), worker)
    d.text((36, wy + 252), "hold_worker_sheet.png (4x1, 256x256)", fill=(235, 220, 180))

    # 4 comic panels row
    cy = 810
    for i, (cname, cim) in enumerate(comics):
        x = 24 + i * 470
        ct = cim.resize((448, 252), Image.Resampling.LANCZOS)
        sheet.paste(ct, (x, cy))
        d.text((x + 6, cy + 258), cname, fill=(235, 220, 180))

    out_p = AUDIT / "v2_raw_art_check.png"
    sheet.save(out_p)
    print("SAVED PROOF SHEET:", out_p)


if __name__ == "__main__":
    p = pack_props()
    w = pack_hold_worker()
    c = pack_comics()
    save_proof(p, w, c)
