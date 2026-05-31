extends CharacterBody2D
class_name Player
## Player — máy trạng thái + combat (PRD FR-1, FR-2).
##
## States: IDLE / RUN / JUMP / FALL / WALL_SLIDE / ATTACK / DASH / ROLL / HURT / DEAD.
## Năng lực ma cà rồng (dash "lướt máu", hút sinh lực) làm TĂNG Huyết Nhiễm; combat
## thường thì theo `corruption_per_hit` của vũ khí. Không có thanh thể lực (FR-1.4) —
## sức nặng đến từ cơ chế checkpoint, không từ stamina.

signal health_changed(current: float, maximum: float)
signal rage_changed(current: float, maximum: float)
signal ultimate_started(mode: int)   # 1 = Dawn's Wrath, 2 = Crimson Throne
signal ultimate_ended()
signal died()

enum State { IDLE, RUN, JUMP, FALL, WALL_SLIDE, ATTACK, DASH, ROLL, HURT, DEAD, BLOCK, BAT_FORM, GRAPPLE, GLIDE }

@export_group("Movement")
@export var speed: float = 140.0
@export var acceleration: float = 1400.0
@export var friction: float = 1800.0
@export var jump_velocity: float = -340.0
@export var max_jumps: int = 2                  ## nhảy 2 tầng (FR-2.1)
@export var gravity: float = 1100.0
@export var max_fall_speed: float = 600.0
@export_group("Glide")
@export var glide_gravity: float = 220.0          ## trọng lực khi đang lượn (rất nhẹ)
@export var glide_max_fall: float = 90.0          ## tốc độ rơi tối đa khi lượn
@export var glide_horizontal_mul: float = 1.10    ## boost ngang khi lượn (cape catching wind)
@export var glide_min_fall_y: float = 80.0        ## chỉ kích hoạt glide khi đã rơi đủ tốc độ
@export var wall_slide_speed: float = 80.0
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.12

@export_group("Vampire abilities")
@export var dash_speed: float = 420.0            ## lướt máu (FR-1.3)
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.45
@export var dash_corruption: float = 4.0         ## +Huyết Nhiễm mỗi lần dash
@export var lifesteal_damage: float = 8.0        ## hút sinh lực
@export var lifesteal_heal: float = 10.0
@export var lifesteal_corruption: float = 6.0
@export var lifesteal_cooldown: float = 0.8

@export_group("Defense")
@export var roll_speed: float = 220.0            ## lăn né, có i-frame (FR-1.4)
@export var roll_duration: float = 0.35
@export var hurt_duration: float = 0.25
@export var hurt_invincibility: float = 0.6

@export_group("Parry / Block")
@export var block_duration: float = 0.45         ## tổng thời gian thế thủ (tap)
@export var parry_window: float = 0.18           ## cửa sổ parry hoàn hảo (đầu thế thủ)
@export var block_damage_mult: float = 0.3       ## đỡ trễ: chỉ ăn 30% sát thương
@export var parry_corruption_reduce: float = 3.0 ## kỹ thuật con người → giảm Huyết Nhiễm
@export var counter_damage_mult: float = 2.0     ## đòn phản công sau parry mạnh gấp đôi
@export var counter_ready_time: float = 1.2      ## thời hạn dùng đòn phản công

@export_group("Skills — Blood Burst / Bat Form / Grapple")
@export var burst_damage_base: float = 14.0     ## sát thương nền của đòn hắc ám
@export var burst_damage_per_corr: float = 0.25 ## thêm sát thương theo Huyết Nhiễm (FR-3.3)
@export var burst_radius: float = 92.0
@export var burst_cooldown: float = 3.5
@export var burst_lifesteal_ratio: float = 0.4
@export var burst_corruption: float = 6.0
@export var bat_speed: float = 360.0
@export var bat_duration: float = 1.4
@export var bat_cooldown: float = 5.0
@export var bat_corruption: float = 8.0
@export var grapple_range: float = 240.0
@export var grapple_cooldown: float = 2.0
@export var grapple_duration: float = 0.28

@export_group("Ultimate — Cây Nộ / Blood Fury")
@export var rage_gain_attack_hit: float = 3.0       ## chém trúng quái
@export var rage_gain_lifesteal: float = 8.0        ## hút máu thành công
@export var rage_gain_burst_hit: float = 5.0        ## blood burst trúng/quái
@export var rage_gain_parry: float = 10.0           ## parry hoàn hảo
@export var rage_gain_take_hit: float = 3.0         ## bị đánh (tuyệt vọng)
@export var rage_decay_rate: float = 6.0            ## nộ giảm/giây khi ngoài combat
@export var rage_decay_delay: float = 8.0           ## sau bao lâu không combat mới giảm
@export var ult_duration: float = 6.0               ## thời lượng cực kỹ
@export var ult_corruption_threshold: float = 50.0  ## ngưỡng đổi giữa hai cực kỹ
@export var ult_dawn_damage_mult: float = 1.5       ## Bình Minh: +50% sát thương
@export var ult_dawn_heal_on_cast: float = 30.0     ## Bình Minh: hồi máu khi kích hoạt
@export var ult_dawn_purify_per_hit: float = 1.5    ## Bình Minh: lifesteal/chém giảm corruption
@export var ult_dawn_corruption: float = -10.0      ## Bình Minh: corruption khi cast
@export var ult_crimson_damage_mult: float = 1.8    ## Ngai Huyết: x1.8 sát thương
@export var ult_crimson_lifesteal_per_hit: float = 4.0  ## Ngai Huyết: hồi máu mỗi đòn trúng
@export var ult_crimson_corruption: float = 10.0    ## Ngai Huyết: corruption khi cast

@export_group("Stats / loadout")
@export var max_health: float = 100.0
@export var weapon: WeaponData                  ## light attack — mouse trái / J
@export var heavy_weapon: WeaponData             ## heavy attack — chuột giữa / K, chậm-mạnh
@export var ranged_weapon: WeaponData            ## vũ khí tầm xa #1 (dao ném) — FR-1.2
@export var ranged_weapon_2: WeaponData          ## vũ khí tầm xa #2 (nỏ) — FR-1.2

@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Sprite
@onready var guard: Polygon2D = $Visual/Guard
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var name_tag: Label = $NameTag

# Bộ animation vẽ tay (nạp từ poses.json). Frame đã thu cùng tỉ lệ trong tool;
# ở đây chỉ nhân một scale chung + tinh chỉnh từng anim nếu cần. Neo theo chân.
const GLOBAL_SCALE := 0.072             # art mới (frame chuẩn hoá ~600px) → cao ~43px trên màn
const ART_FACES := -1                   # art vẽ quay TRÁI → cần đảo chiều lật cho khớp hướng
const POSES_JSON := "res://assets/sprites/player/poses.json"
var _anims := {}                       # key -> {fps, loop, frames:[{tex,ax,ay,h}]}
var _pose_flip := {"glide": -1}        # anim nào vẽ ngược hướng thì lật (glide: face đối ngược _facing)
# Per-frame flip override (áp lên trên _pose_flip). Dùng khi 1 pose có vài frame
# vẽ ngược chiều khác nhau (vd heavy1 file 1 ngược, file 2 đúng).
var _pose_frame_flip := {
	"heavy1": [-1, 1, 1],  # frame 0 (windup) ngược canonical → flip. Frame 1 (strike NEW), 2 (aftermath) đúng.
}
var _land_timer := 0.0                 # hiện pose "land" (khuỵu gối) một chút sau khi đáp
# Tỉ lệ pose-specific. Body height đã normalize ở processor, NHƯNG vài pose có
# extension xa khác thường → cần fine-tune scale để visual đồng đều với idle.
# Tăng (>1.0) cho pose có cape/sabre extending UP nhiều (frame tall → body phần
# nhỏ → cần boost). Giảm (<1.0) cho pose body to relative tới frame.
# ════════════════════════════════════════════════════════════════════════════════
# USER-TUNED VALUES — KHÔNG đổi không có lý do!
# Đã calibrate by tay qua nhiều iteration với user. Xem docs/SCALE_RULES.md §"User-tuned multipliers".
# Quy tắc: khi user replace ảnh mới, KHÔNG reset các giá trị này — chỉ tune nếu user
# explicit báo pose đó vẫn lệch.
# ════════════════════════════════════════════════════════════════════════════════
var _pose_scale_mul := {
	"attack1": 0.92,   # combo 1 wind-up + strike (light)
	"attack2": 0.92,   # combo 2 wind-up + strike
	"attack3": 0.85,   # combo 3 thrust: sabre+body horizontal rất dài
	"heavy1": 1.00,    # overhead slam — baseline
	"heavy2": 0.90,    # horizontal cleave wide
	"heavy3": 0.72,    # ground stab thrust: pose horizontal dài
	"run": 0.93,       # 12-frame cycle: hơi to → giảm nhẹ
	"jump": 1.18,      # rise pose (chỉ chứa player_jump 1,2 — windup + launch)
	"fall": 1.85,      # player_jump 3 — air/wall-dash; cape extending → extent_norm nhỏ → boost mạnh
	"land": 0.55,      # player_jump 4 — body fill frame → giảm vừa
	"dash": 0.90,      # dash hơi to
	"dash_light": 0.90,# dash slash — body horizontal, tương tự dash
	"dash_heavy": 0.82,# dash pierce thrust: extending xa hơn → nhỏ thêm
	"grapple_t": 1.27, # grapple — frame 0 extent_norm=0.79, frame 1 hook extends up → boost match idle
	"throw": 0.95,    # phi tiêu — sprite total ~41px (~idle 43); body ~21px — pose có arm raised cao
	"throw_combo": 0.95, # slash+toss — body ~24px, sprite ~41px (sát idle 43)
	"throw_combo2": 0.95, # double toss — body ~25px, sprite ~41px (match throw_combo)
	"glide": 0.80,    # lượn cape mở rộng — sprite ~35px (smaller than idle 43, cape area chiếm visual)
}
# Per-frame override (áp lên trên pose mul). Dùng khi 1 pose có vài frame extent
# khác xa nhau — vd jump 1,2 body fill nguyên frame nhưng 3,4 cape extending up.
# Key = anim_key, value = array of mul (1 phần tử / frame). Thiếu key → bỏ qua.
var _pose_frame_mul := {
	# jump pose chỉ chứa 2 frame (player_jump 1,2 = windup + launch).
	# Frame 3,4 đi qua pose `fall` và `land` — tune tại _pose_scale_mul.
	# Calibrate: cả 2 frame body display = 23.5px (match fall pose).
	# Frame 0 extent_norm=0.726, frame 1 extent_norm=0.621 → frame_mul khác nhau.
	"jump": [0.75, 0.88],
	# heavy1: 3 frame — frame 0 windup (sabre UP, body nhỏ), frame 1 strike (NEW mid-frame),
	# frame 2 aftermath. Equalize body ~26px (strike + aftermath gần nhau, windup boost lên).
	"heavy1": [1.22, 1.05, 1.05],
	# grapple: frame 0 (bắn móc, body fill frame), frame 1 (đu — hook extending UP làm frame_h x1.58 frame 0).
	# Calibrate: cả 2 frame body display ≈ 36.5px (= idle baseline).
	"grapple_t": [1.0, 1.58],
	# throw: pose_mul=1.15 → giảm tổng sprite size; frame ratio giữ 1.0 cả 2.
	"throw": [1.0, 1.0],
	# throw_combo: 3 frame. Frame 2 release có frame_h thấp hơn → body to → cần nhỏ thêm.
	"throw_combo": [1.0, 1.0, 0.84],
}
# Idle's frame height = baseline cho extent normalize trong _show_frame.
# Mọi pose khác (attack/run/heavy với sabre/cape extending) sẽ scale xuống bằng tỉ lệ
# idle_h / frame_h để visual display HEIGHT bằng idle ở mọi pose.
var _idle_frame_h := 600.0
var _anim_key := ""
var _anim_t := 0.0
var _anim_frame := -1

