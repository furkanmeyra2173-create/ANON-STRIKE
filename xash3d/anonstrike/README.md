# ANON STRIKE — independent Xash3D game

ANON STRIKE uses **Xash3D FWGS as its engine only**. It is not the Half-Life game and must not require the retail Half-Life `valve/` game directory.

## Independence rules

- Game directory: `anonstrike/` only.
- Server module name: `dlls/anonstrike_server`.
- Client module name: `cl_dlls/anonstrike_client`.
- No `hl.dll`, `libhl_*.so`, `client.so`, or Half-Life gameplay module may be packaged.
- No `valve/` fallback directory and no Half-Life retail data dependency.
- The modules must implement the Xash3D/GoldSrc engine's required game-DLL ABI. That ABI is an engine interface, not a dependency on Half-Life gameplay code.

## Current honest status

This commit corrects the game identity/configuration and removes the old build path that compiled FWGS HLSDK gameplay code as ANON STRIKE. The custom ANON STRIKE server/client modules are **not implemented yet**, so this package is not advertised as playable. The asset workflow validates and packages game assets only. A later build will compile the independent modules against engine interface headers and must pass Android ARM64 symbol/load checks before being called playable.

## Assets

- The supplied BSP map is extracted from `map1.zip`.
- GoldSrc MDL and WAV assets are extracted from `ak-47-dark-lord.zip`.
- GLB assets remain source assets; Xash3D cannot load GLB directly. They need a deliberate conversion/export pipeline before use in-game.
