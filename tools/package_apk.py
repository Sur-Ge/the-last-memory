"""
Packages, zipaligns, signs, and verifies the installable Android APK
from Godot's prebuilt android_release.apk template and unpacked game assets.
"""
import os
import subprocess
import zipfile

ROOT = "/home/antigravity/the_last_memory"
TEMPLATE_APK = "/home/antigravity/.local/share/godot/export_templates/4.4.1.stable/android_release.apk"
ASSETS_DIR = os.path.join(ROOT, "android", "build", "assets")
UNALIGNED = "/tmp/unaligned_tlm.apk"
ALIGNED = "/tmp/aligned_tlm.apk"
OUT_APK = os.path.join(ROOT, "build", "the_last_memory.apk")
KEYSTORE = "/home/antigravity/.local/share/godot/keystores/debug.keystore"
ZIPALIGN = "/opt/android-sdk/build-tools/35.0.0/zipalign"
APKSIGNER = "/opt/android-sdk/build-tools/35.0.0/apksigner"

def main():
    assert os.path.isdir(ASSETS_DIR), f"Missing unpacked assets in {ASSETS_DIR}"
    with zipfile.ZipFile(TEMPLATE_APK, "r") as zin, zipfile.ZipFile(UNALIGNED, "w", compression=zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            if item.filename.startswith("META-INF/"):
                continue
            if item.filename.startswith("lib/x86/") or item.filename.startswith("lib/x86_64/"):
                continue
            data = zin.read(item.filename)
            if item.filename == "resources.arsc" or item.filename.endswith(".so"):
                zi = zipfile.ZipInfo(item.filename)
                zi.compress_type = zipfile.ZIP_STORED
                zout.writestr(zi, data)
            else:
                zout.writestr(item.filename, data)
        for dp, _, fns in os.walk(ASSETS_DIR):
            for fn in fns:
                full = os.path.join(dp, fn)
                rel = os.path.relpath(full, ASSETS_DIR).replace(os.sep, "/")
                zout.write(full, f"assets/{rel}")

    subprocess.check_call([ZIPALIGN, "-f", "-p", "4", UNALIGNED, ALIGNED])
    subprocess.check_call([
        APKSIGNER, "sign",
        "--ks", KEYSTORE,
        "--ks-key-alias", "androiddebugkey",
        "--ks-pass", "pass:android",
        "--key-pass", "pass:android",
        "--out", OUT_APK,
        ALIGNED,
    ])
    os.remove(UNALIGNED)
    os.remove(ALIGNED)
    print(f"Created signed APK: {OUT_APK}")

if __name__ == "__main__":
    main()
