extends CharacterBody2D
class_name InfectedVillager
## Dân làng nhiễm độc — quái cận chiến Ải 1.
## AI đơn giản: tuần tra → phát hiện player → đuổi → lấy đà → bổ → hồi.
## Dùng EnemyData (.tres) cho chỉ số. Visual placeholder, thay art sau.

@export var data: EnemyData
@export var detect_range: float = 150.0
@export var attack_range: float = 30.0
@export var patrol_distance: float = 60.0
@export var attack_windup: float = 0.35      # lấy đà (telegraph)
@export var attack_active: float = 0.14      # cửa sổ gây sát thương
@export var attack_recover: float = 0.45
@export var attack_cooldown: float = 0.8
@export var respawn_delay: float = 4.0
@export var gravity: float = 1100.0

enum S { PATROL, CHASE, WINDUP, ATTACK, RECOVER, HURT, DEAD, CORPSE, SKELETON }

@onready var sprite: Sprite2D = $Sprite
@onready var health_bar: ProgressBar = $HealthBar
@onready var atk_box: Area2D = $AttackBox
@onready var atk_shape: CollisionShape2D = $AttackBox/CollisionShape2D
@onready var body_coll: CollisionShape2D = $CollisionShape2D

const _ORIG_BODY_SIZE := Vector2(20, 36)
var _last_zone_scale := -1.0

const VILLAGER_JSON := "res://assets/sprites/enemies/villager/villager_poses.json"
const GLOBAL_SCALE := 0.072             # = player GLOBAL_SCALE → cao bằng player KHI cùng zone_scale_mul
const ART_FACES := -1                   # art vẽ quay TRÁI → đảo chiều lật
## Override cho biến thể art khác (vd Sói Nhiễm Ải 2): rỗng/0 = giữ Ải 1.
@export var poses_json_path: String = ""
@export var art_faces_override: int = 0
var zone_scale_mul := 1.35              # set bởi level _update_zone (broadcast). Default outdoor.
var _anims := {}
var _anim_key := ""
var _anim_t := 0.0
var _anim_frame := -1
var _flash_t := 0.0

var _state: int = S.PATROL
var _health: float = 0.0
var _facing: int = 1
var _spawn := Vector2.ZERO
var _t := 0.0
var _atk_cd := 0.0
var _turn_cd := 0.0                 # hãm tốc độ đổi hướng (tránh xoay vòng vòng)
var _player: Node2D = null
var _hit_this_swing := false

func _ready() -> void:
	add_to_group("enemy")
	_spawn = global_position
	_set_atkbox(false)
	_load_anims()
	_reset()

func _load_anims() -> void:
	var jp := poses_json_path if poses_json_path != "" else VILLAGER_JSON
	if not FileAccess.file_exists(jp):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(jp))
	if typeof(data) != TYPE_DICTIONARY:
		return
	sprite.centered = false
	for key in data["poses"]:
		var a: Dictionary = data["poses"][key]
		var frames := []
		for fr in a["frames"]:
			var tex := load(fr["file"]) as Texture2D
			if tex != null:
				frames.append({"tex": tex, "ax": float(fr["ax"]), "ay": float(fr["ay"])})
		if not frames.is_empty():
			_anims[key] = {"fps": float(a["fps"]), "loop": bool(a["loop"]), "frames": frames}

func _physics_process(delta: float) -> void:
	_t = maxf(0.0, _t - delta)
	_atk_cd = maxf(0.0, _atk_cd - delta)
	_turn_cd = maxf(0.0, _turn_cd - delta)
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 600.0)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")

	match _state:
		S.PATROL:    _do_patrol(delta)
		S.CHASE:     _do_chase(delta)
		S.WINDUP:    _do_windup(delta)
		S.ATTACK:    _do_attack(delta)
		S.RECOVER:   _do_recover(delta)
		S.HURT:      _do_hurt(delta)
		S.DEAD:      velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		S.CORPSE, S.SKELETON:
			velocity = Vector2.ZERO       # nằm yên — vẫn áp gravity ở trên cho dính sàn

	move_and_slide()
	_update_visual()

