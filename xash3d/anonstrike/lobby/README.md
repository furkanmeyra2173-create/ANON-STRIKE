# ANON STRIKE Lobby — Xash3D

This is the first lobby implementation milestone for the Xash3D port.

## Visual direction
- Original ANON STRIKE identity; tactical black / graphite panels with restrained red accents.
- Main screen is a landscape, mobile-first lobby.
- Central hero area is reserved for a full-body 3D operator preview and the currently selected weapon.
- Left navigation: PLAY, INVENTORY, STORE, MISSIONS.
- Top bar: player profile, level, credits, settings.
- Play panel: Practice with Bots first; Ranked and Online are visible as future modes and must remain unavailable until networking/matchmaking exists.

## Interaction rules
- PLAY > PRACTICE WITH BOTS launches css_india_go only after the map and game DLL load test passes.
- INVENTORY is initially a local weapon-preview screen, not a fake online inventory.
- STORE and MISSIONS must be marked as coming soon until backed by real systems.
- No fake player count, fake matchmaking, fake currency balance, or fake online status.

## Implementation stages
1. Establish the Xash3D FWGS GameUI (menu library) build and package it beside the client library.
2. Replace the stock main menu with ANON STRIKE navigation and touch-friendly controls.
3. Add a real 3D lobby scene with an operator model and weapon preview.
4. Wire Practice with Bots to the map and server game code.
5. Add inventory, progression, and online systems only when implemented.

The current SDK prototype is not yet a playable standalone game. This folder is design/implementation scaffolding, not a claim that the lobby UI is already running.
