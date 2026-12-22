#!/usr/bin/env python3
"""Prepares all 16 unique Google Flow MP4 clips from raw_art/Parallex menu screen/
into compact, watermark-free, gl_compatibility-safe flipbook sprite sheets under
assets/menu/eclipse/ plus a complete manifest JSON. Source MP4s are never modified."""

from __future__ import annotations

import json
import subprocess
from pathlib import Path
import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "raw_art" / "Parallex menu screen"
OUT_ROOT = ROOT / "assets" / "menu" / "eclipse"

# (src_filename, category, out_stem, cols, rows, cell_w, cell_h, crop_box_frac(l,t,r,b), blend_mode, role, edge_feather, quality, mask_watermark)
SPECS = [
    ("Living solar eclipse.mp4", "sky", "eclipse_sky", 5, 4, 512, 180, (0.12, 0.01, 0.84, 0.46), "opaque", "Background solar eclipse above temple", 0.0, 76, True),
    ("Moving storm clouds.mp4", "clouds", "storm_clouds", 4, 4, 400, 225, (0.04, 0.03, 0.90, 0.86), "alpha_luma", "Drifting storm cloud sky layer", 0.14, 72, True),
    ("Ancient tomb dust particles.mp4", "particles", "tomb_dust", 4, 4, 384, 216, (0.04, 0.03, 0.90, 0.86), "additive", "Sunbeam tomb dust motes", 0.16, 72, True),
    ("Desert sand gust.mp4", "particles", "sand_gust", 4, 4, 384, 216, (0.04, 0.03, 0.90, 0.86), "screen_alpha", "Controlled desert sand gusts", 0.16, 72, True),
    # Crop left 24% on fog clip to eliminate the visible match/flame on left edge!
    ("Ground-level supernatural fog.mp4", "fog", "ground_fog", 4, 4, 384, 216, (0.24, 0.08, 0.90, 0.86), "fog_alpha", "Floor-level supernatural mist", 0.18, 72, True),
    ("Ancient torch flame.mp4", "fire", "torch_flame", 4, 4, 224, 224, (0.28, 0.06, 0.72, 0.92), "additive", "Animated doorway torch flames", 0.10, 76, False),
    ("Floating embers.mp4", "fire", "floating_embers", 4, 4, 384, 216, (0.04, 0.03, 0.90, 0.86), "additive", "Upward floating warm embers", 0.12, 72, True),
    ("Ancient stone collapse.mp4", "environment", "stone_collapse", 4, 4, 320, 180, (0.04, 0.03, 0.90, 0.86), "alpha_soft", "Occasional distant stone crumble event", 0.16, 68, True),
    ("Ancient hieroglyph awakening.mp4", "supernatural", "hieroglyph_glow", 4, 4, 320, 180, (0.05, 0.05, 0.90, 0.85), "additive", "Selective temple wall hieroglyph pulse", 0.18, 70, True),
    ("Scarab energy.mp4", "supernatural", "scarab_energy", 4, 4, 256, 256, (0.22, 0.04, 0.78, 0.88), "additive", "Restrained arcane scarab crest energy", 0.16, 74, False),
    ("Cursed sand vortex.mp4", "supernatural", "sand_vortex", 4, 4, 256, 256, (0.22, 0.04, 0.78, 0.88), "additive", "Distant background sandstorm vortex", 0.14, 72, False),
    ("Guardian eye awakening.mp4", "supernatural", "guardian_eyes", 4, 3, 384, 216, (0.04, 0.04, 0.90, 0.86), "alpha_soft", "Guardian close-up awakening lunge overlay", 0.14, 74, True),
    ("Treasure discovery glow.mp4", "treasure", "treasure_glow", 4, 4, 384, 176, (0.10, 0.04, 0.86, 0.66), "additive", "Warm golden chamber relic aura", 0.18, 70, True),
    ("Ancient relic sparkle.mp4", "treasure", "relic_sparkle", 4, 3, 256, 256, (0.26, 0.06, 0.82, 0.82), "additive", "Subtle cyan-gold sparkle accent", 0.20, 72, False),
    ("Ancient temple door awakening.mp4", "transitions", "temple_door", 4, 4, 448, 252, (0.04, 0.03, 0.90, 0.86), "opaque", "New Game / Continue temple doorway reveal", 0.0, 74, True),
    ("Cinematic eclipse transition.mp4", "transitions", "eclipse_wipe", 4, 3, 448, 252, (0.04, 0.03, 0.90, 0.86), "alpha_luma", "Eclipse smoke reveal and scene wipe", 0.08, 72, True),
]