var _state: int = State.IDLE
var _facing: int = 1
var _health: float = 0.0
var control_locked := false      ## khóa điều khiển khi đang chiếu cutscene
var zone_scale_mul := 1.0        ## hệ số cỡ theo cảnh (nhà to, ngoài trời chuẩn, boss to nhẹ)
var _jumps_left: int = 0
var _invincible: bool = false

# timers
var _coyote := 0.0
var _jump_buffer := 0.0
var _state_timer := 0.0
var _dash_cd := 0.0
var _lifesteal_cd := 0.0
var _ranged_cd := 0.0
var _ranged2_cd := 0.0           ## hồi nỏ riêng
var _combo_throw_window := 0.0   ## window sau combo throw cho phép chain throw_combo2
var _burst_cd := 0.0             ## hồi đòn hắc ám
var _bat_cd := 0.0               ## hồi hóa dơi
var _bat_t := 0.0                ## thời lượng hóa dơi còn lại
var _grapple_cd := 0.0           ## hồi móc đu
var _cast_anim_t := 0.0          ## thời gian còn lại hiện pose cast (crossbow/burst)
var _cast_anim_key := ""
var _bat_swarm: Sprite2D = null
var _grapple_line: Line2D = null
var _grapple_hook: Sprite2D = null

# Rage / Ultimate — Cây Nộ
const RAGE_MAX := 100.0
var rage: float = 0.0
var _rage_idle_t := 0.0          ## thời gian không combat (để bắt đầu suy giảm)
var _ult_t := 0.0                ## thời lượng cực kỹ còn lại
var _ult_mode := 0               ## 0=off, 1=Bình Minh Phẫn Nộ, 2=Ngai Huyết Giáng Lâm
var _ult_aura: Node2D = null     ## hào quang khi đang ult
var _ult_phantom_bats: Sprite2D = null   ## dơi ma đeo bên hông khi Ngai Huyết

# parry / block
var _parry_window_t := 0.0      # còn trong cửa sổ parry hoàn hảo nếu > 0
var _counter_t := 0.0           # đòn phản công còn hiệu lực nếu > 0
var _parry_flash := 0.0         # chớp sáng khi parry thành công
var _block_flash := 0.0         # chớp khi đỡ (trễ)

# combo
var _combo_index := 0
var _combo_type := 0                  ## 0=LIGHT, 1=HEAVY; type của chiêu hiện tại trong combo
var _combo_seq: Array = []            ## lịch sử [0,0,1] = L-L-H, để tính mix bonus
var _attack_buffered := false         ## buffered light
var _heavy_buffered := false          ## buffered heavy
var _hit_this_swing: Array = []
const COMBO_LIGHT := 0
const COMBO_HEAVY := 1
const COMBO_DASH_LIGHT := 2   ## dash-cancel → light strike (sliding slash)
const COMBO_DASH_HEAVY := 3   ## dash-cancel → heavy pierce (lunge stab)

# visual juice — animation "giả" cho sprite tĩnh (squash/stretch, bob, lean, flash)
var _bob_t := 0.0
var _impulse := Vector2.ONE     # cú hích tức thời (nhảy/tiếp đất/dash), tự về 1
var _lean := 0.0                # nghiêng người khi chạy
var _roll_spin := 0.0           # xoay tròn khi lăn
var _flip_left := 0.0           # nhào lộn còn lại (rad) khi nhảy đôi
var _flip_angle := 0.0
var _attack_lunge := 0.0        # lao người tới khi chém
var _hurt_flash := 0.0

func _ready() -> void:
	add_to_group("player")
	# Áp nâng cấp Vitality đã lưu (nâng cấp tại Sanctuary cộng dồn vào max_health).
	var saved_mx := float(SaveManager.current.get("max_health", max_health))
	if saved_mx > max_health:
		max_health = saved_mx
	_health = max_health
	_set_attack_hitbox_enabled(false)
	_load_poses()
	_set_anim("idle")
	_update_anim(0.0)
	GameManager.register_player(self)
	health_changed.emit(_health, max_health)

func _load_poses() -> void:
	if not FileAccess.file_exists(POSES_JSON):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(POSES_JSON))
	if typeof(data) != TYPE_DICTIONARY:
		return
	sprite.centered = false
	for key in data["poses"]:
		var a: Dictionary = data["poses"][key]
		var frames := []
		for fr in a["frames"]:
			var tex := load(fr["file"]) as Texture2D
			if tex != null:
				frames.append({"tex": tex, "ax": float(fr["ax"]), "ay": float(fr["ay"]), "h": float(fr["h"])})
		if not frames.is_empty():
			_anims[key] = {"fps": float(a["fps"]), "loop": bool(a["loop"]), "frames": frames}
	# Capture idle frame h làm extent baseline cho per-frame scale normalize.
	if _anims.has("idle") and _anims["idle"]["frames"].size() > 0:
		_idle_frame_h = float(_anims["idle"]["frames"][0]["h"])

## Chọn anim theo trạng thái (combo dùng attack1/2/3).
func _pose_key_for_state() -> String:
	# Đang cast kỹ năng không-state (crossbow/burst) → hiện pose tạm.
	if _cast_anim_t > 0.0 and _cast_anim_key != "":
		return _cast_anim_key
	# Vừa đáp đất → khuỵu gối một chút trước khi đứng/chạy.
	if _land_timer > 0.0 and is_on_floor() and (_state == State.IDLE or _state == State.RUN):
		return "land"
	match _state:
		State.RUN: return "run"
		State.JUMP: return "jump"
		State.FALL: return "fall"
		State.GLIDE: return "glide"
		State.WALL_SLIDE: return "wallslide"
		State.DASH: return "dash"
		State.ROLL: return "roll"
		State.HURT: return "hurt"
		State.DEAD: return "death"
		State.BLOCK: return "block"
		State.BAT_FORM: return "batform"
		State.GRAPPLE: return "grapple_t"
		State.ATTACK:
			if _combo_type == COMBO_DASH_LIGHT:
				return "dash_light"
			elif _combo_type == COMBO_DASH_HEAVY:
				return "dash_heavy"
			elif _combo_type == COMBO_HEAVY:
				return ["heavy1", "heavy2", "heavy3"][clampi(_combo_index, 0, 2)]
			return ["attack1", "attack2", "attack3"][clampi(_combo_index, 0, 2)]
		_: return "idle"

func _set_anim(key: String) -> void:
	if key == _anim_key or not _anims.has(key):
		return
	_anim_key = key
	_anim_t = 0.0
	_anim_frame = -1   # buộc cập nhật frame đầu

