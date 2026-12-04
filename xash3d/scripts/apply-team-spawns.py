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
spawn = '''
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

# ANON STRIKE mobile sprint:
# - +speed is mapped to GoldSrc IN_RUN for keyboard/configured input
# - pushing the analog stick fully forward activates the same state
# - normal movement is capped at 320 and sprint at 400 units/sec
input_cpp = Path("cl_dll/input.cpp")
ic = input_cpp.read_text()
needle_ic = "\tif( in_reload.state & 3 )\n\t{\n\t\tbits |= IN_RELOAD;\n\t}\n"
addition_ic = needle_ic + """
\t// ANON STRIKE: +speed is sprint, not the stock slow-walk modifier.
\tif( in_speed.state & 3 )
\t\tbits |= IN_RUN;
"""
if "ANON STRIKE: +speed is sprint" not in ic:
    if ic.count(needle_ic) != 1:
        raise SystemExit("Expected one reload button block in cl_dll/input.cpp; refusing unsafe edit")
    input_cpp.write_text(ic.replace(needle_ic, addition_ic, 1))

touch_input = Path("cl_dll/input_xash3d.cpp")
ti = touch_input.read_text()
auto_marker = "\tdead_viewangles = viewangles; // keep them actual\n\tif( ac_movecount )"
auto_addition = """\tdead_viewangles = viewangles; // keep them actual
\t// ANON STRIKE: full-forward analog input automatically engages sprint.
\t// Treat missing movement events as a released stick so sprint cannot stick on.
\tconst float forwardInput = ac_movecount ? ac_forwardmove / ac_movecount : 0.0f;
\tstatic bool autoSprintFromStick = false;
\tif( forwardInput >= 0.94f )
\t{
\t\tin_speed.state |= BUTTON_DOWN;
\t\tautoSprintFromStick = true;
\t}
\telse if( autoSprintFromStick )
\t{
\t\tif( in_speed.down[0] || in_speed.down[1] )
\t\t\tin_speed.state |= BUTTON_DOWN;
\t\telse
\t\t\tin_speed.state &= ~BUTTON_DOWN;
\t\tautoSprintFromStick = false;
\t}
\tif( ac_movecount )"""
if "full-forward analog input automatically engages sprint" not in ti:
    if ti.count(auto_marker) != 1:
        raise SystemExit("Expected one touch movement aggregation block; refusing unsafe edit")
    ti = ti.replace(auto_marker, auto_addition, 1)
slow_walk = """\t\tif( ( in_speed.state & 1 ) && ( ac_sidemove || ac_forwardmove ) )
\t\t{
\t\t\tcmd->forwardmove *= cl_movespeedkey->value;
\t\t\tcmd->sidemove *= cl_movespeedkey->value;
\t\t}
"""
if slow_walk in ti:
    ti = ti.replace(slow_walk, "", 1)
elif "ANON STRIKE sprint is sent as IN_RUN" not in ti:
    raise SystemExit("Expected stock speed scaling block in input_xash3d.cpp; refusing unsafe edit")
if "ANON STRIKE sprint is sent as IN_RUN" not in ti:
    ti = ti.replace("\t\t// ANON STRIKE: full-forward analog input automatically engages sprint.",
                    "\t\t// ANON STRIKE sprint is sent as IN_RUN; do not apply stock slow-walk scaling.\n\t\t// ANON STRIKE: full-forward analog input automatically engages sprint.", 1)
touch_input.write_text(ti)

player = Path("dlls/player.cpp")
pc = player.read_text()
speed_marker = "\tUpdateClientData();\n\n\tCheckTimeBasedDamage();"
speed_addition = """\t// ANON STRIKE: server-authoritative movement speed. Normal 320, sprint 400.
\tif( g_pGameRules && g_pGameRules->IsMultiplayer() )
\t\tpev->maxspeed = ( pev->button & IN_RUN ) ? 400.0f : 320.0f;

""" + speed_marker
if "ANON STRIKE: server-authoritative movement speed" not in pc:
    if pc.count(speed_marker) != 1:
        raise SystemExit("Expected one player PreThink client-data update marker; refusing unsafe edit")
    player.write_text(pc.replace(speed_marker, speed_addition, 1))

# Replace the SDK MP5 presentation with the supplied AK-47 model. The MDL
# audit confirms these exact sequence names and indices: idle1=0, reload=1,
# draw=2, shoot1=3, shoot2=4, shoot3=5.
mp5 = Path("dlls/mp5.cpp")
m = mp5.read_text()
old_enum = """enum mp5_e
{
\tMP5_LONGIDLE = 0,
\tMP5_IDLE1,
\tMP5_LAUNCH,
\tMP5_RELOAD,
\tMP5_DEPLOY,
\tMP5_FIRE1,
\tMP5_FIRE2,
\tMP5_FIRE3
};"""
new_enum = """enum mp5_e
{
\tMP5_LONGIDLE = 0, // AK47 idle1
\tMP5_IDLE1 = 0,
\tMP5_LAUNCH = 5,   // AK47 shoot3 fallback
\tMP5_RELOAD = 1,   // AK47 reload
\tMP5_DEPLOY = 2,   // AK47 draw
\tMP5_FIRE1 = 3,    // AK47 shoot1
\tMP5_FIRE2 = 4,    // AK47 shoot2
\tMP5_FIRE3 = 5     // AK47 shoot3
};"""
if "AK47 idle1" not in m:
    if m.count(old_enum) != 1:
        raise SystemExit("Expected original MP5 animation enum; refusing unsafe AK animation mapping")
    m = m.replace(old_enum, new_enum, 1)
for old, new in (
    ("models/v_9mmAR.mdl", "models/v_ak47.mdl"),
    ("models/p_9mmAR.mdl", "models/p_ak47.mdl"),
    ("models/w_9mmAR.mdl", "models/w_ak47.mdl"),
):
    if old in m:
        m = m.replace(old, new)
    elif new not in m:
        raise SystemExit(f"Expected MP5 model path {old}; refusing unsafe AK model mapping")
mp5.write_text(m)

weapon_header = Path("dlls/weapons.h")
wh = weapon_header.read_text()
if "#define MP5_MAX_CLIP\t\t\t30" not in wh:
    if wh.count("#define MP5_MAX_CLIP\t\t\t50") != 1:
        raise SystemExit("Expected one 50-round MP5 clip constant; refusing unsafe AK magazine change")
    weapon_header.write_text(wh.replace("#define MP5_MAX_CLIP\t\t\t50", "#define MP5_MAX_CLIP\t\t\t30", 1))

# Keep animated hands visible after the last active weapon is dropped.
# The build creates v_hands.mdl from the AK model by excluding its separate
# final "weapon" bodypart; all four hand/forearm bones remain in the model.
player = Path("dlls/player.cpp")
pc = player.read_text()
precache_marker = "void CBasePlayer::Precache( void )\n{"
precache_addition = precache_marker + "\n\tPRECACHE_MODEL( \"models/v_hands.mdl\" );"
if "PRECACHE_MODEL( \"models/v_hands.mdl\" )" not in pc:
    if pc.count(precache_marker) != 1:
        raise SystemExit("Expected one CBasePlayer::Precache function; refusing unsafe hands model registration")
    pc = pc.replace(precache_marker, precache_addition, 1)

drop_marker = """\t\t\tif( !g_pGameRules->GetNextBestWeapon( this, pWeapon ) )
\t\t\t\treturn; // can't drop the item they asked for, may be our last item or something we can't holster"""
drop_addition = """\t\t\tif( !g_pGameRules->GetNextBestWeapon( this, pWeapon ) )
\t\t\t{
\t\t\t\t// ANON STRIKE: allow dropping the final weapon and show empty hands.
\t\t\t\tif( pWeapon != m_pActiveItem )
\t\t\t\t\treturn;
\t\t\t\tpWeapon->Holster();
\t\t\t\tm_pActiveItem = NULL;
\t\t\t\tm_pLastItem = NULL;
\t\t\t\tpev->viewmodel = MAKE_STRING( "models/v_hands.mdl" );
\t\t\t\tpev->weaponmodel = 0;
\t\t\t\tpev->weaponanim = 0;
\t\t\t}"""
if "ANON STRIKE: allow dropping the final weapon" not in pc:
    if pc.count(drop_marker) != 1:
        raise SystemExit("Expected one last-weapon drop guard; refusing unsafe empty-hands change")
    pc = pc.replace(drop_marker, drop_addition, 1)

remove_marker = """\tif( m_pActiveItem == pItem )
\t{
\t\tResetAutoaim();
\t\tif( bCallHolster )
\t\t\tpItem->Holster();
\t\tm_pActiveItem = NULL;
\t\tpev->viewmodel = 0;
\t\tpev->weaponmodel = 0;
\t}

\t// In some cases an item can be both the active and last item"""
remove_addition = """\tif( m_pActiveItem == pItem )
\t{
\t\tResetAutoaim();
\t\tif( bCallHolster )
\t\t\tpItem->Holster();
\t\tm_pActiveItem = NULL;
\t\tpev->viewmodel = 0;
\t\tpev->weaponmodel = 0;
\t}

\tif( !m_pActiveItem && pev->deadflag == DEAD_NO )
\t{
\t\tpev->viewmodel = MAKE_STRING( "models/v_hands.mdl" );
\t\tpev->weaponmodel = 0;
\t\tpev->weaponanim = 0;
\t}

\t// In some cases an item can be both the active and last item"""
if "models/v_hands.mdl" not in pc[pc.find("int CBasePlayer::RemovePlayerItem"):pc.find("int CBasePlayer::GiveAmmo")]:
    if pc.count(remove_marker) != 1:
        raise SystemExit("Expected one RemovePlayerItem block; refusing unsafe hands fallback")
    pc = pc.replace(remove_marker, remove_addition, 1)
player.write_text(pc)

# Precache the supplied AK-47 sound set so viewmodel animation events can use it.
m = mp5.read_text()
old_sounds = """\tPRECACHE_SOUND( "weapons/hks1.wav" );// H to the K
\tPRECACHE_SOUND( "weapons/hks2.wav" );// H to the K
\tPRECACHE_SOUND( "weapons/hks3.wav" );// H to the K"""
new_sounds = """\t// ANON STRIKE AK-47 firing, reload and draw sounds.
\tPRECACHE_SOUND( "weapons/ak47-1.wav" );
\tPRECACHE_SOUND( "weapons/ak47_boltback.wav" );
\tPRECACHE_SOUND( "weapons/ak47_boltpull.wav" );
\tPRECACHE_SOUND( "weapons/ak47_boltrelease.wav" );
\tPRECACHE_SOUND( "weapons/ak47_clipin.wav" );
\tPRECACHE_SOUND( "weapons/ak47_clipout.wav" );
\tPRECACHE_SOUND( "weapons/ak47_draw.wav" );
\tPRECACHE_SOUND( "weapons/movement1.wav" );
\tPRECACHE_SOUND( "weapons/movement2.wav" );
\tPRECACHE_SOUND( "weapons/movement3.wav" );"""
if "weapons/ak47-1.wav" not in m:
    if m.count(old_sounds) != 1:
        raise SystemExit("Expected original MP5 sound precache block; refusing unsafe AK sound setup")
    mp5.write_text(m.replace(old_sounds, new_sounds, 1))

# The AK viewmodel has its own six-sequence animation table and embedded
# reload/draw events. Bypass the stock MP5 event script so its unrelated
# animation numbers and sounds cannot override the AK model.
m = mp5.read_text()
event_block = """\tint flags;
#if CLIENT_WEAPONS
\tflags = FEV_NOTHOST;
#else
\tflags = 0;
#endif
\tPLAYBACK_EVENT_FULL( flags, m_pPlayer->edict(), m_usMP5, 0.0f, g_vecZero, g_vecZero, vecDir.x, vecDir.y, 0, 0, 0, 0 );"""
event_replacement = """\t// ANON STRIKE: play the AK's own shoot sequence and sound.
\tSendWeaponAnim( RANDOM_LONG( MP5_FIRE1, MP5_FIRE3 ) );
\tEMIT_SOUND( ENT( m_pPlayer->pev ), CHAN_WEAPON, "weapons/ak47-1.wav", 1.0f, ATTN_NORM );"""
if "ANON STRIKE: play the AK's own shoot sequence" not in m:
    if m.count(event_block) != 1:
        raise SystemExit("Expected one stock MP5 primary event block; refusing unsafe AK animation replacement")
    m = m.replace(event_block, event_replacement, 1)

old_events = """\tm_usMP5 = PRECACHE_EVENT( 1, "events/mp5.sc" );
\tm_usMP52 = PRECACHE_EVENT( 1, "events/mp52.sc" );"""
if old_events in m:
    m = m.replace(old_events, "", 1)

old_secondary = "void CMP5::SecondaryAttack( void )"
secondary_end = "void CMP5::Reload( void )"
if old_secondary in m:
    start = m.index(old_secondary)
    end = m.index(secondary_end, start)
    m = m[:start] + """void CMP5::SecondaryAttack( void )
{
\t// ANON STRIKE AK-47 has no secondary grenade launcher.
\tm_flNextSecondaryAttack = UTIL_WeaponTimeBase() + 0.2f;
}

""" + m[end:]
elif "has no secondary grenade launcher" not in m:
    raise SystemExit("Could not locate CMP5 secondary attack; refusing AK weapon cleanup")

m = m.replace('p->pszAmmo2 = "ARgrenades";', 'p->pszAmmo2 = NULL;', 1)
m = m.replace('p->iMaxAmmo2 = M203_GRENADE_MAX_CARRY;', 'p->iMaxAmmo2 = -1;', 1)

old_deploy = """BOOL CMP5::Deploy()
{
\treturn DefaultDeploy( "models/v_ak47.mdl", "models/p_ak47.mdl", MP5_DEPLOY, "mp5" );
}"""
new_deploy = """BOOL CMP5::Deploy()
{
\tBOOL deployed = DefaultDeploy( "models/v_ak47.mdl", "models/p_ak47.mdl", MP5_DEPLOY, "mp5" );
\tif( deployed )
\t{
\t\t// Keep the draw animation visible for its measured 1.08-second duration.
\t\tm_pPlayer->m_flNextAttack = UTIL_WeaponTimeBase() + 1.1f;
\t\tm_flTimeWeaponIdle = UTIL_WeaponTimeBase() + 1.1f;
\t}
\treturn deployed;
}"""
if old_deploy in m:
    m = m.replace(old_deploy, new_deploy, 1)
elif "measured 1.08-second duration" not in m:
    raise SystemExit("Expected AK deploy function; refusing unsafe deploy timing edit")

m = m.replace("DefaultReload( MP5_MAX_CLIP, MP5_RELOAD, 1.5f );",
              "DefaultReload( MP5_MAX_CLIP, MP5_RELOAD, 3.0f );", 1)
mp5.write_text(m)

weapon_header = Path("dlls/weapons.h")
wh = weapon_header.read_text()
old_event_fields = """private:
\tunsigned short m_usMP5;
\tunsigned short m_usMP52;
};"""
if old_event_fields in wh:
    wh = wh.replace(old_event_fields, "};", 1)
weapon_header.write_text(wh)

# The custom AK firing animation no longer consumes the old MP5 event's
# returned direction vector; keep the server weapon code warning-free.
m = mp5.read_text()
if "ANON STRIKE: play the AK's own shoot sequence" in m:
    m = m.replace("\tVector vecDir;\n", "", 1)
    m = m.replace("vecDir = m_pPlayer->FireBulletsPlayer(", "m_pPlayer->FireBulletsPlayer(")
    mp5.write_text(m)
