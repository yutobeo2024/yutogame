extends CanvasLayer
class_name Cutscene
## Cắt cảnh đơn giản (PRD FR-6.1): hiện lần lượt các dòng chữ (mờ vào → giữ → mờ ra)
## trên nền tối, song ngữ qua localization, BỎ QUA được bằng phím bất kỳ. Tạm dừng game
## khi chiếu. Phát xong tự giải phóng + phát tín hiệu `finished`.

signal finished

const FADE := 0.45
const HOLD := 2.6

@onready var bg: ColorRect = $Bg
@onready var label: Label = $Center/Text
@onready var skip_hint: Label = $SkipHint

var _keys: Array = []
var _idx := -1
var _t := 0.0
var _phase := "in"          # in | hold | out
var _active := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	skip_hint.text = tr("CUT_SKIP")

## keys: mảng khóa localization, mỗi khóa là một dòng.
func play(keys: Array) -> void:
	_keys = keys
	visible = true
	_active = true
	get_tree().paused = true
	label.modulate.a = 0.0
	_idx = -1
	_next_line()

func _next_line() -> void:
	_idx += 1
	if _idx >= _keys.size():
		_finish()
		return
	label.text = tr(_keys[_idx])
	label.modulate.a = 0.0
	_phase = "in"
	_t = 0.0

func _process(delta: float) -> void:
	if not _active:
		return
	_t += delta
	match _phase:
		"in":
			label.modulate.a = minf(1.0, _t / FADE)
			if _t >= FADE:
				_phase = "hold"; _t = 0.0
		"hold":
			if _t >= HOLD:
				_phase = "out"; _t = 0.0
		"out":
			label.modulate.a = maxf(0.0, 1.0 - _t / FADE)
			if _t >= FADE:
				_next_line()

func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	for a in ["ui_accept", "ui_cancel", "interact", "jump", "attack"]:
		if event.is_action_pressed(a):
			_next_line()                 # bỏ qua dòng hiện tại
			get_viewport().set_input_as_handled()
			return

func _finish() -> void:
	_active = false
	visible = false
	get_tree().paused = false
	finished.emit()
	queue_free()
