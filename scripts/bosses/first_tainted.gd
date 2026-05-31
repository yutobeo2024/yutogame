extends CharacterBody2D
class_name FirstTaintedBoss
## Ải 1 — Boss "Kẻ Nhiễm Đầu Tiên" (The First Tainted).
##
## Boss dạy chơi (PRD §6 / task GĐ4): dạy người chơi đọc telegraph, né bằng lăn/dash
## có i-frame, và tận dụng cửa sổ phản đòn. Có SIÊU GIÁP — đòn của player không làm
## khựng boss (chỉ trừ máu), nên người chơi phải canh thời điểm thay vì spam.
##
## Hai pha (đổi ở 50% máu): pha 1 chậm & dễ đọc (Bổ trên đầu + Lao húc); pha 2 nổi
## điên — nhanh hơn, thêm Combo 2 nhát và Giậm đất tạo sóng xung kích (dạy người chơi
## nhảy). Hạ boss đặt cờ cốt truyện ⇒ KHÔNG hồi sinh (khác quái thường) và mở đường tắt.
##
## Visual placeholder: tái dùng frame vẽ tay của dân làng, phóng to + nhuộm huyết đỏ —
## đúng lore (dân làng đầu tiên bị Huyết Nhiễm nuốt trọn). Thay art riêng sau.

signal engaged(display_key: String)        ## phát khi bắt đầu trận (cho thanh máu boss)
signal life_changed(current: float, maximum: float)
signal phase_changed(phase: int)
signal defeated()
signal disengaged()                         ## player chết → reset trận (ẩn thanh máu)

@export var data: EnemyData
@export var story_flag: StringName = &"boss_first_tainted_defeated"

@export_group("Spacing / AI")
@export var melee_range: float = 78.0       ## tầm bổ
@export var lunge_range: float = 360.0      ## ngoài tầm này thì lao húc
@export var gravity: float = 1200.0
@export var max_fall_speed: float = 700.0

@export_group("Tuning — pha 1")
@export var p1_attack_cooldown: float = 1.5
@export var p1_speed_mul: float = 1.0

@export_group("Tuning — pha 2 (nổi điên ở 50% máu)")
@export var p2_attack_cooldown: float = 0.9
@export var p2_speed_mul: float = 1.35

enum S { DORMANT, INTRO, IDLE, APPROACH,
	TELE_SLAM, SLAM,
	TELE_LUNGE, LUNGE,
	TELE_COMBO, COMBO,
	POUND_RISE, POUND_FALL, SHOCKWAVE,
	PHASE_SHIFT, HURT, DEAD }

@onready var sprite: Sprite2D = $Sprite
@onready var melee_box: Area2D = $MeleeBox
@onready var melee_shape: CollisionShape2D = $MeleeBox/CollisionShape2D
@onready var shock_box: Area2D = $ShockBox
@onready var shock_shape: CollisionShape2D = $ShockBox/CollisionShape2D
@onready var tele_marker: Polygon2D = $TelegraphMarker

const POSES_JSON := "res://assets/sprites/bosses/first_tainted/first_tainted_poses.json"
const GLOBAL_SCALE := 0.144                 ## 2× player — to gấp đôi, áp đảo (xem docs/SCALE_RULES.md)
var zone_scale_mul := 1.5                   ## set bởi level _update_zone (broadcast). Default arena.
const ART_FACES := -1                       ## art vẽ quay TRÁI → đảo chiều lật
## Override cho biến thể boss khác (vd Sói Trắng Ải 2): rỗng/0 = giữ Ải 1.
@export var poses_json_path: String = ""
@export var art_faces_override: int = 0
const INTRO_DUR := 3.0                       ## chuỗi thức tỉnh: gục → trỗi dậy → gầm
var _anims := {}
var _anim_key := ""
var _anim_t := 0.0
var _anim_frame := -1