# ---------------------------------------------------------------- states
func _do_patrol(delta: float) -> void:
	var spd := (data.move_speed if data else 58.0) * 0.5
	velocity.x = _facing * spd
	if (absf(global_position.x - _spawn.x) > patrol_distance or is_on_wall()) and _turn_cd <= 0.0:
		_facing = -_facing
		_turn_cd = 0.6                       # không quay lại ngay (tránh giật/xoay)
	if _can_see_player():
		_state = S.CHASE

func _do_chase(delta: float) -> void:
	if not _can_see_player(detect_range * 1.5):
		_state = S.PATROL
		return
	_face_player()
	var dx: float = _player.global_position.x - global_position.x
	if absf(dx) <= attack_range:
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		if _atk_cd <= 0.0:
			_t = attack_windup
			_state = S.WINDUP
	else:
		velocity.x = _facing * (data.move_speed if data else 58.0)

func _do_windup(_delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 1000.0 * _delta)
	if _t <= 0.0:
		_t = attack_active
		_hit_this_swing = false
		_set_atkbox(true)
		velocity.x = _facing * 150.0          # bổ tới
		_state = S.ATTACK

func _do_attack(_delta: float) -> void:
	if not _hit_this_swing:
		for b in atk_box.get_overlapping_bodies():
			if b.is_in_group("player") and b.has_method("take_hit"):
				b.take_hit(data.contact_damage if data else 12.0, _facing, self)
				_hit_this_swing = true
	if _t <= 0.0:
		_set_atkbox(false)
		_t = attack_recover
		_atk_cd = attack_cooldown
		_state = S.RECOVER

func _do_recover(_delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 800.0 * _delta)
	if _t <= 0.0:
		_state = S.CHASE

func _do_hurt(_delta: float) -> void:
	if _t <= 0.0:
		_state = S.CHASE

# ---------------------------------------------------------------- combat
## Player gọi khi đánh trúng.
func take_hit(damage: float, from_dir: int = 0, _source: Object = null) -> void:
	if _state == S.DEAD:
		return
	var was_exec := _is_executable()
	_health = maxf(0.0, _health - damage)
	_update_bar()
	_flash()
	velocity = Vector2(from_dir * 140.0, -90.0)
	if _health <= 0.0:
		_die(was_exec)
	else:
		_t = 0.22
		_state = S.HURT

## Player parry trúng đòn của quái → choáng, hủy đòn, mở cửa sổ phản công.
func on_parried() -> void:
	if _state == S.DEAD:
		return
	_set_atkbox(false)
	_hit_this_swing = true
	_flash()
	velocity.x = 0.0
	_t = 0.9
	_state = S.HURT

func _is_executable() -> bool:
	return data != null and _health <= data.max_health * data.execute_health_ratio

func _die(execute_bonus: bool) -> void:
	_state = S.DEAD
	_set_atkbox(false)
	if data:
		var drop := data.ichor_drop + (data.execute_ichor_bonus if execute_bonus else 0)
		SaveManager.current["ichor"] = int(SaveManager.current.get("ichor", 0)) + drop
		if data.is_npc and data.corruption_on_kill > 0.0:
			CorruptionManager.add(data.corruption_on_kill)
	# Chờ death anim chạy xong (~0.5s) rồi chuyển sang xác nằm sàn.
	await get_tree().create_timer(0.55).timeout
	if _state == S.DEAD:                        # đề phòng sanctuary reset trước khi timer xong
		_to_corpse()

## Chuyển sang xác — tắt collision, ra khỏi group "enemy", vào group "corpse" để
## player hút máu detect được. Persistent đến khi sanctuary reset.
func _to_corpse() -> void:
	_state = S.CORPSE
	add_to_group("corpse")
	remove_from_group("enemy")
	$CollisionShape2D.set_deferred("disabled", true)
	if health_bar:
		health_bar.visible = false

## Player gọi khi hút máu cạnh xác — biến thành bộ xương ngà vàng. Hút lần 2
## không có tác dụng (đã rời khỏi group "corpse").
func drain_to_skeleton() -> void:
	if _state != S.CORPSE:
		return
	_state = S.SKELETON
	remove_from_group("corpse")

