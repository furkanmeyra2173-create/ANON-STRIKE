extends Node
class_name WeaponDatabase

# ANON STRIKE — Weapon Database
# Data-driven. Later you can add model_path, animation names, sound ids etc.
# Categories: 0=Rifle, 1=Sniper, 2=Pistol, 3=SMG, 4=Shotgun, 5=LMG, 6=Knife

enum Category {
	RIFLE,
	SNIPER,
	PISTOL,
	SMG,
	SHOTGUN,
	LMG,
	KNIFE
}

# Each entry:
# id, name, category, price, damage, headshot_mult, fire_rate (sec), mag_size, reserve,
# reload_time, move_speed_mod, recoil_pitch, recoil_yaw, spread_base, spread_move,
# automatic, armor_pen (0-1), model_scale (for future), accent_color

const WEAPONS: Array[Dictionary] = [
	# === RIFLES ===
	{
		"id": "ak47", "name": "AK-47", "cat": Category.RIFLE, "price": 2700,
		"damage": 36.0, "hs_mult": 4.0, "fire_rate": 0.10, "mag": 30, "reserve": 90,
		"reload": 2.4, "speed": 0.92, "recoil_p": 1.35, "recoil_y": 0.55, "spread": 0.018, "spread_move": 0.045,
		"auto": true, "armor_pen": 0.77, "accent": Color(0.75, 0.55, 0.20),
		"model_path": "res://assets/imported_models/fps_ak_animated.glb"
	},
	{
		"id": "m4a1", "name": "M4A1", "cat": Category.RIFLE, "price": 3100,
		"damage": 33.0, "hs_mult": 4.0, "fire_rate": 0.09, "mag": 30, "reserve": 90,
		"reload": 2.2, "speed": 0.95, "recoil_p": 1.05, "recoil_y": 0.40, "spread": 0.014, "spread_move": 0.038,
		"auto": true, "armor_pen": 0.70, "accent": Color(0.35, 0.38, 0.42),
		"model_path": "res://assets/weapons/gun_rifle_m4a1_sopmod.gltf"
	},
	{
		"id": "m4a1s", "name": "M4A1-S", "cat": Category.RIFLE, "price": 2900,
		"damage": 31.0, "hs_mult": 4.0, "fire_rate": 0.095, "mag": 25, "reserve": 75,
		"reload": 2.3, "speed": 0.96, "recoil_p": 0.95, "recoil_y": 0.32, "spread": 0.012, "spread_move": 0.034,
		"auto": true, "armor_pen": 0.70, "accent": Color(0.25, 0.45, 0.55),
		"model_path": "res://assets/weapons/gun_rifle_m4a1_sopmod.gltf"
	},
	{
		"id": "aug", "name": "AUG", "cat": Category.RIFLE, "price": 3300,
		"damage": 32.0, "hs_mult": 4.0, "fire_rate": 0.10, "mag": 30, "reserve": 90,
		"reload": 2.5, "speed": 0.93, "recoil_p": 0.90, "recoil_y": 0.28, "spread": 0.011, "spread_move": 0.032,
		"auto": true, "armor_pen": 0.72, "accent": Color(0.40, 0.45, 0.30),
		"model_path": "res://assets/weapons/gun_bullpup_steyr_aug.gltf"
	},
	{
		"id": "sg553", "name": "SG 553", "cat": Category.RIFLE, "price": 3000,
		"damage": 34.0, "hs_mult": 4.0, "fire_rate": 0.105, "mag": 30, "reserve": 90,
		"reload": 2.4, "speed": 0.91, "recoil_p": 1.20, "recoil_y": 0.48, "spread": 0.016, "spread_move": 0.042,
		"auto": true, "armor_pen": 0.75, "accent": Color(0.55, 0.48, 0.25),
		"model_path": "res://assets/weapons/gun_rifle_sig_sg550.gltf"
	},
	{
		"id": "famas", "name": "FAMAS", "cat": Category.RIFLE, "price": 2050,
		"damage": 28.0, "hs_mult": 4.0, "fire_rate": 0.085, "mag": 25, "reserve": 90,
		"reload": 2.6, "speed": 0.94, "recoil_p": 1.10, "recoil_y": 0.42, "spread": 0.017, "spread_move": 0.040,
		"auto": true, "armor_pen": 0.68, "accent": Color(0.50, 0.42, 0.28),
		"model_path": "res://assets/weapons/gun_bullpup_famas_f1.gltf"
	},
	{
		"id": "galil", "name": "Galil AR", "cat": Category.RIFLE, "price": 1800,
		"damage": 30.0, "hs_mult": 4.0, "fire_rate": 0.095, "mag": 35, "reserve": 90,
		"reload": 2.5, "speed": 0.93, "recoil_p": 1.25, "recoil_y": 0.50, "spread": 0.019, "spread_move": 0.046,
		"auto": true, "armor_pen": 0.73, "accent": Color(0.45, 0.50, 0.35),
		"model_path": "res://assets/weapons/gun_rifle_galil_arm.gltf"
	},

	# === SNIPERS ===
	{
		"id": "awp", "name": "AWP", "cat": Category.SNIPER, "price": 4750,
		"damage": 115.0, "hs_mult": 2.5, "fire_rate": 1.45, "mag": 10, "reserve": 30,
		"reload": 3.6, "speed": 0.82, "recoil_p": 4.5, "recoil_y": 0.8, "spread": 0.002, "spread_move": 0.08,
		"auto": false, "armor_pen": 0.97, "accent": Color(0.15, 0.18, 0.22),
		"model_path": "res://assets/weapons/gun_sniper_ai_awm.gltf"
	},
	{
		"id": "ssg08", "name": "SSG 08", "cat": Category.SNIPER, "price": 1700,
		"damage": 88.0, "hs_mult": 3.5, "fire_rate": 1.25, "mag": 10, "reserve": 90,
		"reload": 3.2, "speed": 0.90, "recoil_p": 2.8, "recoil_y": 0.5, "spread": 0.004, "spread_move": 0.06,
		"auto": false, "armor_pen": 0.85, "accent": Color(0.55, 0.52, 0.40),
		"model_path": "res://assets/weapons/gun_sniper_steyr_scout.gltf"
	},
	{
		"id": "scar20", "name": "SCAR-20", "cat": Category.SNIPER, "price": 5000,
		"damage": 80.0, "hs_mult": 3.0, "fire_rate": 0.25, "mag": 20, "reserve": 90,
		"reload": 3.1, "speed": 0.85, "recoil_p": 1.8, "recoil_y": 0.6, "spread": 0.008, "spread_move": 0.05,
		"auto": true, "armor_pen": 0.82, "accent": Color(0.30, 0.32, 0.28),
		"model_path": "res://assets/weapons/gun_dmr_scar_h_mk17.gltf"
	},
	{
		"id": "g3sg1", "name": "G3SG1", "cat": Category.SNIPER, "price": 5000,
		"damage": 80.0, "hs_mult": 3.0, "fire_rate": 0.25, "mag": 20, "reserve": 90,
		"reload": 3.3, "speed": 0.84, "recoil_p": 1.9, "recoil_y": 0.65, "spread": 0.009, "spread_move": 0.052,
		"auto": true, "armor_pen": 0.82, "accent": Color(0.28, 0.30, 0.26),
		"model_path": "res://assets/weapons/gun_dmr_hk_g3a3.gltf"
	},

	# === PISTOLS ===
	{
		"id": "glock", "name": "Glock-18", "cat": Category.PISTOL, "price": 200,
		"damage": 28.0, "hs_mult": 4.0, "fire_rate": 0.15, "mag": 20, "reserve": 120,
		"reload": 2.2, "speed": 1.0, "recoil_p": 0.9, "recoil_y": 0.35, "spread": 0.022, "spread_move": 0.04,
		"auto": false, "armor_pen": 0.47, "accent": Color(0.25, 0.28, 0.32),
		"model_path": "res://assets/weapons/gun_pistol_glock_17.gltf"
	},
	{
		"id": "usps", "name": "USP-S", "cat": Category.PISTOL, "price": 200,
		"damage": 35.0, "hs_mult": 4.0, "fire_rate": 0.17, "mag": 12, "reserve": 24,
		"reload": 2.1, "speed": 1.0, "recoil_p": 0.85, "recoil_y": 0.25, "spread": 0.015, "spread_move": 0.03,
		"auto": false, "armor_pen": 0.50, "accent": Color(0.40, 0.42, 0.48),
		"model_path": "res://assets/weapons/gun_pistol_hk_usp_tactical.gltf"
	},
	{
		"id": "deagle", "name": "Desert Eagle", "cat": Category.PISTOL, "price": 700,
		"damage": 53.0, "hs_mult": 4.0, "fire_rate": 0.22, "mag": 7, "reserve": 35,
		"reload": 2.3, "speed": 0.98, "recoil_p": 3.2, "recoil_y": 0.9, "spread": 0.025, "spread_move": 0.05,
		"auto": false, "armor_pen": 0.93, "accent": Color(0.70, 0.55, 0.15),
		"model_path": "res://assets/imported_models/desert_eagle__first_person_animations.glb"
	},
	{
		"id": "p250", "name": "P250", "cat": Category.PISTOL, "price": 300,
		"damage": 35.0, "hs_mult": 4.0, "fire_rate": 0.15, "mag": 13, "reserve": 26,
		"reload": 2.0, "speed": 1.0, "recoil_p": 1.1, "recoil_y": 0.4, "spread": 0.02, "spread_move": 0.038,
		"auto": false, "armor_pen": 0.64, "accent": Color(0.45, 0.40, 0.35),
		"model_path": "res://assets/weapons/gun_pistol_sig_p226.gltf"
	},
	{
		"id": "fiveseven", "name": "Five-SeveN", "cat": Category.PISTOL, "price": 500,
		"damage": 32.0, "hs_mult": 4.0, "fire_rate": 0.15, "mag": 20, "reserve": 100,
		"reload": 2.2, "speed": 1.0, "recoil_p": 0.95, "recoil_y": 0.3, "spread": 0.016, "spread_move": 0.032,
		"auto": false, "armor_pen": 0.91, "accent": Color(0.55, 0.50, 0.35),
		"model_path": "res://assets/weapons/gun_pistol_fn_fiveseven.gltf"
	},
	{
		"id": "tec9", "name": "Tec-9", "cat": Category.PISTOL, "price": 500,
		"damage": 33.0, "hs_mult": 4.0, "fire_rate": 0.12, "mag": 18, "reserve": 90,
		"reload": 2.4, "speed": 1.0, "recoil_p": 1.3, "recoil_y": 0.55, "spread": 0.028, "spread_move": 0.05,
		"auto": false, "armor_pen": 0.90, "accent": Color(0.50, 0.45, 0.30),
		"model_path": "res://assets/weapons/gun_smg_imi_uzi.gltf"
	},
	{
		"id": "cz75", "name": "CZ75-Auto", "cat": Category.PISTOL, "price": 500,
		"damage": 31.0, "hs_mult": 4.0, "fire_rate": 0.10, "mag": 12, "reserve": 12,
		"reload": 2.5, "speed": 1.0, "recoil_p": 1.4, "recoil_y": 0.6, "spread": 0.022, "spread_move": 0.045,
		"auto": true, "armor_pen": 0.77, "accent": Color(0.35, 0.32, 0.28),
		"model_path": "res://assets/weapons/gun_pistol_cz75_shadow.gltf"
	},

	# === SMGs ===
	{
		"id": "mp5", "name": "MP5-SD", "cat": Category.SMG, "price": 1500,
		"damage": 27.0, "hs_mult": 4.0, "fire_rate": 0.08, "mag": 30, "reserve": 120,
		"reload": 2.3, "speed": 0.98, "recoil_p": 0.7, "recoil_y": 0.3, "spread": 0.015, "spread_move": 0.028,
		"auto": true, "armor_pen": 0.62, "accent": Color(0.30, 0.32, 0.36),
		"model_path": "res://assets/weapons/gun_smg_hk_mp5a3.gltf"
	},
	{
		"id": "mp7", "name": "MP7", "cat": Category.SMG, "price": 1500,
		"damage": 29.0, "hs_mult": 4.0, "fire_rate": 0.075, "mag": 30, "reserve": 120,
		"reload": 2.4, "speed": 0.99, "recoil_p": 0.75, "recoil_y": 0.35, "spread": 0.014, "spread_move": 0.026,
		"auto": true, "armor_pen": 0.62, "accent": Color(0.40, 0.38, 0.32),
		"model_path": "res://assets/weapons/gun_smg_hk_mp7a1.gltf"
	},
	{
		"id": "mp9", "name": "MP9", "cat": Category.SMG, "price": 1250,
		"damage": 26.0, "hs_mult": 4.0, "fire_rate": 0.07, "mag": 30, "reserve": 120,
		"reload": 2.1, "speed": 1.0, "recoil_p": 0.65, "recoil_y": 0.28, "spread": 0.016, "spread_move": 0.03,
		"auto": true, "armor_pen": 0.60, "accent": Color(0.35, 0.40, 0.45),
		"model_path": "res://assets/weapons/gun_smg_bt_mp9.gltf"
	},
	{
		"id": "ump45", "name": "UMP-45", "cat": Category.SMG, "price": 1200,
		"damage": 35.0, "hs_mult": 4.0, "fire_rate": 0.10, "mag": 25, "reserve": 100,
		"reload": 2.5, "speed": 0.97, "recoil_p": 0.95, "recoil_y": 0.4, "spread": 0.018, "spread_move": 0.035,
		"auto": true, "armor_pen": 0.65, "accent": Color(0.42, 0.40, 0.35),
		"model_path": "res://assets/weapons/gun_smg_sig_mpx.gltf"
	},
	{
		"id": "p90", "name": "P90", "cat": Category.SMG, "price": 2350,
		"damage": 26.0, "hs_mult": 4.0, "fire_rate": 0.07, "mag": 50, "reserve": 100,
		"reload": 2.8, "speed": 0.96, "recoil_p": 0.8, "recoil_y": 0.35, "spread": 0.017, "spread_move": 0.032,
		"auto": true, "armor_pen": 0.69, "accent": Color(0.45, 0.42, 0.30),
		"model_path": "res://assets/weapons/gun_bullpup_fn_p90.gltf"
	},
	{
		"id": "mac10", "name": "MAC-10", "cat": Category.SMG, "price": 1050,
		"damage": 29.0, "hs_mult": 4.0, "fire_rate": 0.075, "mag": 30, "reserve": 100,
		"reload": 2.3, "speed": 0.99, "recoil_p": 1.15, "recoil_y": 0.55, "spread": 0.025, "spread_move": 0.048,
		"auto": true, "armor_pen": 0.57, "accent": Color(0.38, 0.36, 0.32),
		"model_path": "res://assets/weapons/gun_smg_imi_uzi.gltf"
	},

	# === SHOTGUNS ===
	{
		"id": "nova", "name": "Nova", "cat": Category.SHOTGUN, "price": 1050,
		"damage": 26.0, "hs_mult": 2.0, "fire_rate": 0.85, "mag": 8, "reserve": 32,
		"reload": 0.6, "speed": 0.94, "recoil_p": 2.5, "recoil_y": 0.6, "spread": 0.06, "spread_move": 0.09,
		"auto": false, "armor_pen": 0.50, "accent": Color(0.50, 0.45, 0.30), "pellets": 9,
		"model_path": "res://assets/weapons/gun_sg_remington_870_tact.gltf"
	},
	{
		"id": "xm1014", "name": "XM1014", "cat": Category.SHOTGUN, "price": 2000,
		"damage": 20.0, "hs_mult": 2.0, "fire_rate": 0.35, "mag": 7, "reserve": 32,
		"reload": 0.55, "speed": 0.93, "recoil_p": 2.2, "recoil_y": 0.5, "spread": 0.055, "spread_move": 0.085,
		"auto": true, "armor_pen": 0.50, "accent": Color(0.40, 0.38, 0.32), "pellets": 6,
		"model_path": "res://assets/weapons/gun_sg_benelli_m4.gltf"
	},
	{
		"id": "mag7", "name": "MAG-7", "cat": Category.SHOTGUN, "price": 1300,
		"damage": 30.0, "hs_mult": 2.0, "fire_rate": 0.75, "mag": 5, "reserve": 32,
		"reload": 2.4, "speed": 0.95, "recoil_p": 2.8, "recoil_y": 0.7, "spread": 0.05, "spread_move": 0.08,
		"auto": false, "armor_pen": 0.75, "accent": Color(0.35, 0.32, 0.28), "pellets": 8,
		"model_path": "res://assets/weapons/gun_sg_keltec_ksg.gltf"
	},

	# === LMGs ===
	{
		"id": "m249", "name": "M249", "cat": Category.LMG, "price": 5200,
		"damage": 32.0, "hs_mult": 4.0, "fire_rate": 0.08, "mag": 100, "reserve": 200,
		"reload": 5.5, "speed": 0.78, "recoil_p": 1.4, "recoil_y": 0.7, "spread": 0.025, "spread_move": 0.06,
		"auto": true, "armor_pen": 0.80, "accent": Color(0.32, 0.35, 0.28),
		"model_path": "res://assets/weapons/gun_lmg_m249_saw.gltf"
	},
	{
		"id": "negev", "name": "Negev", "cat": Category.LMG, "price": 1700,
		"damage": 35.0, "hs_mult": 4.0, "fire_rate": 0.10, "mag": 150, "reserve": 300,
		"reload": 5.8, "speed": 0.76, "recoil_p": 1.6, "recoil_y": 0.85, "spread": 0.03, "spread_move": 0.07,
		"auto": true, "armor_pen": 0.75, "accent": Color(0.42, 0.40, 0.28),
		"model_path": "res://assets/weapons/gun_lmg_m249_saw.gltf"
	},

	# === KNIFE ===
	{
		"id": "knife", "name": "Knife", "cat": Category.KNIFE, "price": 0,
		"damage": 45.0, "hs_mult": 2.0, "fire_rate": 0.55, "mag": 1, "reserve": 0,
		"reload": 0.0, "speed": 1.05, "recoil_p": 0.0, "recoil_y": 0.0, "spread": 0.0, "spread_move": 0.0,
		"auto": false, "armor_pen": 0.85, "accent": Color(0.70, 0.70, 0.75),
		"model_path": "res://assets/imported_models/knife_animated.glb"
	},
]

static func get_weapon(index: int) -> Dictionary:
	if index < 0 or index >= WEAPONS.size():
		return WEAPONS[0]
	return WEAPONS[index]


static func get_by_id(weapon_id: String) -> Dictionary:
	for w in WEAPONS:
		if w["id"] == weapon_id:
			return w
	return WEAPONS[0]


static func get_index_by_id(weapon_id: String) -> int:
	for i in range(WEAPONS.size()):
		if WEAPONS[i]["id"] == weapon_id:
			return i
	return 0


static func get_weapons_by_category(cat: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for w in WEAPONS:
		if int(w["cat"]) == cat:
			result.append(w)
	return result


static func count() -> int:
	return WEAPONS.size()
