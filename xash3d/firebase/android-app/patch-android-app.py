#!/usr/bin/env python3
from pathlib import Path
import re

workspace = Path.cwd()
engine = workspace / "xash-engine"
root = engine / "android/app"
if not root.is_dir():
    raise SystemExit(f"Xash3D Android app directory not found: {root}")

gradle = root / "build.gradle.kts"
manifest = root / "src/main/AndroidManifest.xml"
strings = root / "src/main/res/values/strings.xml"
login_src = workspace / "anonstrike-source/xash3d/firebase/android-app/LoginActivity.kt"
login_dst = root / "src/main/java/su/xash/engine/LoginActivity.kt"

for required in (gradle, manifest, login_src):
    if not required.is_file():
        raise SystemExit(f"Required integration file not found: {required}")

gradle_text = gradle.read_text()
if 'com.google.firebase:firebase-auth' not in gradle_text:
    if 'dependencies {' not in gradle_text:
        raise SystemExit("Could not find dependencies block in Android Gradle file")
    gradle_text = gradle_text.replace(
        'dependencies {',
        'dependencies {\n\timplementation("com.google.firebase:firebase-auth:23.2.1")',
        1
    )
gradle_text, app_id_count = re.subn(
    r'applicationId\s*=\s*"[^"]+"',
    'applicationId = "com.anonstrike.mobile"',
    gradle_text,
    count=1
)
if app_id_count != 1:
    raise SystemExit("Could not set ANON STRIKE Android applicationId")
gradle_text = gradle_text.replace('\n\t\t\tapplicationIdSuffix = ".test"', '')
# Firebase Auth 23.2.1 requires Android API 23 or newer.
gradle_text, min_sdk_count = re.subn(
    r"minSdk\s*=\s*\d+",
    "minSdk = 23",
    gradle_text,
    count=1
)
if min_sdk_count != 1:
    raise SystemExit("Could not raise Android minSdk to 23 for Firebase Auth")
gradle.write_text(gradle_text)

xml = manifest.read_text()
launcher_pattern = (
    r'<activity\s+android:name="\.MainActivity"\s+android:exported="true">'
    r'\s*<intent-filter>\s*'
    r'<action android:name="android.intent.action.MAIN"\s*/>\s*'
    r'<category android:name="android.intent.category.LAUNCHER"\s*/>\s*'
    r'</intent-filter>\s*</activity>'
)
xml, replaced = re.subn(
    launcher_pattern,
    '<activity android:name=".MainActivity" android:exported="true" />\n'
    '\t\t<activity android:name=".LoginActivity" android:exported="true">\n'
    '\t\t\t<intent-filter>\n'
    '\t\t\t\t<action android:name="android.intent.action.MAIN" />\n'
    '\t\t\t\t<category android:name="android.intent.category.LAUNCHER" />\n'
    '\t\t\t</intent-filter>\n'
    '\t\t</activity>',
    xml,
    count=1
)
if replaced != 1:
    raise SystemExit("Could not replace MainActivity launcher intent-filter")
manifest.write_text(xml)

if strings.exists():
    strings_text = strings.read_text()
    strings_text = re.sub(
        r'(<string name="app_name"[^>]*>).*?(</string>)',
        r'\1ANON STRIKE\2',
        strings_text,
        count=1
    )
    strings.write_text(strings_text)

login_dst.parent.mkdir(parents=True, exist_ok=True)
login_dst.write_text(login_src.read_text())
print("ANON STRIKE Firebase Android login patch applied.")
