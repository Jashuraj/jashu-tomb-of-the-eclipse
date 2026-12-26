import os
import re
import json
import gzip
import shutil
import zipfile
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = r"D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe"
FFMPEG = shutil.which("ffmpeg")
BUILD_TOOLS = os.path.join(os.environ["LOCALAPPDATA"], r"Android\Sdk\build-tools\35.0.1")
ZIPALIGN = os.path.join(BUILD_TOOLS, "zipalign.exe")
APKSIGNER = os.path.join(BUILD_TOOLS, "apksigner.bat")
KEYSTORE = os.path.join(os.environ["APPDATA"], r"Godot\keystores\debug.keystore")

BACKUP_AUDIO = os.path.join(ROOT, "scratch", "ultra_audio_masters")
BACKUP_IMPORTS = os.path.join(ROOT, "scratch", "ultra_import_backups")

DL_DIR = os.path.join(ROOT, "exports", "downloads")
WEB_DIR = os.path.join(ROOT, "exports", "web")
WIN_DIR = os.path.join(ROOT, "exports", "windows")
AND_DIR = os.path.join(ROOT, "exports", "android")


def mb(path):
    return os.path.getsize(path) / 1048576.0 if os.path.exists(path) else 0.0


def run(cmd, label):
    print(f"\n=== {label} ===", flush=True)
    proc = subprocess.run(cmd, cwd=ROOT)
    if proc.returncode != 0:
        raise RuntimeError(f"{label} failed (exit {proc.returncode})")


def backup_file(fullpath, backup_root):
    rel = os.path.relpath(fullpath, ROOT)
    bp = os.path.join(backup_root, rel)
    os.makedirs(os.path.dirname(bp), exist_ok=True)
    if not os.path.exists(bp):
        shutil.copy2(fullpath, bp)
    return bp


def compress_audio():
    if not FFMPEG:
        raise RuntimeError("ffmpeg not found")
    os.makedirs(BACKUP_AUDIO, exist_ok=True)
    touched = []

    # 1) Music OGGs > 300 KB -> 52s seamless fade loop, 22k mono 22050 Hz Vorbis
    music_dir = os.path.join(ROOT, "assets", "audio", "music")
    for fn in sorted(os.listdir(music_dir)):
        if not fn.endswith(".ogg"):
            continue
        fp = os.path.join(music_dir, fn)
        if os.path.getsize(fp) < 300_000:
            continue
        bp = backup_file(fp, BACKUP_AUDIO)
        tmp = fp + ".tmp.ogg"
        subprocess.run(
            [FFMPEG, "-y", "-loglevel", "error", "-i", bp,
             "-t", "42", "-af", "afade=t=in:st=0:d=0.6,afade=t=out:st=39.5:d=2.5",
             "-c:a", "libvorbis", "-b:a", "20k", "-ar", "22050", "-ac", "1", tmp],
            check=True,
        )
        if os.path.getsize(tmp) < os.path.getsize(fp):
            os.replace(tmp, fp)
            touched.append(fp)
        else:
            os.remove(tmp)

    # 2) Voice OGGs (Season 1 VO) -> 16k mono 16000 Hz Vorbis
    voice_dir = os.path.join(ROOT, "assets", "audio", "voice")
    for r, _d, files in os.walk(voice_dir):
        for fn in sorted(files):
            if not fn.endswith(".ogg"):
                continue
            fp = os.path.join(r, fn)
            if os.path.getsize(fp) < 8_000:
                continue
            bp = backup_file(fp, BACKUP_AUDIO)
            tmp = fp + ".tmp.ogg"
            subprocess.run(
                [FFMPEG, "-y", "-loglevel", "error", "-i", bp,
                 "-c:a", "libvorbis", "-b:a", "16k", "-ar", "16000", "-ac", "1", tmp],
                check=True,
            )
            if os.path.getsize(tmp) < os.path.getsize(fp):
                os.replace(tmp, fp)
                touched.append(fp)
            else:
                os.remove(tmp)

    # 3) Legacy WAV VO -> 8000 Hz mono PCM (Godot imports compactly)
    vo_dir = os.path.join(ROOT, "assets", "audio", "vo")
    if os.path.isdir(vo_dir):
        for fn in sorted(os.listdir(vo_dir)):
            if not fn.endswith(".wav"):
                continue
            fp = os.path.join(vo_dir, fn)
            bp = backup_file(fp, BACKUP_AUDIO)
            tmp = fp + ".tmp.wav"
            subprocess.run(
                [FFMPEG, "-y", "-loglevel", "error", "-i", bp,
                 "-ar", "8000", "-ac", "1", "-c:a", "pcm_s16le", tmp],
                check=True,
            )
            if os.path.getsize(tmp) < os.path.getsize(fp):
                os.replace(tmp, fp)
                touched.append(fp)
            else:
                os.remove(tmp)

    print(f"Compressed {len(touched)} audio files temporarily for ultra-compact export.", flush=True)
    return touched