## Tính frame hiện tại theo thời gian (hoặc theo tiến trình đòn với attack).
func _update_anim(delta: float) -> void:
	if not _anims.has(_anim_key):
		return
	var a: Dictionary = _anims[_anim_key]
	var n: int = a["frames"].size()
	var f := 0
	if _anim_key.begins_with("attack"):
		var dur: float = weapon.attack_duration if weapon else 0.3
		var pr := clampf(1.0 - _state_timer / dur, 0.0, 1.0)
		f = clampi(int(pr * n), 0, n - 1)
	else:
		_anim_t += delta
		var fps: float = a["fps"]
		if _anim_key == "run":
			# 12 frame cycle (1.5x so với 8 frame cũ) → bump coef 22→33 & clamp 9..26→14..40
			# để stride frequency (số bước/giây) GIỮ NGUYÊN — chỉ chuyển pose mượt hơn.
			fps = clampf(absf(velocity.x) / speed * 33.0, 14.0, 40.0)
		if fps <= 0.0:
			fps = 1.0
		var idx := int(_anim_t * fps)
		f = (idx % n) if a["loop"] else mini(idx, n - 1)
	if f != _anim_frame:
		_anim_frame = f
		_show_frame(a["frames"][f])

func _show_frame(p: Dictionary) -> void:
	sprite.texture = p["tex"]
	sprite.offset = Vector2(-p["ax"], -p["ay"])   # neo điểm chân về gốc node
	# Per-frame extent normalize: idle frame h = baseline. Frame nào có sabre/cape
	# extending lên cao thì frame_h lớn → scale nhỏ lại để visual extent display = idle.
	# Tránh attack/run/heavy tower lên gấp đôi idle (sabre giơ cao).
	var frame_h: float = float(p.get("h", _idle_frame_h))
	var extent_norm: float = _idle_frame_h / max(frame_h, 1.0)
	var mul: float = _pose_scale_mul.get(_anim_key, 1.0)
	# Per-frame override (jump 1,2 vs 3 — xem _pose_frame_mul)
	if _pose_frame_mul.has(_anim_key):
		var arr: Array = _pose_frame_mul[_anim_key]
		if _anim_frame >= 0 and _anim_frame < arr.size():
			mul *= float(arr[_anim_frame])
	var s: float = GLOBAL_SCALE * mul * extent_norm
	var flip: float = _pose_flip.get(_anim_key, 1)
	# Per-frame flip override (vd heavy1 file 1 cần flip, file 2 không).
	if _pose_frame_flip.has(_anim_key):
		var arr: Array = _pose_frame_flip[_anim_key]
		if _anim_frame >= 0 and _anim_frame < arr.size():
			flip *= float(arr[_anim_frame])
	sprite.scale = Vector2(s * flip, s)

# ---------------------------------------------------------------- main loop
func _physics_process(delta: float) -> void:
	_tick_timers(delta)
	if control_locked and _state != State.DEAD:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		_apply_gravity(delta)
		_change_state(State.IDLE if is_on_floor() else State.FALL)
		move_and_slide()
		_animate_visual(delta)
		return
	if _state != State.DEAD:
		_read_buffers()
		_try_throw()
		_try_crossbow()
		_try_blood_burst()
		_try_bat_form()
		_try_grapple()
		_try_ultimate()

	match _state:
		State.IDLE, State.RUN:
			_state_ground(delta)
		State.JUMP, State.FALL:
			_state_air(delta)
		State.GLIDE:
			_state_glide(delta)
		State.WALL_SLIDE:
			_state_wall(delta)
		State.ATTACK:
			_state_attack(delta)
		State.DASH:
			_state_dash(delta)
		State.ROLL:
			_state_roll(delta)
		State.BLOCK:
			_state_block(delta)
		State.BAT_FORM:
			_state_bat(delta)
		State.GRAPPLE:
			if _grapple_line and is_instance_valid(_grapple_line):
				_grapple_line.set_point_position(0, global_position + Vector2(0, -18))
		State.HURT:
			_state_hurt(delta)
		State.DEAD:
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)
			_apply_gravity(delta)

	move_and_slide()
	_animate_visual(delta)

func _tick_timers(delta: float) -> void:
	_coyote = maxf(0.0, _coyote - delta)
	_jump_buffer = maxf(0.0, _jump_buffer - delta)
	_state_timer = maxf(0.0, _state_timer - delta)
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_lifesteal_cd = maxf(0.0, _lifesteal_cd - delta)
	_ranged_cd = maxf(0.0, _ranged_cd - delta)
	_ranged2_cd = maxf(0.0, _ranged2_cd - delta)
	_burst_cd = maxf(0.0, _burst_cd - delta)
	_bat_cd = maxf(0.0, _bat_cd - delta)
	_grapple_cd = maxf(0.0, _grapple_cd - delta)
	_combo_throw_window = maxf(0.0, _combo_throw_window - delta)
	_bat_t = maxf(0.0, _bat_t - delta)
	_cast_anim_t = maxf(0.0, _cast_anim_t - delta)
	_land_timer = maxf(0.0, _land_timer - delta)
	_parry_window_t = maxf(0.0, _parry_window_t - delta)
	_counter_t = maxf(0.0, _counter_t - delta)
	_rage_idle_t += delta
	# Cực kỹ: đếm ngược; khi hết thì gọi _on_ult_end để dọn buff/aura.
	if _ult_t > 0.0:
		_ult_t = maxf(0.0, _ult_t - delta)
		if _ult_t == 0.0 and _ult_mode != 0:
			_on_ult_end()
	# Ngoài combat đủ lâu → nộ suy giảm về 0.
	if _ult_t <= 0.0 and _rage_idle_t > rage_decay_delay and rage > 0.0:
		rage = maxf(0.0, rage - rage_decay_rate * delta)
		rage_changed.emit(rage, RAGE_MAX)

func _read_buffers() -> void:
	if Input.is_action_just_pressed("jump"):
		_jump_buffer = jump_buffer_time
	if Input.is_action_just_pressed("attack"):
		_attack_buffered = true
	if Input.is_action_just_pressed("heavy_attack"):
		_heavy_buffered = true

# ---------------------------------------------------------------- states
func _state_ground(delta: float) -> void:
	_apply_gravity(delta)
	var dir := _input_dir()
	_move_horizontal(dir, delta)
	_update_facing(dir)

	if not is_on_floor():
		_change_state(State.FALL)
		return
	_jumps_left = max_jumps

	if _try_actions():
		return
	if _jump_buffer > 0.0:
		_do_jump()
		return
	_change_state(State.RUN if absf(velocity.x) > 5.0 else State.IDLE)

func _state_air(delta: float) -> void:
	_apply_gravity(delta)
	var dir := _input_dir()
	_move_horizontal(dir, delta)
	_update_facing(dir)

	if is_on_floor():
		_impulse = Vector2(1.22, 0.8)        # ép dẹt khi tiếp đất
		_land_timer = 0.12                   # hiện pose khuỵu gối một chút
		_change_state(State.IDLE)
		return
	if is_on_wall_only() and dir == _wall_normal_dir() * -1 and velocity.y > 0.0:
		_change_state(State.WALL_SLIDE)
		return
	if _try_actions():
		return
	if _jump_buffer > 0.0 and (_jumps_left > 0 or _coyote > 0.0):
		_do_jump()
		return
	# Glide: đang rơi đủ tốc + giữ jump (không phải vừa nhấn → tránh đè lên air jump).
	if velocity.y > glide_min_fall_y and Input.is_action_pressed("jump") \
			and not Input.is_action_just_pressed("jump"):
		_change_state(State.GLIDE)

## Lượn trên không bằng cape: trọng lực rất nhẹ, fall speed bị cap thấp, có boost ngang.
## Giữ "jump" để duy trì. Tap "jump" → air jump (nếu còn). Release "jump" → trở về FALL.
func _state_glide(delta: float) -> void:
	var s: float = _msc()
	var dir := _input_dir()
	# Tap jump → exit + air jump (nếu còn nhảy).
	if Input.is_action_just_pressed("jump") and _jumps_left > 0:
		_do_jump()
		return
	# Release jump → exit về FALL.
	if not Input.is_action_pressed("jump"):
		_change_state(State.FALL)
		return
	# Chạm đất → IDLE.
	if is_on_floor():
		_impulse = Vector2(1.05, 0.95)
		_land_timer = 0.10
		_change_state(State.IDLE)
		return
	# Chạm tường khi đang lao xuống → wallslide.
	if is_on_wall_only() and dir == _wall_normal_dir() * -1:
		_change_state(State.WALL_SLIDE)
		return
	# Action ưu tiên (throw/crossbow/skill).
	if _try_actions():
		return
	# Trọng lực + cap fall speed (cape catching air).
	velocity.y = minf(velocity.y + glide_gravity * s * delta, glide_max_fall * s)
	# Di chuyển ngang với boost (drag forward).
	if absf(dir) > 0.01:
		velocity.x = move_toward(velocity.x, dir * speed * glide_horizontal_mul * s, acceleration * s * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * 0.4 * s * delta)
	_update_facing(dir)

func _state_wall(delta: float) -> void:
	var dir := _input_dir()
	var s: float = _msc()
	velocity.y = minf(velocity.y + gravity * s * delta, wall_slide_speed * s)
	_facing = _wall_normal_dir()        # quay mặt RA NGOÀI (cùng hướng wall normal)
	_apply_facing()
	_jumps_left = max_jumps

	if is_on_floor() or not is_on_wall():
		_change_state(State.FALL)
		return
	if _jump_buffer > 0.0:               # nhảy bật tường
		velocity.y = jump_velocity * s
		velocity.x = _wall_normal_dir() * speed * s
		_jump_buffer = 0.0
		_jumps_left -= 1
		_change_state(State.JUMP)
		return
	if _try_actions():
		return
	if dir == _wall_normal_dir():        # rời tường
		_change_state(State.FALL)

