#!/usr/bin/env python3
"""Validate a GoldSrc BSP30 map's header, lumps, and player spawn entities."""
from pathlib import Path
import re
import struct
import sys

path = Path(sys.argv[1] if len(sys.argv) > 1 else "dist/anonstrike/maps/css_india_go.bsp")
data = path.read_bytes()
header_size = 4 + 15 * 8
if len(data) < header_size:
    raise SystemExit(f"ERROR: BSP too small ({len(data)} bytes)")
version = struct.unpack_from("<i", data, 0)[0]
if version != 30:
    raise SystemExit(f"ERROR: expected GoldSrc BSP version 30, got {version}")

lumps = []
for index in range(15):
    offset, length = struct.unpack_from("<ii", data, 4 + index * 8)
    if offset < 0 or length < 0 or offset + length > len(data):
        raise SystemExit(f"ERROR: lump {index} outside file: offset={offset} length={length}")
    if length and offset < header_size:
        raise SystemExit(f"ERROR: lump {index} overlaps BSP header")
    lumps.append((offset, length))

entity_offset, entity_length = lumps[0]
entities = data[entity_offset:entity_offset + entity_length].decode("latin-1", "replace")
classes = re.findall(r'"classname"\\s+"([^"]+)"', entities, flags=re.IGNORECASE)
print(f"BSP HEADER: version={version}, entity_lump_offset={entity_offset}, entity_lump_bytes={entity_length}")
print("ENTITY PREVIEW:", repr(entities[:600]))
print("PLAYER ENTITY CLASSES:", sorted({name for name in classes if "player" in name.lower()}))

def count(classname):
    return sum(1 for name in classes if name.lower() == classname.lower())

terror_spawns = count("info_player_deathmatch")
ct_spawns = count("info_player_start")
if terror_spawns < 1 or ct_spawns < 1:
    raise SystemExit(f"ERROR: missing team spawn entities (T={terror_spawns}, CT={ct_spawns})")

print(f"MAP AUDIT PASSED: {path.name} BSP{version}, bytes={len(data)}, lumps={len(lumps)}")
print(f"TEAM SPAWNS: Terrorist deathmatch starts={terror_spawns}; Counter-Terrorist player starts={ct_spawns}")
