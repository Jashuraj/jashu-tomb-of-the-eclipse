#!/usr/bin/env python3
"""Generate crisp soft-alpha RGBA VFX textures for gl_compatibility rendering.

Replaces solid BoxMesh/QuadMesh VFX squares across dust/gas clouds, explosions,
combat alert/parry flares, laser beams, hazard rings, and hit sparks.
"""

from __future__ import annotations

from pathlib import Path
import numpy as np
from PIL import Image

OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "sprites" / "vfx"


def _fbm(size: int, seed: int = 42, octaves: int = 5) -> np.ndarray:
    rng = np.random.default_rng(seed)
    acc = np.zeros((size, size), dtype=np.float32)
    amp = 0.5
    norm = 0.0
    for o in range(octaves):
        grid = max(4, 2 ** (o + 2))
        noise = rng.random((grid, grid), dtype=np.float32)
        im = Image.fromarray((noise * 255.0).astype(np.uint8), mode="L").resize((size, size), Image.BICUBIC)
        acc += (np.asarray(im, dtype=np.float32) / 255.0) * amp
        norm += amp
        amp *= 0.5
    return acc / max(norm, 1e-6)


def make_dust_cloud(size: int = 256) -> None:
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    cx = (xx - (size - 1) * 0.5) / (size * 0.48)
    cy = (yy - (size - 1) * 0.5) / (size * 0.48)
    dist = np.sqrt(cx * cx + cy * cy)
    n1 = _fbm(size, seed=11, octaves=5)
    n2 = _fbm(size, seed=29, octaves=4)
    # Multi-lobe billowing cloud silhouette.
    radial = np.clip(1.0 - dist, 0.0, 1.0)
    alpha = np.clip((radial * 1.18 + (n1 - 0.5) * 0.72) * np.clip(1.0 - dist * 0.96, 0.0, 1.0), 0.0, 1.0)
    alpha = np.power(alpha, 1.35) * 0.94
    shade = np.clip(0.68 + 0.32 * n2 + 0.16 * (1.0 - cy), 0.0, 1.0)
    rgba = np.zeros((size, size, 4), dtype=np.uint8)
    rgba[..., 0] = (shade * 255.0).astype(np.uint8)
    rgba[..., 1] = (shade * 252.0).astype(np.uint8)
    rgba[..., 2] = (shade * 246.0).astype(np.uint8)
    rgba[..., 3] = (np.clip(alpha, 0.0, 1.0) * 255.0).astype(np.uint8)
    Image.fromarray(rgba, mode="RGBA").save(OUT_DIR / "vfx_dust_cloud.png")


def make_explosion_burst(size: int = 256) -> None:
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    cx = (xx - (size - 1) * 0.5) / (size * 0.48)
    cy = (yy - (size - 1) * 0.5) / (size * 0.48)
    dist = np.sqrt(cx * cx + cy * cy)
    n = _fbm(size, seed=77, octaves=5)
    shape = np.clip(1.08 - dist * 1.05 + (n - 0.5) * 0.78, 0.0, 1.0)
    alpha = np.clip(shape * 1.45, 0.0, 1.0) * np.clip(1.0 - np.power(dist, 3.0), 0.0, 1.0)
    heat = np.clip(1.0 - dist * 0.92 + (n - 0.45) * 0.55, 0.0, 1.0)
    # Ramp: charcoal smoke -> deep crimson-orange -> amber -> white-hot core.
    r = np.clip(0.18 + heat * 1.45, 0.0, 1.0)
    g = np.clip(np.power(np.clip(heat - 0.15, 0.0, 1.0), 1.25) * 1.35, 0.0, 1.0)
    b = np.clip(np.power(np.clip(heat - 0.58, 0.0, 1.0), 1.8) * 1.9, 0.0, 1.0)
    rgba = np.zeros((size, size, 4), dtype=np.uint8)
    rgba[..., 0] = (r * 255.0).astype(np.uint8)
    rgba[..., 1] = (g * 255.0).astype(np.uint8)
    rgba[..., 2] = (b * 255.0).astype(np.uint8)
    rgba[..., 3] = (np.clip(alpha, 0.0, 1.0) * 255.0).astype(np.uint8)
    Image.fromarray(rgba, mode="RGBA").save(OUT_DIR / "vfx_explosion_burst.png")


