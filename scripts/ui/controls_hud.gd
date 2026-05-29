extends CanvasLayer
class_name ControlsHUD
## Dải nút bấm dưới đáy màn hình (Dead Cells-style).
## Hiện 4 slot skill chính (F/Q/E/R) + icon mobility (Shift/Ctrl/Space) + mouse hint.
## Mỗi slot gồm icon kỹ năng + nhãn phím + cooldown overlay (lerp alpha).

const SLOT_KEYS := ["F", "Q", "E", "R"]
const SLOT_ACTIONS := ["lifesteal", "throw", "crossbow", "blood_burst"]
const SLOT_ICON_PATHS := [
	"res://assets/sprites/ui/icon_lifesteal.png",
	"res://assets/sprites/ui/icon_throw.png",
	"res://assets/sprites/ui/icon_crossbow.png",
	"res://assets/sprites/ui/icon_blood_burst.png",
]

@onready var slots_root: HBoxContainer = $Margin/Row/Slots
@onready var mobility_root: HBoxContainer = $Margin/Row/Mobility
@onready var mouse_root: HBoxContainer = $Margin/Row/Mouse

var _slot_nodes: Array = []         ## [{ panel, icon, key_label, cd_overlay }]
var _player: Node = null

func _ready() -> void:
	_build_slots()
	_build_mobility()
	_build_mouse_combat()
	_connect_player.call_deferred()

func _build_slots() -> void:
	for i in SLOT_KEYS.size():
		var panel := _make_slot(SLOT_KEYS[i], SLOT_ICON_PATHS[i] if i < SLOT_ICON_PATHS.size() else "")
		slots_root.add_child(panel)
		_slot_nodes.append(panel.get_meta("parts"))

func _build_mobility() -> void:
	# Shift = dash, Ctrl = roll, Space = jump, Hold Space (in air) = Glide.
	mobility_root.add_child(_make_slot("⇧", ""))  # Shift = dash
	mobility_root.add_child(_make_slot("Ctrl", ""))
	mobility_root.add_child(_make_slot("␣", ""))   # Space = jump
	mobility_root.add_child(_make_slot("␣⇩", ""))  # Hold Space = Glide

func _build_mouse_combat() -> void:
	mouse_root.add_child(_make_slot("LMB", ""))   # light attack
	mouse_root.add_child(_make_slot("RMB", ""))   # heavy attack
	mouse_root.add_child(_make_slot("MMB", ""))   # parry

func _make_slot(key_text: String, icon_path: String) -> Control:
	# Panel nhỏ gọn với border + icon + key label dưới.
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(26, 26)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.06, 0.10, 0.85)
	bg.border_width_left = 1
	bg.border_width_right = 1
	bg.border_width_top = 1
	bg.border_width_bottom = 1
	bg.border_color = Color(0.55, 0.18, 0.22, 0.9)
	bg.corner_radius_top_left = 3
	bg.corner_radius_top_right = 3
	bg.corner_radius_bottom_left = 3
	bg.corner_radius_bottom_right = 3
	panel.add_theme_stylebox_override("panel", bg)

	var stack := MarginContainer.new()
	stack.add_theme_constant_override("margin_left", 2)
	stack.add_theme_constant_override("margin_right", 2)
	stack.add_theme_constant_override("margin_top", 2)
	stack.add_theme_constant_override("margin_bottom", 2)
	panel.add_child(stack)

	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.modulate = Color(0.92, 0.88, 0.85)
	if icon_path != "" and FileAccess.file_exists(icon_path):
		icon.texture = load(icon_path)
	stack.add_child(icon)

	# Cooldown overlay — phủ đen mờ từ dưới lên khi cooldown
	var cd_overlay := ColorRect.new()
	cd_overlay.color = Color(0, 0, 0, 0)
	cd_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cd_overlay.anchor_left = 0
	cd_overlay.anchor_top = 0
	cd_overlay.anchor_right = 1
	cd_overlay.anchor_bottom = 1
	panel.add_child(cd_overlay)

	# Key label TRÊN panel (để chữ phím ở trên, icon dưới — đỡ che người chơi).
	var key_lbl := Label.new()
	key_lbl.text = key_text
	key_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key_lbl.add_theme_font_size_override("font_size", 8)
	key_lbl.add_theme_color_override("font_color", Color(0.88, 0.82, 0.78))
	key_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	key_lbl.add_theme_constant_override("outline_size", 2)
	# Wrap label + panel in VBox — label TRÊN, icon DƯỚI.
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	box.add_child(key_lbl)
	box.add_child(panel)

	# Lưu refs để cập nhật cooldown sau
	box.set_meta("parts", {"icon": icon, "key_label": key_lbl, "cd_overlay": cd_overlay})
	return box

func _connect_player() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	_player = players[0]

func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	# Cập nhật cooldown overlay cho 4 slot dựa trên cooldown timers của player
	_update_cd(0, _player.get("_lifesteal_cd"), _player.get("lifesteal_cooldown"))
	_update_cd(1, _player.get("_ranged_cd"), _player.get("ranged_weapon").ranged_cooldown if _player.get("ranged_weapon") else 0.4)
	_update_cd(2, _player.get("_ranged2_cd"), _player.get("ranged_weapon_2").ranged_cooldown if _player.get("ranged_weapon_2") else 0.95)
	_update_cd(3, _player.get("_burst_cd"), _player.get("burst_cooldown"))

func _update_cd(slot_idx: int, t: Variant, max_t: Variant) -> void:
	if slot_idx >= _slot_nodes.size():
		return
	var parts: Dictionary = _slot_nodes[slot_idx]
	var overlay: ColorRect = parts["cd_overlay"]
	var icon: TextureRect = parts["icon"]
	if t == null or max_t == null or float(max_t) <= 0.0:
		overlay.color.a = 0.0
		icon.modulate = Color(0.92, 0.88, 0.85)
		return
	var pct: float = clampf(float(t) / float(max_t), 0.0, 1.0)
	overlay.color = Color(0, 0, 0, 0.55 * pct)
	# Icon mờ khi cooldown, sáng khi sẵn sàng
	icon.modulate = Color(0.92, 0.88, 0.85) if pct <= 0.0 else Color(0.55, 0.5, 0.48)
