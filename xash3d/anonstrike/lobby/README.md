# ANON STRIKE — Standoff-style lobby plan

This folder documents the intended in-game lobby. It is not a claim that the finished 3D screen is already rendered by Xash3D.

## Main lobby visual target

- Landscape, mobile-first screen; no generic New Game front page.
- Full-height 3D operator preview in the center/right, standing with the currently selected weapon.
- Real 3D military-base / hangar scene behind the operator, with restrained idle animation and camera movement.
- Top bar: player avatar/name, level, credits, settings.
- Left rail: PLAY, INVENTORY, STORE, MISSIONS.
- Play panel: Competitive 5v5, Team Deathmatch, Practice.
- Selected operator and weapon are visible in the lobby; selecting one changes the preview when model assets are wired.
- Buttons navigate to real screens. Store, missions, ranked queue and online status must not show fake data.

## Room lobby

- Ten player cards split into Terrorist (5) and Counter-Terrorist (5).
- Each card shows player name, team, and ready state.
- Host indicator and host-only Start control.
- Room code and invite/copy action.
- Map preview/name and selected mode.
- Team switching only while the destination team has capacity.
- A match can start only with ten occupied slots, five players per side, and every player ready.

## Implemented in the C++ game-core layer

- LobbyState, lobby pages and match modes.
- Room setup with a caller-provided room code (the core does not invent a fake online room service).
- Up to ten player slots, balanced automatic team assignment, team switching, ready states, host handoff on leave, and host-only start validation.
- Native CMake tests cover full 5v5 readiness, over-capacity joins, invalid room codes, host permissions and host handoff.

## Not implemented yet

- This C++ lobby model is not yet connected to an Xash3D GameUI/client module and does not render the Standoff-style screen.
- No real room-code backend, invites, matchmaking, dedicated server or online player list exists yet.
- 3D operator preview, lobby scene, animation, inventory/store screens and touch navigation still need the actual client-side UI implementation.
- Do not call this build a finished/playable lobby until those pieces are connected and tested on the Android device.

## Integration order

1. Build the touch-friendly GameUI/client screen using the layout above.
2. Connect its navigation and room widgets to this lobby core.
3. Wire the operator/weapon preview to actual GoldSrc-compatible model assets and validate model formats.
4. Add a real room service and server connection before enabling online actions.
5. Test the complete screen and touch controls in Xash3D FWGS on Android.

## Engine / game distinction

Xash3D is the engine; ANON STRIKE is the game. The target is an ANON STRIKE-branded game UI and gameplay, not the Half-Life menu or Half-Life game. Xash3D still expects its compatible engine/module interfaces; this lobby model alone is not a replacement for those modules.
