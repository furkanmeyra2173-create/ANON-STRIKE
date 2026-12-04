#!/usr/bin/env python3
"""
ANON STRIKE — strip / retarget unused HL weapon & item precaches.

Stock HLSDK still precaches dozens of Half-Life models and sprites that
are not present in the ANON STRIKE package. Missing models produce the
console flood and ultimately the
  "There is something wrong with your game data! Please reinstall"
dialog when New Game is selected.

This script runs after apply-team-spawns.py against the checked-out
hlsdk-portable tree. It:

1. Retargets every known-missing model path to an existing ANON STRIKE
   model (w_ak47 / v_ak47 / v_hands) so PRECACHE_MODEL succeeds.
2. Neutralises the most common missing sprites and sounds that appear
   in the Android log.
3. Leaves the already-mapped AK-47 (former MP5) and player / hands
   systems untouched.

The result is a self-contained prototype that can load css_india_go
without the game-data warning. Later stages can replace the stubs with
real ANON STRIKE assets or delete the unused weapon classes entirely.
"""

from pathlib import Path
import re
import sys

# Models that exist in the packaged mod
EXISTING_W = "models/w_ak47.mdl"
EXISTING_V = "models/v_ak47.mdl"
EXISTING_P = "models/p_ak47.mdl"
EXISTING_HANDS = "models/v_hands.mdl"

# Map of every model path that appears in the user's error log (and a few
# common siblings) → a safe existing model.
MODEL_REDIRECTS = {
    # World items
    "models/w_battery.mdl": EXISTING_W,
    "models/w_antidote.mdl": EXISTING_W,
    "models/w_security.mdl": EXISTING_W,
    "models/w_longjump.mdl": EXISTING_W,
    "models/w_suit.mdl": EXISTING_W,
    "models/w_medkit.mdl": EXISTING_W,
    "models/w_shotbox.mdl": EXISTING_W,
    "models/w_chainammo.mdl": EXISTING_W,
    "models/w_9mmclip.mdl": EXISTING_W,
    "models/w_9mmarclip.mdl": EXISTING_W,
    "models/w_357ammobox.mdl": EXISTING_W,
    "models/w_gaussammo.mdl": EXISTING_W,
    "models/w_rpgammo.mdl": EXISTING_W,
    "models/w_crossbow_clip.mdl": EXISTING_W,
    "models/w_argrenade.mdl": EXISTING_W,
    "models/w_grenade.mdl": EXISTING_W,
    "models/w_satchel.mdl": EXISTING_W,
    "models/w_satchel_thrown.mdl": EXISTING_W,
    "models/w_squeak.mdl": EXISTING_W,
    "models/w_weaponbox.mdl": EXISTING_W,
    "models/w_adrenaline.mdl": EXISTING_W,
    "models/w_rad.mdl": EXISTING_W,
    "models/w_isotopebox.mdl": EXISTING_W,
    "models/w_oxygen.mdl": EXISTING_W,
    "models/w_flashlight.mdl": EXISTING_W,
    "models/barney_vest.mdl": EXISTING_W,
    "models/barney_helmet.mdl": EXISTING_W,

    # View / player / world weapons that are still registered
    "models/v_crowbar.mdl": EXISTING_HANDS,
    "models/p_crowbar.mdl": EXISTING_P,
    "models/w_crowbar.mdl": EXISTING_W,
    "models/v_9mmhandgun.mdl": EXISTING_V,
    "models/p_9mmhandgun.mdl": EXISTING_P,
    "models/w_9mmhandgun.mdl": EXISTING_W,
    "models/v_shotgun.mdl": EXISTING_V,
    "models/p_shotgun.mdl": EXISTING_P,
    "models/w_shotgun.mdl": EXISTING_W,
    "models/v_9mmAR.mdl": EXISTING_V,
    "models/p_9mmAR.mdl": EXISTING_P,
    "models/w_9mmAR.mdl": EXISTING_W,
    "models/v_357.mdl": EXISTING_V,
    "models/p_357.mdl": EXISTING_P,
    "models/w_357.mdl": EXISTING_W,
    "models/v_gauss.mdl": EXISTING_V,
    "models/p_gauss.mdl": EXISTING_P,
    "models/w_gauss.mdl": EXISTING_W,
    "models/v_rpg.mdl": EXISTING_V,
    "models/p_rpg.mdl": EXISTING_P,
    "models/w_rpg.mdl": EXISTING_W,
    "models/v_crossbow.mdl": EXISTING_V,
    "models/p_crossbow.mdl": EXISTING_P,
    "models/w_crossbow.mdl": EXISTING_W,
    "models/v_egon.mdl": EXISTING_V,
    "models/p_egon.mdl": EXISTING_P,
    "models/w_egon.mdl": EXISTING_W,
    "models/v_tripmine.mdl": EXISTING_V,
    "models/p_tripmine.mdl": EXISTING_P,
    "models/w_tripmine.mdl": EXISTING_W,
    "models/v_satchel.mdl": EXISTING_V,
    "models/p_satchel.mdl": EXISTING_P,
    "models/v_satchel_radio.mdl": EXISTING_V,
    "models/v_handgrenade.mdl": EXISTING_V,
    "models/p_grenade.mdl": EXISTING_P,
    "models/v_squeak.mdl": EXISTING_V,
    "models/p_squeak.mdl": EXISTING_P,
    "models/v_hgun.mdl": EXISTING_V,
    "models/p_hgun.mdl": EXISTING_P,
    "models/w_hgun.mdl": EXISTING_W,
    "models/v_grenade.mdl": EXISTING_V,

    # Projectiles / shells / misc
    "models/grenade.mdl": EXISTING_W,
    "models/shell.mdl": EXISTING_W,
    "models/shotgunshell.mdl": EXISTING_W,
    "models/rpgrocket.mdl": EXISTING_W,
    "models/crossbow_bolt.mdl": EXISTING_W,
    "models/spore.mdl": EXISTING_W,
    "models/shock_effect.mdl": EXISTING_W,
    "models/pine.mdl": EXISTING_W,
    "models/tree.mdl": EXISTING_W,
    "models/hair.mdl": EXISTING_W,
    "models/p_rpg.mdl": EXISTING_P,
}

