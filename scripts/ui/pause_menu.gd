extends CanvasLayer
class_name PauseMenu
## Menu tạm dừng (Esc): Tiếp tục / Lưu (slot 1) / Về Menu chính / Thoát.
## Lưu thủ công ghi cả vị trí hiện tại. Không mở nếu game đang bị dừng bởi thứ khác
## (vd menu Sanctuary) để tránh xung đột.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const MANUAL_SLOT := 1

@onready var panel: Control = $Panel
@onready var title: Label = $Panel/VBox/Title
@onready var btn_resume: Button = $Panel/VBox/Resume
@onready var btn_save: Button = $Panel/VBox/Save
@onready var btn_settings: Button = $Panel/VBox/Settings
@onready var btn_guide: Button = $Panel/VBox/Guide
@onready var btn_title: Button = $Panel/VBox/ToTitle
@onready var btn_quit: Button = $Panel/VBox/Quit
@onready var status: Label = $Panel/VBox/Status

var _open := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false
	title.text = tr("PAUSE_TITLE")
	btn_resume.text = tr("MENU_RESUME")
	btn_save.text = tr("MENU_SAVE")
	btn_settings.text = tr("MENU_SETTINGS")
	btn_guide.text = tr("MENU_GUIDE")
	btn_title.text = tr("MENU_TITLE_RETURN")
	btn_quit.text = tr("MENU_QUIT")
	status.text = ""
	btn_resume.pressed.connect(_close)
	btn_save.pressed.connect(_on_save)
	btn_settings.pressed.connect(_open_settings)
	btn_guide.pressed.connect(_open_guide)
	btn_title.pressed.connect(_on_title)
	btn_quit.pressed.connect(func(): get_tree().quit())

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _open:
		_close()
		get_viewport().set_input_as_handled()
	elif not get_tree().paused:
		_open_menu()
		get_viewport().set_input_as_handled()

func _open_menu() -> void:
	_open = true
	status.text = ""
	panel.visible = true
	get_tree().paused = true
	btn_resume.grab_focus()

func _close() -> void:
	_open = false
	panel.visible = false
	get_tree().paused = false

func _on_save() -> void:
	# Ghi cả vị trí hiện tại vào slot thủ công.
	var p := get_tree().get_first_node_in_group("player")
	if p is Node2D:
		SaveManager.current["player_position"] = {"x": p.global_position.x, "y": p.global_position.y}
	SaveManager.save_game(MANUAL_SLOT)
	status.text = "%s %d" % [tr("MENU_SAVED"), MANUAL_SLOT]

func _open_settings() -> void:
	var panel := preload("res://scenes/ui/settings_panel.tscn").instantiate()
	add_child(panel)
	panel.closed.connect(func():
		# Ngôn ngữ có thể đã đổi → dịch lại nhãn pause menu.
		title.text = tr("PAUSE_TITLE")
		btn_resume.text = tr("MENU_RESUME")
		btn_save.text = tr("MENU_SAVE")
		btn_settings.text = tr("MENU_SETTINGS")
		btn_title.text = tr("MENU_TITLE_RETURN")
		btn_quit.text = tr("MENU_QUIT")
		btn_resume.grab_focus())

func _open_guide() -> void:
	# Đóng pause menu rồi mở bảng hướng dẫn (tutorial overlay tự pause game lại).
	_close()
	var tut := get_tree().get_first_node_in_group("tutorial_overlay")
	if tut and tut.has_method("open"):
		tut.open()

func _on_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU)