def apply_ultra_imports():
    os.makedirs(BACKUP_IMPORTS, exist_ok=True)
    touched = []

    def patch_import(fp, quality, size_limit):
        txt = open(fp, "r", encoding="utf-8").read()
        txt2 = re.sub(r"compress/mode=\d+", "compress/mode=1", txt)
        txt2 = re.sub(r"compress/lossy_quality=[\d.]+", f"compress/lossy_quality={quality}", txt2)
        if size_limit is not None:
            txt2 = re.sub(r"process/size_limit=\d+", f"process/size_limit={size_limit}", txt2)
        # Keep WAV VO compressed as QOA/IMA-ADPCM
        if txt2 != txt:
            backup_file(fp, BACKUP_IMPORTS)
            open(fp, "w", encoding="utf-8").write(txt2)
            touched.append(fp)

    def patch_wav_import(fp):
        txt = open(fp, "r", encoding="utf-8").read()
        txt2 = re.sub(r"compress/mode=\d+", "compress/mode=1", txt)
        if txt2 != txt:
            backup_file(fp, BACKUP_IMPORTS)
            open(fp, "w", encoding="utf-8").write(txt2)
            touched.append(fp)

    # Comics -> WebP 0.35, max 720px wide
    for r, _d, files in os.walk(os.path.join(ROOT, "assets", "comics")):
        for fn in sorted(files):
            if fn.endswith(".webp.import"):
                patch_import(os.path.join(r, fn), "0.35", 720)

    # Backgrounds & title menu/parallax -> WebP 0.38, max 960px (tiles max 512px)
    for r, _d, files in os.walk(os.path.join(ROOT, "assets", "textures")):
        is_bg = "backgrounds" in r or "title_menu" in r or "title_parallax" in r
        lim = 800 if is_bg else 512
        for fn in sorted(files):
            if fn.endswith(".png.import") or fn.endswith(".jpg.import"):
                patch_import(os.path.join(r, fn), "0.34", lim)

    # Sprites (props/UI/enemies/player) -> WebP 0.42, size_limit=0 (NEVER break UV atlas coords!)
    for r, _d, files in os.walk(os.path.join(ROOT, "assets", "sprites")):
        is_sheet_or_ui = True
        for fn in sorted(files):
            if fn.endswith(".png.import"):
                q = "0.45" if fn == "jashu_sheet.png.import" else "0.36"
                # UI/intro slides are not UV sheets so safe to cap at 768
                lim = 768 if ("intro" in r) else 0
                patch_import(os.path.join(r, fn), q, lim if is_sheet_or_ui else 0)

    # Legacy WAV VO -> compress/mode=1 (IMA-ADPCM 4-bit)
    vo_dir = os.path.join(ROOT, "assets", "audio", "vo")
    if os.path.isdir(vo_dir):
        for fn in sorted(os.listdir(vo_dir)):
            if fn.endswith(".wav.import"):
                patch_wav_import(os.path.join(vo_dir, fn))

    print(f"Patched {len(touched)} .import files temporarily for ultra-compact export.", flush=True)
    return touched


