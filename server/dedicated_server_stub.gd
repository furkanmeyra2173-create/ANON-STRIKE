extends Node
class_name DedicatedServerController

var regions: Dictionary = {
	"EU-CENTRAL": 28,
	"TR-ISTANBUL": 16,
	"US-EAST": 84,
	"ASIA-SINGAPORE": 132
}


func estimate_ping(region: String) -> int:
	var base_ms: int = int(regions.get(region, 35))
	return maxi(8, base_ms + randi_range(-4, 7))


func validate_room_entry(password_required: String, provided_password: String, current_count: int, max_count: int) -> Dictionary:
	if current_count >= max_count:
		return {"ok": false, "reason": "ODA DOLU"}
	if password_required != "" and password_required != provided_password:
		return {"ok": false, "reason": "HATALI ODA ŞİFRESİ"}
	return {"ok": true, "reason": "BAĞLANTI ONAYLANDI"}


func verify_match_result(kills: int, deaths: int, damage_dealt: int, shots_hit: int, shots_fired: int) -> Dictionary:
	var valid: bool = kills >= 0 and deaths >= 0 and damage_dealt >= 0 and shots_hit <= maxi(shots_fired, shots_hit)
	var suspicious: bool = shots_fired > 15 and (float(shots_hit) / float(maxi(1, shots_fired))) > 0.96
	return {
		"valid": valid,
		"suspicious_movement_or_aim": suspicious,
		"verified_xp": maxi(25, kills * 45 + int(damage_dealt * 0.1))
	}