func _state_attack(delta: float) -> void:
	# Mỗi đòn chém đẩy người tới trước (đã set ở _begin_attack), giảm tốc dần để
	# kết thúc swing thì gần đứng — chém thứ 2/3 lại bật ra trước.
	velocity.x = move_toward(velocity.x, 0.0, friction * 0.45 * _msc() * delta)
	_apply_gravity(delta)

	var w: WeaponData = _current_weapon()
	var dur := w.attack_duration if w else 0.3
	var elapsed := dur - _state_timer
	# Cửa sổ active của lưỡi đòn.
	var active := elapsed >= dur * 0.15 and elapsed <= dur * 0.6
	_set_attack_hitbox_enabled(active)
	if active:
		_process_attack_hits()

	if _state_timer <= 0.0:
		_set_attack_hitbox_enabled(false)
		# Dash attack là 1-shot. Sau khi kết thúc, có thể chain vào combo light/heavy bình thường
		# (combo_index reset về 0, combo_type chuyển sang light/heavy).
		var was_dash := _combo_type == COMBO_DASH_LIGHT or _combo_type == COMBO_DASH_HEAVY
		if was_dash:
			if _heavy_buffered:
				_combo_index = 0
				_combo_type = COMBO_HEAVY
				_begin_attack(false)
				return
			elif _attack_buffered:
				_combo_index = 0
				_combo_type = COMBO_LIGHT
				_begin_attack(false)
				return
			else:
				_combo_index = 0
				_combo_seq.clear()
				_change_state(State.IDLE if is_on_floor() else State.FALL)
				return
		# Light/Heavy combo normal — branch giữa combo nếu buffered, hoặc reset.
		var combo_max := w.combo_count if w else 1
		if _heavy_buffered and _combo_index < combo_max - 1:
			_combo_index += 1
			_combo_type = COMBO_HEAVY
			_begin_attack(false)
		elif _attack_buffered and _combo_index < combo_max - 1:
			_combo_index += 1
			_combo_type = COMBO_LIGHT
			_begin_attack(false)
		else:
			_combo_index = 0
			_combo_seq.clear()
			_change_state(State.IDLE if is_on_floor() else State.FALL)

## Vũ khí hiện tại theo combo type — light/heavy/dash variants.
func _current_weapon() -> WeaponData:
	if (_combo_type == COMBO_HEAVY or _combo_type == COMBO_DASH_HEAVY) and heavy_weapon != null:
		return heavy_weapon
	return weapon

## Damage multiplier theo combo type — dash light 1.5×, dash heavy 2.0×.
func _dash_damage_mult() -> float:
	if _combo_type == COMBO_DASH_LIGHT:
		return 1.5
	if _combo_type == COMBO_DASH_HEAVY:
		return 2.0
	return 1.0

## Dash-cancel attack: tung đòn mạnh hơn thường + lunge sâu + i-frame ngắn.
func _begin_dash_attack(is_heavy: bool) -> void:
	_attack_buffered = false
	_heavy_buffered = false
	_hit_this_swing.clear()
	_combo_index = 0
	_combo_type = COMBO_DASH_HEAVY if is_heavy else COMBO_DASH_LIGHT
	_combo_seq.clear()
	_combo_seq.append(_combo_type)
	# Duration ngắn — dash-attack snappy.
	_state_timer = 0.4 if is_heavy else 0.25
	_position_attack_hitbox()
	# Lunge sâu — dash đẩy player tới xa hơn cú chém thường.
	var lunge: float = 320.0 if is_heavy else 220.0
	velocity.x = _facing * lunge * _msc()
	_cast_anim_t = 0.0    # tắt cast pose để dùng dash_light/dash_heavy
	_change_state(State.ATTACK)

func _state_dash(delta: float) -> void:
	velocity.x = _facing * dash_speed * _msc()
	velocity.y = 0.0
	# DASH CANCEL: bấm light/heavy giữa dash → tung đòn dash-attack (mạnh hơn thường).
	if Input.is_action_just_pressed("heavy_attack") and heavy_weapon != null:
		_invincible = false
		_begin_dash_attack(true)
		return
	if Input.is_action_just_pressed("attack") and weapon != null:
		_invincible = false
		_begin_dash_attack(false)
		return
	if _state_timer <= 0.0:
		_invincible = false
		_change_state(State.FALL)

func _state_roll(delta: float) -> void:
	_apply_gravity(delta)
	velocity.x = _facing * roll_speed * _msc()
	if _state_timer <= 0.0:
		_invincible = false
		_change_state(State.IDLE if is_on_floor() else State.FALL)

func _state_hurt(delta: float) -> void:
	_apply_gravity(delta)
	velocity.x = move_toward(velocity.x, 0.0, friction * 0.5 * delta)
	if _state_timer <= 0.0:
		_change_state(State.IDLE if is_on_floor() else State.FALL)

func _state_block(delta: float) -> void:
	# Đứng yên giữ thế thủ; có thể hủy sớm bằng lăn để né tiếp.
	_apply_gravity(delta)
	velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	if Input.is_action_just_pressed("roll"):
		_do_roll()
		return
	if _state_timer <= 0.0:
		_change_state(State.IDLE if is_on_floor() else State.FALL)

# ---------------------------------------------------------------- actions
## Trả về true nếu một hành động (dash/roll/lifesteal/attack) đã chiếm quyền state.
func _try_actions() -> bool:
	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_do_dash()
		return true
	if Input.is_action_just_pressed("roll"):
		_do_roll()
		return true
	if Input.is_action_just_pressed("parry"):
		_do_block()
		return true
	if Input.is_action_just_pressed("lifesteal") and _lifesteal_cd <= 0.0:
		_do_lifesteal()
		return true
	# Heavy ưu tiên trước light nếu cả 2 cùng buffered (phép quyết liệt hơn).
	if _heavy_buffered and heavy_weapon != null:
		_combo_index = 0
		_combo_type = COMBO_HEAVY
		_combo_seq.clear()
		_begin_attack(true)
		return true
	if _attack_buffered and weapon != null:
		_combo_index = 0
		_combo_type = COMBO_LIGHT
		_combo_seq.clear()
		_begin_attack(true)
		return true
	return false

func _do_jump() -> void:
	velocity.y = jump_velocity * _msc()       # nhảy cao tỉ lệ thuận với cỡ nhân vật
	_jump_buffer = 0.0
	_coyote = 0.0
	_jumps_left -= 1
	_impulse = Vector2(0.82, 1.22)           # vươn cao khi bật nhảy (không xoay)
	_change_state(State.JUMP)
	AudioManager.play_sfx_path("res://assets/audio/sfx/jump.ogg")

func _do_dash() -> void:
	# Lướt máu — năng lực ma cà rồng: +Huyết Nhiễm, có i-frame (FR-1.3 / FR-3.2).
	_dash_cd = dash_cooldown
	_invincible = true
	_state_timer = dash_duration
	_impulse = Vector2(1.12, 0.94)           # nhẹ — pose dash lo phần lực
	CorruptionManager.add(dash_corruption)
	_change_state(State.DASH)
	AudioManager.play_sfx_path("res://assets/audio/sfx/dash.ogg")

func _do_roll() -> void:
	# Lăn né — i-frame, không đổi Huyết Nhiễm (FR-1.4).
	_invincible = true
	_state_timer = roll_duration
	_change_state(State.ROLL)

func _do_block() -> void:
	# Đỡ đòn / parry — tap đúng lúc để chặn sạch + choáng địch (kỹ thuật con người).
	_state_timer = block_duration
	_parry_window_t = parry_window
	velocity.x = 0.0
	_change_state(State.BLOCK)

func _do_lifesteal() -> void:
	# Hút sinh lực — đổi sát thương lấy hồi máu, +Huyết Nhiễm (FR-1.3).
	_lifesteal_cd = lifesteal_cooldown
	_cast_anim_key = "lifesteal"
	_cast_anim_t = 0.45
	CorruptionManager.add(lifesteal_corruption)
	_position_attack_hitbox()
	_set_attack_hitbox_enabled(true)
	var healed := false
	for body in attack_hitbox.get_overlapping_bodies():
		if body.is_in_group("enemy") and body.has_method("take_hit"):
			body.take_hit(lifesteal_damage, _facing, self)
			healed = true
	_set_attack_hitbox_enabled(false)
	# Hút máu xác → biến xương. Xác đã tắt collision nên không bắt qua hitbox
	# được — phải distance-check trong group "corpse" trong tầm với của player.
	var atk_origin := global_position + Vector2(14.0 * _facing, -6.0)
	var corpse_range := 56.0 * _msc()
	for c in get_tree().get_nodes_in_group("corpse"):
		if c is Node2D and atk_origin.distance_to((c as Node2D).global_position) < corpse_range:
			if c.has_method("drain_to_skeleton"):
				c.drain_to_skeleton()
				healed = true
				_add_rage(rage_gain_lifesteal * 0.5)  # nửa nộ — xác đã sẵn, không khó như quái sống
				break                                 # mỗi cú hút chỉ rút 1 xác
	if healed:
		_heal(lifesteal_heal)
		_add_rage(rage_gain_lifesteal)

## Ném vũ khí tầm xa — bắn-rồi-chạy, không khoá state (FR-1.2).
func _try_throw() -> void:
	if ranged_weapon == null or _ranged_cd > 0.0:
		return
	if _state == State.HURT:
		return
	if Input.is_action_just_pressed("throw"):
		_do_throw()

