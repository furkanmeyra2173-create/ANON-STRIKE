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

## Verified assets and package

- Xash3D/GoldSrc BSP map: `maps/css_india_go.bsp`.
- AK-47 view, player, and world models plus weapon WAV files.
- Five GoldSrc v10 player models: terror, gign, gsg9, sas, urban.
- ARM64 client and HLSDK game libraries are currently packaged by GitHub Actions.
- `nomodels 0` is set so the engine is not configured to suppress player model selection.
- `server.cfg` now contains initial internet-server network settings.

## Current limitations — do not present these as finished

- The packaged game libraries are still the generic FWGS Half-Life SDK build, not a custom ANON STRIKE Counter-Terrorist/terrorist game DLL.
- The player models are packaged, but T/CT model assignment and an in-game model picker are not implemented yet.
- The map contains Counter-Strike-specific entities (buy zones, equipment entities, etc.); the generic Half-Life DLL does not implement the complete Counter-Strike rules for them.
- There is no custom GameUI lobby, room-code service, public dedicated server, or internet matchmaking yet.
- The mod still depends on compatible base Valve game data; the current ZIP is not a standalone Xash3D installation.

## Implementation order

1. Build and verify a custom GameUI/menu library with touch-friendly ANON STRIKE navigation.
2. Implement T/CT game rules, spawn selection, team balancing, and model assignment in the game DLL.
3. Make the map and weapon load correctly under those rules; then add bot practice.
4. Implement room creation, short room codes, invitations, and player/team slots.
5. Bring up a public internet-reachable dedicated server and test 2–3 remote clients.
6. Expand to 5v5, add reconnect handling, and only then expose ranked/online matchmaking.

## Honesty rule

Never display fake player counts, fake online status, fake matchmaking, or fake currency. Online actions must remain marked as unavailable until a real server and room service are connected.
