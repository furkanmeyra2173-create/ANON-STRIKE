#!/usr/bin/env python3
"""Validate Xash3D's mandatory gfx/conchars resource in gfx.wad."""
from pathlib import Path
import struct
import sys

path = Path(sys.argv[1] if len(sys.argv) > 1 else "dist/anonstrike/gfx.wad")
data = path.read_bytes()
if len(data) < 12 or data[:4] != b"WAD3":
    raise SystemExit(f"ERROR: {path} is not a WAD3 archive")
count, directory = struct.unpack_from("<II", data, 4)
if count <= 0 or directory + count * 32 > len(data):
    raise SystemExit("ERROR: invalid WAD3 directory bounds")
found = None
for i in range(count):
    pos, disk_size, size, lump_type, compression, _, raw_name = struct.unpack_from(
        "<III BB 2s 16s", data, directory + i * 32
    )
    name = raw_name.split(b"\0", 1)[0].decode("ascii", "replace").lower()
    if name == "conchars":
        found = (pos, disk_size, size, lump_type, compression)
        break
if found is None:
    raise SystemExit("ERROR: gfx.wad does not contain the required conchars lump")
pos, disk_size, size, lump_type, compression = found
if lump_type != 68 or compression != 0 or disk_size != size:
    raise SystemExit(f"ERROR: conchars must be uncompressed WAD type 68, got type={lump_type}")
if pos + disk_size > len(data) or size < 8:
    raise SystemExit("ERROR: conchars lump is truncated")
width, height = struct.unpack_from("<II", data, pos)
if (width, height) != (128, 128) or size != 8 + width * height:
    raise SystemExit(f"ERROR: invalid conchars LMP dimensions/size: {width}x{height}, {size} bytes")
print(f"OK: {path} contains gfx/conchars (WAD type 68, {width}x{height}, {size} bytes)")
