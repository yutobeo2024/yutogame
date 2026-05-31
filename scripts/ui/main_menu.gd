extends Control
class_name MainMenu
## Dead Cells-inspired main menu: full-screen atmospheric BG + title top-left + menu
## options left-aligned + gothic font. PRD FR-7.2 / FR-7.4 (localization).

const LEVEL := "res://scenes/levels/lang_bien_ai.tscn"
const BG_PATH := "res://assets/sprites/ui/menu_bg.png"
const TITLE_PATH := "res://assets/sprites/ui/menu_title.png"
const FONT_TITLE := "res://assets/fonts/title.ttf"      # gothic blackletter (UnifrakturMaguntia)
const FONT_BODY  := "res://assets/fonts/body.ttf"       # serif (IM Fell English)

@onready var bg_image: TextureRect = $BgImage
@onready var title_image: TextureRect = $LeftMargin/LeftStack/TitleImage
@onready var title: Label = $LeftMargin/LeftStack/Title
@onready var subtitle: Label = $LeftMargin/LeftStack/Subtitle
@onready var banner_label: Label = $LeftMargin/LeftStack/UpdateBanner/BannerLabel
@onready var btn_continue: Button = $LeftMargin/LeftStack/Menu/Continue
@onready var btn_new: Button = $LeftMargin/LeftStack/Menu/NewGame
@onready var btn_load: Button = $LeftMargin/LeftStack/Menu/Load
@onready var btn_settings: Button = $LeftMargin/LeftStack/Menu/Settings
@onready var btn_quit: Button = $LeftMargin/LeftStack/Menu/Quit
@onready var load_panel: Panel = $LoadPanel
@onready var slot1: Button = $LoadPanel/VBox/Slot1
@onready var slot2: Button = $LoadPanel/VBox/Slot2
@onready var slot3: Button = $LoadPanel/VBox/Slot3
@onready var back_btn: Button = $LoadPanel/VBox/Back
@onready var version_label: Label = $VersionLabel
@onready var hint_label: Label = $HintLabel

var _buttons: Array[Button] = []
var _focused_idx := 0

func _ready() -> void:
	get_tree().paused = false
	load_panel.visible = false
	AudioManager.play_music_path("res://assets/audio/music/menu.ogg", -8.0)
	# Background art — load nếu có, không thì fallback ColorRect đen.
	if FileAccess.file_exists(BG_PATH):
		bg_image.texture = load(BG_PATH)
	# Title logo image — ưu tiên hơn text Label nếu có file.
	if FileAccess.file_exists(TITLE_PATH):
		title_image.texture = load(TITLE_PATH)
		title_image.visible = true
		title.visible = false
		subtitle.visible = false
	else:
		title_image.visible = false
		title.visible = true
		subtitle.visible = true
	# Font gothic — load nếu có.
	_apply_fonts()
	btn_continue.disabled = not SaveManager.has_save(SaveManager.AUTOSAVE_SLOT)
	_buttons = [btn_continue, btn_new, btn_load, btn_settings, btn_quit]
	_apply_texts()

	btn_continue.pressed.connect(_on_continue)
	btn_new.pressed.connect(_on_new)
	btn_load.pressed.connect(_open_load)
	btn_settings.pressed.connect(_open_settings)
	btn_quit.pressed.connect(func(): get_tree().quit())
	back_btn.pressed.connect(func(): _show_load(false))
	# Mỗi button khi focus → update arrow indicator + animate
	for i in _buttons.size():
		var b := _buttons[i]
		b.focus_entered.connect(_on_focus_changed.bind(i))
		b.mouse_entered.connect(b.grab_focus)
	for i in 3:
		var slot := i + 1
		[slot1, slot2, slot3][i].disabled = not SaveManager.has_save(slot)
		[slot1, slot2, slot3][i].pressed.connect(_on_load_slot.bind(slot))

	(btn_continue if not btn_continue.disabled else btn_new).grab_focus()

func _apply_fonts() -> void:
	# Title + subtitle dùng font gothic. Body buttons dùng font serif.
	if FileAccess.file_exists(FONT_TITLE):
		var ft := load(FONT_TITLE) as Font
		title.add_theme_font_override("font", ft)
		subtitle.add_theme_font_override("font", ft)
	if FileAccess.file_exists(FONT_BODY):
		var fb := load(FONT_BODY) as Font
		for b in [btn_continue, btn_new, btn_load, btn_settings, btn_quit, back_btn,
				  slot1, slot2, slot3, banner_label, hint_label, version_label]:
			if b:
				b.add_theme_font_override("font", fb)

## Chỉ cập nhật nhãn (gọi lại được sau khi đổi ngôn ngữ, không nối lại tín hiệu).
func _apply_texts() -> void:
	title.text = tr("GAME_TITLE")            # "Màn Huyết"
	subtitle.text = "CRIMSON VEIL"
	banner_label.text = tr("MENU_BANNER")
	# Indicator ▸ chỉ hiện trên button focused; mặc định leading spaces giữ căn đều.
	_set_button_text(btn_continue, tr("MENU_CONTINUE"))
	_set_button_text(btn_new,      tr("MENU_NEW"))
	_set_button_text(btn_load,     tr("MENU_LOAD"))
	_set_button_text(btn_settings, tr("MENU_SETTINGS"))
	_set_button_text(btn_quit,     tr("MENU_QUIT"))
	back_btn.text = tr("MENU_BACK")
	for i in 3:
		[slot1, slot2, slot3][i].text = _slot_label(i + 1)
	hint_label.text = tr("MENU_HINT")

func _set_button_text(b: Button, txt: String) -> void:
	b.set_meta("base_text", txt)
	b.text = "  " + txt    # 2 space lead — sẽ thay bằng "▸ " khi focused

func _on_focus_changed(idx: int) -> void:
	_focused_idx = idx
	for i in _buttons.size():
		var b := _buttons[i]
		var base: String = b.get_meta("base_text", b.text.strip_edges())
		b.text = ("▸ " + base) if i == idx else "  " + base

func _slot_label(slot: int) -> String:
	var s := "%s %d" % [tr("MENU_SLOT"), slot]
	return s if SaveManager.has_save(slot) else "%s — %s" % [s, tr("MENU_EMPTY")]

func _open_load() -> void:
	_show_load(true)

func _show_load(on: bool) -> void:
	load_panel.visible = on
	if on:
		slot1.grab_focus()
	else:
		btn_load.grab_focus()

func _open_settings() -> void:
	var panel := preload("res://scenes/ui/settings_panel.tscn").instantiate()
	add_child(panel)
	panel.closed.connect(_on_settings_closed)

func _on_settings_closed() -> void:
	_apply_texts()                 # ngôn ngữ có thể đã đổi → dịch lại nhãn
	btn_settings.grab_focus()

func _enter_level() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(LEVEL)

func _on_new() -> void:
	SaveManager.new_game()
	_enter_level()

func _on_continue() -> void:
	if SaveManager.has_save(SaveManager.AUTOSAVE_SLOT):
		SaveManager.load_game(SaveManager.AUTOSAVE_SLOT)
	_enter_level()

func _on_load_slot(slot: int) -> void:
	if SaveManager.has_save(slot):
		SaveManager.load_game(slot)
		_enter_level()
