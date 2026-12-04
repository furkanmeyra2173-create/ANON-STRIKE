#!/usr/bin/env python3
"""
ANON STRIKE — neutralize the fatal HUD sprite check in HLSDK client.

Root cause of:
  "There is something wrong with your game data! Please, reinstall"

Exact source (FWGS hlsdk-portable, cl_dll/hud.cpp, CHud::VidInit):

  m_HUD_number_0 = GetSpriteIndex( "number_0" );
  if( m_HUD_number_0 == -1 )
  {
      const char *msg = "There is something wrong with your game data! Please, reinstall\\n";
      if( HUD_MessageBox( msg ) )
          gEngfuncs.pfnClientCmd( "quit\\n" );
      return;
  }

This fires when sprites/hud.txt and the number_*.spr files from Half-Life
are absent. ANON STRIKE is a self-contained mod without those valve assets,
so the check is converted into a non-fatal log line. Numeric HUD (health /
ammo digits) simply will not draw; the rest of the game continues.
"""

from pathlib import Path
import sys


def main() -> int:
    hud = Path("cl_dll/hud.cpp")
    if not hud.is_file():
        print("patch-hud-nofatal: cl_dll/hud.cpp not found", file=sys.stderr)
        return 1

    text = hud.read_text(encoding="utf-8", errors="replace")

    if "ANON STRIKE: HUD number sprites missing" in text:
        print("patch-hud-nofatal: already applied")
        return 0

    needle = 'There is something wrong with your game data! Please, reinstall'
    if needle not in text:
        print("patch-hud-nofatal: expected message string not found", file=sys.stderr)
        return 1

    # Disable the fatal branch by making the condition always false,
    # keep the original code as a comment for clarity.
    old_cond = "if( m_HUD_number_0 == -1 )"
    new_cond = (
        "if( 0 /* ANON STRIKE: was m_HUD_number_0 == -1 — missing valve HUD sprites are non-fatal */ )\n"
        "\t{\n"
        "\t\tgEngfuncs.Con_Printf( \"ANON STRIKE: HUD number sprites missing (sprites/hud.txt); continuing without numeric HUD.\\n\" );\n"
        "\t}\n"
        "\tif( 0 /* disabled fatal path */ )"
    )

    if old_cond not in text:
        print("patch-hud-nofatal: condition pattern not found", file=sys.stderr)
        return 1

    text = text.replace(old_cond, new_cond, 1)

    # Also neutralize the quit command as a second safety net
    text = text.replace(
        'gEngfuncs.pfnClientCmd( "quit\\n" );',
        '// ANON STRIKE: do not quit\n\t\t\t// gEngfuncs.pfnClientCmd( "quit\\n" );',
        1,
    )

    hud.write_text(text, encoding="utf-8")
    print("patch-hud-nofatal: patched cl_dll/hud.cpp — New Game will no longer abort on missing number_0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
