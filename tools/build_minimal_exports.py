import os
import sys
import shutil
import subprocess
import zipfile
import gzip
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = r"D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe"
FFMPEG = shutil.which("ffmpeg")
BACKUP_MUSIC = os.path.join(ROOT, "scratch", "music_masters")
BACKUP_IMPORTS = os.path.join(ROOT, "scratch", "import_backups")
MUSIC_DIR = os.path.join(ROOT, "assets", "audio", "music")
LOSSY_DIRS = [
    os.path.join(ROOT, "assets", "textures", "backgrounds"),
    os.path.join(ROOT, "assets", "textures", "title_menu"),
    os.path.join(ROOT, "assets", "textures", "title_parallax"),
]
COMICS_DIR = os.path.join(ROOT, "assets", "comics")
DL_DIR = os.path.join(ROOT, "exports", "downloads")
WEB_DIR = os.path.join(ROOT, "exports", "web")
WIN_DIR = os.path.join(ROOT, "exports", "windows")
AND_DIR = os.path.join(ROOT, "exports", "android")


def run(cmd, label):
    print(f"\n=== {label} ===", flush=True)
    proc = subprocess.run(cmd, cwd=ROOT)
    if proc.returncode != 0:
        raise RuntimeError(f"{label} failed with exit {proc.returncode}")


def mb(path):
    return os.path.getsize(path) / (1024 * 1024) if os.path.exists(path) else 0.0


def backup_and_compress_music():
    if not FFMPEG:
        print("WARN: ffmpeg not found, skipping music compression")
        return []
    os.makedirs(BACKUP_MUSIC, exist_ok=True)
    touched = []
    for fn in sorted(os.listdir(MUSIC_DIR)):
        if not fn.endswith(".ogg"):
            continue
        fp = os.path.join(MUSIC_DIR, fn)
        if os.path.getsize(fp) < 500_000:
            continue
        bp = os.path.join(BACKUP_MUSIC, fn)
        shutil.copy2(fp, bp)
        tmp = fp + ".tmp.ogg"
        subprocess.run(
            [FFMPEG, "-y", "-loglevel", "error", "-i", bp,
             "-c:a", "libvorbis", "-b:a", "48k", "-ar", "32000", "-ac", "2", tmp],
            check=True,
        )
        old_sz = os.path.getsize(fp)
        new_sz = os.path.getsize(tmp)
        if new_sz < old_sz:
            os.replace(tmp, fp)
            print(f"  music {fn}: {old_sz/1048576:.2f} MB -> {new_sz/1048576:.2f} MB", flush=True)
            touched.append(fn)
        else:
            os.remove(tmp)
    return touched


def restore_music(touched):
    for fn in touched:
        bp = os.path.join(BACKUP_MUSIC, fn)
        fp = os.path.join(MUSIC_DIR, fn)
        if os.path.exists(bp):
            shutil.copy2(bp, fp)
    if touched:
        print(f"Restored {len(touched)} master music OGGs.", flush=True)


def set_lossy_imports():
    os.makedirs(BACKUP_IMPORTS, exist_ok=True)
    changed = 0
    for d in LOSSY_DIRS:
        if not os.path.isdir(d):
            continue
        for fn in sorted(os.listdir(d)):
            if not fn.endswith(".png.import"):
                continue
            fp = os.path.join(d, fn)
            txt = open(fp, "r", encoding="utf-8").read()
            if "compress/mode=1" in txt and "compress/lossy_quality=0.72" in txt:
                continue
            bp = os.path.join(BACKUP_IMPORTS, os.path.basename(d) + "__" + fn)
            if not os.path.exists(bp):
                shutil.copy2(fp, bp)
            txt2 = re.sub(r"compress/mode=\d+", "compress/mode=1", txt)
            txt2 = re.sub(r"compress/lossy_quality=[\d.]+", "compress/lossy_quality=0.72", txt2)
            if txt2 != txt:
                open(fp, "w", encoding="utf-8").write(txt2)
                changed += 1
    print(f"Updated {changed} backdrop/menu .import files to lossy WebP (0.72). Locked atlases untouched.", flush=True)
    c_changed = 0
    for croot, _dirs, files in os.walk(COMICS_DIR):
        for fn in sorted(files):
            if not fn.endswith(".webp.import"):
                continue
            fp = os.path.join(croot, fn)
            txt = open(fp, "r", encoding="utf-8").read()
            if "compress/mode=1" in txt and "compress/lossy_quality=0.65" in txt and "process/size_limit=1280" in txt:
                continue
            txt2 = re.sub(r"compress/mode=\d+", "compress/mode=1", txt)
            txt2 = re.sub(r"compress/lossy_quality=[\d.]+", "compress/lossy_quality=0.65", txt2)
            txt2 = re.sub(r"process/size_limit=\d+", "process/size_limit=1280", txt2)
            if txt2 != txt:
                open(fp, "w", encoding="utf-8").write(txt2)
                c_changed += 1
    print(f"Updated {c_changed} comic .webp.import files to lossy WebP (0.65, max 1280px).", flush=True)


