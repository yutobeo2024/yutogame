extends CanvasLayer
class_name CorruptionVeil
## Lớp phủ màn đỏ Huyết Nhiễm (FR-3.3 / NFR-5). Đọc CorruptionManager → đặt `amount`
## cho shader. Mượt hoá thay đổi để khi thanh tẩy thì màn đỏ lùi từ từ thay vì giật.

@onready var rect: ColorRect = $Rect

var _target := 0.0
var _current := 0.0

func _ready() -> void:
	CorruptionManager.changed.connect(_on_changed)
	_target = CorruptionManager.get_ratio()
	_current = _target
	_apply()

func _process(delta: float) -> void:
	if absf(_current - _target) > 0.001:
		_current = lerpf(_current, _target, clampf(delta * 3.0, 0.0, 1.0))
		_apply()

func _on_changed(_value: float) -> void:
	_target = CorruptionManager.get_ratio()

func _apply() -> void:
	var mat := rect.material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("amount", _current)