# ---------------------------------------------------------------- helpers
func _reset() -> void:
	_state = S.PATROL
	_health = data.max_health if data else 45.0
	_update_bar()

## Hồi sinh quái thường khi player "Nghỉ" tại Sanctuary (Souls-style) — FR-4.2.
## Cũng dọn dẹp xác/xương nếu đang ở 2 state đó.
func reset_to_spawn() -> void:
	if is_in_group("corpse"):
		remove_from_group("corpse")
	if not is_in_group("enemy"):
		add_to_group("enemy")
	global_position = _spawn
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred("disabled", false)
	visible = true
	_set_atkbox(false)
	_reset()

func _can_see_player(range_override: float = -1.0) -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	var r := range_override if range_override > 0.0 else detect_range
	var d := _player.global_position - global_position
	return absf(d.x) <= r and absf(d.y) <= 50.0

func _face_player() -> void:
	if _player == null:
		return
	var dx := _player.global_position.x - global_position.x
	if absf(dx) > 10.0:                      # vùng chết: ở sát quá thì không lật (tránh xoay)
		_facing = 1 if dx >= 0.0 else -1

func _set_atkbox(on: bool) -> void:
	atk_box.monitoring = on
	atk_shape.set_deferred("disabled", not on)
	atk_box.position = Vector2(20.0 * _facing, -4.0)

func _update_visual() -> void:
	var delta := get_physics_process_delta_time()
	_flash_t = maxf(0.0, _flash_t - delta)
	_set_anim(_state_to_anim())
	_update_anim(delta)
	# màu: chớp đỏ khi trúng đòn > telegraph vàng khi lấy đà > thường
	var tint := Color.WHITE
	if _flash_t > 0.0:
		tint = Color(2.2, 1.6, 1.6)
	elif _state == S.WINDUP:
		tint = Color(1.8, 1.3, 0.5)
	sprite.modulate = sprite.modulate.lerp(tint, clampf(delta * 20.0, 0.0, 1.0))
	# Scale theo zone — villager cao bằng player ở mọi zone (xem docs/SCALE_RULES.md).
	# Corpse/skeleton pose vẽ ngược canonical → flip facing.
	var face := _facing
	if _state == S.CORPSE or _state == S.SKELETON:
		face = -_facing
	var af := art_faces_override if art_faces_override != 0 else ART_FACES
	sprite.scale = Vector2(GLOBAL_SCALE * zone_scale_mul * af * face,
	                       GLOBAL_SCALE * zone_scale_mul)
	# Scale collider theo zone để projectile (aim ở visual chest) thật sự hit được —
	# duplicate shape per instance (tránh shared sub_resource ảnh hưởng tới villager khác).
	if body_coll and not is_equal_approx(_last_zone_scale, zone_scale_mul):
		_last_zone_scale = zone_scale_mul
		var s := RectangleShape2D.new()
		s.size = _ORIG_BODY_SIZE * Vector2(1.0, zone_scale_mul)   # chỉ scale chiều cao
		body_coll.shape = s
		# Offset shape lên trên để bottom đứng ở floor (vốn ở y = +18 với size cũ).
		body_coll.position.y = (_ORIG_BODY_SIZE.y * 0.5) - (s.size.y * 0.5)

func _state_to_anim() -> String:
	match _state:
		S.WINDUP:  return "windup"
		S.ATTACK:  return "strike"
		S.RECOVER: return "recover"
		S.HURT:    return "hurt"
		S.DEAD:    return "death"
		S.CORPSE:  return "corpse"
		S.SKELETON:return "skeleton"
		S.CHASE, S.PATROL: return "walk"
		_: return "idle"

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

func _flash() -> void:
	_flash_t = 0.12

func _on_hit_flash_timeout() -> void:
	pass

func _update_bar() -> void:
	var mx := data.max_health if data else 45.0
	health_bar.max_value = mx
	health_bar.value = _health
	health_bar.visible = _health < mx and _health > 0.0
