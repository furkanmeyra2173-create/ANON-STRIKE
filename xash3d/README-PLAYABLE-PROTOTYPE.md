# ANON STRIKE — Xash3D port status

The previous prototype build used FWGS HLSDK Portable gameplay code and produced Half-Life-derived game libraries. That is not acceptable for the independent ANON STRIKE target and is no longer the build path.

The target is a standalone `anonstrike/` game directory using custom `anonstrike_server` and `anonstrike_client` modules. Xash3D remains the engine; its GoldSrc-compatible module ABI is required, but Half-Life gameplay code and retail data are not.

Current milestone: correct game identity/configuration and asset-only packaging. The custom server/client modules still need implementation and Android ARM64 validation. Until then, this project must not be described as playable.
