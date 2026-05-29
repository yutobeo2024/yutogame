extends Node
## Smoke test: SettingsManager (âm lượng + đổi ngôn ngữ) + dịch thuật hoạt động.

func _ready() -> void:
	SettingsManager.set_master_volume(0.5)
	SettingsManager.set_locale("en")
	var bus := AudioServer.get_bus_index("Master")
	var vol_db := AudioServer.get_bus_volume_db(bus)
	var en_text := tr("MENU_NEW")
	SettingsManager.set_locale("vi")
	var vi_text := tr("MENU_NEW")
	# nạp lại từ file đã lưu
	SettingsManager.master_volume = 0.0
	SettingsManager.load_settings()
	print("[TEST] master_volume reloaded=", SettingsManager.master_volume, " (expect 0.5)")
	print("[TEST] locale reloaded=", SettingsManager.locale, " (expect vi)")
	print("[TEST] master bus dB=", vol_db, " (expect ~ -6, not 0)")
	print("[TEST] EN MENU_NEW=", en_text, " | VI MENU_NEW=", vi_text)
	var ok := absf(SettingsManager.master_volume - 0.5) < 0.01 \
		and SettingsManager.locale == "vi" \
		and vol_db < -1.0 \
		and en_text == "New Game" and vi_text == "Chơi Mới"
	print("[TEST] RESULT = ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
