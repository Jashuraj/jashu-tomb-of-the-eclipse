#!/usr/bin/env python3
"""Packs the 6 user-generated Eclipse Parallax Title Screen layers from raw_art/
into assets/textures/title_menu/ with exact square-template reverse-alpha Gemini
watermark removal, soft fire-preserving chroma keying, and edge green despill.
Never modifies raw_art/ originals.
"""

from __future__ import annotations

from collections import deque
from pathlib import Path
import sys
import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import remove_gemini_wm as rw

RAW = ROOT / "raw_art"
OUT_DIR = ROOT / "assets" / "textures" / "title_menu"
AUDIT_DIR = RAW / "_audit_sheets"


def _remove_square_gemini_wm(rgb: np.ndarray, label: str) -> tuple[np.ndarray, dict]:
    """Finds and reverse-alpha-removes Gemini's square bottom-right 4-point star."""
    alpha_ref = rw._load_alpha()
    h, w = rgb.shape[:2]
    search_h = min(460, h)
    search_w = min(460, w)
    sub = rgb[h - search_h:, w - search_w:].mean(axis=2).astype(np.float32)
    low = cv2.GaussianBlur(sub, (0, 0), sigmaX=24.0)
    hp = sub - low

    best_corr = -1.0
    best_x0 = 0
    best_y0 = 0
    best_sz = 102
    best_am = alpha_ref

    if w == 2720 and h == 1530:
        best_sz = 102
        best_x0 = 2414
        best_y0 = 1224
        best_am = alpha_ref
        best_corr = rw._compute_wm_corr(rgb[2414 - 2414 + 1224:1224 + 102, 2414:2414 + 102], alpha_ref)
    else:
        for sz in (92, 98, 102, 106, 108, 112, 116, 120):
            if sz >= search_h or sz >= search_w:
                continue
            am = cv2.resize(alpha_ref, (sz, sz), interpolation=cv2.INTER_LINEAR)
            tmpl = am - am.mean()
            if float(tmpl.std()) < 1e-4:
                continue
            res = cv2.matchTemplate(hp, tmpl, cv2.TM_CCOEFF_NORMED)
            _, mx, _, loc = cv2.minMaxLoc(res)
            if mx > best_corr:
                best_corr = float(mx)
                best_x0 = w - search_w + int(loc[0])
                best_y0 = h - search_h + int(loc[1])
                best_sz = sz
                best_am = am

    info = {"label": label, "corr": best_corr, "x0": best_x0, "y0": best_y0, "sz": best_sz}
    if best_corr < 0.35:
        print(f"[WM]    {label}: no confident star found (best={best_corr:.3f})")
        return rgb.copy(), info

    out = rgb.copy()
    roi = out[best_y0:best_y0 + best_sz, best_x0:best_x0 + best_sz, :3].astype(np.float32)
    a3 = best_am[:, :, None]
    denom = np.maximum(1.0 - a3, 0.10)
    restored = (roi - a3 * 255.0) / denom
    # Softly remove faint quantization edge right along the star silhouette if residual remains.
    out[best_y0:best_y0 + best_sz, best_x0:best_x0 + best_sz, :3] = np.clip(restored, 0.0, 255.0).astype(np.uint8)
    print(f"[WM]    {label}: removed corr={best_corr:.3f} at ({best_x0},{best_y0}) {best_sz}x{best_sz}")
    return out, info


