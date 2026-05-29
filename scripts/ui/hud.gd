extends CanvasLayer
class_name HUD
## HUD tối giản (PRD FR-7.1): máu, thanh Huyết Nhiễm, Cây Nộ, Ichor.
## Lấy text qua localization key, không hard-code (FR-7.4).

@onready var health_bar: ProgressBar = $Margin/Root/HealthBar
@onready var corruption_bar: ProgressBar = $Margin/Root/CorruptionBar
@onready var rage_bar: ProgressBar = $Margin/Root/RageBar
@onready var ichor_label: Label = $Margin/Root/IchorLabel

var _rage_flash_t := 0.0    ## hiệu ứng nhấp nháy khi nộ đầy 100

func _ready() -> void:
	CorruptionManager.changed.connect(_on_corruption_changed)
	_on_corruption_changed(CorruptionManager.get_value())
	_connect_player.call_deferred()

func _connect_player() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0]
	if player.has_signal("health_changed"):
		player.health_changed.connect(_on_health_changed)
		if "max_health" in player:
			health_bar.max_value = player.max_health
	if player.has_signal("rage_changed"):
		player.rage_changed.connect(_on_rage_changed)
		if "rage" in player:
			_on_rage_changed(player.rage, 100.0)

func _process(delta: float) -> void:
	ichor_label.text = "%s: %d" % [tr("HUD_ICHOR"), int(SaveManager.current.get("ichor", 0))]
	# Nhấp nháy thanh nộ khi đầy — báo cực kỹ đã sẵn sàng.
	if rage_bar.value >= rage_bar.max_value:
		_rage_flash_t += delta
		var k: float = 0.5 + 0.5 * sin(_rage_flash_t * 8.0)
		rage_bar.modulate = Color(1.0, 0.55, 0.2).lerp(Color(1.6, 0.95, 0.45), k)
	else:
		_rage_flash_t = 0.0

func _on_health_changed(current: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = current

func _on_corruption_changed(value: float) -> void:
	corruption_bar.value = value
	# Càng nhiễm càng đỏ (phản hồi thị giác cho cơ chế — GDD §9).
	var t := value / CorruptionManager.MAX
	corruption_bar.modulate = Color(0.6, 0.6, 0.6).lerp(Color(0.85, 0.1, 0.15), t)

func _on_rage_changed(current: float, maximum: float) -> void:
	rage_bar.max_value = maximum
	rage_bar.value = current
	if current < maximum:
		# Cam-đỏ ấm khi đang nạp; sẽ tự nhấp nháy ở _process khi đầy.
		rage_bar.modulate = Color(0.95, 0.45, 0.18)
