extends Node
## SettingsManager — cài đặt người chơi (PRD FR-7.3/7.4): âm lượng tổng + ngôn ngữ.
## Lưu/đọc user://settings.cfg, áp dụng ngay khi khởi động để giữ xuyên suốt phiên chơi.

const PATH := "user://settings.cfg"

var master_volume: float = 1.0     ## tuyến tính 0..1
var locale: String = "vi"          ## "en" | "vi"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	apply_all()

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		master_volume = clampf(float(cfg.get_value("audio", "master", 1.0)), 0.0, 1.0)
		locale = String(cfg.get_value("locale", "code", "vi"))

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("locale", "code", locale)
	cfg.save(PATH)

func apply_all() -> void:
	_apply_volume()
	_apply_locale()

func set_master_volume(v: float) -> void:
	master_volume = clampf(v, 0.0, 1.0)
	_apply_volume()
	save_settings()

func set_locale(code: String) -> void:
	locale = code
	_apply_locale()
	save_settings()

func _apply_volume() -> void:
	var bus := AudioServer.get_bus_index("Master")
	# Câm hẳn khi =0; còn lại đổi tuyến tính → dB.
	AudioServer.set_bus_mute(bus, master_volume <= 0.001)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(master_volume, 0.0001)))

func _apply_locale() -> void:
	TranslationServer.set_locale(locale)
