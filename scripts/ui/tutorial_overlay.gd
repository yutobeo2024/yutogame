extends CanvasLayer
class_name TutorialOverlay
## Bảng hướng dẫn điều khiển cho người mới — hiện khi vào game lần đầu mỗi phiên.
## Nhấn phím bất kỳ (hoặc click) để đóng. Mở lại bằng phím H bất cứ lúc nào.

const SHOW_KEY := KEY_H            ## phím mở lại bảng hướng dẫn

# Nhóm điều khiển: [tiêu đề nhóm, [[phím, mô tả], ...]]
const GROUPS := [
	["DI CHUYỂN", [
		["A / D", "Đi trái / phải"],
		["Space", "Nhảy (nhấn 2 lần = nhảy đôi)"],
		["Giữ Space (khi rơi)", "Lượn trên không (cape)"],
		["Shift", "Lướt máu (dash, có i-frame)"],
		["Ctrl", "Lăn né (roll)"],
	]],
	["TẤN CÔNG", [
		["Chuột Trái (LMB)", "Chém nhẹ (combo 3 đòn)"],
		["Chuột Phải (RMB)", "Chém nặng (combo 3 đòn)"],
		["Chuột Giữa (MMB)", "Đỡ đòn / Parry"],
	]],
	["KỸ NĂNG", [
		["F", "Hút máu (lifesteal)"],
		["Q", "Ném phi tiêu"],
		["E", "Bắn nỏ"],
		["R", "Đòn hắc ám (Blood Burst)"],
	]],
	["COMBO NÂNG CAO", [
		["LMB → Q", "Chém + Ném dao (Slash & Toss)"],
		["LMB → Q → Q", "Ném dao đôi (Double Toss)"],
		["Shift → LMB", "Dash chém (Dash Slash)"],
		["Shift → RMB", "Dash đâm (Dash Pierce)"],
	]],
	["NĂNG LỰC ĐẶC BIỆT", [
		["V", "Hóa dơi (bất tử ngắn)"],
		["G", "Móc đu (grapple)"],
		["T", "Tương tác (NPC / cửa / sanctuary)"],
		["Y", "Cực kỹ (Cây Nộ)"],
	]],
]

var _root: Control = null

func _ready() -> void:
	layer = 21                      # trên pause menu (layer 20)
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("tutorial_overlay")
	_build()
	_show_panel(false)              # KHÔNG auto-hiện — mở từ pause menu (nút Hướng Dẫn) hoặc phím H

## Mở bảng hướng dẫn (gọi từ pause menu).
func open() -> void:
	_show_panel(true)

func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	# Nền tối mờ phủ toàn màn.
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.01, 0.02, 0.86)
	_root.add_child(dim)

	# Khung giữa màn hình.
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.04, 0.06, 0.96)
	bg.set_border_width_all(2)
	bg.border_color = Color(0.55, 0.16, 0.2, 1.0)
	bg.set_corner_radius_all(6)
	bg.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", bg)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	# Tiêu đề.
	var title := Label.new()
	title.text = "ĐIỀU KHIỂN — YUTO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.95, 0.2, 0.24))
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 4)
	vbox.add_child(title)

	# Lưới 2 cột chứa các nhóm.
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 36)
	vbox.add_child(grid)

	var col_a := VBoxContainer.new()
	col_a.add_theme_constant_override("separation", 12)
	var col_b := VBoxContainer.new()
	col_b.add_theme_constant_override("separation", 12)
	grid.add_child(col_a)
	grid.add_child(col_b)

	for i in GROUPS.size():
		var target: VBoxContainer = col_a if i < 3 else col_b
		target.add_child(_make_group(GROUPS[i][0], GROUPS[i][1]))

	# Dòng nhắc dưới cùng.
	var hint := Label.new()
	hint.text = "[ Nhấn phím bất kỳ để bắt đầu  ·  H để mở lại bảng này ]"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.85, 0.78, 0.72, 0.9))
	vbox.add_child(hint)

func _make_group(header: String, rows: Array) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)

	var h := Label.new()
	h.text = header
	h.add_theme_font_size_override("font_size", 15)
	h.add_theme_color_override("font_color", Color(0.95, 0.65, 0.45))
	box.add_child(h)

	for r in rows:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		var key := Label.new()
		key.text = r[0]
		key.custom_minimum_size = Vector2(170, 0)
		key.add_theme_font_size_override("font_size", 13)
		key.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82))
		var desc := Label.new()
		desc.text = r[1]
		desc.add_theme_font_size_override("font_size", 13)
		desc.add_theme_color_override("font_color", Color(0.7, 0.66, 0.62))
		line.add_child(key)
		line.add_child(desc)
		box.add_child(line)

	return box

func _show_panel(on: bool) -> void:
	_root.visible = on
	get_tree().paused = on          # tạm dừng game khi xem hướng dẫn

func _unhandled_input(event: InputEvent) -> void:
	if _root.visible:
		# Đang mở → bất kỳ key/click nào (đã nhấn) → đóng.
		if (event is InputEventKey and event.pressed) \
				or (event is InputEventMouseButton and event.pressed):
			_show_panel(false)
			get_viewport().set_input_as_handled()
	else:
		# Đang đóng → H để mở lại.
		if event is InputEventKey and event.pressed and event.keycode == SHOW_KEY:
			_show_panel(true)
			get_viewport().set_input_as_handled()