def restore_files(paths, backup_root, label):
    for fp in paths:
        rel = os.path.relpath(fp, ROOT)
        bp = os.path.join(backup_root, rel)
        if os.path.exists(bp):
            shutil.copy2(bp, fp)
    if paths:
        print(f"Restored {len(paths)} {label}.", flush=True)


def repack_and_sign_apk(raw_apk, final_apk):
    repacked = raw_apk + ".repacked.apk"
    aligned = raw_apk + ".aligned.apk"
    with zipfile.ZipFile(raw_apk, "r") as zin, zipfile.ZipFile(repacked, "w") as zout:
        for info in zin.infolist():
            if info.filename.startswith("META-INF/") and info.filename.endswith((".SF", ".RSA", ".DSA", ".MF")):
                continue
            data = zin.read(info.filename)
            zi = zipfile.ZipInfo(info.filename)
            zi.date_time = info.date_time
            zi.external_attr = info.external_attr
            # Android 11+ requires resources.arsc stored uncompressed and 4-byte aligned.
            if info.filename == "resources.arsc":
                zi.compress_type = zipfile.ZIP_STORED
            else:
                zi.compress_type = zipfile.ZIP_DEFLATED
                zi.compress_level = 9
            zout.writestr(zi, data, compress_type=zi.compress_type, compresslevel=9 if zi.compress_type == zipfile.ZIP_DEFLATED else None)
    subprocess.run([ZIPALIGN, "-p", "-f", "4", repacked, aligned], check=True)
    subprocess.run(
        [APKSIGNER, "sign", "--ks", KEYSTORE,
         "--ks-pass", "pass:android", "--ks-key-alias", "androiddebugkey",
         "--out", final_apk, aligned],
        check=True,
    )
    subprocess.run([APKSIGNER, "verify", final_apk], check=True)
    for p in (repacked, aligned):
        if os.path.exists(p):
            os.remove(p)
    print(f"REPACKED & SIGNED APK: {final_apk} -> {mb(final_apk):.2f} MB", flush=True)


