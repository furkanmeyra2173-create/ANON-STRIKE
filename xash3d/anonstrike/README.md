# ANON STRIKE — independent Xash3D game

ANON STRIKE uses **Xash3D FWGS as its engine only**. It is not the Half-Life game and must not require the retail Half-Life `valve/` game directory.

## Independence rules

- Game directory: `anonstrike/` only.
- Android ARM64 server module: `dlls/libanonstrike_server_android_arm64.so`.
- The Android module must be installed into Xash3D's private `files/gamelibs/anonstrike/dlls/` directory. Shared external storage is not an executable library path on Android.
- Client HUD module and full gameplay implementation are future work.
- No `hl.dll`, `libhl_*.so`, or Half-Life gameplay module may be packaged.
- No `valve/` fallback directory and no Half-Life retail data dependency.
- The module boundary is implemented independently; no Valve/GoldSrc SDK headers or source files are vendored.

## Current honest status

The independent server-module bridge is built for Android ARM64 and validated as an AArch64 shared object. Xash3D Android's VFS only searches executable paths for native libraries; on Android the engine marks its app-private `/data/.../files/gamelibs/` tree executable, not the shared `/storage/emulated/0/` game folder. Use `INSTALL-ANON-STRIKE-LIBS.sh` from an ADB shell to copy the bridge into the correct private location.

This is **not yet a playable FPS**. Unsupported gameplay callbacks are inert; the client HUD module, real player movement, weapon logic, and multiplayer implementation remain future work. Device testing is required before the module can be called runtime-compatible.

## Assets

- The supplied BSP map is extracted from `map1.zip`.
- GoldSrc MDL and WAV assets are extracted from `ak-47-dark-lord.zip`.
- GLB assets remain source assets; Xash3D cannot load GLB directly. They need a deliberate conversion/export pipeline before use in-game.
