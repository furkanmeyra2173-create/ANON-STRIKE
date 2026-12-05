#!/usr/bin/env python3
"""Validate the generated ANON STRIKE hangar as a GoldSrc BSP30 background map."""
from pathlib import Path
import re, struct, sys
p=Path(sys.argv[1] if len(sys.argv)>1 else "dist/anonstrike/maps/lobby_hangar.bsp")
d=p.read_bytes()
if len(d)<124: raise SystemExit("ERROR: BSP is truncated")
version=struct.unpack_from("<i",d,0)[0]
if version!=30: raise SystemExit(f"ERROR: expected GoldSrc BSP30, got {version}")
lumps=[]
for i in range(15):
    off,n=struct.unpack_from("<ii",d,4+i*8)
    if off<0 or n<0 or off+n>len(d): raise SystemExit(f"ERROR: invalid lump {i}")
    lumps.append((off,n))
off,n=lumps[0]
entities=d[off:off+n].decode("latin1","replace")
for required in ('"classname" "worldspawn"','"classname" "info_player_start"','ANON STRIKE - HANGAR LOBBY'):
    if required not in entities: raise SystemExit(f"ERROR: missing entity marker {required}")
if lumps[2][1] == 0: raise SystemExit("ERROR: BSP has no visible geometry")
print(f"PASS: {p.name} is BSP{version}, {len(d)} bytes, geometry={lumps[2][1]} bytes")
print("PASS: worldspawn, player start, and ANON STRIKE lobby marker present")
