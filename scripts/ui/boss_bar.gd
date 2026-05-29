extends CanvasLayer
class_name BossBar
## Thanh máu boss (PRD FR-7.1 mở rộng): ẩn cho tới khi vào trận, hiện tên + máu lớn
## dưới đáy màn hình. Đổi màu đỏ đậm khi boss sang pha 2. Tên lấy qua localization key.
##
## Tự tìm boss trong nhóm "boss" (giống cách HUD nối player) và nối tín hiệu — không
## cần level wire thủ công. Hỗ trợ nhiều boss xuất hiện lần lượt.

@onready var root: Control = $Root
@onready var name_label: Label = $Root/VBox/NameLabel
@onready var bar: ProgressBar = $Root/VBox/Bar

var _boss: Node = null

func _ready() -> void:
	root.visible = false
	_try_connect.call_deferred()

func _process(_delta: float) -> void:
	# Boss có thể spawn sau HUD; rà cho tới khi nối được.
	if _boss == null or not is_instance_valid(_boss):
		_try_connect()

func _try_connect() -> void:
	var b := get_tree().get_first_node_in_group("boss")
	if b == null or b == _boss:
		return
	_boss = b
	if b.has_signal("engaged"):
		b.engaged.connect(_on_engaged)
	if b.has_signal("life_changed"):
		b.life_changed.connect(_on_life_changed)
	if b.has_signal("phase_changed"):
		b.phase_changed.connect(_on_phase_changed)
	if b.has_signal("defeated"):
		b.defeated.connect(_on_defeated)
	if b.has_signal("disengaged"):
		b.disengaged.connect(_hide)

func _on_engaged(display_key: String) -> void:
	name_label.text = tr(display_key)
	root.visible = true

func _on_life_changed(current: float, maximum: float) -> void:
	bar.max_value = maximum
	bar.value = current

func _on_phase_changed(phase: int) -> void:
	bar.modulate = Color(0.7, 0.12, 0.14) if phase < 2 else Color(1.0, 0.15, 0.2)

func _on_defeated() -> void:
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(root, "modulate:a", 0.0, 0.6)
	tw.tween_callback(_hide)

func _hide() -> void:
	root.visible = false
	root.modulate.a = 1.0
