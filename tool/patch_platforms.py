#!/usr/bin/env python3
"""Applies Sharp Paper's platform settings after `flutter create`.

- App name "Sharp Paper" (Android label, iOS display name, web title)
- Android storage permissions (used by the Files tab)
Safe to run more than once.
"""
import pathlib
import re

NAME = "Sharp Paper"
root = pathlib.Path(__file__).resolve().parent.parent


def edit(path, fn):
    p = root / path
    if not p.exists():
        return
    s = p.read_text(encoding="utf-8")
    n = fn(s)
    if n != s:
        p.write_text(n, encoding="utf-8")
        print("patched", path)


def android(s):
    s = re.sub(r'android:label="[^"]*"', f'android:label="{NAME}"', s, count=1)
    perms = [
        '<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32"/>',
        '<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="29"/>',
        '<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE"/>',
    ]
    add = "".join(f"    {p}\n" for p in perms if p.split('"')[1] not in s)
    if add:
        s = s.replace("<application", add + "    <application", 1)
    return s


def plist(s):
    for key in ("CFBundleDisplayName", "CFBundleName"):
        s = re.sub(rf"(<key>{key}</key>\s*<string>)[^<]*(</string>)", rf"\g<1>{NAME}\g<2>", s)
    return s


def web_index(s):
    s = re.sub(r"<title>[^<]*</title>", f"<title>{NAME}</title>", s)
    s = re.sub(r'(apple-mobile-web-app-title" content=")[^"]*', rf"\g<1>{NAME}", s)
    return s


def web_manifest(s):
    s = re.sub(r'("name":\s*")[^"]*', rf"\g<1>{NAME}", s, count=1)
    s = re.sub(r'("short_name":\s*")[^"]*', rf"\g<1>{NAME}", s, count=1)
    return s


edit("android/app/src/main/AndroidManifest.xml", android)
edit("ios/Runner/Info.plist", plist)
edit("web/index.html", web_index)
edit("web/manifest.json", web_manifest)
print("done")
