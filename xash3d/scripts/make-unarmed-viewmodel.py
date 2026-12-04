#!/usr/bin/env python3
"""Create a hands-only GoldSrc viewmodel by excluding the separate weapon bodypart."""
from pathlib import Path
import struct

models = Path("dist/anonstrike/models")
source = models / "v_ak47.mdl"
target = models / "v_hands.mdl"
data = bytearray(source.read_bytes())
if len(data) < 244 or data[:4] != b"IDST" or struct.unpack_from("<i", data, 4)[0] != 10:
    raise SystemExit("ERROR: v_ak47.mdl is not a GoldSrc v10 model")

count = struct.unpack_from("<i", data, 204)[0]
index = struct.unpack_from("<i", data, 208)[0]
if count < 2 or index < 0 or index + count * 76 > len(data):
    raise SystemExit(f"ERROR: invalid AK bodypart table count={count} index={index}")

last = data[index + (count - 1) * 76:index + (count - 1) * 76 + 64]
last_name = last.split(b"\\0", 1)[0].decode("latin-1", "replace").strip().lower()
if last_name != "weapon":
    raise SystemExit(f"ERROR: expected final AK bodypart 'weapon', got {last_name!r}")

# The supplied viewmodel stores its weapon mesh in a separate final bodypart.
# Excluding that one bodypart leaves the animated forearms and hands intact.
struct.pack_into("<i", data, 204, count - 1)
data[8:72] = b"v_hands" + b"\\0" * (64 - len("v_hands"))
target.write_bytes(data)
print(f"HANDS MODEL CREATED: {target} (kept {count - 1} hand/arm bodyparts; removed weapon bodypart)")