var _state: int = S.DORMANT
var _phase: int = 1
var _health: float = 0.0
var _facing: int = -1
var _t := 0.0                               ## đếm ngược của state hiện tại
var _atk_cd := 0.0
var _player: Node2D = null
var _hit_this_swing := false
var _combo_left := 0
var _flash_t := 0.0
var _shake := 0.0                           ## rung sprite khi giậm/đổi pha
var _spawn_pos := Vector2.ZERO

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("boss")
	_spawn_pos = global_position
	_health = data.max_health if data else 420.0
	_set_box(melee_box, melee_shape, false)
	_set_box(shock_box, shock_shape, false)
	tele_marker.visible = false
	_load_anims()
	# Nếu đã hạ boss trong lần chơi trước (cờ lưu) → biến mất, để cổng mở sẵn.
	if _already_defeated():
		queue_free()

func _already_defeated() -> bool:
	return bool(SaveManager.current.get("story_flags", {}).get(String(story_flag), false))

# ---------------------------------------------------------------- kích hoạt
## Level gọi khi player bước vào đấu trường.
func engage() -> void:
	if _state != S.DORMANT:
		return
	_state = S.INTRO
	_t = INTRO_DUR                           # gục → trỗi dậy → gầm
	_shake = 0.4
	AudioManager.play_sfx_path("res://assets/audio/sfx/boss_roar.ogg")
	AudioManager.play_music_path("res://assets/audio/music/boss_first_tainted.ogg", -4.0)
	engaged.emit(data.display_key if data else "BOSS_FIRST_TAINTED")
	life_changed.emit(_health, _max_hp())
	phase_changed.emit(_phase)

## Player chết khi đang đánh boss → trận reset (Souls): boss về chỗ cũ, đầy máu, pha 1.
func reset_arena_state() -> void:
	if _state == S.DEAD:
		return
	_state = S.DORMANT
	_phase = 1
	_health = _max_hp()
	velocity = Vector2.ZERO
	global_position = _spawn_pos
	_atk_cd = 0.0
	_combo_left = 0
	_set_box(melee_box, melee_shape, false)
	_set_box(shock_box, shock_shape, false)
	tele_marker.visible = false
	disengaged.emit()

# ---------------------------------------------------------------- vòng chính
func _physics_process(delta: float) -> void:
	_t = maxf(0.0, _t - delta)
	_atk_cd = maxf(0.0, _atk_cd - delta)
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")

	match _state:
		S.DORMANT:      velocity.x = 0.0
		S.INTRO:        _do_intro(delta)
		S.IDLE:         _do_idle(delta)
		S.APPROACH:     _do_approach(delta)
		S.TELE_SLAM:    _do_telegraph(delta, S.SLAM)
		S.SLAM:         _do_slam(delta)
		S.TELE_LUNGE:   _do_telegraph(delta, S.LUNGE)
		S.LUNGE:        _do_lunge(delta)
		S.TELE_COMBO:   _do_telegraph(delta, S.COMBO)
		S.COMBO:        _do_combo(delta)
		S.POUND_RISE:   _do_pound_rise(delta)
		S.POUND_FALL:   _do_pound_fall(delta)
		S.SHOCKWAVE:    _do_shockwave(delta)
		S.PHASE_SHIFT:  _do_phase_shift(delta)
		S.HURT:         _do_hurt(delta)
		S.DEAD:         velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)

	move_and_slide()
	_update_visual(delta)

# ---------------------------------------------------------------- states
func _do_intro(_d: float) -> void:
	velocity.x = 0.0
	_face_player()
	if _t <= 0.0:
		_enter_idle(0.4)

func _do_idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	_face_player()
	if _t > 0.0:
		return
	if _atk_cd > 0.0:
		_state = S.APPROACH
		return
	_choose_attack()

func _do_approach(delta: float) -> void:
	if not _has_player():
		_enter_idle(0.5)
		return
	_face_player()
	var dist := _dist_x()
	if _atk_cd <= 0.0 and dist <= lunge_range:
		_choose_attack()
		return
	# Giữ khoảng cách "đi vào tầm bổ" rồi dừng để ra đòn.
	if dist > melee_range * 0.8:
		velocity.x = _facing * _speed()
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		_enter_idle(0.15)

