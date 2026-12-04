#!/usr/bin/env python3
"""Build a tiny original WAD3 archive for ANON STRIKE's Xash3D bootstrap.

This intentionally contains original placeholder utility textures only; it does
not copy or recreate proprietary Half-Life resources.
"""
from pathlib import Path
import struct

OUT = Path("dist/anonstrike/gfx.wad")
OUT.parent.mkdir(parents=True, exist_ok=True)

def miptex(name: str, seed: int) -> bytes:
    w = h = 16
    # Four mip levels, deterministic simple grayscale/red tactical pattern.
    levels = []
    for level in range(4):
        size = max(1, 16 >> level)
        pixels = bytearray()
        for y in range(size):
            for x in range(size):
                edge = x == 0 or y == 0 or x == size - 1 or y == size - 1
                cross = (x == y or x + y == size - 1)
                pixels.append((seed + (48 if edge else 0) + (24 if cross else 0)) & 255)
        levels.append(bytes(pixels))
    header_size = 40
    offsets = []
    cursor = header_size
    for data in levels:
        offsets.append(cursor)
        cursor += len(data)
    palette = struct.pack("<H", 256) + bytes(v for i in range(256) for v in (i, i, i))
    return (name.encode("ascii")[:15].ljust(16, b"\0")
            + struct.pack("<II4I", w, h, *offsets)
            + b"".join(levels) + palette)

# Useful common bootstrap/UI names; all artwork is newly generated.
lumps = [
    ("conchars", miptex("conchars", 32)),
    ("loading", miptex("loading", 96)),
    ("lambda", miptex("lambda", 128)),
    ("crosshair", miptex("crosshair", 180)),
]
header_size = 12
payload = bytearray()
entries = []
for name, data in lumps:
    pos = header_size + len(payload)
    payload.extend(data)
    entries.append((pos, len(data), len(data), 0x43, 0, b"\\0\\0", name.encode("ascii")[:15].ljust(16, b"\0")))
table_offset = header_size + len(payload)
directory = b"".join(struct.pack("<III BB 2s 16s", *e) for e in entries)
OUT.write_bytes(b"WAD3" + struct.pack("<II", len(entries), table_offset) + payload + directory)
print(f"Created {OUT}: {OUT.stat().st_size} bytes, {len(entries)} original WAD3 lumps")