def zip_files(out_zip, file_pairs):
    with zipfile.ZipFile(out_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for arcname, fp in file_pairs:
            zf.write(fp, arcname)
    print(f"ZIP {out_zip}: {mb(out_zip):.2f} MB", flush=True)


def gzip_mb(path):
    return len(gzip.compress(open(path, "rb").read(), compresslevel=9)) / 1048576.0


def main():
    os.makedirs(DL_DIR, exist_ok=True)
    os.makedirs(WEB_DIR, exist_ok=True)
    os.makedirs(WIN_DIR, exist_ok=True)
    os.makedirs(AND_DIR, exist_ok=True)

    t_audio = []
    t_imp = []
    try:
        t_imp = apply_ultra_imports()
        t_audio = compress_audio()
        run([GODOT, "--headless", "--path", ROOT, "--import"], "Godot Ultra-Compact Import")

        # Web HTML5 release
        run([GODOT, "--headless", "--path", ROOT, "--export-release", "Web",
             os.path.join(WEB_DIR, "index.html")], "Export Web (Ultra-Compact)")

        # Windows Desktop release
        run([GODOT, "--headless", "--path", ROOT, "--export-release", "Windows Desktop",
             os.path.join(WIN_DIR, "JashuTombOfTheEclipse.exe")], "Export Windows (Ultra-Compact)")

        # Android RELEASE template (smaller libgodot_android.so: 22.9 vs 26.5 MB!) + max deflate + align + sign
        raw_apk = os.path.join(AND_DIR, "jashu-release-unsigned.apk")
        final_apk = os.path.join(AND_DIR, "jashu-tomb-of-the-eclipse.apk")
        if os.path.exists(raw_apk):
            os.remove(raw_apk)
        # Temporarily export unsigned release APK by passing package/signed flag via export_presets override?
        # Easier: --export-release signs automatically if debug keystore or outputs unsigned if no release key.
        presets_path = os.path.join(ROOT, "export_presets.cfg")
        p_txt = open(presets_path, "r", encoding="utf-8").read()
        # Disable signing inside Godot temporarily so we repack DEFLATE-9 BEFORE signing!
        p_unsigned = re.sub(r"package/signed=true", "package/signed=false", p_txt)
        open(presets_path, "w", encoding="utf-8").write(p_unsigned)
        try:
            run([GODOT, "--headless", "--path", ROOT, "--export-release", "Android", raw_apk],
                "Export Android (Release Template Unsigned)")
        finally:
            open(presets_path, "w", encoding="utf-8").write(p_txt)

        repack_and_sign_apk(raw_apk, final_apk)
        if os.path.exists(raw_apk):
            os.remove(raw_apk)

        shutil.copy2(final_apk, os.path.join(DL_DIR, "JashuTombOfTheEclipse.apk"))

        win_pairs = [(fn, os.path.join(WIN_DIR, fn)) for fn in sorted(os.listdir(WIN_DIR)) if os.path.isfile(os.path.join(WIN_DIR, fn))]
        zip_files(os.path.join(DL_DIR, "JashuTombOfTheEclipse-win64.zip"), win_pairs)

        web_pairs = [(fn, os.path.join(WEB_DIR, fn)) for fn in sorted(os.listdir(WEB_DIR)) if os.path.isfile(os.path.join(WEB_DIR, fn)) and not fn.endswith(".zip")]
        zip_files(os.path.join(DL_DIR, "JashuTombOfTheEclipse-web.zip"), web_pairs)

        apk_mb = mb(os.path.join(DL_DIR, "JashuTombOfTheEclipse.apk"))
        win_zip_mb = mb(os.path.join(DL_DIR, "JashuTombOfTheEclipse-win64.zip"))
        web_pck_gz = gzip_mb(os.path.join(WEB_DIR, "index.pck"))
        web_wasm_gz = gzip_mb(os.path.join(WEB_DIR, "index.wasm"))
        web_zip_mb = mb(os.path.join(DL_DIR, "JashuTombOfTheEclipse-web.zip"))
        with open(os.path.join(WEB_DIR, "sizes.json"), "w", encoding="utf-8") as sf:
            json.dump({
                "apk_mb": f"{apk_mb:.1f}",
                "win_zip_mb": f"{win_zip_mb:.1f}",
                "web_gz_mb": f"{web_pck_gz + web_wasm_gz:.1f}",
                "web_zip_mb": f"{web_zip_mb:.1f}",
            }, sf, indent=2)

        print("\n=== ULTRA-COMPACT FINAL SIZES ===")
        print(f"  APK (release-template signed arm64-v8a): {apk_mb:.2f} MB  (TARGET < 45.00 MB)")
        print(f"  PCK raw (Windows / Web):                 {mb(os.path.join(WEB_DIR, 'index.pck')):.2f} MB")
        print(f"  Windows ZIP download:                    {win_zip_mb:.2f} MB")
        print(f"  Web gzip total (pck + wasm):             {web_pck_gz + web_wasm_gz:.2f} MB ({web_pck_gz:.2f} + {web_wasm_gz:.2f})")
        print(f"  Web ZIP download:                        {web_zip_mb:.2f} MB")
    finally:
        restore_files(t_audio, BACKUP_AUDIO, "master audio files")
        restore_files(t_imp, BACKUP_IMPORTS, "original .import files")
        subprocess.run([GODOT, "--headless", "--path", ROOT, "--import"], check=False)


if __name__ == "__main__":
    main()
