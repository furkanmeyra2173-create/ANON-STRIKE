from pathlib import Path

header = Path("dlls/teamplay_gamerules.h")
source = Path("dlls/teamplay_gamerules.cpp")

h = header.read_text()
needle_h = "\tvirtual void Think( void );"
addition_h = needle_h + "\n\tvirtual edict_t *GetPlayerSpawnSpot( CBasePlayer *pPlayer );"
if "GetPlayerSpawnSpot( CBasePlayer *pPlayer );" not in h:
    if h.count(needle_h) != 1:
        raise SystemExit("Expected one teamplay Think declaration; refusing unsafe edit")
    header.write_text(h.replace(needle_h, addition_h, 1))

s = source.read_text()
needle_s = "\treturn pPlayer->m_szTeamName;\n}"
spawn = r'''
\treturn pPlayer->m_szTeamName;
}

// ANON STRIKE: India map uses deathmatch starts for Terrorists and
// info_player_start entities for Counter-Terrorists.
edict_t *CHalfLifeTeamplay::GetPlayerSpawnSpot( CBasePlayer *pPlayer )
{
\tif( !pPlayer->m_szTeamName[0] )
\t\tSetDefaultPlayerTeam( pPlayer );

\tconst char *pszSpawnClass = FStrEq( pPlayer->m_szTeamName, "terror" )
\t\t? "info_player_deathmatch" : "info_player_start";

\tint iSpawnCount = 0;
\tCBaseEntity *pSpot = NULL;
\twhile( ( pSpot = UTIL_FindEntityByClassname( pSpot, pszSpawnClass ) ) != NULL )
\t\tiSpawnCount++;

\tif( iSpawnCount <= 0 )
\t\treturn CGameRules::GetPlayerSpawnSpot( pPlayer );

\tint iSelected = RANDOM_LONG( 0, iSpawnCount - 1 );
\tpSpot = NULL;
\twhile( ( pSpot = UTIL_FindEntityByClassname( pSpot, pszSpawnClass ) ) != NULL )
\t{
\t\tif( iSelected-- == 0 )
\t\t\tbreak;
\t}

\tif( !pSpot )
\t\treturn CGameRules::GetPlayerSpawnSpot( pPlayer );

\tpPlayer->pev->origin = pSpot->pev->origin + Vector( 0, 0, 1 );
\tpPlayer->pev->v_angle = g_vecZero;
\tpPlayer->pev->velocity = g_vecZero;
\tpPlayer->pev->angles = pSpot->pev->angles;
\tpPlayer->pev->punchangle = g_vecZero;
\tpPlayer->pev->fixangle = TRUE;
\treturn pSpot->edict();
}
'''
if "CHalfLifeTeamplay::GetPlayerSpawnSpot" not in s:
    if s.count(needle_s) != 1:
        raise SystemExit("Expected one SetDefaultPlayerTeam return block; refusing unsafe edit")
    source.write_text(s.replace(needle_s, spawn, 1))
