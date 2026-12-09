#!/usr/bin/env python3
"""Menyetel nama aplikasi dan detail platform setelah `flutter create`."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
APP_NAME = "Sholatku Anak"


def patch_android():
    manifest = ROOT / "android/app/src/main/AndroidManifest.xml"
    if not manifest.exists():
        print("AndroidManifest.xml tidak ditemukan, lewati")
        return
    text = manifest.read_text()
    text = re.sub(
        r'android:label="[^"]*"',
        f'android:label="{APP_NAME}"',
        text,
        count=1,
    )
    manifest.write_text(text)
    print("Android label disetel ke", APP_NAME)


def patch_ios():
    plist = ROOT / "ios/Runner/Info.plist"
    if not plist.exists():
        print("Info.plist tidak ditemukan, lewati")
        return
    text = plist.read_text()
    for key in ("CFBundleDisplayName", "CFBundleName"):
        pattern = rf"(<key>{key}</key>\s*<string>)[^<]*(</string>)"
        if re.search(pattern, text):
            value = APP_NAME if key == "CFBundleDisplayName" else "sholatku"
            text = re.sub(pattern, rf"\g<1>{value}\g<2>", text, count=1)
    plist.write_text(text)
    print("iOS display name disetel ke", APP_NAME)

    # Tampilkan hanya mode potret, sesuai aplikasi anak.
    proj = ROOT / "ios/Runner.xcodeproj/project.pbxproj"
    if proj.exists():
        body = proj.read_text()
        body = body.replace(
            "INFOPLIST_KEY_UISupportedInterfaceOrientations = "
            '"UIInterfaceOrientationPortrait, UIInterfaceOrientationLandscapeLeft, '
            'UIInterfaceOrientationLandscapeRight";',
            'INFOPLIST_KEY_UISupportedInterfaceOrientations = '
            '"UIInterfaceOrientationPortrait";',
        )
        proj.write_text(body)


if __name__ == "__main__":
    patch_android()
    patch_ios()
