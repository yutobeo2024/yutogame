extends CanvasLayer
class_name JournalToast
## Thông báo nhặt trang nhật ký (FR-6.2). Trang nhật ký gọi qua nhóm "journal_toast".
## Hiện tiêu đề + trích đoạn ngắn rồi tự mờ đi. Text lấy qua localization key (FR-7.4).

@onready var panel: Control = $Panel
@onready var title_label: Label = $Panel/VBox/Title
@onready var body_label: Label = $Panel/VBox/Body
@onready var count_label: Label = $Panel/VBox/Count

var _tween: Tween

func _ready() -> void:
	add_to_group("journal_toast")
	panel.modulate.a = 0.0

## title_key/body_key: khóa localization; collected/total: tiến độ sưu tập.
func show_page(title_key: String, body_key: String, collected: int, total: int) -> void:
	title_label.text = tr(title_key)
	body_label.text = tr(body_key)
	count_label.text = "%s %d/%d" % [tr("JOURNAL_PROGRESS"), collected, total]
	if _tween and _tween.is_running():
		_tween.kill()
	panel.modulate.a = 0.0
	panel.position.y = 8.0
	_tween = create_tween()
	_tween.tween_property(panel, "modulate:a", 1.0, 0.35)
	_tween.parallel().tween_property(panel, "position:y", 18.0, 0.35)
	_tween.tween_interval(3.6)
	_tween.tween_property(panel, "modulate:a", 0.0, 0.6)