## Cửa sổ telegraph chung: đứng yên, hiện vạch cảnh báo nhấp nháy, ngả người lấy đà.
func _do_telegraph(_d: float, next_state: int) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 1200.0 * _d)
	if _t <= 0.0:
		tele_marker.visible = false
		_begin_active(next_state)

func _do_slam(_d: float) -> void:
	_scan_melee(data.contact_damage * 1.6 if data else 26.0)
	velocity.x = _facing * 60.0              # bổ chồm tới một chút
	if _t <= 0.0:
		_set_box(melee_box, melee_shape, false)
		_enter_recover(0.7)                  # cửa sổ phản đòn rộng — dạy người chơi đập lại

func _do_lunge(delta: float) -> void:
	velocity.x = _facing * _speed() * 4.2    # lao húc nhanh — né bằng lăn/dash i-frame
	_scan_melee(data.contact_damage if data else 16.0)
	if _t <= 0.0 or is_on_wall():
		_set_box(melee_box, melee_shape, false)
		_enter_recover(0.55)

func _do_combo(_d: float) -> void:
	_scan_melee(data.contact_damage if data else 16.0)
	velocity.x = _facing * 40.0
	if _t <= 0.0:
		_set_box(melee_box, melee_shape, false)
		_combo_left -= 1
		if _combo_left > 0:
			_face_player()                   # nhát kế: telegraph ngắn rồi chém lại
			tele_marker.visible = true
			_state = S.TELE_COMBO
			_t = 0.22
		else:
			_enter_recover(0.6)

func _do_pound_rise(_d: float) -> void:
	# bật lên rồi rơi xuống giậm đất
	if velocity.y >= 0.0 and not is_on_floor():
		_state = S.POUND_FALL

func _do_pound_fall(_d: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 400.0 * _d)
	if is_on_floor():
		_shake = 0.5
		_set_box(shock_box, shock_shape, true)
		_t = 0.18
		_hit_this_swing = false
		_state = S.SHOCKWAVE

func _do_shockwave(_d: float) -> void:
	velocity.x = 0.0
	if not _hit_this_swing:
		for b in shock_box.get_overlapping_bodies():
			if b.is_in_group("player") and b.has_method("take_hit"):
				b.take_hit((data.contact_damage * 1.3 if data else 20.0), _facing, self)
				_hit_this_swing = true
	if _t <= 0.0:
		_set_box(shock_box, shock_shape, false)
		_enter_recover(0.65)

func _do_phase_shift(_d: float) -> void:
	velocity.x = 0.0
	if _t <= 0.0:
		_phase = 2
		phase_changed.emit(_phase)
		_enter_idle(0.3)

func _do_hurt(_d: float) -> void:
	# Siêu giáp: chỉ dùng cho lúc DORMANT bị đánh sớm — gần như không bao giờ.
	if _t <= 0.0:
		_enter_idle(0.2)

# ---------------------------------------------------------------- chọn đòn
func _choose_attack() -> void:
	if not _has_player():
		_enter_idle(0.4)
		return
	_face_player()
	var dist := _dist_x()
	if dist > melee_range:
		# xa: lao húc; pha 2 đôi khi nhảy giậm để bọc khoảng cách
		if _phase == 2 and randf() < 0.4:
			_start_pound()
		else:
			_start_telegraph(S.TELE_LUNGE, 0.55)
	else:
		# gần: pha 1 bổ; pha 2 xen kẽ combo / bổ / giậm
		if _phase == 2:
			var r := randf()
			if r < 0.4:
				_start_combo()
			elif r < 0.7:
				_start_telegraph(S.TELE_SLAM, 0.45)
			else:
				_start_pound()
		else:
			_start_telegraph(S.TELE_SLAM, 0.7)

func _start_telegraph(state: int, dur: float) -> void:
	_state = state
	_t = dur / (p2_speed_mul if _phase == 2 else 1.0)
	tele_marker.visible = true
	_position_melee()

