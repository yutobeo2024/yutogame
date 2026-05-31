extends Node2D
class_name Sanctuary
## Sanctuary đầy đủ (PRD FR-4.1) — trụ cột lõi của game.
## Vào vùng → hiện gợi ý; bấm [interact] mở menu (game tạm dừng):
##   • Nghỉ      — hồi đầy máu, lưu (checkpoint), HỒI SINH quái thường (Souls-style, FR-4.2)
##   • Thanh tẩy — tốn Ichor để GIẢM Huyết Nhiễm (nghi thức, FR-3.2) → màn đỏ lùi ngay
##   • Nâng cấp  — tốn Ichor để +máu tối đa (FR-5.1), lưu vào save
##   • Rời đi
## Sprite dựng từ texture trong _ready (neo chân) để khỏi phụ thuộc kích thước ảnh.

const TEX := "res://assets/sprites/environment/sanctuary_cut.png"
const TARGET_H := 110.0

## Art riêng theo ải (Ải 2 dùng tháp canh tuyết). Default = Ải 1.
@export var sprite_tex_path: String = TEX
@export var sanctuary_id: StringName = &"sanctuary_lang"
@export var purify_cost: int = 30
@export var purify_amount: float = 25.0
@export var upgrade_cost: int = 50
@export var vitality_gain: float = 20.0

@onready var sprite: Sprite2D = $Sprite
@onready var area: Area2D = $Area
@onready var prompt: Label = $Prompt
@onready var menu: CanvasLayer = $Menu
@onready var title: Label = $Menu/Panel/VBox/Title
@onready var info: Label = $Menu/Panel/VBox/Info
@onready var btn_rest: Button = $Menu/Panel/VBox/Rest
@onready var btn_purify: Button = $Menu/Panel/VBox/Purify
@onready var btn_upgrade: Button = $Menu/Panel/VBox/Upgrade
@onready var btn_leave: Button = $Menu/Panel/VBox/Leave

var _player: Node = null
var _in_range := false
var _open := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS      # nhận input cả khi game tạm dừng
	_setup_sprite()
	prompt.visible = false
	menu.visible = false
	title.text = tr("SANCT_TITLE")
	area.body_entered.connect(_on_enter)
	area.body_exited.connect(_on_exit)
	btn_rest.pressed.connect(_on_rest)
	btn_purify.pressed.connect(_on_purify)
	btn_upgrade.pressed.connect(_on_upgrade)
	btn_leave.pressed.connect(_close)

func _setup_sprite() -> void:
	var tex := load(sprite_tex_path) as Texture2D
	if tex == null:
		return
	var scl := TARGET_H / tex.get_height()
	sprite.texture = tex
	sprite.scale = Vector2(scl, scl)
	# Neo đáy-giữa của ảnh vào gốc node (điểm chân).
	sprite.position = Vector2(-tex.get_width() * scl * 0.5, -tex.get_height() * scl)

# ---------------------------------------------------------------- vùng tương tác
func _on_enter(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	_player = body
	_in_range = true
	prompt.text = tr("SANCT_PROMPT")
	prompt.visible = true
	# Đặt điểm hồi sinh + auto-save khi tới Sanctuary.
	GameManager.set_checkpoint(global_position, String(sanctuary_id))

func _on_exit(body: Node) -> void:
	if body != _player:
		return
	_in_range = false
	prompt.visible = false
	if _open:
		_close()

func _unhandled_input(event: InputEvent) -> void:
	if _open:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact"):
			_close()
			get_viewport().set_input_as_handled()
	elif _in_range and event.is_action_pressed("interact"):
		_open_menu()
		get_viewport().set_input_as_handled()

# ---------------------------------------------------------------- menu
func _open_menu() -> void:
	_open = true
	prompt.visible = false
	menu.visible = true
	get_tree().paused = true
	_refresh()
	btn_rest.grab_focus()

func _close() -> void:
	_open = false
	menu.visible = false
	get_tree().paused = false
	if _in_range:
		prompt.visible = true

func _refresh() -> void:
	var ichor := int(SaveManager.current.get("ichor", 0))
	var corr := CorruptionManager.get_value()
	info.text = "%s: %d" % [tr("HUD_ICHOR"), ichor]
	btn_rest.text = tr("SANCT_REST")
	btn_purify.text = "%s  (-%d, -%d%%)" % [tr("SANCT_PURIFY"), purify_cost, int(purify_amount)]
	btn_upgrade.text = "%s  (-%d, +%d HP)" % [tr("SANCT_UPGRADE"), upgrade_cost, int(vitality_gain)]
	btn_leave.text = tr("SANCT_LEAVE")
	btn_purify.disabled = ichor < purify_cost or corr <= 0.0
	btn_upgrade.disabled = ichor < upgrade_cost

# ---------------------------------------------------------------- hành động
func _on_rest() -> void:
	if is_instance_valid(_player) and _player.has_method("full_heal"):
		_player.full_heal()
	# Hồi sinh quái thường (trừ boss).
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.is_in_group("boss"):
			continue
		if e.has_method("reset_to_spawn"):
			e.reset_to_spawn()
	GameManager.set_checkpoint(global_position, String(sanctuary_id))
	SaveManager.autosave()
	_close()

func _on_purify() -> void:
	var ichor := int(SaveManager.current.get("ichor", 0))
	if ichor < purify_cost or CorruptionManager.get_value() <= 0.0:
		return
	SaveManager.current["ichor"] = ichor - purify_cost
	CorruptionManager.reduce(purify_amount)
	SaveManager.autosave()
	_refresh()

func _on_upgrade() -> void:
	var ichor := int(SaveManager.current.get("ichor", 0))
	if ichor < upgrade_cost:
		return
	SaveManager.current["ichor"] = ichor - upgrade_cost
	var new_mx := float(SaveManager.current.get("max_health", 100.0)) + vitality_gain
	SaveManager.current["max_health"] = new_mx
	if is_instance_valid(_player) and _player.has_method("apply_vitality"):
		_player.apply_vitality(vitality_gain)
	SaveManager.autosave()
	_refresh()