SPRITE_REDIRECTS = {
    "sprites/hotglow.spr": "sprites/steam1.spr",
    "sprites/smoke.spr": "sprites/steam1.spr",
    "sprites/laserdot.spr": "sprites/steam1.spr",
    "sprites/streak.spr": "sprites/steam1.spr",
    "sprites/xbeam1.spr": "sprites/steam1.spr",
    "sprites/xspark1.spr": "sprites/steam1.spr",
    "sprites/blueflare1.spr": "sprites/steam1.spr",
    "sprites/animglow01.spr": "sprites/steam1.spr",
    "sprites/bubble.spr": "sprites/steam1.spr",
    "sprites/laserbeam.spr": "sprites/steam1.spr",
}

def replace_in_file(path: Path, mapping: dict) -> int:
    if not path.is_file():
        return 0
    text = path.read_text(encoding="utf-8", errors="replace")
    original = text
    count = 0
    for old, new in mapping.items():
        pattern = re.compile(re.escape(f'"{old}"'))
        new_text, n = pattern.subn(f'"{new}"', text)
        if n:
            text = new_text
            count += n
    if text != original:
        path.write_text(text, encoding="utf-8")
    return count

def main() -> int:
    root = Path(".")
    dlls = root / "dlls"
    cl_dll = root / "cl_dll"

    if not dlls.is_dir():
        print("strip-unused-precaches: dlls/ not found – are we inside the HLSDK tree?", file=sys.stderr)
        return 1

    total = 0

    for cpp in dlls.glob("*.cpp"):
        total += replace_in_file(cpp, MODEL_REDIRECTS)
        total += replace_in_file(cpp, SPRITE_REDIRECTS)

    if cl_dll.is_dir():
        for cpp in cl_dll.glob("*.cpp"):
            total += replace_in_file(cpp, MODEL_REDIRECTS)
            total += replace_in_file(cpp, SPRITE_REDIRECTS)
        for h in cl_dll.glob("*.h"):
            total += replace_in_file(h, MODEL_REDIRECTS)

    for h in (dlls / "weapons.h", root / "common" / "const.h"):
        if h.is_file():
            total += replace_in_file(h, MODEL_REDIRECTS)

    print(f"ANON STRIKE strip-unused-precaches: {total} path(s) retargeted")
    return 0

if __name__ == "__main__":
    sys.exit(main())
