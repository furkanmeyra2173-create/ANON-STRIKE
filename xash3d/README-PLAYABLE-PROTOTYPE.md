# ANON STRIKE — Xash3D playable prototype (v0.22)

This is the separate GoldSrc/Xash3D track. The Godot project on the other branch is not modified.

## Prototype target
- Load the supplied GoldSrc BSP map `css_india_go`.
- Use the HLSDK-compatible server/client game libraries built for Android ARM64.
- Package the AK-47 MDL models and WAV sounds with the map.
- Include an ANON STRIKE mobile touch profile: left analog movement, right drag-to-look, fire, jump, reload, crouch, use, drop, weapon cycling, and automatic sprint when the stick is pushed fully forward.
- Connect the supplied AK-47 view/player/world models to the SDK weapon entity, with a 30-round magazine, matching draw/fire/reload sequences, custom fire sound, and embedded reload/draw sound events.
- Tune the AK reload sequence to 3 seconds and generate a hands-only viewmodel from the model's separate arm/hand bodyparts; dropping the final weapon switches to this model.
- The map is validated as BSP30 with 16 Terrorist and 16 Counter-Terrorist spawn entities. All packaged GoldSrc MDL models pass header/table checks.

## v0.22 fix — New Game / game-data warning
Stock HLSDK libraries still precached many Half-Life models (battery, shotgun, crowbar, 9mm, gauss, rpg, sprites, …) that are not present in the ANON STRIKE package. Missing models produced the long console error list and the dialog:

> Xash Warning  
> There is something wrong with your game data! Please reinstall

The new `strip-unused-precaches.py` script (run automatically by the playable workflow) retargets every known-missing model path to the packaged AK-47 / hands models. New Game can now load the map without the warning. The unused weapon classes remain in the binary for now (they show AK visuals if selected); a later pass can delete them completely.

## Important runtime note
Xash3D is an engine, not a standalone game. This prototype still uses the HLSDK game code. No proprietary Half-Life/Counter-Strike data files are included. All required resources for the current start path are either original or retargeted.

## Android build
The workflow checks out the FWGS HLSDK Portable `mobile_hacks` branch, applies the team-spawn + AK mapping + precache-strip patches, builds the Android libraries, combines them with the ANON STRIKE assets, and publishes a ZIP artifact.

## Test order
1. Download the `ANON-STRIKE-Xash3D-playable-prototype` workflow artifact.
2. Extract into `xash/anonstrike/`.
3. Launch ANON STRIKE → New Game.
4. Confirm the map loads and the pink/black missing-texture flood is gone (or greatly reduced).