def zip_dir(out_zip, files):
    with zipfile.ZipFile(out_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for arcname, fullpath in files:
            zf.write(fullpath, arcname)
    print(f"ZIP {out_zip}: {mb(out_zip):.2f} MB", flush=True)


def gzip_size_mb(path):
    data = open(path, "rb").read()
    comp = gzip.compress(data, compresslevel=6)
    return len(comp) / (1024 * 1024)


def main():
    os.makedirs(DL_DIR, exist_ok=True)
    os.makedirs(WEB_DIR, exist_ok=True)
    os.makedirs(WIN_DIR, exist_ok=True)
    os.makedirs(AND_DIR, exist_ok=True)

    touched_music = []
    try:
        set_lossy_imports()
        touched_music = backup_and_compress_music()
        run([GODOT, "--headless", "--path", ROOT, "--import"], "Godot Import (Optimized)")
        run([GODOT, "--headless", "--path", ROOT, "--export-release", "Web",
             os.path.join(WEB_DIR, "index.html")], "Export Web (HTML5 Release)")
        run([GODOT, "--headless", "--path", ROOT, "--export-release", "Windows Desktop",
             os.path.join(WIN_DIR, "JashuTombOfTheEclipse.exe")], "Export Windows (EXE Release)")
        apk_out = os.path.join(AND_DIR, "jashu-tomb-of-the-eclipse.apk")
        run([GODOT, "--headless", "--path", ROOT, "--export-debug", "Android", apk_out],
            "Export Android (Signed Debug APK, arm64-v8a)")

        shutil.copy2(apk_out, os.path.join(DL_DIR, "JashuTombOfTheEclipse.apk"))

        win_files = []
        for fn in sorted(os.listdir(WIN_DIR)):
            fp = os.path.join(WIN_DIR, fn)
            if os.path.isfile(fp):
                win_files.append((fn, fp))
        zip_dir(os.path.join(DL_DIR, "JashuTombOfTheEclipse-win64.zip"), win_files)

        web_files = []
        for fn in sorted(os.listdir(WEB_DIR)):
            fp = os.path.join(WEB_DIR, fn)
            if os.path.isfile(fp) and not fn.endswith(".zip"):
                web_files.append((fn, fp))
        zip_dir(os.path.join(DL_DIR, "JashuTombOfTheEclipse-web.zip"), web_files)

        apk_mb = mb(os.path.join(DL_DIR, 'JashuTombOfTheEclipse.apk'))
        win_zip_mb = mb(os.path.join(DL_DIR, 'JashuTombOfTheEclipse-win64.zip'))
        web_pck_gz = gzip_size_mb(os.path.join(WEB_DIR, 'index.pck'))
        web_wasm_gz = gzip_size_mb(os.path.join(WEB_DIR, 'index.wasm'))
        web_zip_mb = mb(os.path.join(DL_DIR, 'JashuTombOfTheEclipse-web.zip'))

        import json
        sizes_json = {
            "apk_mb": f"{apk_mb:.1f}",
            "win_zip_mb": f"{win_zip_mb:.1f}",
            "web_gz_mb": f"{web_pck_gz + web_wasm_gz:.1f}",
            "web_zip_mb": f"{web_zip_mb:.1f}",
        }
        with open(os.path.join(WEB_DIR, "sizes.json"), "w", encoding="utf-8") as sf:
            json.dump(sizes_json, sf, indent=2)

        print("\n=== FINAL BUILD SIZES ===")
        print(f"  APK (signed arm64-v8a): {apk_mb:.2f} MB")
        print(f"  EXE raw:                {mb(os.path.join(WIN_DIR, 'JashuTombOfTheEclipse.exe')):.2f} MB")
        print(f"  PCK raw (Windows):      {mb(os.path.join(WIN_DIR, 'JashuTombOfTheEclipse.pck')):.2f} MB")
        print(f"  Windows ZIP download:   {win_zip_mb:.2f} MB")
        print(f"  Web index.pck raw/gz:   {mb(os.path.join(WEB_DIR, 'index.pck')):.2f} MB / {web_pck_gz:.2f} MB")
        print(f"  Web index.wasm raw/gz:  {mb(os.path.join(WEB_DIR, 'index.wasm')):.2f} MB / {web_wasm_gz:.2f} MB")
        print(f"  Web ZIP download:       {web_zip_mb:.2f} MB")
    finally:
        if touched_music:
            restore_music(touched_music)
            subprocess.run([GODOT, "--headless", "--path", ROOT, "--import"], check=False)


if __name__ == "__main__":
    main()
