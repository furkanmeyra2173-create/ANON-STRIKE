# ANON STRIKE — Godot 4 Mobile FPS (Tam Düzenlenmiş Paket v6)

## Yapılan Tip ve Derleme Düzeltmeleri (`scripts/main.gd`)
- `ping_val`: `var ping_val: int = int(server_ctrl.estimate_ping(settings.server_region))`
- `col_wall_stripe`: `var col_wall_stripe: Color = MAP_CATALOG[m_idx]["accent"] as Color`
- `m_name` (her iki satır): `var m_name: String = str(MAP_CATALOG[clampi(settings.selected_map_index, 0, MAP_CATALOG.size() - 1)]["name"])`

## Dahil Olan Sistemler
- Takım seçimi (Vanguard / Shadow), lobi modları (Training, 5v5 Clash, Deathmatch, 2v2 Wingman), 5 harita seçimi, envanter/mağaza/profil/görevler/battle pass/oda & sosyal modalları.
- Grafik, FPS sınırı, hava durumu, donanım otomatik algılama, kontrol/jiroskop/oto-ateş/solak HUD ve `user://anon_strike_settings_v6.cfg` kaydı.
- Silahlar (AK-47, SMG, AWP, DEAGLE, KNIFE), bombalar (HE, SMOKE, FLASH), prosedürel sesler (`SoundFX`) ve sunucu doğrulama yardımcısı (`server/dedicated_server_stub.gd`).
