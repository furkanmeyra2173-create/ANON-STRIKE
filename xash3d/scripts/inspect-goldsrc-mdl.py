#!/usr/bin/env python3
"""Inspect GoldSrc v10 MDL headers and report viewmodel sequences/hands."""
from pathlib import Path
import struct
import sys

ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else "dist/anonstrike/models")

def i32(data, offset):
    if offset < 0 or offset + 4 > len(data):
        raise ValueError(f"header integer outside file at {offset}")
    return struct.unpack_from("<i", data, offset)[0]

def read_name(data, offset, size):
    if offset < 0 or offset + size > len(data):
        raise ValueError(f"name outside file at {offset}")
    return data[offset:offset + size].split(b"\0", 1)[0].decode("latin-1", "replace")

def inspect(path):
    data = path.read_bytes()
    if len(data) < 244 or data[:4] != b"IDST":
        raise ValueError("not a valid GoldSrc studio model (IDST)")
    version = i32(data, 4)
    if version != 10:
        raise ValueError(f"unsupported studio model version {version}")
    length = i32(data, 72)
    if length <= 0 or length > len(data):
        raise ValueError(f"invalid model length {length} (file {len(data)})")

    num_bones, bone_index = i32(data, 140), i32(data, 144)
    num_seq, seq_index = i32(data, 164), i32(data, 168)
    num_textures, texture_index = i32(data, 180), i32(data, 184)
    num_parts, part_index = i32(data, 204), i32(data, 208)

    sequences = []
    sequence_details = []
    for n in range(max(0, num_seq)):
        off = seq_index + n * 176
        label = read_name(data, off, 32)
        fps = struct.unpack_from("<f", data, off + 32)[0]
        frames = i32(data, off + 56)
        sequences.append(label)
        sequence_details.append((label, frames, fps, (frames / fps) if fps > 0 else 0.0))

    bones = []
    for n in range(max(0, num_bones)):
        off = bone_index + n * 112
        bones.append(read_name(data, off, 32))

    textures = []
    for n in range(max(0, num_textures)):
        off = texture_index + n * 80
        textures.append(read_name(data, off, 64))

    bodyparts = []
    for n in range(max(0, num_parts)):
        off = part_index + n * 76
        bodyparts.append(f"{read_name(data, off, 64)} (models={i32(data, off + 64)})")

    for label, count, offset, stride in (
        ("sequence", num_seq, seq_index, 176),
        ("bone", num_bones, bone_index, 112),
        ("texture", num_textures, texture_index, 80),
        ("bodypart", num_parts, part_index, 76),
    ):
        if count < 0 or count > 4096 or (count and (offset < 0 or offset + count * stride > length)):
            raise ValueError(f"invalid {label} table count={count} offset={offset}")

    hand_bones = [b for b in bones if "hand" in b.lower() or "arm" in b.lower()]
    return {
        "file": str(path.relative_to(ROOT)),
        "bytes": len(data),
        "version": version,
        "bones": len(bones),
        "hand_arm_bones": hand_bones,
        "textures": textures,
        "bodyparts": bodyparts,
        "sequences": sequences,
        "sequence_details": sequence_details,
    }

models = sorted(ROOT.rglob("*.mdl"))
if not models:
    raise SystemExit(f"No MDL files found under {ROOT}")
reports = []
errors = []
for path in models:
    try:
        report = inspect(path)
        reports.append(report)
        print(f"OK {report['file']} v{report['version']} bytes={report['bytes']} bones={report['bones']} textures={len(report['textures'])} sequences={len(report['sequences'])}")
        if path.name.lower() in ("v_ak47.mdl", "v_hands.mdl"):
            print(f"  {path.name.upper()} BODY PARTS:", ", ".join(report["bodyparts"]) or "(none)")
            print(f"  {path.name.upper()} HAND/ARM BONES:", ", ".join(report["hand_arm_bones"]) or "(none detected)")
        if path.name.lower() == "v_ak47.mdl":
            print("  AK47 SEQUENCES:", " | ".join(f"{i}:{name}" for i, name in enumerate(report["sequences"])))
            print("  AK47 ANIMATION TIMINGS:", " | ".join(f"{name}={frames}/{fps:.1f}fps ({duration:.2f}s)" for name, frames, fps, duration in report["sequence_details"]))
            print("  AK47 HAND/ARM BONES:", ", ".join(report["hand_arm_bones"]) or "(none detected)")
            print("  AK47 TEXTURES:", ", ".join(report["textures"]) or "(none)")
            print("  AK47 BODYPARTS:", ", ".join(report["bodyparts"]) or "(none)")
    except Exception as exc:
        errors.append(f"{path}: {exc}")
        print(f"ERROR {path.relative_to(ROOT)}: {exc}")

required = [ROOT / f"{prefix}_ak47.mdl" for prefix in ("v", "p", "w")]
for path in required:
    if not path.is_file():
        errors.append(f"missing required AK model: {path.name}")
        print(f"ERROR missing required AK model: {path.name}")

if errors:
    raise SystemExit("\n".join(errors))
print(f"MODEL AUDIT PASSED: {len(reports)} GoldSrc v10 models inspected")
