#!/usr/bin/env python3
"""Universal single-folder asset scanner for raw_art/ (recursive, newest-wins).

Routes newly dropped files automatically by filename pattern:
  - bg_l*.png               -> 6% edge crop, 1920x1080 -> assets/textures/backgrounds/
  - tex_*.png               -> 7% edge crop, 512x512 seamless -> assets/textures/ (in-place if matched)
  - *_ref_right.png         -> 128x128 dark circular portrait -> assets/sprites/ui/<name>_portrait.png
  - l*_*.{mp3,ogg,wav}      -> loudnorm looping OGG -> assets/audio/music/
  - theme_*.{mp3,ogg,wav}   -> loudnorm looping OGG -> assets/audio/music/

Skips up-to-date destinations unless --force is passed.
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image

from make_npc_portraits import OUT_SIZE as PORTRAIT_SIZE, make_midnight_dock_backdrop, remove_outer_bg_safe
from pack_batch4_assets import make_seamless_tile, patch_watermark_by_template

ROOT = Path(__file__).resolve().parent.parent
RAW_ROOT = ROOT / "raw_art"
OUT_BG = ROOT / "assets" / "textures" / "backgrounds"
OUT_TEX_ROOT = ROOT / "assets" / "textures"
OUT_UI = ROOT / "assets" / "sprites" / "ui"
OUT_MUSIC = ROOT / "assets" / "audio" / "music"

AUDIO_EXTS = {".mp3", ".ogg", ".wav"}
SKIP_DIR_NAMES = {"fails", "__pycache__"}
SKIP_PORTRAIT_STEMS = {"jashu", "smuggler", "rifleman", "ironwing_shield"}

CANONICAL_BG_PREFIXES: dict[str, str] = {
    "bg_l1": "bg_l1_pier_nine.png",
    "bg_l2": "bg_l2_cairo_museum.png",
    "bg_l3": "bg_l3_viaduct_chase.png",
    "bg_l4": "bg_l4_auction_ship.png",
}

BG_RE = re.compile(r"^(bg_l\d+)", re.IGNORECASE)
AUDIO_RE = re.compile(r"^(l\d+_|theme_)", re.IGNORECASE)


def _should_skip_file(path: Path) -> bool:
    if any(part.lower() in SKIP_DIR_NAMES for part in path.parts):
        return True
    name_l = path.name.lower()
    if name_l in {".gdignore", ".sync_manifest.json"} or name_l.endswith(".import"):
        return True
    if name_l.startswith("temp") or name_l.endswith("_check.png") or name_l.endswith("_preview.png"):
        return True
    return False


def _collect_newest_files() -> tuple[dict[str, Path], dict[str, Path]]:
    """Return (image_map by lower filename, audio_map by lower stem), newest mtime wins."""
    images: dict[str, Path] = {}
    audio: dict[str, Path] = {}
    if not RAW_ROOT.exists():
        return images, audio
    for p in RAW_ROOT.rglob("*"):
        if not p.is_file() or _should_skip_file(p):
            continue
        ext_l = p.suffix.lower()
        if ext_l == ".png":
            key = p.name.lower()
            prev = images.get(key)
            if prev is None or p.stat().st_mtime > prev.stat().st_mtime:
                images[key] = p
        elif ext_l in AUDIO_EXTS:
            key = p.stem.lower()
            prev = audio.get(key)
            if prev is None or p.stat().st_mtime > prev.stat().st_mtime:
                audio[key] = p
    return images, audio


def _build_existing_texture_map() -> dict[str, Path]:
    """Map lower tex_*.png filename -> existing path under assets/textures/ (excluding backgrounds/)."""
    mapping: dict[str, Path] = {}
    if not OUT_TEX_ROOT.exists():
        return mapping
    for p in OUT_TEX_ROOT.rglob("tex_*.png"):
        if "backgrounds" in [part.lower() for part in p.parts]:
            continue
        mapping[p.name.lower()] = p
    return mapping


def _is_up_to_date(src: Path, dst: Path, force: bool) -> bool:
    return (not force) and dst.exists() and (src.stat().st_mtime <= dst.stat().st_mtime)


def _resolve_bg_dest(filename: str) -> Path:
    m = BG_RE.match(filename)
    if m:
        canon = CANONICAL_BG_PREFIXES.get(m.group(1).lower())
        if canon:
            return OUT_BG / canon
    return OUT_BG / filename.lower()


def _process_bg(src: Path, dst: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] BG: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    rgb = np.array(Image.open(src).convert("RGB"), dtype=np.uint8)
    h, w, _ = rgb.shape
    # Patch Gemini bottom-right diamond watermark before 6% edge crop (search same horizon band to the left).
    if w >= 1024 and h >= 576:
        bx0, bx1 = int(w * 0.875), int(w * 0.945)
        by0, by1 = int(h * 0.815), int(h * 0.945)
        rgb = patch_watermark_by_template(rgb, (bx0, by0, bx1, by1))
    mx = int(round(w * 0.06))
    my = int(round(h * 0.06))
    cropped = Image.fromarray(rgb[my:h - my, mx:w - mx], mode="RGB").resize(
        (1920, 1080), Image.Resampling.LANCZOS
    )
    cropped.save(dst, "PNG")
    print(f"[OK] BG: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (1920x1080)")


def _process_crate_texture(src: Path, dst: Path) -> None:
    rgb = np.array(Image.open(src).convert("RGB"), dtype=np.float32)
    h, w, _ = rgb.shape
    sz = int(round(min(w, h) * 0.25))
    bl_mirrored = np.fliplr(rgb[h - sz:h, 0:sz])
    ramp = max(8, min(38, sz // 4))
    wy = np.ones(sz, dtype=np.float32)
    wx = np.ones(sz, dtype=np.float32)
    r_lin = 0.5 - 0.5 * np.cos(np.linspace(0.0, 1.0, ramp, dtype=np.float32) * np.pi)
    wy[:ramp] = r_lin
    wx[:ramp] = r_lin
    alpha = np.minimum(wy[:, None], wx[None, :])[:, :, None]
    dst_arr = rgb.copy()
    dst_arr[h - sz:h, w - sz:w] = dst_arr[h - sz:h, w - sz:w] * (1.0 - alpha) + bl_mirrored * alpha
    Image.fromarray(np.clip(dst_arr, 0, 255).astype(np.uint8), mode="RGB").resize(
        (512, 512), Image.Resampling.LANCZOS
    ).save(dst, "PNG")


def _process_texture(src: Path, dst: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] TEX: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    if src.name.lower() == "tex_ancient_crate.png":
        _process_crate_texture(src, dst)
        print(f"[OK] TEX: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (512x512 crate)")
        return
    rgb = np.array(Image.open(src).convert("RGB"), dtype=np.uint8)
    h, w, _ = rgb.shape
    if h >= 1024 and w >= 1024:
        bx0, bx1 = int(w * 0.77), int(w * 0.90)
        by0, by1 = int(h * 0.77), int(h * 0.90)
        rgb = patch_watermark_by_template(rgb, (bx0, by0, bx1, by1))
    my = int(round(h * 0.07))
    mx = int(round(w * 0.07))
    cropped = Image.fromarray(rgb[my:h - my, mx:w - mx], mode="RGB")
    seamless = make_seamless_tile(cropped, out_size=512, blend_width=48)
    seamless.save(dst, "PNG")
    print(f"[OK] TEX: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (512x512 seamless)")


def _process_portrait(src: Path, dst: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] PORTRAIT: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    raw = np.array(Image.open(src).convert("RGBA"))
    cleaned = remove_outer_bg_safe(raw)
    alpha = cleaned[:, :, 3] > 0
    ys, _xs = np.where(alpha)
    if len(ys) == 0:
        print(f"[SKIP] PORTRAIT empty after bg removal: {src.relative_to(RAW_ROOT)}")
        return
    char_top = int(ys.min())
    char_bottom = int(ys.max())
    char_h = max(1, char_bottom - char_top)
    head_band_y1 = char_top + max(1, int(char_h * 0.14))
    _hys, hxs = np.where(alpha[char_top:head_band_y1, :])
    head_cx = float(hxs.mean()) if len(hxs) > 0 else float(cleaned.shape[1]) * 0.5

    crop_size = max(16, int(round(char_h * 0.305)))
    top_pad = int(round(crop_size * 0.11))
    y0 = max(0, char_top - top_pad)
    y1 = min(cleaned.shape[0], y0 + crop_size)
    x0 = max(0, min(cleaned.shape[1] - crop_size, int(round(head_cx - crop_size * 0.5))))
    x1 = min(cleaned.shape[1], x0 + crop_size)

    crop = cleaned[y0:y1, x0:x1]
    fg_arr = np.array(
        Image.fromarray(crop, mode="RGBA").resize((PORTRAIT_SIZE, PORTRAIT_SIZE), Image.Resampling.LANCZOS),
        dtype=np.float32,
    )
    bg_arr = make_midnight_dock_backdrop(PORTRAIT_SIZE).astype(np.float32)
    a = fg_arr[:, :, 3:4] / 255.0
    comp = fg_arr[:, :, :3] * a + bg_arr[:, :, :3] * (1.0 - a)
    out_rgba = np.zeros((PORTRAIT_SIZE, PORTRAIT_SIZE, 4), dtype=np.uint8)
    out_rgba[:, :, :3] = np.clip(comp, 0, 255).astype(np.uint8)
    out_rgba[:, :, 3] = 255
    Image.fromarray(out_rgba, mode="RGBA").save(dst, "PNG")
    print(f"[OK] PORTRAIT: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (128x128)")


def _process_audio(src: Path, dst: Path, ffmpeg_path: str | None, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] AUDIO: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    if ffmpeg_path:
        cmd = [
            ffmpeg_path,
            "-y",
            "-loglevel",
            "error",
            "-i",
            str(src),
            "-af",
            "loudnorm=I=-16:TP=-1.5:LRA=11",
            "-c:a",
            "libvorbis",
            "-q:a",
            "5",
            "-ar",
            "44100",
            str(dst),
        ]
        subprocess.run(cmd, check=True)
        print(f"[OK] AUDIO: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (loudnorm OGG)")
    else:
        copy_dst = dst.with_suffix(src.suffix.lower())
        shutil.copy2(src, copy_dst)
        print(f"[OK] AUDIO: {src.relative_to(RAW_ROOT)} -> {copy_dst.relative_to(ROOT)} (copied)")


def sync(force: bool = False, dry_run: bool = False) -> dict[str, int]:
    images, audio = _collect_newest_files()
    tex_map = _build_existing_texture_map()
    ffmpeg_path = shutil.which("ffmpeg")
    stats = {"updated": 0, "up_to_date": 0, "skipped": 0}

    for fname_l, src in sorted(images.items()):
        if fname_l.startswith("bg_l"):
            dst = _resolve_bg_dest(fname_l)
            if _is_up_to_date(src, dst, force):
                stats["up_to_date"] += 1
            else:
                _process_bg(src, dst, dry_run)
                stats["updated"] += 1
        elif fname_l.startswith("tex_"):
            dst = tex_map.get(fname_l, OUT_TEX_ROOT / fname_l)
            if _is_up_to_date(src, dst, force):
                stats["up_to_date"] += 1
            else:
                _process_texture(src, dst, dry_run)
                stats["updated"] += 1
        elif fname_l.endswith("_ref_right.png"):
            char_name = fname_l[:-len("_ref_right.png")].strip()
            if not char_name or char_name in SKIP_PORTRAIT_STEMS:
                stats["skipped"] += 1
                continue
            dst = OUT_UI / f"{char_name}_portrait.png"
            if _is_up_to_date(src, dst, force):
                stats["up_to_date"] += 1
            else:
                _process_portrait(src, dst, dry_run)
                stats["updated"] += 1
        else:
            stats["skipped"] += 1

    for stem_l, src in sorted(audio.items()):
        if not AUDIO_RE.match(stem_l):
            stats["skipped"] += 1
            continue
        dst = (OUT_MUSIC / f"{stem_l}.ogg") if ffmpeg_path else (OUT_MUSIC / src.name.lower())
        if _is_up_to_date(src, dst, force):
            stats["up_to_date"] += 1
        else:
            _process_audio(src, dst, ffmpeg_path, dry_run)
            stats["updated"] += 1

    print(
        f"sync_raw_art summary: updated={stats['updated']} "
        f"up_to_date={stats['up_to_date']} skipped={stats['skipped']}"
    )
    return stats


def main() -> None:
    parser = argparse.ArgumentParser(description="Scan raw_art/ and sync matching assets into res://assets/.")
    parser.add_argument("--force", action="store_true", help="Reprocess even when destination is newer.")
    parser.add_argument("--dry-run", action="store_true", help="Print planned actions without writing files.")
    args = parser.parse_args()
    sync(force=args.force, dry_run=args.dry_run)


if __name__ == "__main__":
    main()
