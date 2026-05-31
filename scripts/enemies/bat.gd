extends CharacterBody2D
class_name CorruptBat
## Dơi nhiễm độc — quái bay Ải 1 (task GĐ4). Khác dân làng: bay, không trọng lực.
## AI: lượn quanh tổ → phát hiện player → bám phía trên → bổ nhào (swoop) → rút lên.
## Chỉ số qua EnemyData (.tres). Visual placeholder vẽ bằng code (thân + 2 cánh vỗ).

@export var data: EnemyData
@export var detect_range: float = 200.0
@export var hover_radius: float = 36.0       ## bán kính lượn quanh tổ
@export var swoop_speed: float = 360.0
@export var swoop_cooldown: float = 1.6
@export var touch_cooldown: float = 0.7       ## giãn cách gây sát thương chạm
@export var contact_radius: float = 20.0
@export var respawn_delay: float = 5.0

enum S { HOVER, CHASE, SWOOP, RETREAT, HURT, DEAD, CORPSE, SKELETON }

const POSES_JSON := "res://assets/sprites/enemies/bat/bat_poses.json"
const GLOBAL_SCALE := 0.063                   # 0.88× player → dơi bay tự nhiên nhỏ hơn người
const ART_FACES := -1                         # art vẽ quay TRÁI → đảo chiều lật
## Override cho biến thể art khác (vd Quạ dịch Ải 2): rỗng/0 = giữ Ải 1.
@export var poses_json_path: String = ""
@export var art_faces_override: int = 0
var zone_scale_mul := 1.35                    # set bởi level _update_zone (broadcast)

@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Sprite
@onready var health_bar: ProgressBar = $HealthBar

var _anims := {}
var _anim_key := ""
var _anim_t := 0.0
var _anim_frame := -1

var _state: int = S.HOVER
var _health: float = 0.0
var _facing: int = 1
var _spawn := Vector2.ZERO
var _t := 0.0
var _swoop_cd := 0.0
var _touch_cd := 0.0
var _flash_t := 0.0
var _flap := 0.0                              # lệch pha quỹ đạo lượn (random mỗi con)
var _player: Node2D = null
var _swoop_target := Vector2.ZERO

func _ready() -> void:
	add_to_group("enemy")
	_spawn = global_position
	_health = data.max_health if data else 22.0
	_update_bar()
	_flap = randf() * TAU
	_load_anims()

func _physics_process(delta: float) -> void:
	_t = maxf(0.0, _t - delta)
	_swoop_cd = maxf(0.0, _swoop_cd - delta)
	_touch_cd = maxf(0.0, _touch_cd - delta)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")

	match _state:
		S.HOVER:   _do_hover(delta)
		S.CHASE:   _do_chase(delta)
		S.SWOOP:   _do_swoop(delta)
		S.RETREAT: _do_retreat(delta)
		S.HURT:    _do_hurt(delta)
		S.DEAD:    velocity = velocity.move_toward(Vector2(0, 60), 400.0 * delta)
		S.CORPSE, S.SKELETON:
			# Đáp xuống đất + nằm im. Còn gravity nhẹ để không bay lủng lẳng.
			velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
			velocity.y = minf(velocity.y + 600.0 * delta, 300.0)

	move_and_slide()
	_try_contact_damage()
	_update_visual(delta)

# ---------------------------------------------------------------- states
func _do_hover(delta: float) -> void:
	# Lượn quanh tổ theo quỹ đạo tròn nhẹ.
	var ang := Time.get_ticks_msec() * 0.0016 + _flap
	var target := _spawn + Vector2(cos(ang), sin(ang * 1.3) * 0.5) * hover_radius
	velocity = (target - global_position) * 3.0
	if _can_see_player():
		_state = S.CHASE

func _do_chase(delta: float) -> void:
	if not _can_see_player(detect_range * 1.4):
		_state = S.RETREAT
		return
	_face_player()
	# Bám tới điểm phía trên đầu player, chờ cooldown rồi bổ nhào.
	var above := _player.global_position + Vector2(0, -70)
	velocity = (above - global_position).limit_length((data.move_speed if data else 96.0))
	if _swoop_cd <= 0.0 and global_position.distance_to(above) < 48.0:
		_swoop_target = _player.global_position + Vector2(0, 6)
		_t = 0.6
		_state = S.SWOOP

func _do_swoop(delta: float) -> void:
	velocity = (_swoop_target - global_position).limit_length(swoop_speed)
	if _t <= 0.0 or global_position.distance_to(_swoop_target) < 14.0:
		_swoop_cd = swoop_cooldown
		_t = 0.5
		_state = S.RETREAT

func _do_retreat(delta: float) -> void:
	var up := Vector2(_spawn.x, _spawn.y) + Vector2(0, -10)
	velocity = (up - global_position).limit_length((data.move_speed if data else 96.0) * 1.1)
	if _t <= 0.0:
		_state = S.CHASE if _can_see_player() else S.HOVER