func _do_throw() -> void:
	_ranged_cd = ranged_weapon.ranged_cooldown
	# Combo level 2 (Double Toss): nếu vừa làm combo 1 trong window 0.45s → chain throw_combo2.
	# Combo level 1 (Slash & Toss): nếu đang trong light attack → cancel attack thành toss.
	var is_combo2 := _combo_throw_window > 0.0 and _anims.has("throw_combo2")
	var is_combo1 := not is_combo2 and _state == State.ATTACK and _combo_type == COMBO_LIGHT and _anims.has("throw_combo")
	if is_combo2:
		_cast_anim_key = "throw_combo2"
		_cast_anim_t = 0.35
		_combo_throw_window = 0.0     # consumed
		_spawn_throw_projectile_delayed(0.20, 2)     # combo 2 boost: damage 1.6×, speed 1.3×
	elif is_combo1:
		_cast_anim_key = "throw_combo"
		_cast_anim_t = 0.35
		_combo_seq.clear()
		_set_attack_hitbox_enabled(false)
		_change_state(State.IDLE if is_on_floor() else State.FALL)
		_combo_throw_window = 0.45    # mở window cho combo 2
		_spawn_throw_projectile_delayed(0.20, 1)
	else:
		_cast_anim_key = "throw"
		_cast_anim_t = 0.22
		_spawn_throw_projectile_delayed(0.09, 0)

## combo_lvl: 0 = throw thường, 1 = Slash & Toss, 2 = Double Toss.
func _spawn_throw_projectile_delayed(delay: float, combo_lvl: int) -> void:
	# Capture facing + zone tại lúc bấm (tránh quay mặt giữa lúc đợi).
	var spawn_facing := _facing
	var spawn_zone := zone_scale_mul
	# Combo throws: tay duỗi xa hơn → offset lớn hơn (45 vs 25 throw thường).
	var x_off := (45.0 if combo_lvl > 0 else 25.0) * spawn_facing * spawn_zone
	var spawn_offset := Vector2(x_off, 15.0 - 35.0 * spawn_zone)
	await get_tree().create_timer(delay).timeout
	if not is_instance_valid(self):
		return
	var proj := preload("res://scenes/systems/projectile.tscn").instantiate()
	var host := get_parent()
	if host == null:
		host = get_tree().current_scene
	host.add_child(proj)
	proj.global_position = global_position + spawn_offset
	proj.setup(spawn_facing, ranged_weapon, self, spawn_zone)
	# Boost theo combo level.
	match combo_lvl:
		1:
			proj._damage *= 1.4
			proj._vel *= 1.2
		2:
			proj._damage *= 1.6
			proj._vel *= 1.3

# -------------------------------------------------------- NỎ (vũ khí tầm xa #2)
func _try_crossbow() -> void:
	if ranged_weapon_2 == null or _ranged2_cd > 0.0:
		return
	if _state == State.HURT or _state == State.BAT_FORM or _state == State.GRAPPLE:
		return
	if Input.is_action_just_pressed("crossbow"):
		_do_crossbow()

func _do_crossbow() -> void:
	_ranged2_cd = ranged_weapon_2.ranged_cooldown
	_cast_anim_key = "crossbow"
	_cast_anim_t = 0.35
	AudioManager.play_sfx_path("res://assets/audio/sfx/crossbow.ogg")
	var proj := preload("res://scenes/systems/projectile.tscn").instantiate()
	var host := get_parent()
	if host == null:
		host = get_tree().current_scene
	host.add_child(proj)
	# Spawn ở tay cầm crossbow phía trước (cách body ~25px scale theo zone) + hông level.
	proj.global_position = global_position + Vector2(25.0 * _facing * zone_scale_mul, 15.0 - 35.0 * zone_scale_mul)
	proj.setup(_facing, ranged_weapon_2, self, zone_scale_mul)

# -------------------------------------------------------- ĐÒN HẮC ÁM (Blood Burst)
func _try_blood_burst() -> void:
	if _burst_cd > 0.0:
		return
	if _state == State.HURT or _state == State.BAT_FORM or _state == State.GRAPPLE:
		return
	if Input.is_action_just_pressed("blood_burst"):
		_do_blood_burst()

func _do_blood_burst() -> void:
	_burst_cd = burst_cooldown
	_cast_anim_key = "burst"
	_cast_anim_t = 0.5
	AudioManager.play_sfx_path("res://assets/audio/sfx/blood_burst.ogg")
	var corr := CorruptionManager.get_value()
	var dmg: float = burst_damage_base + corr * burst_damage_per_corr   # mạnh dần theo Huyết Nhiễm (FR-3.3)
	var healed := 0.0
	for e in get_tree().get_nodes_in_group("enemy"):
		if e is Node2D and global_position.distance_to((e as Node2D).global_position) < burst_radius:
			if e.has_method("take_hit"):
				e.take_hit(dmg, _facing, self)
				healed += dmg * burst_lifesteal_ratio
				_add_rage(rage_gain_burst_hit)
	if healed > 0.0:
		_heal(minf(healed, 35.0))
	CorruptionManager.add(burst_corruption)
	_spawn_burst_vfx()
	_do_hitstop(0.08)

func _spawn_burst_vfx() -> void:
	var frames: Array = []
	for i in 4:
		var t := load("res://assets/sprites/vfx/burst_%d.png" % i)
		if t:
			frames.append(t)
	if frames.is_empty():
		return
	var spr := Sprite2D.new()
	spr.texture = frames[0]
	spr.centered = true
	# scale ảnh sao cho đường kính khớp burst_radius*2.
	var sscl: float = burst_radius * 2.0 / float(spr.texture.get_width())
	spr.scale = Vector2(sscl, sscl)
	spr.position = global_position + Vector2(0, -22)
	spr.z_index = 11
	var host := get_parent()
	if host == null:
		host = get_tree().current_scene
	host.add_child(spr)
	# Chạy 4 frame ~0.4s rồi mờ đi.
	var tw := create_tween()
	for i in range(1, frames.size()):
		tw.tween_interval(0.085)
		tw.tween_callback(func(): spr.texture = frames[i])
	tw.tween_property(spr, "modulate:a", 0.0, 0.3)
	tw.tween_callback(spr.queue_free)

# -------------------------------------------------------- HÓA DƠI (Bat Form)
## Năng lực mở khoá Metroidvania (relic Ải 2): chỉ dùng được khi đã nhặt relic
## tương ứng. Save mới khởi tạo story_flags = {} → khoá tới khi mở (giữ Ải 1 nguyên vẹn).
func _has_ability(flag: String) -> bool:
	return bool(SaveManager.current.get("story_flags", {}).get(flag, false))

func _try_bat_form() -> void:
	if _bat_cd > 0.0 or _bat_t > 0.0:
		return
	if _state == State.DEAD or _state == State.HURT or _state == State.GRAPPLE:
		return
	if Input.is_action_just_pressed("bat_form") and _has_ability("ability_bat_form"):
		_do_bat_form()

func _do_bat_form() -> void:
	_bat_cd = bat_cooldown
	_bat_t = bat_duration
	_invincible = true
	CorruptionManager.add(bat_corruption)
	_spawn_bat_swarm()
	_change_state(State.BAT_FORM)
	AudioManager.play_sfx_path("res://assets/audio/sfx/bat_transform.ogg")

func _spawn_bat_swarm() -> void:
	var first: Texture2D = load("res://assets/sprites/vfx/swarm_0.png")
	if first == null:
		return
	_bat_swarm = Sprite2D.new()
	_bat_swarm.texture = first
	_bat_swarm.centered = true
	var ws: float = 110.0 / float(first.get_width())
	_bat_swarm.scale = Vector2(ws, ws)
	_bat_swarm.position = Vector2(0, -20)              # quanh giữa thân player
	_bat_swarm.z_index = 11
	add_child(_bat_swarm)

func _state_bat(delta: float) -> void:
	var dir := _input_dir()
	var s: float = _msc()
	_update_facing(dir)
	velocity.x = move_toward(velocity.x, dir * bat_speed * s, acceleration * 1.4 * s * delta)
	# trọng lực giảm mạnh + giữ jump để bay lên
	velocity.y = minf(velocity.y + gravity * 0.18 * s * delta, max_fall_speed * 0.4 * s)
	if Input.is_action_pressed("jump"):
		velocity.y = -bat_speed * 0.65 * s
	# cycle frame đàn dơi
	if _bat_swarm and is_instance_valid(_bat_swarm):
		var f := int(Time.get_ticks_msec() / 90.0) % 4
		var tex: Texture2D = load("res://assets/sprites/vfx/swarm_%d.png" % f)
		if tex:
			_bat_swarm.texture = tex
	if _bat_t <= 0.0:
		# Cleanup chạy bên trong _change_state → _exit_bat_form.
		_change_state(State.FALL if not is_on_floor() else State.IDLE)

# -------------------------------------------------------- MÓC ĐU (Grappling Hook)
func _try_grapple() -> void:
	if _grapple_cd > 0.0:
		return
	if _state == State.DEAD or _state == State.HURT or _state == State.GRAPPLE:
		return
	if Input.is_action_just_pressed("grapple") and _has_ability("ability_grapple"):
		_do_grapple()

func _do_grapple() -> void:
	# Bắn tia chéo lên trước theo hướng đối mặt; nếu trúng vật thể (layer 1) → kéo tới.
	# Lưu ý: art quay TRÁI canonical → khi _facing=1 (player visually-right), tia bắn
	# về NGƯỢC chiều với hand_offset của pose. Đảo dấu _facing trong dir_v để khớp.
	var origin := global_position + Vector2(0, -18)
	var dir_v := Vector2(-0.65 * _facing, -0.78).normalized()
	var to := origin + dir_v * grapple_range
	var q := PhysicsRayQueryParameters2D.create(origin, to, 1)
	q.exclude = [self]
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		_grapple_cd = 0.35           # bắn hụt: hồi ngắn
		return
	_grapple_cd = grapple_cooldown
	_invincible = true
	var anchor: Vector2 = hit["position"]
	var target: Vector2 = anchor + Vector2(_facing * 14.0, 14.0)
	_change_state(State.GRAPPLE)
	_spawn_grapple_visual(anchor)
	var tw := create_tween()
	tw.tween_property(self, "global_position", target, grapple_duration).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func():
		_invincible = false
		velocity = Vector2.ZERO
		_clear_grapple_visual()
		_change_state(State.FALL))