def _probe_video(path: Path) -> dict:
    cmd = [
        "ffprobe", "-v", "error", "-select_streams", "v:0",
        "-show_entries", "stream=width,height,r_frame_rate,duration,nb_frames,codec_name",
        "-show_entries", "format=duration",
        "-of", "json", str(path),
    ]
    data = json.loads(subprocess.check_output(cmd, text=True))
    st = data["streams"][0]
    fps_parts = str(st.get("r_frame_rate", "24/1")).split("/")
    fps = float(fps_parts[0]) / max(1.0, float(fps_parts[1] if len(fps_parts) > 1 else 1.0))
    return {
        "width": int(st["width"]),
        "height": int(st["height"]),
        "fps": round(fps, 2),
        "duration_s": round(float(st.get("duration") or data["format"].get("duration") or 0.0), 2),
        "frames": int(st.get("nb_frames") or 0),
        "codec": st.get("codec_name", ""),
    }


def _apply_edge_feather(img_arr: np.ndarray, feather_frac: float) -> np.ndarray:
    if feather_frac <= 0.001:
        return img_arr
    h, w = img_arr.shape[:2]
    fx = max(2, int(w * feather_frac))
    fy = max(2, int(h * feather_frac))
    xs = np.ones(w, dtype=np.float32)
    ys = np.ones(h, dtype=np.float32)
    ramp_x = np.linspace(0.0, 1.0, fx, dtype=np.float32)
    ramp_x = ramp_x * ramp_x * (3.0 - 2.0 * ramp_x)
    ramp_y = np.linspace(0.0, 1.0, fy, dtype=np.float32)
    ramp_y = ramp_y * ramp_y * (3.0 - 2.0 * ramp_y)
    xs[:fx] = ramp_x
    xs[-fx:] = ramp_x[::-1]
    ys[:fy] = ramp_y
    ys[-fy:] = ramp_y[::-1]
    mask = ys[:, None] * xs[None, :]
    out = img_arr.astype(np.float32)
    if out.shape[2] == 4:
        out[:, :, 3] *= mask
    else:
        out *= mask[:, :, None]
    return np.clip(out, 0, 255).astype(np.uint8)


def _process_frame(rgb: np.ndarray, crop_box: tuple[float, float, float, float], cw: int, ch: int, mode: str, feather: float) -> Image.Image:
    h, w = rgb.shape[:2]
    l, t, r, b = crop_box
    x0, y0 = int(w * l), int(h * t)
    x1, y1 = int(w * r), int(h * b)
    crop = rgb[y0:y1, x0:x1]
    resized = cv2.resize(crop, (cw, ch), interpolation=cv2.INTER_AREA)

    if mode in ("opaque", "additive"):
        if mode == "additive":
            # Crush tiny dark compression noise to pure black so additive blend has zero grey card!
            lum = np.max(resized, axis=2)
            resized[lum < 14] = 0
            resized = _apply_edge_feather(resized, feather)
        return Image.fromarray(resized, mode="RGB")

    # Alpha-backed soft modes (fog, clouds, sand gust, stone collapse, guardian eyes, eclipse wipe)
    f = resized.astype(np.float32)
    lum = 0.299 * f[:, :, 0] + 0.587 * f[:, :, 1] + 0.114 * f[:, :, 2]
    maxc = np.max(f, axis=2)
    if mode == "fog_alpha":
        a = np.clip((lum - 24.0) / 115.0, 0.0, 1.0) * 235.0
    elif mode == "alpha_luma":
        a = np.clip((maxc - 18.0) / 135.0, 0.0, 1.0) * 245.0
    elif mode == "screen_alpha":
        a = np.clip((maxc - 20.0) / 120.0, 0.0, 1.0) * 230.0
    else:  # alpha_soft
        a = np.clip((maxc - 12.0) / 72.0, 0.0, 1.0) * 255.0
    rgba = np.dstack([resized, np.clip(a, 0, 255).astype(np.uint8)])
    rgba = _apply_edge_feather(rgba, feather)
    return Image.fromarray(rgba, mode="RGBA")