func _do_hurt(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
	if _t <= 0.0:
		_state = S.CHASE if _can_see_player() else S.HOVER

# ---------------------------------------------------------------- combat
func _try_contact_damage() -> void:
	if _state in [S.DEAD, S.HURT] or _touch_cd > 0.0:
		return
	if _can_see_player() and global_position.distance_to(_player.global_position) <= contact_radius:
		if _player.has_method("take_hit"):
			var dir := 1 if _player.global_position.x >= global_position.x else -1
			_player.take_hit(data.contact_damage if data else 9.0, dir, self)
			_touch_cd = touch_cooldown

## Player gọi khi đánh trúng.
func take_hit(damage: float, from_dir: int = 0, _source: Object = null) -> void:
	if _state == S.DEAD:
		return
	var was_exec := _is_executable()
	_health = maxf(0.0, _health - damage)
	_update_bar()
	_flash_t = 0.12
	velocity = Vector2(from_dir * 160.0, -60.0)
	if _health <= 0.0:
		_die(was_exec)
	else:
		_t = 0.2
		_state = S.HURT

## Player parry trúng cú bổ nhào → dơi choáng, rơi nhịp.
func on_parried() -> void:
	if _state == S.DEAD:
		return
	_flash_t = 0.12
	velocity = Vector2.ZERO
	_t = 0.7
	_state = S.HURT

func _is_executable() -> bool:
	return data != null and _health <= data.max_health * data.execute_health_ratio

func _die(execute_bonus: bool) -> void:
	_state = S.DEAD
	if data:
		var drop := data.ichor_drop + (data.execute_ichor_bonus if execute_bonus else 0)
		SaveManager.current["ichor"] = int(SaveManager.current.get("ichor", 0)) + drop
		if data.is_npc and data.corruption_on_kill > 0.0:
			CorruptionManager.add(data.corruption_on_kill)
	# Tắt collision player để rơi xuyên đối thủ. Đợi death anim chạy xong → xác.
	await get_tree().create_timer(0.55).timeout
	if _state == S.DEAD:
		_to_corpse()

func _to_corpse() -> void:
	_state = S.CORPSE
	add_to_group("corpse")
	remove_from_group("enemy")
	$CollisionShape2D.set_deferred("disabled", true)
	if health_bar:
		health_bar.visible = false

func drain_to_skeleton() -> void:
	if _state != S.CORPSE:
		return
	_state = S.SKELETON
	remove_from_group("corpse")

# ---------------------------------------------------------------- helpers
func _can_see_player(range_override: float = -1.0) -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	var r := range_override if range_override > 0.0 else detect_range
	return global_position.distance_to(_player.global_position) <= r

func _face_player() -> void:
	if _player == null:
		return
	var dx := _player.global_position.x - global_position.x
	if absf(dx) > 8.0:
		_facing = 1 if dx >= 0.0 else -1

func _update_bar() -> void:
	var mx := data.max_health if data else 22.0
	health_bar.max_value = mx
	health_bar.value = _health
	health_bar.visible = _health < mx and _health > 0.0

## Hồi sinh khi player "Nghỉ" tại Sanctuary (Souls-style) — FR-4.2.
## Dọn dẹp xác/xương nếu đang ở 2 state đó.
func reset_to_spawn() -> void:
	if is_in_group("corpse"):
		remove_from_group("corpse")
	if not is_in_group("enemy"):
		add_to_group("enemy")
	global_position = _spawn
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred("disabled", false)
	visible = true
	_health = data.max_health if data else 22.0
	_update_bar()
	_state = S.HOVER

# ---------------------------------------------------------------- visual (sprite frames)
func _load_anims() -> void:
	var jp := poses_json_path if poses_json_path != "" else POSES_JSON
	if not FileAccess.file_exists(jp):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(jp))
	if typeof(d) != TYPE_DICTIONARY:
		return
	sprite.centered = false
	for key in d["poses"]:
		var a: Dictionary = d["poses"][key]
		var frames := []
		for fr in a["frames"]:
			var tex := load(fr["file"]) as Texture2D
			if tex != null:
				frames.append({"tex": tex, "ax": float(fr["ax"]), "ay": float(fr["ay"])})
		if not frames.is_empty():
			_anims[key] = {"fps": float(a["fps"]), "loop": bool(a["loop"]), "frames": frames}

func _state_to_anim() -> String:
	match _state:
		S.SWOOP: return "swoop"
		S.HURT:  return "hurt"
		S.DEAD:  return "death"
		S.CORPSE:   return "corpse"
		S.SKELETON: return "skeleton"
		_:       return "fly"

func _update_visual(delta: float) -> void:
	_flash_t = maxf(0.0, _flash_t - delta)
	_set_anim(_state_to_anim())
	_update_anim(delta)
	var tint := Color(2.0, 1.0, 1.0) if _flash_t > 0.0 else Color.WHITE
	sprite.modulate = sprite.modulate.lerp(tint, clampf(delta * 16.0, 0.0, 1.0))
	# Scale theo zone — dơi giữ tỉ lệ 0.88× player ở mọi zone (xem docs/SCALE_RULES.md).
	var af := art_faces_override if art_faces_override != 0 else ART_FACES
	sprite.scale = Vector2(GLOBAL_SCALE * zone_scale_mul * af * _facing,
	                       GLOBAL_SCALE * zone_scale_mul)

func _set_anim(key: String) -> void:
	if key == _anim_key or not _anims.has(key):
		return
	_anim_key = key
	_anim_t = 0.0
	_anim_frame = -1

func _update_anim(delta: float) -> void:
	if not _anims.has(_anim_key):
		return
	var a: Dictionary = _anims[_anim_key]
	var n: int = a["frames"].size()
	_anim_t += delta
	var fps: float = a["fps"]
	if fps <= 0.0:
		fps = 1.0
	var idx := int(_anim_t * fps)
	var f := (idx % n) if a["loop"] else mini(idx, n - 1)
	if f != _anim_frame:
		_anim_frame = f
		var p: Dictionary = a["frames"][f]
		sprite.texture = p["tex"]
		sprite.offset = Vector2(-p["ax"], -p["ay"])
