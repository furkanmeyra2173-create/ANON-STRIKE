# ANON STRIKE — Xash3D port

This folder is the isolated GoldSrc/Xash3D asset project. The original Godot project is not modified.

## Included assets
- Map: `maps/css_india_go.bsp`
- Environment textures: `gfx/env/css_dust*.tga`
- AK-47 models: `models/p_ak47.mdl`, `models/v_ak47.mdl`, `models/w_ak47.mdl`
- Weapon audio: `sound/weapons/*.wav`

## Current stage
Asset extraction and format validation only. This is not yet a complete playable mod: game DLL/client code, weapon registration, player hands/animations, menu and gameplay systems still need implementation and testing.

## Build
The GitHub Actions workflow `Build Xash3D asset package` validates the BSP/MDL headers and publishes a ZIP artifact for the next development stage.
