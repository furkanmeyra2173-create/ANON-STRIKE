#!/usr/bin/env python3
"""Generate the original ANON STRIKE 3D hangar lobby background and WAD3 textures."""
from pathlib import Path
import struct

OUT = Path("dist/anonstrike")
MAPS = OUT / "maps"
MAPS.mkdir(parents=True, exist_ok=True)

def texture(name, base):
    w = h = 16
    levels = []
    offsets = []
    cursor = 40
    for level in range(4):
        size = max(1, 16 >> level)
        pixels = bytearray()
        for y in range(size):
            for x in range(size):
                edge = x in (0, size - 1) or y in (0, size - 1)
                grid = (x % max(2, size // 4) == 0) or (y % max(2, size // 4) == 0)
                shade = 0.55 if edge else (0.78 if grid else 1.0)
                pixels.append(max(1, min(255, int((x * 7 + y * 11 + 31) % 256))))
        levels.append(bytes(pixels))
        offsets.append(cursor)
        cursor += len(pixels)
    palette = bytearray()
    for i in range(256):
        factor = 0.28 + 0.72 * (i / 255.0)
        palette.extend(max(0, min(255, int(c * factor))) for c in base)
    return (name.encode("ascii")[:15].ljust(16, b"\0")
            + struct.pack("<II4I", w, h, *offsets)
            + b"".join(levels) + struct.pack("<H", 256) + palette)

# Add the mandatory console character atlas as a Quake LMP lump.
conchars = make_conchars()
entries.append((12 + len(payload), len(conchars), len(conchars), 68, 0, b"\0\0", b"conchars".ljust(16, b"\0")))
payload.extend(conchars)

textures = [
    ("AS_CONCRETE", (105, 111, 116)),
    ("AS_METAL", (73, 91, 105)),
    ("AS_FLOOR", (48, 54, 60)),
    ("AS_ACCENT", (174, 76, 35)),
    ("AS_CEILING", (39, 48, 56)),
    ("AS_CRATE", (93, 103, 70)),
]
# Xash3D's Host_InitCommon requires the virtual file gfx/conchars.
# The filesystem resolves that path through gfx.wad and expects a Quake LMP
# (WAD lump type 68), not another BSP miptex (type 67).
FONT = {
"0":["01110","10001","10011","10101","11001","10001","01110"],
"1":["00100","01100","00100","00100","00100","00100","01110"],
"2":["01110","10001","00001","00010","00100","01000","11111"],
"3":["11110","00001","00001","01110","00001","00001","11110"],
"4":["00010","00110","01010","10010","11111","00010","00010"],
"5":["11111","10000","10000","11110","00001","00001","11110"],
"6":["01110","10000","10000","11110","10001","10001","01110"],
"7":["11111","00001","00010","00100","01000","01000","01000"],
"8":["01110","10001","10001","01110","10001","10001","01110"],
"9":["01110","10001","10001","01111","00001","00001","01110"],
"A":["01110","10001","10001","11111","10001","10001","10001"],
"B":["11110","10001","10001","11110","10001","10001","11110"],
"C":["01111","10000","10000","10000","10000","10000","01111"],
"D":["11110","10001","10001","10001","10001","10001","11110"],
"E":["11111","10000","10000","11110","10000","10000","11111"],
"F":["11111","10000","10000","11110","10000","10000","10000"],
"G":["01111","10000","10000","10111","10001","10001","01111"],
"H":["10001","10001","10001","11111","10001","10001","10001"],
"I":["01110","00100","00100","00100","00100","00100","01110"],
"J":["00111","00010","00010","00010","10010","10010","01100"],
"K":["10001","10010","10100","11000","10100","10010","10001"],
"L":["10000","10000","10000","10000","10000","10000","11111"],
"M":["10001","11011","10101","10101","10001","10001","10001"],
"N":["10001","11001","10101","10011","10001","10001","10001"],
"O":["01110","10001","10001","10001","10001","10001","01110"],
"P":["11110","10001","10001","11110","10000","10000","10000"],
"Q":["01110","10001","10001","10001","10101","10010","01101"],
"R":["11110","10001","10001","11110","10100","10010","10001"],
"S":["01111","10000","10000","01110","00001","00001","11110"],
"T":["11111","00100","00100","00100","00100","00100","00100"],
"U":["10001","10001","10001","10001","10001","10001","01110"],
"V":["10001","10001","10001","10001","10001","01010","00100"],
"W":["10001","10001","10001","10101","10101","10101","01010"],
"X":["10001","10001","01010","00100","01010","10001","10001"],
"Y":["10001","10001","01010","00100","00100","00100","00100"],
"Z":["11111","00001","00010","00100","01000","10000","11111"],
".":["00000","00000","00000","00000","00000","00110","00110"],
":":["00000","00110","00110","00000","00110","00110","00000"],
"-":["00000","00000","00000","11111","00000","00000","00000"],
"/":["00001","00010","00010","00100","01000","01000","10000"],
"_":["00000","00000","00000","00000","00000","00000","11111"],
"+":["00000","00100","00100","11111","00100","00100","00000"],
" ":["00000"]*7
}
def make_conchars():
    pixels = bytearray(128 * 128)
    for code in range(128):
        ch = chr(code).upper()
        rows = FONT.get(ch, ["00000"] * 7)
        ox, oy = (code % 16) * 8, (code // 16) * 8
        for y, row in enumerate(rows[:7]):
            for x, bit in enumerate(row[:5]):
                if bit == "1":
                    pixels[(oy + y) * 128 + ox + x + 1] = 255
    return struct.pack("<II", 128, 128) + pixels

payload = bytearray()
entries = []
for name, color in textures:
    data = texture(name, color)
    pos = 12 + len(payload)
    payload.extend(data)
    entries.append((pos, len(data), len(data), 0x43, 0, b"\0\0",
                    name.encode("ascii")[:15].ljust(16, b"\0")))
table_offset = 12 + len(payload)
directory = b"".join(struct.pack("<III BB 2s 16s", *e) for e in entries)
(OUT / "gfx.wad").write_bytes(b"WAD3" + struct.pack("<II", len(entries), table_offset) + payload + directory)

def face(a, b, c, tex, sx=1, sy=1):
    # Classic Quake/GoldSrc MAP texture projection syntax.
    # The BSP30 compiler expects shifts, rotation, and scale after the texture name.
    # MAP brush planes use inward-facing winding for the compiler's solid half-space.
    return (f"( {a[0]} {a[1]} {a[2]} ) ( {c[0]} {c[1]} {c[2]} ) "
            f"( {b[0]} {b[1]} {b[2]} ) {tex} 0 0 0 {sx} {sy}")

def box(x1, y1, z1, x2, y2, z2, tex):
    # Six outward-facing planes; standard Quake MAP face syntax.
    faces = [
        face((x1,y1,z1),(x1,y1,z2),(x1,y2,z2),tex),
        face((x2,y1,z1),(x2,y2,z1),(x2,y2,z2),tex),
        face((x1,y1,z1),(x2,y1,z1),(x2,y1,z2),tex),
        face((x1,y2,z1),(x1,y2,z2),(x2,y2,z2),tex),
        face((x1,y1,z1),(x1,y2,z1),(x2,y2,z1),tex),
        face((x1,y1,z2),(x2,y1,z2),(x2,y2,z2),tex),
    ]
    return "{\n" + "\n".join(faces) + "\n}"

brushes = []
# Sealed hangar shell.
brushes += [
    box(-640,-640,-64,640,640,0,"AS_FLOOR"),
    box(-640,-640,560,640,640,592,"AS_CEILING"),
    box(-640,-640,0,-608,640,560,"AS_CONCRETE"),
    box(608,-640,0,640,640,560,"AS_CONCRETE"),
    box(-608,608,0,608,640,560,"AS_CONCRETE"),
    box(-608,-640,0,608,-608,560,"AS_CONCRETE"),
]
# Reinforced pillars and ceiling cross-beams.
for x in (-520, 520):
    for y in (-420, -120, 180, 480):
        brushes.append(box(x-20,y-20,0,x+20,y+20,520,"AS_METAL"))
for y in (-430,-80,270):
    brushes.append(box(-608,y,510,608,y+24,536,"AS_METAL"))
# A lit display plinth where the operator preview will later stand.
brushes += [
    box(170,40,0,430,330,24,"AS_METAL"),
    box(184,54,24,416,316,40,"AS_ACCENT"),
    box(196,66,40,404,304,48,"AS_FLOOR"),
]
# Military storage props along both sides.
for x in (-470, 470):
    for y in (-390, -80, 230):
        brushes.append(box(x-58,y-48,0,x+58,y+48,88,"AS_CRATE"))
        brushes.append(box(x-62,y-52,88,x+62,y+52,96,"AS_METAL"))
# Wall-mounted accent panels and ceiling light housings.
for y in (-360, -80, 200, 460):
    brushes.append(box(-606,y,210,-600,y+150,390,"AS_ACCENT"))
    brushes.append(box(600,y,210,606,y+150,390,"AS_ACCENT"))
for x in (-360,-120,120,360):
    brushes.append(box(x-34,-24,536,x+34,24,548,"AS_ACCENT"))

entities = [
    '{\n"classname" "worldspawn"\n"wad" "gfx.wad"\n"message" "ANON STRIKE - HANGAR LOBBY"\n"_sunlight" "55"\n"_sunlight_color" "0.72 0.78 0.88"\n' + "\n".join(brushes) + "\n}\n",
    '{\n"classname" "info_player_start"\n"origin" "0 -250 32"\n"angle" "90"\n}\n',
    '{\n"classname" "light"\n"origin" "0 0 500"\n"light" "255 220 180 220"\n}\n',
    '{\n"classname" "light"\n"origin" "-420 300 480"\n"light" "120 160 210 180"\n}\n',
    '{\n"classname" "light"\n"origin" "420 -300 480"\n"light" "210 130 90 180"\n}\n',
    # GoldSrc cycler entities are model-preview placeholders. The ANON STRIKE
    # server module must implement/precache these entities before runtime rendering.
    '{\n"classname" "cycler"\n"origin" "260 180 48"\n"angles" "0 180 0"\n"model" "models/player/terror/terror.mdl"\n"targetname" "lobby_terror_operator"\n}\n',
    '{\n"classname" "cycler"\n"origin" "340 180 48"\n"angles" "0 180 0"\n"model" "models/player/gign/gign.mdl"\n"targetname" "lobby_ct_operator"\n}\n',
]
(MAPS / "lobby_hangar.map").write_text("\n".join(entities), encoding="utf-8")
print(f"Generated {MAPS / 'lobby_hangar.map'} ({len(brushes)} brushes)")
print(f"Generated {OUT / 'gfx.wad'} ({len(textures)} original textures)")
