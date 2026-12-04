# ANON STRIKE — Xash3D playable prototype

This is the separate GoldSrc/Xash3D track. The Godot project on the other branch is not modified.

## Prototype target
- Load the supplied GoldSrc BSP map `css_india_go`.
- Use the HLSDK-compatible server/client game libraries built for Android ARM64.
- Package the AK-47 MDL models and WAV sounds with the map.
- First milestone: enter the map, move/look, and use the SDK weapon/gameplay baseline. Custom hands, animations, bots, and polished mobile HUD are follow-up milestones.

## Important runtime dependency
Xash3D is an engine, not a standalone game. The mod needs compatible game libraries and the resources those libraries reference. The package does not contain proprietary Half-Life/Counter-Strike game data. If the stock SDK client/server libraries request base Valve resources that are not present, the first test will expose those missing dependencies; they must be replaced with ANON STRIKE-owned assets before the mod can be called standalone.

## Android build
The workflow checks out the FWGS HLSDK Portable `mobile_hacks` branch, builds its Android libraries with the Android Gradle project, extracts only the game libraries, combines them with the ANON STRIKE assets, and publishes a ZIP artifact. It does not publish or install an APK.

## Test order
1. Download the `ANON-STRIKE-Xash3D-playable-prototype` workflow artifact.
2. Extract the `anonstrike` folder into the Xash3D game directory.
3. Launch ANON STRIKE from Xash3D. A valid test requires the engine to load the game libraries and the map without missing-resource errors.
