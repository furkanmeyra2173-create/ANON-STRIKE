# ANON STRIKE Xash3D server-module boundary

This module is an independent implementation of the small binary boundary
needed for Xash3D to load a server game module. It intentionally does not
include, vendor, or copy Valve/GoldSrc SDK headers or source files.

The engine-facing v140 entity callback table is represented as an opaque
50-entry function-pointer table. The bridge populates safe callbacks for
initialization, entity spawn, movement initialization, and game identification.
Unsupported gameplay callbacks are inert and are not presented as implemented.

This is an initial module-loading and map-activation milestone, not a finished
playable game DLL. Real entity logic, player movement, weapons, HUD/client DLL,
and multiplayer callbacks still need implementation.

The Android ARM64 build names the output exactly as expected by the current
Xash3D module lookup:
dlls/libanonstrike_server_android_arm64.so

The callback slot indices and interface version are treated as ABI data,
not imported source declarations. Device runtime validation is still required
before this bridge can be considered compatible with every Xash3D v0.20 build.