func _spawn_grapple_visual(anchor: Vector2) -> void:
	var host := get_parent()
	if host == null:
		host = get_tree().current_scene
	# Móc cắm vào điểm neo (xoay theo hướng dây)
	var hook_tex: Texture2D = load("res://assets/sprites/vfx/grapple_hook.png")
	if hook_tex:
		_grapple_hook = Sprite2D.new()
		_grapple_hook.texture = hook_tex
		var hs: float = 32.0 / float(hook_tex.get_width())
		_grapple_hook.scale = Vector2(hs, hs)
		_grapple_hook.centered = true
		_grapple_hook.position = anchor
		_grapple_hook.rotation = (anchor - global_position).angle() + PI * 0.5
		_grapple_hook.z_index = 11
		host.add_child(_grapple_hook)
	# Dây xích kéo căng giữa player và móc, vẽ tile texture.
	var chain_tex: Texture2D = load("res://assets/sprites/vfx/grapple_chain.png")
	_grapple_line = Line2D.new()
	_grapple_line.width = 6.0
	_grapple_line.default_color = Color(0.16, 0.13, 0.12)
	if chain_tex:
		_grapple_line.texture = chain_tex
		_grapple_line.texture_mode = Line2D.LINE_TEXTURE_TILE
	_grapple_line.z_index = 10
	_grapple_line.add_point(global_position + Vector2(0, -18))
	_grapple_line.add_point(anchor)
	host.add_child(_grapple_line)

func _clear_grapple_visual() -> void:
	if _grapple_line and is_instance_valid(_grapple_line):
		_grapple_line.queue_free()
		_grapple_line = null
	if _grapple_hook and is_instance_valid(_grapple_hook):
		_grapple_hook.queue_free()
		_grapple_hook = null

# -------------------------------------------------------- CỰC KỸ (Cây Nộ / Blood Fury)
## Cộng nộ; reset đồng hồ ngoài-combat để hoãn suy giảm. Trong khi ult thì không tích.
func _add_rage(amount: float) -> void:
	if _ult_t > 0.0 or amount <= 0.0:
		return
	rage = clampf(rage + amount, 0.0, RAGE_MAX)
	_rage_idle_t = 0.0
	rage_changed.emit(rage, RAGE_MAX)

func _try_ultimate() -> void:
	if Input.is_action_just_pressed("ultimate"):
		# Diagnostic — luôn print khi bấm Y để biết tại sao ult không nổ.
		print("[ULT] Y pressed | rage=%.0f/%.0f | ult_t=%.2f | state=%d | locked=%s"
			% [rage, RAGE_MAX, _ult_t, _state, str(control_locked)])
		if _ult_t > 0.0:
			return
		if rage < RAGE_MAX:
			return
		if _state == State.DEAD or _state == State.GRAPPLE:
			return                  # chỉ chặn DEAD & GRAPPLE; HURT/BAT_FORM/BLOCK đều cho cast
		_do_ultimate()

## Một nút, hai hình thái: corruption < ngưỡng → Bình Minh; ngược lại → Ngai Huyết.
## Game đọc Huyết Nhiễm hiện tại rồi triệu hồi flavor tương ứng (FR-3 — củng cố 3 endings).
func _do_ultimate() -> void:
	rage = 0.0
	rage_changed.emit(rage, RAGE_MAX)
	var corr := CorruptionManager.get_value()
	_ult_t = ult_duration
	_cast_anim_t = 0.9                # hiện pose cast lâu hơn — ult có sức nặng
	if corr < ult_corruption_threshold:
		_ult_mode = 1                 # Bình Minh Phẫn Nộ
		_cast_anim_key = "ult_dawn" if _anims.has("ult_dawn") else "burst"
		CorruptionManager.set_value(corr + ult_dawn_corruption)
		_heal(ult_dawn_heal_on_cast)
		_spawn_ult_aura(1)            # VFX dawn_aura (4 frame loop)
	else:
		_ult_mode = 2                 # Ngai Huyết Giáng Lâm
		_cast_anim_key = "ult_crimson" if _anims.has("ult_crimson") else "burst"
		CorruptionManager.set_value(corr + ult_crimson_corruption)
		_invincible = true
		_spawn_ult_aura(2)            # VFX crimson_wings (4 frame loop)
		_spawn_phantom_bats()
	ultimate_started.emit(_ult_mode)
	_do_hitstop(0.12)

func _on_ult_end() -> void:
	if _ult_mode == 2:
		_invincible = false
	_ult_mode = 0
	_despawn_ult_aura()
	_despawn_phantom_bats()
	ultimate_ended.emit()

## mode: 1 = Bình Minh (dawn_aura), 2 = Ngai Huyết (crimson_wings).
## Load 4 frame VFX & cycle thành Sprite2D phía sau player.
func _spawn_ult_aura(mode: int) -> void:
	_despawn_ult_aura()
	var prefix := "dawn_aura" if mode == 1 else "crimson_wings"
	var first: Texture2D = load("res://assets/sprites/vfx/%s_0.png" % prefix)
	if first == null:
		return
	_ult_aura = Sprite2D.new()
	_ult_aura.texture = first
	_ult_aura.centered = true
	# Scale ảnh sao cho bề ngang ~140px (đủ phủ thân player + viền).
	var target_w := 140.0
	var ws: float = target_w / float(first.get_width())
	_ult_aura.scale = Vector2(ws, ws)
	# Bình Minh: vòng quanh thân; Ngai Huyết: phía sau, neo theo gốc chân hơi cao hơn.
	_ult_aura.position = Vector2(0, -22 if mode == 1 else -34)
	_ult_aura.z_index = -1            # phía sau sprite player
	_ult_aura.set_meta("prefix", prefix)
	add_child(_ult_aura)

func _despawn_ult_aura() -> void:
	if _ult_aura and is_instance_valid(_ult_aura):
		_ult_aura.queue_free()
	_ult_aura = null

## Ngai Huyết Giáng Lâm: 3 dơi linh hồn cosmetic xoay quanh người. Dùng lại swarm.png.
func _spawn_phantom_bats() -> void:
	var tex: Texture2D = load("res://assets/sprites/vfx/swarm_0.png")
	if tex == null:
		return
	_ult_phantom_bats = Sprite2D.new()
	_ult_phantom_bats.texture = tex
	_ult_phantom_bats.centered = true
	var ws: float = 90.0 / float(tex.get_width())
	_ult_phantom_bats.scale = Vector2(ws, ws)
	_ult_phantom_bats.position = Vector2(0, -28)
	_ult_phantom_bats.modulate = Color(1.1, 0.6, 0.7, 0.9)
	_ult_phantom_bats.z_index = 11
	add_child(_ult_phantom_bats)

func _despawn_phantom_bats() -> void:
	if _ult_phantom_bats and is_instance_valid(_ult_phantom_bats):
		_ult_phantom_bats.queue_free()
	_ult_phantom_bats = null

## Lunge tới trước mỗi cú chém. Heavy lunge sâu hơn light.
const _LUNGE_LIGHT := [80.0, 110.0, 170.0]
const _LUNGE_HEAVY := [120.0, 180.0, 280.0]

func _begin_attack(_reset_buffer: bool) -> void:
	_attack_buffered = false
	_heavy_buffered = false
	_hit_this_swing.clear()
	var w: WeaponData = _current_weapon()
	_state_timer = w.attack_duration if w else 0.3
	_position_attack_hitbox()
	# Lunge tùy theo type và combo index.
	var lunge_table: Array = _LUNGE_HEAVY if _combo_type == COMBO_HEAVY else _LUNGE_LIGHT
	var lunge: float = lunge_table[clampi(_combo_index, 0, lunge_table.size() - 1)]
	# Bonus mix H→L→L: light hit thứ 2 sau heavy có +50% lunge (xông xáo)
	if _combo_type == COMBO_LIGHT and _combo_index == 1 and _combo_seq.size() >= 1 and _combo_seq[0] == COMBO_HEAVY:
		lunge *= 1.5
	velocity.x = _facing * lunge * _msc()
	_combo_seq.append(_combo_type)
	_change_state(State.ATTACK)
	AudioManager.play_sfx_path(
		"res://assets/audio/sfx/attack_heavy.ogg" if _combo_type == COMBO_HEAVY
		else "res://assets/audio/sfx/attack_light.ogg",
		0.0, randf_range(0.92, 1.08))

