extends CanvasLayer
class_name SettingsPanel
## Bảng cài đặt overlay (FR-7.3/7.4): âm lượng tổng + ngôn ngữ EN/VI.
## Dùng chung cho Menu chính và Menu tạm dừng. Tự lưu khi đổi (qua SettingsManager).

signal closed

@onready var title: Label = $Panel/VBox/Title
@onready var vol_label: Label = $Panel/VBox/VolRow/VolLabel
@onready var slider: HSlider = $Panel/VBox/VolRow/Slider
@onready var lang_label: Label = $Panel/VBox/LangRow/LangLabel
@onready var btn_en: Button = $Panel/VBox/LangRow/EN
@onready var btn_vi: Button = $Panel/VBox/LangRow/VI
@onready var btn_back: Button = $Panel/VBox/Back

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = round(SettingsManager.master_volume * 100.0)
	slider.value_changed.connect(func(v): SettingsManager.set_master_volume(v / 100.0))
	btn_en.pressed.connect(_set_lang.bind("en"))
	btn_vi.pressed.connect(_set_lang.bind("vi"))
	btn_back.pressed.connect(func(): closed.emit(); queue_free())
	_retranslate()
	btn_back.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		closed.emit()
		queue_free()
		get_viewport().set_input_as_handled()

func _set_lang(code: String) -> void:
	SettingsManager.set_locale(code)
	_retranslate()

func _retranslate() -> void:
	title.text = tr("MENU_SETTINGS")
	vol_label.text = tr("SET_VOLUME")
	lang_label.text = tr("SET_LANGUAGE")
	btn_back.text = tr("MENU_BACK")
	btn_en.text = "English"
	btn_vi.text = "Tiếng Việt"
	btn_en.disabled = SettingsManager.locale == "en"
	btn_vi.disabled = SettingsManager.locale == "vi"
