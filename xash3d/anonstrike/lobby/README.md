# ANON STRIKE Lobby — Xash3D

This document tracks the actual lobby and multiplayer implementation. It is not a claim that the finished lobby is already running.

## Target lobby layout

- Landscape, mobile-first layout with tactical graphite panels and restrained red accents.
- Central operator preview, selected weapon, and player card.
- Left navigation: PLAY, INVENTORY, STORE, MISSIONS.
- Top bar: profile, level, credits, settings.
- PLAY contains Practice, Create Room, Join by Code, and Online Match.
- A room screen shows the map, room code, invite/copy action, player slots, and team assignment.
- T and CT each have five slots. The host can start only when the room is ready.
- STORE, ranked matchmaking, and progression remain unavailable until their real systems exist.

## Verified assets and current configuration

- Xash3D/GoldSrc BSP map: `maps/css_india_go.bsp`.
- AK-47 view, player, and world models plus weapon WAV files.
- Five GoldSrc v10 player models: terror, gign, gsg9, sas, urban.
- ARM64 client and HLSDK game libraries are packaged by GitHub Actions.
- `nomodels 0` allows the engine to accept player model selection.
- `game.cfg` enables the SDK's basic two-team mode with `terror` and `gign`, and auto-assigns a player to the smaller team.
- `server.cfg` contains initial internet-server network settings.

## Current limitations — do not present these as finished

- The current DLL is still the generic FWGS Half-Life SDK with its stock teamplay mode; it is not yet a custom ANON STRIKE game DLL.
- The initial two-team configuration uses terror and gign as the two team model names. GSG9, SAS, and Urban are packaged but are not yet selectable CT appearances.
- The map has 16 `info_player_deathmatch` and 16 `info_player_start` entities. The build patch now selects deathmatch starts for `terror` and player-start entities for `gign`; this still needs in-device spawn verification.
- Counter-Strike-specific buy zones and equipment entities are present in the map; the generic Half-Life DLL does not implement full Counter-Strike round/buy rules.
- The packaged `touch.cfg` provides left analog movement, right drag-to-look, fire, jump, reload, crouch, use, drop, weapon cycling, and automatic sprint on full-forward joystick input. Touch is explicitly enabled and the profile is loaded from `touch.cfg`; actual feel and multitouch behavior still need device testing.
- The AK-47 viewmodel is connected to the weapon code with correct draw/fire/reload sequence indices. Its 3-second reload keeps all three embedded sound events; firing uses the supplied AK sound. A generated `v_hands.mdl` excludes the weapon bodypart and is selected after dropping the final weapon.
- The BSP30 map and its 16 Terrorist / 16 Counter-Terrorist spawn entities pass automated validation. Player and weapon MDL files pass GoldSrc v10 integrity checks.
- There is no custom GameUI lobby, room-code service, public dedicated server, or internet matchmaking yet.
- The mod still depends on compatible base Valve game data; the current ZIP is not a standalone Xash3D installation.

## Implementation order

1. Verify team-specific spawns, movement, weapon orientation, and animation timing on the actual Xash3D device.
2. Add the other CT appearances (GIGN, GSG9, SAS, Urban) without treating them as separate teams.
3. Add bot practice and the touch-friendly ANON STRIKE GameUI lobby.
4. Implement room creation, short room codes, invitations, and player/team slots.
5. Bring up a public internet-reachable dedicated server and test 2–3 remote clients.
6. Expand to 5v5, add reconnect handling, and only then expose ranked/online matchmaking.

## Licensing checkpoint

The upstream HLSDK source includes a Valve/Id Software notice restricting use to non-commercial enhancements unless separate permission is obtained. Before any commercial release, replace affected code with a properly licensed clean-room implementation or obtain the required rights. Do not assume the current SDK prototype is cleared for sale.

## Honesty rule

Never display fake player counts, fake online status, fake matchmaking, or fake currency. Online actions must remain unavailable until a real server and room service are connected.
