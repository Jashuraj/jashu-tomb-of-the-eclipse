#!/usr/bin/env python3
"""Downscale oversized 2048x2048 HUD portrait copies to crisp 256x256 PNGs.
Saves ~15 MB of Android APK size and mobile GPU VRAM while keeping raw_art/ untouched.
"""
import os
from pathlib import Path
from PIL import Image

TARGETS = [
    Path("assets/sprites/ui/jashu_portrait_normal.png"),
    Path("assets/sprites/ui/jashu_portrait_low.png"),
]
MAX_SIZE = 256

def main() -> None:
    saved_total = 0
    for p in TARGETS:
        if not p.exists():
            print(f"[SKIP] Missing: {p}")
            continue
        before = p.stat().st_size
        with Image.open(p) as im:
            w, h = im.size
            if w <= MAX_SIZE and h <= MAX_SIZE:
                print(f"[OK] Already compact: {p} ({w}x{h}, {before // 1024} KB)")
                continue
            resized = im.convert("RGBA").resize((MAX_SIZE, MAX_SIZE), Image.Resampling.LANCZOS)
            resized.save(p, format="PNG", optimize=True)
        after = p.stat().st_size
        saved_total += max(0, before - after)
        print(f"[OPTIMIZED] {p}: {w}x{h} ({before // 1024} KB) -> {MAX_SIZE}x{MAX_SIZE} ({after // 1024} KB)")
    print(f"Total UI VRAM / APK saved: {saved_total / (1024 * 1024):.2f} MB")

if __name__ == "__main__":
    main()