# ---------------------------------------------------------------- hit detection
func _process_attack_hits() -> void:
	var w: WeaponData = _current_weapon()
	var landed := false
	for body in attack_hitbox.get_overlapping_bodies():
		if body in _hit_this_swing:
			continue
		if body.is_in_group("enemy") and body.has_method("take_hit"):
			_hit_this_swing.append(body)
			var dmg := w.damage if w else 10.0
			if _counter_t > 0.0:                      # đòn phản công sau parry
				dmg *= counter_damage_mult
			# Dash-attack damage multiplier (1.5× light / 2.0× heavy)
			dmg *= _dash_damage_mult()
			# Bonus mix L→L→H (heavy finisher sau 2 light) → +25% damage trên heavy.
			if _combo_type == COMBO_HEAVY and _combo_seq.size() >= 3 \
					and _combo_seq[-2] == COMBO_LIGHT and _combo_seq[-3] == COMBO_LIGHT:
				dmg *= 1.25
			# Bonus mix L→H→L (mix stacking): +10% damage trên mỗi hit
			elif _combo_seq.size() >= 2 and _combo_seq[-1] != _combo_seq[-2]:
				dmg *= 1.10
			# Buff cực kỹ: Bình Minh +50% sát thương & thanh tẩy; Ngai Huyết +80% & hút máu.
			if _ult_mode == 1:
				dmg *= ult_dawn_damage_mult
			elif _ult_mode == 2:
				dmg *= ult_crimson_damage_mult
			body.take_hit(dmg, _facing, self)
			_apply_weapon_corruption(w)
			# Cực kỹ phụ phẩm theo đòn trúng.
			if _ult_mode == 1:
				CorruptionManager.reduce(ult_dawn_purify_per_hit)
			elif _ult_mode == 2:
				_heal(ult_crimson_lifesteal_per_hit)
			_add_rage(rage_gain_attack_hit)
			_spawn_hit_vfx((body as Node2D).global_position)   # tia máu tại điểm va chạm
			landed = true
	if landed and _counter_t > 0.0:
		_counter_t = 0.0                              # tiêu hao buff phản công
	if landed:
		# Heavy hit-stop dài hơn (cảm giác nặng) — light 0.06s, heavy 0.12s
		_do_hitstop(0.12 if _combo_type == COMBO_HEAVY else 0.06)

## Tia máu (`hit_splash_0..3`) spawn tại vị trí quái khi sabre thực sự chạm.
## Cycle 4 frame trong ~0.18s rồi fade ra. Mỗi lần spawn xoay/jitter/scale random
## để không trông trùng nhau dù chém 10 lần liên tiếp.
func _spawn_hit_vfx(world_pos: Vector2) -> void:
	var frames: Array = []
	for i in 4:
		var t: Texture2D = load("res://assets/sprites/vfx/hit_splash_%d.png" % i)
		if t != null:
			frames.append(t)
	if frames.is_empty():
		return
	var spr := Sprite2D.new()
	spr.texture = frames[0]
	spr.centered = true
	# Bề ngang ~50px (đủ thấy đòn nhưng KHÔNG tràn màn), zone scale chỉ ảnh hưởng nhẹ.
	var ws: float = 50.0 / float(frames[0].get_width())
	var partial_zone: float = 1.0 + (_msc() - 1.0) * 0.4   # 1.35x zone → splash 1.14x (không phình to)
	var size_jitter: float = randf_range(0.85, 1.15)        # ±15% mỗi lần cho biến thiên
	spr.scale = Vector2(ws, ws) * partial_zone * size_jitter
	# Jitter vị trí + xoay ngẫu nhiên — không lần nào giống nhau y chang
	spr.position = world_pos + Vector2(randf_range(-6.0, 6.0), randf_range(-14.0, -4.0))
	spr.rotation = randf_range(-PI, PI)                     # full 360° random
	# Modulate alpha hơi random để có lần đậm có lần nhạt
	spr.modulate = Color(1.0, randf_range(0.92, 1.0), randf_range(0.92, 1.0), randf_range(0.85, 1.0))
	spr.z_index = 13
	var host := get_parent()
	if host == null:
		host = get_tree().current_scene
	host.add_child(spr)
	# Cycle frame qua bind() — TRÁNH lambda capture `i` bug khiến chỉ frame cuối hiện.
	var tw := create_tween()
	for i in range(1, frames.size()):
		tw.tween_interval(0.045)
		tw.tween_callback(_set_hit_frame.bind(spr, frames[i]))
	tw.tween_property(spr, "modulate:a", 0.0, 0.12)
	tw.tween_callback(_safe_free.bind(spr))

func _set_hit_frame(spr: Sprite2D, tex: Texture2D) -> void:
	if is_instance_valid(spr):
		spr.texture = tex

func _safe_free(n: Node) -> void:
	if is_instance_valid(n):
		n.queue_free()

## Khựng hình ngắn khi đòn trúng — tăng cảm giác "phê" của combat (FR-1.2).
func _do_hitstop(duration: float = 0.06) -> void:
	if Engine.time_scale < 1.0:
		return
	Engine.time_scale = 0.001
	# timer chạy theo thời gian thực (bỏ qua time_scale) để tự khôi phục.
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func _apply_weapon_corruption(w: WeaponData = null) -> void:
	if w == null:
		w = weapon
	if w == null or is_zero_approx(w.corruption_per_hit):
		return
	# >0 tăng (vũ khí ma cà rồng), <0 giảm (nước thánh / vũ khí con người).
	CorruptionManager.set_value(CorruptionManager.get_value() + w.corruption_per_hit)

func _position_attack_hitbox() -> void:
	var w: WeaponData = _current_weapon()
	if w:
		var hs: Vector2 = w.hitbox_size
		# Dash attack hitbox to hơn (vũ khí kéo dài trong cú lao)
		if _combo_type == COMBO_DASH_LIGHT:
			hs = Vector2(40, 26)
		elif _combo_type == COMBO_DASH_HEAVY:
			hs = Vector2(56, 34)
		(attack_shape.shape as RectangleShape2D).size = hs
		attack_hitbox.position = Vector2(w.hitbox_offset.x * _facing, w.hitbox_offset.y)
	else:
		attack_hitbox.position = Vector2(20 * _facing, 0)

func _set_attack_hitbox_enabled(on: bool) -> void:
	attack_hitbox.monitoring = on
	attack_shape.disabled = not on
	attack_hitbox.visible = on

# ---------------------------------------------------------------- damage / life
## Gọi bởi quái/đòn đánh. `from_dir`: hướng nguồn (-1/1) để hất lùi.
func take_hit(damage: float, from_dir: int = 0, _source: Object = null) -> void:
	if _invincible or _state == State.DEAD or control_locked:   # bất tử khi đang chiếu cutscene
		return
	# Đỡ đòn: parry hoàn hảo (đầu thế thủ) hoặc đỡ trễ (giảm sát thương).
	if _state == State.BLOCK:
		var src_dir := signf(float(from_dir if from_dir != 0 else -_facing))
		if _parry_window_t > 0.0:
			_on_parry_success(_source)
			return
		# Đỡ trễ: chỉ ăn một phần, đẩy lùi nhẹ, vẫn giữ thủ.
		damage *= block_damage_mult
		velocity = Vector2(70.0 * src_dir * _msc(), -40.0 * _msc())
		_block_flash = 0.2
		_health = maxf(0.0, _health - damage)
		health_changed.emit(_health, max_health)
		if _health <= 0.0:
			_die()
		return
	_health = maxf(0.0, _health - damage)
	health_changed.emit(_health, max_health)
	if _health <= 0.0:
		_die()
		return
	var ks: float = _msc()                              # knockback cũng scale theo cỡ
	velocity = Vector2(180.0 * ks * signf(float(from_dir if from_dir != 0 else -_facing)), -160.0 * ks)
	_invincible = true
	_state_timer = hurt_duration
	_hurt_flash = 0.28
	_impulse = Vector2(1.15, 0.86)
	_add_rage(rage_gain_take_hit)                     # tuyệt vọng → nạp nộ
	_change_state(State.HURT)
	_start_invincibility(hurt_invincibility)
	AudioManager.play_sfx_path("res://assets/audio/sfx/player_hurt.ogg", 0.0, randf_range(0.95, 1.05))

func _heal(amount: float) -> void:
	_health = minf(max_health, _health + amount)
	health_changed.emit(_health, max_health)

## Hồi đầy máu — Sanctuary "Nghỉ" gọi (FR-4.1).
func full_heal() -> void:
	_health = max_health
	health_changed.emit(_health, max_health)

## Nâng cấp Sinh Lực tại Sanctuary: +max_health rồi hồi đầy (FR-5.1).
func apply_vitality(amount: float) -> void:
	max_health += amount
	full_heal()

## Parry hoàn hảo: chặn sạch, choáng địch, mở đòn phản công, giảm Huyết Nhiễm.
func _on_parry_success(source: Object) -> void:
	_parry_flash = 0.35
	_parry_window_t = 0.0
	_counter_t = counter_ready_time
	CorruptionManager.reduce(parry_corruption_reduce)   # kỹ thuật con người (FR-3.2)
	_add_rage(rage_gain_parry)                          # parry thành công → tích nộ mạnh
	if source != null and is_instance_valid(source) and source.has_method("on_parried"):
		source.on_parried()
	_do_hitstop(0.09)

func _die() -> void:
	velocity = Vector2.ZERO
	_set_attack_hitbox_enabled(false)
	_change_state(State.DEAD)
	AudioManager.play_sfx_path("res://assets/audio/sfx/player_death.ogg")
	died.emit()

## GameManager gọi sau RESPAWN_DELAY (Phương án A — giữ tiến trình).
func respawn_at(world_position: Vector2) -> void:
	global_position = world_position
	velocity = Vector2.ZERO
	_health = max_health
	_invincible = false
	_combo_index = 0
	health_changed.emit(_health, max_health)
	_change_state(State.IDLE)

func _start_invincibility(duration: float) -> void:
	_invincible = true
	var t := get_tree().create_timer(duration)
	await t.timeout
	if _state != State.DEAD:
		_invincible = false

