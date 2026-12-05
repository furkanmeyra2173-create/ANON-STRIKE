# ANON STRIKE — independent Xash3D game

ANON STRIKE uses **Xash3D FWGS as its engine only**. It is not the Half-Life game and must not require the retail Half-Life `valve/` game directory.

## Independence rules

- Game directory: `anonstrike/` only.
- Server module: `dlls/libanonstrike_server_android_arm64.so` for Android ARM64.
- Client module: `cl_dlls/anonstrike_client` is a later implementation stage.
- No `hl.dll`, `libhl_*.so`, or Half-Life gameplay module may be packaged.
- No `valve/` fallback directory and no Half-Life retail data dependency.
- The module boundary is implemented independently; no Valve/GoldSrc SDK headers or source files are vendored.

## Current honest status

The independent server-module bridge is now in the source tree. It supplies the v140 module entry points and safe initialization callbacks so the engine can begin loading the game module. Unsupported gameplay callbacks are inert; this is **not yet a playable FPS**. The Android ARM64 workflow builds and validates the server shared object, but the client HUD module, real player movement, weapon logic, and multiplayer implementation remain future work. Device testing is required before the module can be called runtime-compatible.

## Assets

- The supplied BSP map is extracted from `map1.zip`.
- GoldSrc MDL and WAV assets are extracted from `ak-47-dark-lord.zip`.
- GLB assets remain source assets; Xash3D cannot load GLB directly. They need a deliberate conversion/export pipeline before use in-game.