def _chroma_key_pro(
    rgb: np.ndarray,
    preserve_fire: bool = False,
    clear_interior_green: bool = True,
    g_min: int = 150,
    diff_min: int = 58,
    despill_radius: float = 5.0,
) -> np.ndarray:
    """High-precision #00FF00 chroma keying with smooth anti-aliased edge despill.
    When preserve_fire=True, warm orange/amber semi-transparent flame pixels are
    extracted via color-difference matte so brazier flames glow naturally."""
    h, w = rgb.shape[:2]
    f = rgb.astype(np.float32)
    r, g, b = f[:, :, 0], f[:, :, 1], f[:, :, 2]
    max_rb = np.maximum(r, b)
    diff = g - max_rb

    if preserve_fire:
        # Smooth matte for glowing flames and wisps blended over #00FF00:
        # Pure neon green has high diff (> 90) and low R/B. Flame pixels have high R (> 130)
        # even when mixed with green (yellowish glow: high R, high G, low B).
        alpha = np.clip(1.0 - (diff - 22.0) / 88.0, 0.0, 1.0)
        # Solid stone/bronze/wood pixels where G doesn't dominate max(R,B).
        solid_stone = diff <= 14.0
        alpha = np.where(solid_stone, 1.0, alpha)
        # Clear crisp neon background completely.
        pure_bg = (g >= 180.0) & (diff >= 110.0) & (r < 120.0) & (b < 120.0)
        alpha = np.where(pure_bg, 0.0, alpha)
        # Also kill stray near-zero haze specks far from real foreground.
        alpha = np.where(alpha < 0.04, 0.0, alpha)
        # Un-premultiply green contamination cleanly on semi-transparent fire/smoke pixels!
        out_rgb = f.copy()
        semi = (alpha > 0.04) & (alpha < 0.99)
        inv_a = 1.0 / np.maximum(alpha, 0.08)
        # Background color is roughly (0, 255, 0). Remove (1 - a) * 255 from G.
        out_rgb[:, :, 0] = np.where(semi, np.clip(r * inv_a, 0.0, 255.0), r)
        out_rgb[:, :, 1] = np.where(semi, np.clip((g - (1.0 - alpha) * 245.0) * inv_a, 0.0, 255.0), g)
        out_rgb[:, :, 2] = np.where(semi, np.clip(b * inv_a, 0.0, 255.0), b)
        # Despill remaining slight green tint around stone/flame rim.
        fg_bin = (alpha > 0.15).astype(np.uint8)
        dist = cv2.distanceTransform(fg_bin, cv2.DIST_L2, 3)
        edge = (dist > 0.0) & (dist <= despill_radius)
        mrb = np.maximum(out_rgb[:, :, 0], out_rgb[:, :, 2])
        spill = np.clip(out_rgb[:, :, 1] - mrb, 0.0, 255.0)
        # On warm fire pixels allow yellow (G up to 0.92 * R), on dark stone clamp G <= max(R,B).
        is_flame = (out_rgb[:, :, 0] > 140.0) & (out_rgb[:, :, 0] > out_rgb[:, :, 2] * 1.4)
        out_rgb[:, :, 1] = np.where(
            edge & ~is_flame & (spill > 3.0),
            mrb + spill * 0.08,
            np.where(edge & is_flame, np.minimum(out_rgb[:, :, 1], out_rgb[:, :, 0] * 0.90), out_rgb[:, :, 1]),
        )
        return np.dstack([np.clip(out_rgb, 0, 255).astype(np.uint8), np.clip(alpha * 255.0, 0, 255).astype(np.uint8)])

    # Non-fire crisp flood-fill + soft edge alpha ramp (ideal for characters & logo).
    is_green_soft = (g >= g_min) & (diff >= diff_min)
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

    if clear_interior_green:
        # Strict neon green threshold preserves turquoise lapis beads & teal patina!
        vivid_green = (g >= 175.0) & (diff >= 95.0)
        bg |= vivid_green

    fg = (~bg).astype(np.uint8)
    dist = cv2.distanceTransform(fg, cv2.DIST_L2, 3)

    # Clear pure green 1-2 px halo fringe hugging the silhouette contour.
    halo = (dist > 0.0) & (dist <= 1.8) & (diff >= 26.0) & (g >= 105.0)
    fg[halo] = 0
    dist = cv2.distanceTransform(fg, cv2.DIST_L2, 3)

    # Smooth edge feather alpha + green despill within despill_radius.
    alpha_f = np.where(fg > 0, 1.0, 0.0).astype(np.float32)
    edge_soft = (dist > 0.0) & (dist < 1.35)
    alpha_f = np.where(edge_soft, np.clip((dist / 1.35) * 0.92 + 0.08, 0.0, 1.0), alpha_f)

    out_rgb = f.copy()
    edge_zone = (dist > 0.0) & (dist <= despill_radius)
    spill = np.clip(out_rgb[:, :, 1] - max_rb, 0.0, 255.0)
    # Despill green strongly across edge zone (and mildly anywhere vivid green leaks onto gold letters).
    out_rgb[:, :, 1] = np.where(edge_zone & (spill > 2.0), max_rb + spill * 0.05, out_rgb[:, :, 1])
    # Warm gold logo edges slightly so yellow-green rim turns crisp antique bronze.
    gold_spill = (out_rgb[:, :, 1] > out_rgb[:, :, 0] * 0.92) & (out_rgb[:, :, 0] > 90.0) & (out_rgb[:, :, 2] < 110.0) & edge_zone
    out_rgb[:, :, 1] = np.where(gold_spill, np.minimum(out_rgb[:, :, 1], out_rgb[:, :, 0] * 0.85), out_rgb[:, :, 1])

    # Kill tiny stray alpha specks outside main objects.
    return np.dstack([np.clip(out_rgb, 0, 255).astype(np.uint8), np.clip(alpha_f * 255.0, 0, 255).astype(np.uint8)])