# ---------------------------------------------------------------- helpers
func _input_dir() -> float:
	return Input.get_axis("move_left", "move_right")

## Tỉ lệ tốc độ theo zone scale — nhân vật to thì bước cũng dài, không bị "to mà chậm".
## Áp cho speed, dash, roll, jump, gravity, knockback → mọi thứ scale đồng nhất theo cảnh.
func _msc() -> float:
	return zone_scale_mul

func _move_horizontal(dir: float, delta: float) -> void:
	var s: float = _msc()
	if absf(dir) > 0.01:
		velocity.x = move_toward(velocity.x, dir * speed * s, acceleration * s * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * s * delta)

func _apply_gravity(delta: float) -> void:
	var s: float = _msc()
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * s * delta, max_fall_speed * s)
	if is_on_floor() and _coyote <= 0.0:
		_coyote = coyote_time

func _update_facing(dir: float) -> void:
	if dir > 0.01:
		_facing = 1
	elif dir < -0.01:
		_facing = -1
	_apply_facing()

func _apply_facing() -> void:
	# Hướng (lật trái/phải) do _animate_visual áp dụng mỗi frame, dựa trên _facing.
	pass

## Animation "giả": squash/stretch, nhún, nghiêng, xoay khi lăn, chớp đỏ khi trúng đòn.
## Làm sprite tĩnh trông sống động mà không cần cắt mảnh ghép xương.
func _animate_visual(delta: float) -> void:
	_set_anim(_pose_key_for_state())
	_update_anim(delta)
	_bob_t += delta
	var k := clampf(delta * 12.0, 0.0, 1.0)
	_impulse = _impulse.lerp(Vector2.ONE, clampf(delta * 9.0, 0.0, 1.0))
	_hurt_flash = maxf(0.0, _hurt_flash - delta)
	_parry_flash = maxf(0.0, _parry_flash - delta)
	_block_flash = maxf(0.0, _block_flash - delta)
	_update_guard(delta)

	var base := Vector2.ONE
	var off := 0.0
	var rot := 0.0
	_attack_lunge = 0.0
	match _state:
		State.IDLE:
			off = sin(_bob_t * 3.2) * 1.0                    # thở nhẹ
			base.y = 1.0 + sin(_bob_t * 3.2) * 0.02
		State.RUN:
			var b := absf(sin(_bob_t * 16.0))
			off = -b * 2.5                                   # nhún theo bước
			base = Vector2(1.0 + (1.0 - b) * 0.03, 1.0 + b * 0.06)
			rot = deg_to_rad(7.0)                            # ngả người tới
		State.JUMP, State.FALL:
			var vy := clampf(velocity.y / 450.0, -1.0, 1.0)
			base = Vector2(1.0 - 0.05 * absf(vy), 1.0 + 0.06 * absf(vy))
		State.WALL_SLIDE:
			base = Vector2(1.05, 0.97)
		State.DASH:
			base = Vector2(1.06, 0.97)                        # dịu — pose dash đã thể hiện lực
		State.ATTACK:
			# Để frame attack tự diễn — KHÔNG squash/stretch, KHÔNG xoay, KHÔNG lunge visual.
			# Forward momentum vẫn có ở physics (xem _begin_attack), nhưng visual giữ nguyên.
			pass
		State.ROLL:
			_roll_spin += (TAU / maxf(roll_duration, 0.05)) * delta
			off = -2.0
		State.HURT:
			off = sin(_bob_t * 70.0) * 1.5                   # rung giật
		State.BLOCK:
			base = Vector2(0.95, 1.05)                       # rụt người giữ thủ
			off = 1.0
		State.BAT_FORM:
			base = Vector2(1.08, 0.96)
			off = sin(_bob_t * 18.0) * 2.5                   # rung như bầy dơi
		State.DEAD:
			base = Vector2(1.12, 0.82)

	if _state != State.ROLL:
		_roll_spin = lerpf(_roll_spin, 0.0, k)

	# Nhào lộn khi nhảy lần 2 (air jump)
	if _flip_left > 0.0:
		var step: float = min((TAU / 0.42) * delta, _flip_left)
		_flip_angle += step
		_flip_left -= step
		if _flip_left <= 0.0:
			_flip_angle = 0.0
	else:
		_flip_angle = 0.0

	_lean = lerpf(_lean, rot, k)

	visual.scale = Vector2(ART_FACES * _facing * base.x * _impulse.x * zone_scale_mul, base.y * _impulse.y * zone_scale_mul)
	visual.position.x = lerpf(visual.position.x, _attack_lunge, clampf(delta * 22.0, 0.0, 1.0))
	# Sprite được offset Y=+15 (= collision_half_height) để chân chạm đáy collision.
	# Khi visual.scale.y bị nhân bởi zone_scale_mul, offset đó cũng bị scale → chân lệch
	# (zone_scale_mul - 1) * 15 px DƯỚI mặt đường. Bù lại bằng cách kéo visual lên đúng số đó.
	const SPRITE_FOOT_OFFSET := 15.0
	var foot_comp: float = -(zone_scale_mul - 1.0) * SPRITE_FOOT_OFFSET
	visual.position.y = lerpf(visual.position.y, off + foot_comp, k)
	visual.rotation = _lean + _roll_spin + _flip_angle
	# NameTag (YUTO) nổi trên đầu — đầu ở foot_comp - body_height(36.5*zone) - margin.
	if name_tag:
		var head_y: float = foot_comp - 36.5 * zone_scale_mul - 8.0
		name_tag.position.y = lerpf(name_tag.position.y, head_y - 9.0, clampf(delta * 14.0, 0.0, 1.0))

	var tint := Color.WHITE
	if _hurt_flash > 0.0:
		tint = Color(2.0, 0.6, 0.6)              # đỏ — trúng đòn
	elif _parry_flash > 0.0:
		tint = Color(1.4, 2.0, 2.4)              # xanh sáng — parry hoàn hảo
	elif _block_flash > 0.0:
		tint = Color(1.3, 1.4, 1.6)              # xám thép — đỡ trễ
	elif _state == State.BLOCK:
		tint = Color(0.8, 0.9, 1.1)              # ánh thủ
	elif _state == State.BAT_FORM:
		tint = Color(0.55, 0.18, 0.22, 0.65)     # sương máu — hóa dơi
	# Ult tint phủ lên trên — vàng thánh (Bình Minh) hoặc đỏ máu (Ngai Huyết).
	if _ult_mode == 1:
		tint = Color(1.35, 1.18, 0.55)
	elif _ult_mode == 2:
		tint = Color(1.4, 0.55, 0.7)
	visual.modulate = visual.modulate.lerp(tint, clampf(delta * 22.0, 0.0, 1.0))
	# Cycle frame dơi ma khi đang Ngai Huyết Giáng Lâm.
	if _ult_phantom_bats and is_instance_valid(_ult_phantom_bats):
		var f := int(Time.get_ticks_msec() / 100.0) % 4
		var tex: Texture2D = load("res://assets/sprites/vfx/swarm_%d.png" % f)
		if tex:
			_ult_phantom_bats.texture = tex
	# Cycle frame hào quang ult (dawn_aura / crimson_wings) ~6 fps loop.
	if _ult_aura and is_instance_valid(_ult_aura):
		var prefix: String = _ult_aura.get_meta("prefix", "")
		if prefix != "":
			var af := int(Time.get_ticks_msec() / 160.0) % 4
			var atex: Texture2D = load("res://assets/sprites/vfx/%s_%d.png" % [prefix, af])
			if atex:
				_ult_aura.texture = atex

## Vành khiên hiện khi thủ; sáng rực + nở ra khi parry hoàn hảo (báo cửa sổ thành công).
func _update_guard(delta: float) -> void:
	if guard == null:
		return
	var show_guard := _state == State.BLOCK or _parry_flash > 0.0 or _block_flash > 0.0
	guard.visible = show_guard
	if not show_guard:
		return
	guard.position = Vector2(14.0 * _facing, -1.0)
	var a := 0.0
	var s := 1.0
	if _parry_flash > 0.0:
		a = 0.9; s = 1.0 + _parry_flash * 1.4         # nở ra khi parry
	elif _state == State.BLOCK and _parry_window_t > 0.0:
		a = 0.85; s = 1.05                            # sáng rõ trong cửa sổ parry
	elif _state == State.BLOCK:
		a = 0.4; s = 0.92                             # mờ hơn ngoài cửa sổ
	elif _block_flash > 0.0:
		a = 0.5; s = 0.95
	guard.modulate.a = lerpf(guard.modulate.a, a, clampf(delta * 24.0, 0.0, 1.0))
	guard.scale = Vector2(s, s)

func _wall_normal_dir() -> int:
	# Hướng pháp tuyến tường theo trục x (1 nếu tường bên trái, -1 nếu bên phải).
	var n := get_wall_normal()
	return 1 if n.x > 0.0 else -1

func _change_state(new_state: int) -> void:
	if _state == new_state:
		return
	# Rời BAT_FORM bằng BẤT KỲ đường nào (timer hết, control_locked, HURT…) đều phải
	# dọn đàn dơi overlay + reset _invincible — tránh kẹt sprite dơi đè lên player.
	if _state == State.BAT_FORM and new_state != State.BAT_FORM:
		_exit_bat_form()
	_state = new_state
	_state_timer = maxf(_state_timer, 0.0)

func _exit_bat_form() -> void:
	_bat_t = 0.0
	_invincible = false
	if _bat_swarm and is_instance_valid(_bat_swarm):
		_bat_swarm.queue_free()
	_bat_swarm = null
