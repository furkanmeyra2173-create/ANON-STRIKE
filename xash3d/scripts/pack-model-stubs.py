#!/usr/bin/env python3
"""Copy real AK models under the names of missing HL models so precache succeeds
even when the game libraries still reference stock Half-Life paths.
Runs during package assembly against dist/anonstrike.
"""
from pathlib import Path
import shutil
import sys

ROOT = Path("dist/anonstrike")
MODELS = ROOT / "models"

EXISTING = {
    "w": MODELS / "w_ak47.mdl",
    "v": MODELS / "v_ak47.mdl",
    "p": MODELS / "p_ak47.mdl",
}

STUBS = {
    "w": [
        "w_battery", "w_antidote", "w_security", "w_longjump", "w_shotgun",
        "w_crowbar", "w_9mmhandgun", "shell", "shotgunshell", "w_shotbox",
        "w_9mmAR", "w_9mmclip", "w_9mmarclip", "grenade", "w_grenade",
        "w_argrenade", "w_357", "w_357ammobox", "w_gauss", "w_gaussammo",
        "w_rpg", "rpgrocket", "w_rpgammo", "w_crossbow", "crossbow_bolt",
        "w_crossbow_clip", "w_egon", "w_tripmine", "w_chainammo", "w_suit",
        "w_medkit",
    ],
    "v": [
        "v_shotgun", "v_crowbar", "v_9mmhandgun", "v_9mmAR", "v_357",
        "v_gauss", "v_rpg", "v_crossbow", "v_egon", "v_tripmine",
    ],
    "p": [
        "p_shotgun", "p_crowbar", "p_9mmhandgun", "p_9mmAR", "p_357",
        "p_gauss", "p_rpg", "p_crossbow", "p_egon", "p_tripmine",
    ],
}

def main() -> int:
    if not MODELS.is_dir():
        print("pack-model-stubs: models/ missing", file=sys.stderr)
        return 1
    for key, names in STUBS.items():
        src = EXISTING[key]
        if not src.is_file():
            print(f"pack-model-stubs: source {src} missing", file=sys.stderr)
            return 1
        for name in names:
            dst = MODELS / f"{name}.mdl"
            if dst.exists():
                continue
            shutil.copy2(src, dst)
            print(f"stub {dst.name} <- {src.name}")
    print("pack-model-stubs: done")
    return 0

if __name__ == "__main__":
    sys.exit(main())