def _drop_tiny_specks(rgba: np.ndarray, min_area: int = 300) -> np.ndarray:
    alpha = (rgba[:, :, 3] > 24).astype(np.uint8)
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


def _tight_crop(rgba: np.ndarray, pad: int = 12, pin_left: bool = False, pin_right: bool = False, pin_bottom: bool = False) -> np.ndarray:
    ys, xs = np.where(rgba[:, :, 3] > 16)
    if ys.size == 0:
        return rgba
    h, w = rgba.shape[:2]
    y0 = max(0, int(ys.min()) - pad)
    y1 = h if pin_bottom else min(h, int(ys.max()) + pad + 1)
    x0 = 0 if pin_left else max(0, int(xs.min()) - pad)
    x1 = w if pin_right else min(w, int(xs.max()) + pad + 1)
    return rgba[y0:y1, x0:x1]


def _fit_max(rgba: np.ndarray, max_w: int = 2000, max_h: int = 1200) -> np.ndarray:
    h, w = rgba.shape[:2]
    scale = min(max_w / float(w), max_h / float(h), 1.0)
    if scale >= 0.999:
        return rgba
    nw, nh = max(1, int(round(w * scale))), max(1, int(round(h * scale)))
    return cv2.resize(rgba, (nw, nh), interpolation=cv2.INTER_AREA)


def _save_wm_zoom_sheet(samples: list[tuple[str, np.ndarray, np.ndarray, dict]]) -> None:
    """Side-by-side zoomed before/after proof of Gemini watermark removal."""
    AUDIT_DIR.mkdir(parents=True, exist_ok=True)
    cell = 220
    canvas = np.full((len(samples) * (cell + 32), cell * 2 + 24, 3), (16, 20, 31), dtype=np.uint8)
    for idx, (label, before, after, info) in enumerate(samples):
        x0, y0, sz = info["x0"], info["y0"], info["sz"]
        pad = 24
        h, w = before.shape[:2]
        cx0, cy0 = max(0, x0 - pad), max(0, y0 - pad)
        cx1, cy1 = min(w, x0 + sz + pad), min(h, y0 + sz + pad)
        b_crop = cv2.resize(before[cy0:cy1, cx0:cx1], (cell, cell), interpolation=cv2.INTER_NEAREST)
        a_crop = cv2.resize(after[cy0:cy1, cx0:cx1], (cell, cell), interpolation=cv2.INTER_NEAREST)
        ry = idx * (cell + 32)
        cv2.putText(canvas, f"{label} BEFORE (corr={info['corr']:.3f})", (8, ry + 20), cv2.FONT_HERSHEY_SIMPLEX, 0.48, (236, 205, 126), 1, cv2.LINE_AA)
        cv2.putText(canvas, f"{label} AFTER", (cell + 20, ry + 20), cv2.FONT_HERSHEY_SIMPLEX, 0.48, (130, 236, 175), 1, cv2.LINE_AA)
        canvas[ry + 26:ry + 26 + cell, 4:4 + cell] = b_crop
        canvas[ry + 26:ry + 26 + cell, cell + 18:cell + 18 + cell] = a_crop
    out_p = AUDIT_DIR / "eclipse_wm_zoom_check.png"
    Image.fromarray(canvas, mode="RGB").save(out_p, "PNG")
    print(f"[WM-AUDIT] {out_p}")


