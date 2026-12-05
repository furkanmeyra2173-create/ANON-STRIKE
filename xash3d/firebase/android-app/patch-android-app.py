#!/usr/bin/env python3
from pathlib import Path
import re

root = Path("android/app")
gradle = root / "build.gradle.kts"
manifest = root / "src/main/AndroidManifest.xml"
strings = root / "src/main/res/values/strings.xml"
login_src = Path("anonstrike-source/xash3d/firebase/android-app/LoginActivity.kt")
login_dst = root / "src/main/java/su/xash/engine/LoginActivity.kt"

text = gradle.read_text()
if 'com.google.firebase:firebase-auth' not in text:
    text = text.replace(
        'dependencies {',
        'dependencies {\n\timplementation("com.google.firebase:firebase-auth:23.2.1")'
    )
text = re.sub(r'applicationId\s*=\s*"[^"]+"', 'applicationId = "com.anonstrike.mobile"', text, count=1)
text = text.replace('\n\t\t\tapplicationIdSuffix = ".test"', '')
gradle.write_text(text)

xml = manifest.read_text()
xml = re.sub(
    r'<activity\s+android:name="\.MainActivity"\s+android:exported="true">\s*<intent-filter>\s*<action android:name="android.intent.action.MAIN"\s*/>\s*<category android:name="android.intent.category.LAUNCHER"\s*/>\s*</intent-filter>\s*</activity>',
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
if 'android:name=".LoginActivity"' not in xml:
    raise SystemExit("Could not replace MainActivity launcher intent-filter")
manifest.write_text(xml)

if strings.exists():
    s = strings.read_text()
    s = re.sub(r'(<string name="app_name">).*?(</string>)', r'\1ANON STRIKE\2', s, count=1)
    strings.write_text(s)

login_dst.parent.mkdir(parents=True, exist_ok=True)
login_dst.write_text(login_src.read_text())
print("ANON STRIKE Firebase Android login patch applied.")
