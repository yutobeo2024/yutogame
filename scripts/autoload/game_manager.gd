extends Node
## GameManager — trạng thái game tổng & vòng chết/hồi sinh (PRD FR-4.2).
##
## Phương án A (đã chốt): chết KHÔNG mất Ichor; chỉ hồi sinh tại checkpoint/Sanctuary
## gần nhất, chỉ tốn thời gian đi lại. Quái thường sẽ hồi (xử lý ở phía level/enemy),
## boss đã hạ thì không — đánh dấu qua story_flags trong SaveManager.

signal player_died()
signal player_respawned()

const RESPAWN_DELAY := 1.2   ## giây trước khi hồi sinh

var player: Node = null
var _respawn_position := Vector2.ZERO
var _respawning := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

## Player tự gọi khi vào scene để GameManager nắm tham chiếu.
func register_player(p: Node) -> void:
	player = p
	# Điểm hồi sinh mặc định = nơi player xuất hiện, tới khi chạm Sanctuary đầu tiên.
	if p is Node2D:
		_respawn_position = (p as Node2D).global_position
	if p.has_signal("died") and not p.died.is_connected(_on_player_died):
		p.died.connect(_on_player_died)

## Sanctuary/checkpoint gọi để đặt điểm hồi sinh (kèm auto-save).
func set_checkpoint(world_position: Vector2, sanctuary_id: String = "") -> void:
	_respawn_position = world_position
	# Lưu vị trí để "Continue" hồi đúng chỗ checkpoint gần nhất.
	SaveManager.current["player_position"] = {"x": world_position.x, "y": world_position.y}
	if sanctuary_id != "":
		SaveManager.current["last_sanctuary"] = sanctuary_id
		if not SaveManager.current["unlocked_sanctuaries"].has(sanctuary_id):
			SaveManager.current["unlocked_sanctuaries"].append(sanctuary_id)
	SaveManager.autosave()

func _on_player_died() -> void:
	if _respawning:
		return
	_respawning = true
	player_died.emit()
	var t := get_tree().create_timer(RESPAWN_DELAY)
	t.timeout.connect(_respawn, CONNECT_ONE_SHOT)

func _respawn() -> void:
	if is_instance_valid(player) and player.has_method("respawn_at"):
		player.respawn_at(_respawn_position)
	_respawning = false
	player_respawned.emit()