def make_alert_flare(size: int = 256) -> None:
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    dx = (xx - (size - 1) * 0.5) / (size * 0.5)
    dy = (yy - (size - 1) * 0.5) / (size * 0.5)
    dist = np.sqrt(dx * dx + dy * dy)
    core = np.exp(-dist * dist * 24.0)
    halo = np.exp(-dist * dist * 5.2) * 0.65
    ray_h = np.exp(-np.abs(dy) * 34.0) * np.exp(-np.abs(dx) * 3.1)
    ray_v = np.exp(-np.abs(dx) * 34.0) * np.exp(-np.abs(dy) * 3.1)
    diag1 = np.exp(-np.abs(dx - dy) * 42.0) * np.exp(-dist * 7.5) * 0.52
    diag2 = np.exp(-np.abs(dx + dy) * 42.0) * np.exp(-dist * 7.5) * 0.52
    intensity = np.clip(core + halo + ray_h + ray_v + diag1 + diag2, 0.0, 1.0)
    intensity *= np.clip((1.0 - dist) * 5.0, 0.0, 1.0)
    rgba = np.zeros((size, size, 4), dtype=np.uint8)
    rgba[..., 0] = 255
    rgba[..., 1] = 255
    rgba[..., 2] = 255
    rgba[..., 3] = (intensity * 255.0).astype(np.uint8)
    Image.fromarray(rgba, mode="RGBA").save(OUT_DIR / "vfx_alert_flare.png")


def make_laser_beam(w: int = 256, h: int = 64) -> None:
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    ny = (yy - (h - 1) * 0.5) / (h * 0.5)
    core = np.exp(-ny * ny * 38.0)
    glow = np.exp(-ny * ny * 5.2) * 0.72
    alpha = np.clip(core + glow, 0.0, 1.0)
    # White-hot center line fading into tintable outer beam.
    r = np.full_like(alpha, 255.0)
    g = np.clip(145.0 + core * 110.0, 0.0, 255.0)
    b = np.clip(145.0 + core * 110.0, 0.0, 255.0)
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[..., 0] = r.astype(np.uint8)
    rgba[..., 1] = g.astype(np.uint8)
    rgba[..., 2] = b.astype(np.uint8)
    rgba[..., 3] = (alpha * 255.0).astype(np.uint8)
    Image.fromarray(rgba, mode="RGBA").save(OUT_DIR / "vfx_laser_beam.png")


def make_blast_ring(size: int = 256) -> None:
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    dx = (xx - (size - 1) * 0.5) / (size * 0.5)
    dy = (yy - (size - 1) * 0.5) / (size * 0.5)
    dist = np.sqrt(dx * dx + dy * dy)
    ang = np.arctan2(dy, dx)
    outer = np.exp(-np.power((dist - 0.86) / 0.055, 2.0))
    dash = 0.65 + 0.35 * np.sign(np.sin(ang * 12.0))
    inner_glow = np.clip(1.0 - dist / 0.86, 0.0, 1.0) * 0.24
    alpha = np.clip(outer * dash + inner_glow, 0.0, 1.0) * np.clip((1.0 - dist) * 14.0, 0.0, 1.0)
    rgba = np.zeros((size, size, 4), dtype=np.uint8)
    rgba[..., 0] = 255
    rgba[..., 1] = (np.clip(80.0 + outer * 115.0, 0.0, 255.0)).astype(np.uint8)
    rgba[..., 2] = 40
    rgba[..., 3] = (alpha * 255.0).astype(np.uint8)
    Image.fromarray(rgba, mode="RGBA").save(OUT_DIR / "vfx_blast_ring.png")


def make_spark_streak(w: int = 128, h: int = 32) -> None:
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    nx = (xx - (w - 1) * 0.5) / (w * 0.5)
    ny = (yy - (h - 1) * 0.5) / (h * 0.5)
    alpha = np.exp(-nx * nx * 4.5) * np.exp(-ny * ny * 18.0)
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[..., 0] = 255
    rgba[..., 1] = 248
    rgba[..., 2] = 215
    rgba[..., 3] = (np.clip(alpha, 0.0, 1.0) * 255.0).astype(np.uint8)
    Image.fromarray(rgba, mode="RGBA").save(OUT_DIR / "vfx_spark_streak.png")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    make_dust_cloud()
    make_explosion_burst()
    make_alert_flare()
    make_laser_beam()
    make_blast_ring()
    make_spark_streak()
    print(f"[OK] Generated 6 VFX RGBA textures in {OUT_DIR}")


if __name__ == "__main__":
    main()