func _start_combo() -> void:
	_combo_left = 2
	_start_telegraph(S.TELE_COMBO, 0.4)

func _start_pound() -> void:
	_state = S.POUND_RISE
	velocity.y = -460.0
	velocity.x = _facing * 80.0
	tele_marker.visible = false

## Kết thúc telegraph → bật hitbox + đặt thời lượng cửa sổ gây sát thương.
func _begin_active(state: int) -> void:
	_hit_this_swing = false
	_state = state
	match state:
		S.SLAM:
			_position_melee()
			_set_box(melee_box, melee_shape, true)
			_t = 0.22
		S.LUNGE:
			_position_melee()
			_set_box(melee_box, melee_shape, true)
			_t = 0.42
		S.COMBO:
			_position_melee()
			_set_box(melee_box, melee_shape, true)
			_t = 0.16

func _enter_idle(dur: float) -> void:
	_state = S.IDLE
	_t = dur
	tele_marker.visible = false

func _enter_recover(dur: float) -> void:
	_state = S.IDLE
	_t = dur
	_atk_cd = (p2_attack_cooldown if _phase == 2 else p1_attack_cooldown)
	tele_marker.visible = false

# ---------------------------------------------------------------- combat nhận đòn
## Player gọi khi đánh trúng. Boss có SIÊU GIÁP: không khựng (trừ khi chết).
func take_hit(damage: float, _from_dir: int = 0, _source: Object = null) -> void:
	# Bất tử lúc chưa vào trận, lúc gầm dựng người, và lúc đổi pha (đặc trưng Soulslike).
	if _state in [S.DEAD, S.DORMANT, S.INTRO, S.PHASE_SHIFT]:
		return
	_health = maxf(0.0, _health - damage)
	life_changed.emit(_health, _max_hp())
	_flash_t = 0.12
	if _health <= 0.0:
		_die()
	elif _phase == 1 and _health <= _max_hp() * 0.5:
		_enter_phase_shift()

## Parry hoàn hảo phá được cả siêu giáp: hủy đòn, choáng boss — phần thưởng cho kỹ năng.
func on_parried() -> void:
	if _state in [S.DEAD, S.DORMANT, S.INTRO, S.PHASE_SHIFT]:
		return
	_set_box(melee_box, melee_shape, false)
	_set_box(shock_box, shock_shape, false)
	tele_marker.visible = false
	_flash_t = 0.15
	_shake = 0.35
	_enter_recover(0.9)            # choáng — cửa sổ phản công vào boss

func _enter_phase_shift() -> void:
	_state = S.PHASE_SHIFT
	_t = 1.4
	_shake = 0.7
	_atk_cd = 0.0
	_set_box(melee_box, melee_shape, false)
	_set_box(shock_box, shock_shape, false)
	tele_marker.visible = false
	# Nổi điên đẩy Huyết Nhiễm của khu vực — phản hồi cơ chế lõi (FR-3).
	CorruptionManager.add(6.0)

func _die() -> void:
	_state = S.DEAD
	_set_box(melee_box, melee_shape, false)
	_set_box(shock_box, shock_shape, false)
	tele_marker.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	AudioManager.play_sfx_path("res://assets/audio/sfx/boss_death.ogg")
	AudioManager.play_music_path("res://assets/audio/music/lang_bien_ai.ogg", -8.0)
	# Cờ cốt truyện ⇒ boss không hồi sinh; phần thưởng Ichor; báo level mở đường tắt.
	SaveManager.current.get("story_flags", {})[String(story_flag)] = true
	SaveManager.current["ichor"] = int(SaveManager.current.get("ichor", 0)) + (data.ichor_drop if data else 120)
	defeated.emit()
	SaveManager.autosave()
	await get_tree().create_timer(2.2).timeout
	queue_free()

# ---------------------------------------------------------------- hitbox / quét
func _scan_melee(dmg: float) -> void:
	if _hit_this_swing:
		return
	for b in melee_box.get_overlapping_bodies():
		if b.is_in_group("player") and b.has_method("take_hit"):
			b.take_hit(dmg, _facing, self)
			_hit_this_swing = true
			return

