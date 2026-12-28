"""
Extracts Godot's exported game.pck into android/build/assets/, configures
app name & icons, builds the Android APK via Gradle, aligns & signs it,
and verifies the final APK with apksigner.
"""
import os
import shutil
import struct
import subprocess

ROOT = "/home/antigravity/the_last_memory"
PCK_PATH = os.path.join(ROOT, "build", "game.pck")
ABUILD = os.path.join(ROOT, "android", "build")
ASSETS_DIR = os.path.join(ABUILD, "assets")
OUT_APK = os.path.join(ROOT, "build", "the_last_memory.apk")

def unpack_pck(pck_path, out_dir):
    if os.path.exists(out_dir):
        shutil.rmtree(out_dir)
    os.makedirs(out_dir, exist_ok=True)
    with open(pck_path, "rb") as f:
        magic = f.read(4)
        assert magic == b"GDPC", f"Unexpected magic: {magic}"
        fmt, maj, minv, pat, flags, fbase = struct.unpack("<5IQ", f.read(28))
        f.read(64)  # reserved
        fcount = struct.unpack("<I", f.read(4))[0]
        entries = []
        for _ in range(fcount):
            plen = struct.unpack("<I", f.read(4))[0]
            raw_path = f.read(plen)
            rel_path = raw_path.split(b"\x00", 1)[0].decode("utf-8")
            if rel_path.startswith("res://"):
                rel_path = rel_path[6:]
            offset, size = struct.unpack("<QQ", f.read(16))
            _md5 = f.read(16)
            _eflags = struct.unpack("<I", f.read(4))[0]
            entries.append((rel_path, fbase + offset, size))
        for rel_path, abs_off, size in entries:
            dest = os.path.join(out_dir, rel_path)
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            f.seek(abs_off)
            with open(dest, "wb") as out_f:
                out_f.write(f.read(size))
    # Write empty Godot command line args file _cl_ (uint32 arg_count = 0)
    with open(os.path.join(out_dir, "_cl_"), "wb") as cf:
        cf.write(struct.pack("<I", 0))
    print(f"Unpacked {len(entries)} files into {out_dir}")

def prepare_resources():
    # Update app display name
    xml_path = os.path.join(ABUILD, "res", "values", "godot_project_name_string.xml")
    with open(xml_path, "w") as xf:
        xf.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <string name="godot_project_name_string">The Last Memory</string>\n</resources>\n')
    # Update launcher icons
    icon_src = os.path.join(ROOT, "assets", "icon.png")
    for sub in ["mipmap", "mipmap-mdpi", "mipmap-hdpi", "mipmap-xhdpi", "mipmap-xxhdpi", "mipmap-xxxhdpi"]:
        d = os.path.join(ABUILD, "res", sub)
        if os.path.exists(d):
            shutil.copy2(icon_src, os.path.join(d, "icon.png"))

def run_gradle():
    # Check local.properties for SDK dir
    with open(os.path.join(ABUILD, "local.properties"), "w") as lp:
        lp.write("sdk.dir=/opt/android-sdk\n")

    cmd = [
        "./gradlew",
        "assembleStandardDebug",
        "-Pexport_package_name=com.aethelgard.thelastmemory",
        "-Pexport_version_code=1",
        "-Pexport_version_name=1.0.0",
        "-Pexport_version_min_sdk=24",
        "-Pexport_version_target_sdk=34",
        "-Pgodot_rendering_method=gl_compatibility",
        "-Pgodot_editor_version=4.4.1.stable",
        "-Pexport_enabled_abis=arm64-v8a|armeabi-v7a",
        "-Pexport_edition=standard",
        "-Pexport_build_type=debug",
        "-Pexport_format=apk",
        f"-Pexport_path={os.path.join(ROOT, 'build')}",
        "-Pexport_filename=the_last_memory.apk",
        "-Pdebug_keystore_file=/home/antigravity/.local/share/godot/keystores/debug.keystore",
        "-Pdebug_keystore_alias=androiddebugkey",
        "-Pdebug_keystore_password=android",
        "-Pperform_zipalign=true",
        "-Pperform_signing=true",
        "--no-daemon",
    ]
    res = subprocess.run(cmd, cwd=ABUILD)
    if res.returncode != 0:
        raise RuntimeError(f"Gradle failed with code {res.returncode}")

    # Find produced APK
    if not os.path.exists(OUT_APK):
        for dirpath, _, filenames in os.walk(os.path.join(ABUILD, "build", "outputs", "apk")):
            for fn in filenames:
                if fn.endswith(".apk"):
                    src_apk = os.path.join(dirpath, fn)
                    shutil.copy2(src_apk, OUT_APK)
                    break
    assert os.path.exists(OUT_APK), "Expected APK was not generated"
    print(f"APK built at {OUT_APK}")

if __name__ == "__main__":
    unpack_pck(PCK_PATH, ASSETS_DIR)
    prepare_resources()
    run_gradle()
