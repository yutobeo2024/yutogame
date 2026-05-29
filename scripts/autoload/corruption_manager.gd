extends Node
## CorruptionManager — chỉ số Huyết Nhiễm (Tainted Blood), 0..100.
##
## Hệ lõi của game (PRD FR-3): dùng năng lực ma cà rồng/giết NPC/chọn lựa "tối"
## làm TĂNG; vũ khí-đạo cụ con người + thanh tẩy tại Sanctuary làm GIẢM.
## Mức cuối game là đầu vào chính chọn ending.
##
## Mọi hệ khác chỉ nên đọc/đổi Huyết Nhiễm qua singleton này, không tự giữ biến riêng.

signal changed(value: float)            ## phát mỗi khi giá trị đổi
signal tier_changed(tier: int)          ## phát khi vượt ngưỡng tô màu/ending

const MAX := 100.0
const MIN := 0.0

# Ngưỡng phân tầng (PRD FR-3.4 / §4 ending).
enum Tier { PURE, TAINTED, CORRUPTED }   ## thấp / cân bằng / cao
const TIER_TAINTED := 34.0
const TIER_CORRUPTED := 67.0

var _value: float = 0.0
var _tier: int = Tier.PURE

func _ready() -> void:
	# Autoload nên sống xuyên suốt; không pause theo cây scene.
	process_mode = Node.PROCESS_MODE_ALWAYS

## Giá trị hiện tại (0..100).
func get_value() -> float:
	return _value

## Đặt thẳng giá trị (dùng khi nạp save).
func set_value(v: float) -> void:
	var clamped := clampf(v, MIN, MAX)
	if is_equal_approx(clamped, _value):
		return
	_value = clamped
	changed.emit(_value)
	_update_tier()

## Tăng Huyết Nhiễm (năng lực ma cà rồng, giết NPC, lựa chọn tối).
func add(amount: float) -> void:
	set_value(_value + absf(amount))

## Giảm Huyết Nhiễm (vũ khí/đạo cụ con người, thanh tẩy).
func reduce(amount: float) -> void:
	set_value(_value - absf(amount))

## Tỷ lệ 0..1 — tiện cho HUD/shader tô đỏ màn hình.
func get_ratio() -> float:
	return _value / MAX

## Tầng hiện tại theo enum Tier.
func get_tier() -> int:
	return _tier

## Tier dùng để chọn ending ở chương cuối (PRD §4.2).
##   PURE      -> Bình Minh (Dawn)
##   CORRUPTED -> Ngai Huyết (Crimson Throne)
##   TAINTED   -> ứng viên Huyết Mạch Đứt Đoạn (cần thêm điều kiện nhật ký/NPC)
func get_ending_tier() -> int:
	return _tier

func _update_tier() -> void:
	var new_tier := Tier.PURE
	if _value >= TIER_CORRUPTED:
		new_tier = Tier.CORRUPTED
	elif _value >= TIER_TAINTED:
		new_tier = Tier.TAINTED
	if new_tier != _tier:
		_tier = new_tier
		tier_changed.emit(_tier)