def _make_audit_sheet(items: list[tuple[str, np.ndarray]]) -> None:
    AUDIT_DIR.mkdir(parents=True, exist_ok=True)
    cell_w, cell_h = 460, 400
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
    print(f"[AUDIT] {out_p}")


def main() -> int:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    audit_items: list[tuple[str, np.ndarray]] = []
    wm_samples: list[tuple[str, np.ndarray, np.ndarray, dict]] = []

    # 1. Master eclipse temple background (2112x1188 RGB PNG, exact reverse-alpha WM removal!).
    bg_raw = np.array(Image.open(RAW / "eclipse_menu_bg.png").convert("RGB"))
    bg_clean, bg_info = _remove_square_gemini_wm(bg_raw, "bg")
    wm_samples.append(("bg", bg_raw, bg_clean, bg_info))
    bg_out = cv2.resize(bg_clean, (2112, 1188), interpolation=cv2.INTER_LANCZOS4)
    Image.fromarray(bg_out, mode="RGB").save(OUT_DIR / "eclipse_menu_bg.png", "PNG", optimize=True)
    print(f"[OUT]   eclipse_menu_bg.png {bg_out.shape[1]}x{bg_out.shape[0]}")
    audit_items.append(("eclipse_menu_bg", bg_out))

    # 2. Towering Royal Pharaoh Mummy (remove WM on bandage BEFORE chroma key!).
    m_raw = np.array(Image.open(RAW / "eclipse_menu_mummy.png").convert("RGB"))
    m_clean, m_info = _remove_square_gemini_wm(m_raw, "mummy")
    wm_samples.append(("mummy", m_raw, m_clean, m_info))
    m_rgba = _drop_tiny_specks(_chroma_key_pro(m_clean, preserve_fire=False, clear_interior_green=True), min_area=500)
    m_out = _fit_max(_tight_crop(m_rgba, pad=8, pin_bottom=True), max_w=1200, max_h=1120)
    Image.fromarray(m_out, mode="RGBA").save(OUT_DIR / "eclipse_menu_mummy.png", "PNG", optimize=True)
    print(f"[OUT]   eclipse_menu_mummy.png {m_out.shape[1]}x{m_out.shape[0]}")
    audit_items.append(("eclipse_menu_mummy", m_out))

    # 3. Photorealistic Jashu 3/4 rear view.
    j_raw = np.array(Image.open(RAW / "eclipse_menu_jashu.png").convert("RGB"))
    j_clean, j_info = _remove_square_gemini_wm(j_raw, "jashu")
    j_rgba = _drop_tiny_specks(_chroma_key_pro(j_clean, preserve_fire=False, clear_interior_green=True), min_area=500)
    j_out = _fit_max(_tight_crop(j_rgba, pad=8), max_w=900, max_h=1024)
    Image.fromarray(j_out, mode="RGBA").save(OUT_DIR / "eclipse_menu_jashu.png", "PNG", optimize=True)
    print(f"[OUT]   eclipse_menu_jashu.png {j_out.shape[1]}x{j_out.shape[0]}")
    audit_items.append(("eclipse_menu_jashu", j_out))

    # 4. Foreground Left Pillar & Brazier (soft flame matte + preserve full height & left edge!).
    fl_raw = np.array(Image.open(RAW / "eclipse_fg_left.png").convert("RGB"))
    fl_clean, fl_info = _remove_square_gemini_wm(fl_raw, "fg_left")
    fl_rgba = _chroma_key_pro(fl_clean, preserve_fire=True, clear_interior_green=False, despill_radius=6.0)
    # Keep tiny flying sparks above the brazier (min_area=8).
    fl_rgba = _drop_tiny_specks(fl_rgba, min_area=8)
    # Keep full portrait height & pinned to left/bottom so column spans cleanly edge-to-edge!
    fl_out = _fit_max(_tight_crop(fl_rgba, pad=12, pin_left=True, pin_bottom=True), max_w=1080, max_h=1188)
    Image.fromarray(fl_out, mode="RGBA").save(OUT_DIR / "eclipse_fg_left.png", "PNG", optimize=True)
    print(f"[OUT]   eclipse_fg_left.png {fl_out.shape[1]}x{fl_out.shape[0]}")
    audit_items.append(("eclipse_fg_left", fl_out))

    # 5. Foreground Right Ruins, Pharaoh Head & Chest (remove WM on chest BEFORE chroma key + soft torch flame!).
    fr_raw = np.array(Image.open(RAW / "eclipse_fg_right.png").convert("RGB"))
    fr_clean, fr_info = _remove_square_gemini_wm(fr_raw, "fg_right")
    wm_samples.append(("fg_right", fr_raw, fr_clean, fr_info))
    fr_rgba = _chroma_key_pro(fr_clean, preserve_fire=True, clear_interior_green=False, despill_radius=6.0)
    fr_rgba = _drop_tiny_specks(fr_rgba, min_area=8)
    fr_out = _fit_max(_tight_crop(fr_rgba, pad=12, pin_right=True, pin_bottom=True), max_w=1600, max_h=1188)
    Image.fromarray(fr_out, mode="RGBA").save(OUT_DIR / "eclipse_fg_right.png", "PNG", optimize=True)
    print(f"[OUT]   eclipse_fg_right.png {fr_out.shape[1]}x{fr_out.shape[0]}")
    audit_items.append(("eclipse_fg_right", fr_out))

    # 6. Title Logo (preserve delicate thin letters + Eye of Horus + Ankh, clear interior green triangles!).
    lg_raw = np.array(Image.open(RAW / "eclipse_title_logo.png").convert("RGB"))
    lg_clean, lg_info = _remove_square_gemini_wm(lg_raw, "logo")
    lg_rgba = _chroma_key_pro(lg_clean, preserve_fire=False, clear_interior_green=True, g_min=145, diff_min=46, despill_radius=6.0)
    # Extra interior green cleanup strictly inside pure-gold logo (zero green artwork exists in logo).
    lf = lg_rgba.astype(np.float32)
    l_diff = lf[:, :, 1] - np.maximum(lf[:, :, 0], lf[:, :, 2])
    lg_rgba[:, :, 3] = np.where((lf[:, :, 1] >= 100.0) & (l_diff >= 28.0), 0, lg_rgba[:, :, 3])
    # Also gently despill any residual olive tint inside tiny Ankh triangles.
    l_mrb = np.maximum(lf[:, :, 0], lf[:, :, 2])
    lg_rgba[:, :, 1] = np.where(l_diff > 4.0, np.clip(l_mrb, 0.0, 255.0).astype(np.uint8), lg_rgba[:, :, 1])
    lg_rgba = _drop_tiny_specks(lg_rgba, min_area=35)
    lg_out = _fit_max(_tight_crop(lg_rgba, pad=12), max_w=1024, max_h=640)
    Image.fromarray(lg_out, mode="RGBA").save(OUT_DIR / "eclipse_title_logo.png", "PNG", optimize=True)
    print(f"[OUT]   eclipse_title_logo.png {lg_out.shape[1]}x{lg_out.shape[0]}")
    audit_items.append(("eclipse_title_logo", lg_out))

    _make_audit_sheet(audit_items)
    _save_wm_zoom_sheet(wm_samples)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
