#!/system/bin/sh
# Install the ANON STRIKE ARM64 server module into Xash3D's private executable library directory.
# Run from an ADB shell (for example, LADB) after extracting the game package.
set -eu

PACKAGE="${1:-su.xash.engine.test}"
SOURCE="/storage/emulated/0/xash/anonstrike/dlls/libanonstrike_server_android_arm64.so"
DEST="files/gamelibs/anonstrike/dlls/libanonstrike_server_android_arm64.so"

if [ ! -f "$SOURCE" ]; then
  echo "ERROR: server module not found: $SOURCE"
  echo "Extract the latest ANON STRIKE package to /storage/emulated/0/xash/ first."
  exit 1
fi

if ! run-as "$PACKAGE" id >/dev/null 2>&1; then
  echo "ERROR: run-as cannot access package '$PACKAGE'."
  echo "The installed Xash3D app must be debuggable for this installation method."
  echo "Check the package name in the Xash3D engine.log header/path."
  exit 2
fi

run-as "$PACKAGE" sh -c 'mkdir -p files/gamelibs/anonstrike/dlls'
run-as "$PACKAGE" sh -c 'cat /storage/emulated/0/xash/anonstrike/dlls/libanonstrike_server_android_arm64.so > files/gamelibs/anonstrike/dlls/libanonstrike_server_android_arm64.so'
run-as "$PACKAGE" sh -c 'chmod 755 files/gamelibs/anonstrike/dlls/libanonstrike_server_android_arm64.so'
echo "Installed into $PACKAGE:$DEST"
run-as "$PACKAGE" sh -c 'ls -l files/gamelibs/anonstrike/dlls/libanonstrike_server_android_arm64.so'
