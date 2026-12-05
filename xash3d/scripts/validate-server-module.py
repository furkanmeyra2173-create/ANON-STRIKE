#!/usr/bin/env python3
"""Validate that the ANON STRIKE server module is an Android ARM64 ELF shared object."""
from pathlib import Path
import struct
import sys

path = Path(sys.argv[1])
data = path.read_bytes()
if len(data) < 64 or data[:4] != bytes((0x7f, 0x45, 0x4c, 0x46)):
    raise SystemExit(f"Not an ELF file: {path}")
if data[4] != 2:
    raise SystemExit("Server module is not ELF64")
if data[5] != 1:
    raise SystemExit("Server module is not little-endian")
machine = struct.unpack_from("<H", data, 18)[0]
if machine != 183:
    raise SystemExit(f"Expected AArch64 ELF (machine 183), got {machine}")
if struct.unpack_from("<H", data, 16)[0] != 3:
    raise SystemExit("ELF is not a shared object")
for symbol in (b"GiveFnptrsToDll", b"GetEntityAPI2"):
    if symbol not in data:
        raise SystemExit(f"Required export name missing: {symbol.decode()}")
print(f"Validated Android ARM64 server module: {path} ({len(data)} bytes)")
