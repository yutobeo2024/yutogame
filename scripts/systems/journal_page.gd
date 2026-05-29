extends Area2D
class_name JournalPage
## Trang nhật ký thu thập (FR-6.2). Nhặt → lưu vào save, hiện toast, biến mất.
## Đã nhặt (cùng save) thì không spawn lại. Là đầu vào cho ending bí mật (FR-6.3).

@export var page_id: String = "lang_1"
@export var title_key: String = "JOURNAL_LANG_1_TITLE"
@export var body_key: String = "JOURNAL_LANG_1_BODY"
@export var total_in_chapter: int = 3        ## tổng trang của ải, cho thanh tiến độ toast

@onready var visual: Node2D = $Visual
@onready var glow: Polygon2D = $Visual/Glow

var _t := 0.0
var _base_y := 0.0
var _taken := false

func _ready() -> void:
	add_to_group("journal_page")
	_base_y = visual.position.y
	body_entered.connect(_on_body_entered)
	if SaveManager.current.get("journals", []).has(page_id):
		queue_free()                          # đã nhặt ở lần chơi trước

func _process(delta: float) -> void:
	_t += delta
	visual.position.y = _base_y + sin(_t * 2.0) * 3.0
	glow.modulate.a = 0.28 + 0.24 * (0.5 + 0.5 * sin(_t * 3.0))

func _on_body_entered(body: Node) -> void:
	if _taken or not body.is_in_group("player"):
		return
	var journals: Array = SaveManager.current.get("journals", [])
	if journals.has(page_id):
		return
	_taken = true
	journals.append(page_id)
	SaveManager.autosave()
	var toast := get_tree().get_first_node_in_group("journal_toast")
	if toast and toast.has_method("show_page"):
		toast.show_page(title_key, body_key, journals.size(), total_in_chapter)
	set_deferred("monitoring", false)
	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector2(1.6, 1.6), 0.15)
	tw.parallel().tween_property(visual, "modulate:a", 0.0, 0.22)
	tw.tween_callback(queue_free)
