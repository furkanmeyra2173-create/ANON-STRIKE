#!/usr/bin/env python3
"""Trim the AK reload sequence to its action frames while preserving sound events."""
from pathlib import Path
import struct

path = Path("dist/anonstrike/models/v_ak47.mdl")
data = bytearray(path.read_bytes())
if len(data) < 244 or data[:4] != b"IDST" or struct.unpack_from("<i", data, 4)[0] != 10:
    raise SystemExit("ERROR: invalid AK GoldSrc viewmodel")
num_seq = struct.unpack_from("<i", data, 164)[0]
seq_index = struct.unpack_from("<i", data, 168)[0]
if num_seq < 2 or seq_index < 0 or seq_index + num_seq * 176 > len(data):
    raise SystemExit("ERROR: invalid AK sequence table")

reload_index = None
for i in range(num_seq):
    off = seq_index + i * 176
    label = data[off:off + 32].split(bytes([0]), 1)[0].decode("latin-1", "replace")
    if label.lower() == "reload":
        reload_index = off
        break
if reload_index is None:
    raise SystemExit("ERROR: AK viewmodel has no reload sequence")

fps = struct.unpack_from("<f", data, reload_index + 32)[0]
old_frames = struct.unpack_from("<i", data, reload_index + 56)[0]
event_count = struct.unpack_from("<i", data, reload_index + 48)[0]
event_index = struct.unpack_from("<i", data, reload_index + 52)[0]
target_frames = 75  # 3.0 seconds at the model's native 25 fps
if fps <= 0 or old_frames < target_frames:
    raise SystemExit(f"ERROR: unexpected AK reload timing fps={fps} frames={old_frames}")
for i in range(event_count):
    event_frame = struct.unpack_from("<i", data, event_index + i * 76)[0]
    if event_frame >= target_frames:
        raise SystemExit(f"ERROR: reload event at frame {event_frame} would be cut by trim")
struct.pack_into("<i", data, reload_index + 56, target_frames)
path.write_bytes(data)
print(f"AK RELOAD TUNED: {old_frames} frames ({old_frames / fps:.2f}s) -> {target_frames} frames ({target_frames / fps:.2f}s); all {event_count} sound events preserved")
