# ANON STRIKE — Xash3D playable prototype

This is the separate GoldSrc/Xash3D track. The Godot project on the other branch is not modified.

## Prototype target
- Load the supplied GoldSrc BSP map `css_india_go`.
- Use the HLSDK-compatible server/client game libraries built for Android ARM64.
- Package the AK-47 MDL models and WAV sounds with the map.
- Include an ANON STRIKE mobile touch profile: left analog movement, right drag-to-look, fire, jump, reload, crouch, use, weapon cycling, and sprint.
- Full-forward joystick input requests sprint; a separate sprint button is also available.
- The current milestone is still a prototype. AK first-person model integration, verified hand placement/animations, bots, and a custom lobby are not yet confirmed.

## Important runtime dependency
Xash3D is an engine, not a standalone game. The mod needs compatible game libraries and the resources those libraries reference. The package does not contain proprietary Half-Life/Counter-Strike game data. If the stock SDK client/server libraries request base Valve resources that are not present, the first test will expose those missing dependencies; they must be replaced with ANON STRIKE-owned assets before the mod can be called standalone.

## Android build
The workflow checks out the FWGS HLSDK Portable `mobile_hacks` branch, builds its Android libraries with the Android Gradle project, extracts only the game libraries, combines them with the ANON STRIKE assets, and publishes a ZIP artifact. It does not publish or install an APK.

## Test order
1. Download the `ANON-STRIKE-Xash3D-playable-prototype` workflow artifact.
2. Extract the `anonstrike` folder into the Xash3D game directory.
3. Launch ANON STRIKE from Xash3D. A valid test requires the engine to load the game libraries, the map, and the touch profile without missing-resource errors. The touch profile is loaded by Xash3D from `touch.cfg` in the mod folder.