func _position_melee() -> void:
	melee_box.position = Vector2(46.0 * _facing, -18.0)

func _set_box(area: Area2D, shape: CollisionShape2D, on: bool) -> void:
	area.monitoring = on
	shape.set_deferred("disabled", not on)

# ---------------------------------------------------------------- helpers
func _max_hp() -> float:
	return data.max_health if data else 420.0

func _speed() -> float:
	return (data.move_speed if data else 70.0) * (p2_speed_mul if _phase == 2 else p1_speed_mul)

func _has_player() -> bool:
	return _player != null and is_instance_valid(_player)

func _dist_x() -> float:
	return absf(_player.global_position.x - global_position.x) if _has_player() else 9999.0

func _face_player() -> void:
	if not _has_player():
		return
	var dx := _player.global_position.x - global_position.x
	if absf(dx) > 14.0:
		_facing = 1 if dx >= 0.0 else -1

# ---------------------------------------------------------------- visual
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
		S.TELE_SLAM, S.TELE_LUNGE, S.TELE_COMBO: return "windup"
		S.SLAM, S.COMBO:                         return "slam"
		S.LUNGE:                                 return "lunge"
		S.POUND_RISE, S.POUND_FALL, S.SHOCKWAVE: return "pound"
		S.APPROACH:                              return "walk"
		S.DEAD:                                  return "death"
		S.DORMANT:                               return "dormant" if _anims.has("dormant") else "idle"
		S.INTRO:                                 return _intro_anim()
		S.PHASE_SHIFT:                           return "enrage" if _anims.has("enrage") else _fallback_roar()
		_:                                       return "idle"

## Chuỗi thức tỉnh theo thời gian trong INTRO: gục → trỗi dậy → gầm.
func _intro_anim() -> String:
	var e := INTRO_DUR - _t
	if e < 0.9 and _anims.has("dormant"):
		return "dormant"
	if e < 2.0 and _anims.has("rise"):
		return "rise"
	return _fallback_roar()

func _fallback_roar() -> String:
	return "roar" if _anims.has("roar") else "idle"

func _update_visual(delta: float) -> void:
	_flash_t = maxf(0.0, _flash_t - delta)
	_shake = maxf(0.0, _shake - delta)
	_set_anim(_state_to_anim())
	_update_anim(delta)

	# Art đã có màu huyết sẵn → nền giữ nguyên (WHITE). Chỉ nhấn khi telegraph/trúng/đổi pha.
	var tint := Color.WHITE
	if _phase == 2:
		tint = Color(1.25, 0.7, 0.72)                    # nổi điên: đỏ hơn
	if _state in [S.TELE_SLAM, S.TELE_LUNGE, S.TELE_COMBO]:
		tint = Color(1.5, 1.15, 0.6)                     # vàng cảnh báo
	if _flash_t > 0.0:
		tint = Color(2.0, 1.7, 1.7)
	if _state == S.PHASE_SHIFT:
		tint = Color(2.2, 0.7, 0.8)
	sprite.modulate = sprite.modulate.lerp(tint, clampf(delta * 18.0, 0.0, 1.0))

	# Hướng + rung lắc (giậm đất / đổi pha). Art quay trái → đảo chiều.
	var shx := (randf() - 0.5) * _shake * 8.0
	# Scale theo zone — boss giữ tỉ lệ 2× player ở mọi zone (xem docs/SCALE_RULES.md).
	var af := art_faces_override if art_faces_override != 0 else ART_FACES
	sprite.scale = Vector2(GLOBAL_SCALE * zone_scale_mul * af * _facing,
	                       GLOBAL_SCALE * zone_scale_mul)
	sprite.position.x = shx
	tele_marker.position = Vector2(46.0 * _facing, -18.0)
	if tele_marker.visible:
		tele_marker.modulate.a = 0.35 + 0.45 * absf(sin(Time.get_ticks_msec() * 0.02))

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