def main() -> int:
    import sys
    only_ids = {s.strip() for s in sys.argv[1:] if s.strip()}
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    manifest_assets = []
    total_bytes = 0
    mf_path = OUT_ROOT / "eclipse_asset_manifest.json"
    existing_by_id = {}
    if only_ids and mf_path.exists():
        old_mf = json.loads(mf_path.read_text(encoding="utf-8"))
        for a in old_mf.get("assets", []):
            existing_by_id[a.get("id", "")] = a

    for src_name, cat, stem, cols, rows, cw, ch, crop_box, mode, role, feather, qual, _mask_wm in SPECS:
        out_dir = OUT_ROOT / cat
        out_file = out_dir / f"{stem}_atlas.webp"
        if only_ids and stem not in only_ids and stem in existing_by_id and out_file.exists():
            sz = out_file.stat().st_size
            total_bytes += sz
            manifest_assets.append(existing_by_id[stem])
            continue
        src_path = SRC_DIR / src_name
        if not src_path.exists():
            print(f"[MISSING] {src_name}")
            manifest_assets.append({"source": src_name, "status": "missing", "role": role})
            continue
        meta = _probe_video(src_path)
        n_out = cols * rows
        cap = cv2.VideoCapture(str(src_path))
        total_nf = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
        # Avoid very first/last 2 frames where transitions/freezes sometimes sit.
        start_f = min(2, max(0, total_nf - 1))
        end_f = max(start_f + 1, total_nf - 3)
        indices = np.linspace(start_f, end_f, n_out, dtype=int)

        is_rgba = mode not in ("opaque", "additive")
        atlas = Image.new("RGBA" if is_rgba else "RGB", (cols * cw, rows * ch), (0, 0, 0, 0) if is_rgba else (0, 0, 0))

        for slot, fi in enumerate(indices):
            cap.set(cv2.CAP_PROP_POS_FRAMES, int(fi))
            ok, bgr = cap.read()
            if not ok:
                continue
            rgb = cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)
            tile = _process_frame(rgb, crop_box, cw, ch, mode, feather)
            r_idx, c_idx = divmod(slot, cols)
            atlas.paste(tile, (c_idx * cw, r_idx * ch))
        cap.release()

        out_dir = OUT_ROOT / cat
        out_dir.mkdir(parents=True, exist_ok=True)
        out_file = out_dir / f"{stem}_atlas.webp"
        atlas.save(out_file, "WEBP", quality=qual, method=5)
        sz = out_file.stat().st_size
        total_bytes += sz
        print(f"[PACKED] {out_file.relative_to(ROOT).as_posix():<54} {cols}x{rows} ({cols*cw}x{rows*ch}) {sz/1024:6.1f} KB  mode={mode}")

        manifest_assets.append({
            "id": stem,
            "source_file": src_name,
            "source_meta": meta,
            "duplicate_ignored": "Solar_eclipse_above_temple_360564a1.mp4" if stem == "eclipse_sky" else "",
            "output_path": "res://" + out_file.relative_to(ROOT).as_posix(),
            "grid": [cols, rows],
            "frame_count": n_out,
            "cell_size": [cw, ch],
            "has_alpha": is_rgba,
            "blend_mode": mode,
            "intended_use": role,
            "import_compat": "gl_compatibility + WebGL2 + Android",
        })

    # Write manifest
    manifest = {
        "schema_version": 1,
        "source_folder": "raw_art/Parallex menu screen",
        "duplicate_skipped": ["Solar_eclipse_above_temple_360564a1.mp4 (byte-identical to Living solar eclipse.mp4)"],
        "total_atlases": len(manifest_assets),
        "total_size_mb": round(total_bytes / (1024 * 1024), 2),
        "assets": manifest_assets,
    }
    mf_path = OUT_ROOT / "eclipse_asset_manifest.json"
    mf_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"DONE total_atlases={len(manifest_assets)} total_mb={total_bytes/(1024*1024):.2f} manifest={mf_path.relative_to(ROOT).as_posix()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
