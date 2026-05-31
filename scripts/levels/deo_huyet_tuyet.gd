extends Node2D
## Ải 2 — "Đèo Huyết Tuyết" (Đèo Borgo & Rừng Carpathian) — PRODUCTION.
##
## LAYOUT 4 cảnh + 2 GATE di chuyển (Hóa Dơi / Móc Đu), tái dùng khung Ải 1
## (zone crossfade, Sanctuary, cổng boss + cinematic, journal, corruption veil,
## HUD, cutscene) với ART THẬT của ải:
##   • backdrop = bg_treeline/pass/camp/den.png (Nano Banana Pro) — ColorRect chỉ là fallback
##   • sói = wolf.tscn  · quạ = crow.tscn  · boss = pale_warg.tscn (sprite + poses_json riêng)
##
## Tham chiếu thiết kế: docs/STORY.md §5. Localization: ZONE_*, CUT_AI2_*,
## JOURNAL_PASS_*/HARKER_*, SKILL_UNLOCK_*, NPC_SURVIVOR_* trong strings.csv.

const VIEW_W := 640.0
const VIEW_H := 360.0
const LEVEL_W := 3600.0
const FLOOR_Y := 322.0

# ----- gate di chuyển (cảnh 2 — Đường Đèo) -----
const BAT_GAP_X1 := 1500.0      # mép gần khe vực (bay qua bằng Hóa Dơi)
const BAT_GAP_X2 := 1760.0      # mép xa (260px — quá rộng cho nhảy đôi, vừa cho bay)
const GRAPPLE_X := 2060.0       # alcove thưởng trên cao (móc đu lên — KHÔNG chặn lối chính)

# ----- đấu trường boss (cảnh 4 — Hẻm Sói) -----
const GATE_X := 2920.0          # cổng sương đỏ
const BOSS_X := 3340.0          # vị trí boss
const CHECKPOINT_X := 2860.0    # respawn trước cổng

const LEVEL_ID := "deo_huyet_tuyet"
const BOSS_FLAG := "boss_pale_warg_defeated"
const NEXT_LEVEL := "res://scenes/levels/tuong_thanh.tscn"   # Ải 3
const NEXT_LEVEL_ID := "tuong_thanh"

# Props môi trường tuyết của ải (đã cắt nền) — vẽ nguyên màu (Color.WHITE), KHÔNG tint.
const TEX := {
	"ground": "res://assets/sprites/environment/ground_strip.png",
	"platform": "res://assets/sprites/environment/platform_hd.png",
	"tree": "res://assets/sprites/environment/prop_stump_cut.png",
	"grave": "res://assets/sprites/environment/prop_gravestone_snow_cut.png",
	"fence": "res://assets/sprites/environment/prop_fence_snow_cut.png",
	"barrel": "res://assets/sprites/environment/prop_barrel_snow_cut.png",
	"cross": "res://assets/sprites/environment/prop_cross_cut.png",
	"wagon": "res://assets/sprites/environment/prop_wagon_cut.png",
	"bones": "res://assets/sprites/environment/prop_bones_cut.png",
}

# ---------------------------------------------------------------- zone (cảnh)
const ZONES := [
	{"name": "ZONE_TREELINE", "x1": 900.0,  "color": Color(0.10, 0.12, 0.20)},
	{"name": "ZONE_PASS",     "x1": 2200.0, "color": Color(0.16, 0.19, 0.27)},
	{"name": "ZONE_CAMP",     "x1": 2850.0, "color": Color(0.15, 0.13, 0.18)},
	{"name": "ZONE_DEN",      "x1": LEVEL_W, "color": Color(0.07, 0.09, 0.15)},
]
const ZONE_CAM_LEFT := [0.0, 900.0, 2200.0, 2850.0]
const ZONE_PLAYER_SCALE := [1.35, 1.35, 1.35, 1.5]
# Nền thật theo cảnh (4 zone) — art Nano Banana Pro, fallback ColorRect nếu thiếu.
const ZONE_BG := [
	"res://assets/sprites/environment/bg_treeline.png",
	"res://assets/sprites/environment/bg_pass.png",
	"res://assets/sprites/environment/bg_camp.png",
	"res://assets/sprites/environment/bg_den.png",
]

var _backdrops: Array = []
var _cur_zone := 0
var _transitioning := false
var _cinematic := false
var _fade: ColorRect
var _zone_label: Label

# ---------------------------------------------------------------- bão tuyết (hook #1)
var _bliz_layer: ColorRect
var _bliz_t := 0.0
const BLIZ_PERIOD := 15.0        # chu kỳ một đợt bão
const BLIZ_PEAK := 0.42          # độ trắng đỉnh điểm

# ---------------------------------------------------------------- gate (hook #4)
var _wards := {}                 # flag -> {body, vis} : barrier "khoá" tới khi nhặt relic

var _camera: Camera2D
var _player: Node2D
var _boss: Node = null
var _gate_body: StaticBody2D
var _gate_fog: Polygon2D
var _arena_started := false

# NPC sống sót (cảnh 3)
var _npc_area: Area2D
var _npc_vis: Node2D
var _npc_prompt: Label
var _npc_in_range := false
var _npc_talked := false

var _safe_x := 90.0             # mốc đất an toàn gần nhất (fall-guard cho khe vực)

var _msg_layer: CanvasLayer
var _msg_label: Label

func _ready() -> void:
	if SaveManager.current.get("current_level", "") != LEVEL_ID:
		# Cho phép chạy thẳng scene (F6) mà chưa qua menu: khởi tạo save tối thiểu.
		if String(SaveManager.current.get("current_level", "")) == "":
			SaveManager.new_game()
	var mpath := "res://assets/audio/music/deo_huyet_tuyet.ogg"
	if FileAccess.file_exists(mpath):
		AudioManager.play_music_path(mpath, -8.0)
	_build_backdrops()
	_build_ground()
	_build_boundaries()
	_build_platforms()
	_build_gates()
	_scatter_props()
	_place_sanctuary(Vector2(1180, FLOOR_Y))
	_spawn_actors()
	_add_corruption_veil()
	_spawn_crows()
	_place_journals()
	_build_npc()
	_setup_boss_arena()
	_setup_camera()
	_build_message_overlay()
	_add_hud()
	GameManager.player_respawned.connect(_on_player_respawned)
	create_tween().tween_property(_fade, "color:a", 0.0, 0.6)   # fade-in từ đen
	_maybe_play_intro.call_deferred()

# ---------------------------------------------------------------- cutscene
func _play_cutscene(keys: Array) -> void:
	var cs := preload("res://scenes/ui/cutscene.tscn").instantiate()
	add_child(cs)
	cs.play(keys)

func _maybe_play_intro() -> void:
	var flags: Dictionary = SaveManager.current.get("story_flags", {})
	if bool(flags.get("ai2_intro_seen", false)):
		return
	flags["ai2_intro_seen"] = true
	SaveManager.current["story_flags"] = flags
	SaveManager.autosave()
	_play_cutscene(["CUT_AI2_INTRO_1", "CUT_AI2_INTRO_2", "CUT_AI2_INTRO_3"])

# ---------------------------------------------------------------- nền (art tuyết theo cảnh)
func _build_backdrops() -> void:
	# Làm sáng lớp gameplay + ngả LẠNH (xanh-trắng) thay vì ấm như Ải 1.
	var cm := CanvasModulate.new()
	cm.color = Color(1.12, 1.18, 1.30)
	add_child(cm)
	var cl := CanvasLayer.new()
	cl.layer = -5
	add_child(cl)
	for i in ZONES.size():
		var z: Dictionary = ZONES[i]
		var bgp: String = ZONE_BG[i]
		var node: Control
		if FileAccess.file_exists(bgp):
			var tr := TextureRect.new()
			tr.texture = load(bgp)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			node = tr
		else:
			var rect := ColorRect.new()
			rect.color = Color(z["color"].r, z["color"].g, z["color"].b, 1.0)
			node = rect
		node.set_anchors_preset(Control.PRESET_FULL_RECT)
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.modulate = Color(1, 1, 1, 0.0)              # fade qua modulate.a (đồng nhất 2 loại node)
		cl.add_child(node)
		_backdrops.append(node)
	if not _backdrops.is_empty():
		_backdrops[0].modulate.a = 1.0
	# Trăng đỏ mờ cố định góc trên — lớp Gothic vẽ thêm, chồng trên art nền.
	var moon := Polygon2D.new()
	moon.color = Color(0.55, 0.10, 0.12, 0.5)
	var pts := PackedVector2Array()
	for k in 18:
		var a := TAU * float(k) / 18.0
		pts.append(Vector2(cos(a), sin(a)) * 34.0 + Vector2(520, 70))
	moon.polygon = pts
	cl.add_child(moon)
	_make_fade_overlay()

func _make_fade_overlay() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 15
	add_child(cl)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)              # bắt đầu ĐEN → fade-in (nối từ Ải 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_fade)
	_zone_label = Label.new()
	_zone_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zone_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_zone_label.modulate = Color(0.88, 0.92, 1.0, 0)
	_zone_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_zone_label)

# ---------------------------------------------------------------- bão tuyết (hook #1)
func _build_blizzard() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 14                      # dưới fade(15), trên gameplay
	add_child(cl)
	_bliz_layer = ColorRect.new()
	_bliz_layer.color = Color(0.86, 0.90, 0.98, 0.0)
	_bliz_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bliz_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_bliz_layer)

func _update_blizzard(delta: float) -> void:
	if _bliz_layer == null:
		return
	_bliz_t += delta
	var phase := fmod(_bliz_t, BLIZ_PERIOD) / BLIZ_PERIOD   # 0..1 trong một chu kỳ
	# Đợt bão: lặng dài (phase<0.62) → trắng dần (0.62..0.78) → đỉnh → tan (..0.92).
	var a := 0.0
	if phase > 0.62 and phase < 0.92:
		var p := (phase - 0.62) / 0.30                      # 0..1 trong đợt
		a = sin(p * PI) * BLIZ_PEAK                          # lên rồi xuống mượt
	_bliz_layer.color.a = lerpf(_bliz_layer.color.a, a, clampf(delta * 6.0, 0.0, 1.0))

# ---------------------------------------------------------------- đất (có khe vực)
func _build_ground() -> void:
	# Va chạm: 2 đoạn đặc, chừa KHE VỰC ở [BAT_GAP_X1, BAT_GAP_X2] (gate Hóa Dơi).
	_floor_segment(-200.0, BAT_GAP_X1)
	_floor_segment(BAT_GAP_X2, LEVEL_W + 200.0)
	# Hình: lát đất, bỏ qua khe vực.
	var tex: Texture2D = load(TEX["ground"])
	var th := 78.0
	var gscale := th / tex.get_height()
	var step := tex.get_width() * gscale * 0.97
	var n := int(ceil(LEVEL_W / step)) + 2
	for i in n:
		var x := i * step
		if x > BAT_GAP_X1 - step and x < BAT_GAP_X2:
			continue                                    # chừa khe
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.scale = Vector2(gscale, gscale)
		s.flip_h = (i % 2 == 1)
		s.modulate = Color(0.78, 0.85, 1.0)             # tint băng tuyết
		s.position = Vector2(x, FLOOR_Y - 10)
		s.z_index = 5
		add_child(s)

func _floor_segment(x1: float, x2: float) -> void:
	var body := StaticBody2D.new()
	add_child(body)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(x2 - x1, 200)
	cs.shape = rect
	cs.position = Vector2((x1 + x2) * 0.5, FLOOR_Y + 100)
	body.add_child(cs)

func _build_boundaries() -> void:
	for x in [-8.0, LEVEL_W + 8.0]:
		var body := StaticBody2D.new()
		add_child(body)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(16, 600)
		cs.shape = rect
		cs.position = Vector2(x, FLOOR_Y - 200)
		body.add_child(cs)

# ---------------------------------------------------------------- bệ (leo dốc)
func _build_platforms() -> void:
	# Bệ rải lên cao dần — gợi cảm giác leo đèo + chỗ đặt nhật ký thưởng.
	for p in [Vector2(700, 250), Vector2(980, 210), Vector2(1850, 175),
			Vector2(2350, 250), Vector2(2560, 205)]:
		_platform(p)

func _platform(pos: Vector2) -> void:
	var tex: Texture2D = load(TEX["platform"])
	var pw := 150.0
	var ph := 44.0
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = true
	spr.scale = Vector2(pw / tex.get_width(), ph / tex.get_height())
	spr.modulate = Color(0.80, 0.86, 1.0)
	spr.position = pos
	spr.z_index = 6
	add_child(spr)
	var body := StaticBody2D.new()
	add_child(body)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(pw * 0.92, 10)
	cs.shape = rect
	cs.position = pos + Vector2(0, -ph * 0.5 + 5)
	body.add_child(cs)

# ---------------------------------------------------------------- 2 GATE di chuyển
func _build_gates() -> void:
	_build_blizzard()
	# GATE A — Hóa Dơi (lối chính BẮT BUỘC): khe vực ngang 260px, fall-guard đỡ rơi.
	# "Ward" chặn mép tới khi nhặt relic dơi; sau đó bay qua bằng Hóa Dơi (V).
	_make_ward("ability_bat_form", Vector2(BAT_GAP_X1 - 18.0, FLOOR_Y - 100.0),
			Vector2(14, 220), Color(0.55, 0.2, 0.6, 0.5))
	_make_relic("ability_bat_form", Vector2(1360, FLOOR_Y - 22.0),
			"SKILL_UNLOCK_BAT", Color(0.7, 0.3, 0.85))

	# GATE B — Móc Đu (nhánh THƯỞNG tùy chọn, không chặn lối chính): xà đá trên cao
	# làm điểm bám. Bắn móc (G) → kéo lên alcove nhặt nhật ký #2. Lối chính vẫn đi bộ
	# qua bên dưới được → tránh kẹt nếu hướng bắn móc khó căn.
	var beam := StaticBody2D.new()        # xà ngang rộng — căn cả khi tia chếch trái/phải
	add_child(beam)
	var bcs := CollisionShape2D.new()
	var br := RectangleShape2D.new()
	br.size = Vector2(300, 14)
	bcs.shape = br
	bcs.position = Vector2(GRAPPLE_X, FLOOR_Y - 178)
	beam.add_child(bcs)
	var bvis := Polygon2D.new()
	bvis.color = Color(0.40, 0.48, 0.62)
	bvis.polygon = PackedVector2Array([Vector2(-150, -7), Vector2(150, -7), Vector2(150, 7), Vector2(-150, 7)])
	bvis.position = Vector2(GRAPPLE_X, FLOOR_Y - 178)
	bvis.z_index = 4
	add_child(bvis)
	# Alcove (one-way) ngay dưới xà — chỗ đáp + nhặt nhật ký #2.
	var alcove := StaticBody2D.new()
	add_child(alcove)
	var acs := CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(140, 10)
	acs.shape = ar
	acs.position = Vector2(GRAPPLE_X, FLOOR_Y - 150)
	acs.one_way_collision = true
	alcove.add_child(acs)
	var avis := Polygon2D.new()
	avis.color = Color(0.42, 0.50, 0.66)
	avis.polygon = PackedVector2Array([Vector2(-70, -6), Vector2(70, -6), Vector2(70, 6), Vector2(-70, 6)])
	avis.position = Vector2(GRAPPLE_X, FLOOR_Y - 150)
	avis.z_index = 4
	add_child(avis)
	_make_relic("ability_grapple", Vector2(1980, FLOOR_Y - 22.0),
			"SKILL_UNLOCK_GRAPPLE", Color(0.85, 0.75, 0.35))

## "Ward" = rào chắn + lớp sáng, biến mất khi nhặt relic tương ứng (gating).
func _make_ward(flag: String, pos: Vector2, size: Vector2, col: Color) -> void:
	if bool(SaveManager.current.get("story_flags", {}).get(flag, false)):
		return                                          # đã mở khoá ở lần chơi trước
	var body := StaticBody2D.new()
	add_child(body)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	cs.position = pos
	body.add_child(cs)
	var vis := Polygon2D.new()
	vis.color = col
	vis.polygon = PackedVector2Array([
		Vector2(-size.x * 0.5, -size.y * 0.5), Vector2(size.x * 0.5, -size.y * 0.5),
		Vector2(size.x * 0.5, size.y * 0.5), Vector2(-size.x * 0.5, size.y * 0.5)])
	vis.position = pos
	vis.z_index = 9
	add_child(vis)
	_wards[flag] = {"body": body, "vis": vis}

func _drop_ward(flag: String) -> void:
	if not _wards.has(flag):
		return
	var w: Dictionary = _wards[flag]
	if is_instance_valid(w["body"]):
		(w["body"].get_child(0) as CollisionShape2D).set_deferred("disabled", true)
		(w["body"] as Node).queue_free()
	if is_instance_valid(w["vis"]):
		create_tween().tween_property(w["vis"], "modulate:a", 0.0, 0.5)
	_wards.erase(flag)

## Relic mở khoá năng lực: nhặt → set cờ + toast + hạ ward.
func _make_relic(flag: String, pos: Vector2, msg_key: String, col: Color) -> void:
	if bool(SaveManager.current.get("story_flags", {}).get(flag, false)):
		return
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2                              # bắt player
	area.position = pos
	add_child(area)
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(34, 44)
	cs.shape = sh
	area.add_child(cs)
	var vis := Polygon2D.new()
	vis.color = col
	vis.polygon = PackedVector2Array([Vector2(0, -16), Vector2(11, 0), Vector2(0, 16), Vector2(-11, 0)])
	vis.z_index = 7
	area.add_child(vis)
	area.body_entered.connect(func(body: Node):
		if not body.is_in_group("player"):
			return
		var flags: Dictionary = SaveManager.current.get("story_flags", {})
		flags[flag] = true
		SaveManager.current["story_flags"] = flags
		SaveManager.autosave()
		_drop_ward(flag)
		_flash_message(tr("SKILL_UNLOCKED") + " — " + tr(msg_key))
		area.queue_free())

# ---------------------------------------------------------------- prop (helper đặt sprite)
func _scatter_props() -> void:
	# Gốc thông chết phủ tuyết rải dọc bìa rừng (Cảnh 1-2) — CHỈ trên đất đặc (tránh khe
	# vực BAT_GAP 1500–1760 và đấu trường boss) để không lơ lửng.
	for x in [200, 470, 760, 1060, 1340]:
		_prop(TEX["tree"], Vector2(x, FLOOR_Y + 6), 132, -2, false, false, Color.WHITE)
	# Cảnh 3 — Trại truyền giáo bị thảm sát: xe ngựa lật + thánh giá gãy + xương + mộ tuyết.
	_prop(TEX["wagon"], Vector2(2300, FLOOR_Y), 86, 4, false, true, Color.WHITE)
	_prop(TEX["barrel"], Vector2(2370, FLOOR_Y), 46, 4, true, true, Color.WHITE)
	_prop(TEX["cross"], Vector2(2450, FLOOR_Y), 96, 3, false, false, Color.WHITE)
	_prop(TEX["bones"], Vector2(2560, FLOOR_Y), 38, 4, false, false, Color.WHITE)
	_prop(TEX["grave"], Vector2(2680, FLOOR_Y), 62, 4, false, false, Color.WHITE)

func _prop(tex_path: String, foot: Vector2, target_h: float, z: int, flip := false, solid := false, tint := Color.WHITE) -> Sprite2D:
	var tex: Texture2D = load(tex_path)
	var scl: float = target_h / tex.get_height()
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.scale = Vector2(scl, scl)
	spr.centered = false
	spr.flip_h = flip
	spr.modulate = tint
	spr.position = foot - Vector2(tex.get_width() * scl * 0.5, tex.get_height() * scl)
	spr.z_index = z
	add_child(spr)
	if solid:
		var body := StaticBody2D.new()
		add_child(body)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(tex.get_width() * scl * 0.55, 8)
		cs.shape = rect
		cs.position = foot + Vector2(0, -target_h + 4)
		cs.one_way_collision = true
		body.add_child(cs)
	return spr

# ---------------------------------------------------------------- Sanctuary
func _place_sanctuary(foot: Vector2) -> void:
	var s := preload("res://scenes/systems/sanctuary.tscn").instantiate()
	s.position = foot
	s.sanctuary_id = &"sanctuary_pass"
	s.sprite_tex_path = "res://assets/sprites/environment/sanctuary_pass_cut.png"   # tháp canh tuyết, KHÔNG dùng art Ải 1
	s.z_index = 3
	add_child(s)

func _add_corruption_veil() -> void:
	add_child(preload("res://scenes/ui/corruption_veil.tscn").instantiate())

# ---------------------------------------------------------------- actors
func _spawn_actors() -> void:
	var spawn := _player_spawn()
	SaveManager.current["current_level"] = LEVEL_ID
	_player = preload("res://scenes/player/player.tscn").instantiate()
	_player.position = spawn
	add_child(_player)
	_player.set("zone_scale_mul", float(ZONE_PLAYER_SCALE[_cur_zone]))
	# Cảnh 1: đúng 1 sói đơn lẻ dạy lunge/parry (không hồi sinh).
	var intro := preload("res://scenes/enemies/wolf.tscn").instantiate()
	intro.position = Vector2(620, FLOOR_Y - 20)
	intro.respawn_delay = 0.0
	intro.zone_scale_mul = float(ZONE_PLAYER_SCALE[_zone_index(620.0)])
	add_child(intro)
	# Sói bầy (wolf.tscn) — cảnh 2 + 3.
	for x in [1240, 1780, 1980, 2380, 2600]:
		var w := preload("res://scenes/enemies/wolf.tscn").instantiate()
		w.position = Vector2(x, FLOOR_Y - 20)
		w.zone_scale_mul = float(ZONE_PLAYER_SCALE[_zone_index(float(x))])
		add_child(w)

func _player_spawn() -> Vector2:
	var default_pos := Vector2(90, FLOOR_Y - 20)
	if SaveManager.current.get("current_level", "") != LEVEL_ID:
		return default_pos
	var pp: Variant = SaveManager.current.get("player_position", null)
	if typeof(pp) == TYPE_DICTIONARY:
		var x := float(pp.get("x", 0.0))
		var y := float(pp.get("y", 0.0))
		if not (is_zero_approx(x) and is_zero_approx(y)):
			return Vector2(x, y)
	return default_pos

func _add_hud() -> void:
	add_child(preload("res://scenes/ui/hud.tscn").instantiate())
	add_child(preload("res://scenes/ui/controls_hud.tscn").instantiate())
	add_child(preload("res://scenes/ui/boss_bar.tscn").instantiate())
	add_child(preload("res://scenes/ui/journal_toast.tscn").instantiate())
	add_child(preload("res://scenes/ui/pause_menu.tscn").instantiate())

# ---------------------------------------------------------------- quạ (reskin bat)
func _spawn_crows() -> void:
	for nest in [Vector2(800, 150), Vector2(1400, 130), Vector2(1900, 150), Vector2(2500, 140)]:
		var b := preload("res://scenes/enemies/crow.tscn").instantiate()
		b.position = nest
		add_child(b)

# ---------------------------------------------------------------- nhật ký
func _place_journals() -> void:
	# #4 lối chính (cảnh 2), #5 trên ALCOVE thưởng (sau gate móc đu). #6 (Harker) do NPC trao.
	_journal("pass_1", "JOURNAL_PASS_1_TITLE", "JOURNAL_PASS_1_BODY", Vector2(1120, FLOOR_Y - 24))
	_journal("pass_2", "JOURNAL_PASS_2_TITLE", "JOURNAL_PASS_2_BODY", Vector2(GRAPPLE_X, FLOOR_Y - 172))

func _journal(id: String, title_key: String, body_key: String, pos: Vector2) -> void:
	var p := preload("res://scenes/systems/journal_page.tscn").instantiate()
	p.page_id = id
	p.title_key = title_key
	p.body_key = body_key
	p.total_in_chapter = 3
	p.position = pos
	add_child(p)

# ---------------------------------------------------------------- NPC sống sót (cảnh 3)
func _build_npc() -> void:
	var pos := Vector2(2520, FLOOR_Y - 18)
	_npc_vis = Node2D.new()
	_npc_vis.position = pos
	_npc_vis.z_index = 8
	add_child(_npc_vis)
	var body := Polygon2D.new()
	body.color = Color(0.55, 0.5, 0.45)
	body.polygon = PackedVector2Array([Vector2(-7, -28), Vector2(7, -28), Vector2(9, 0), Vector2(-9, 0)])
	_npc_vis.add_child(body)
	var head := Polygon2D.new()
	head.color = Color(0.7, 0.64, 0.58)
	var hp := PackedVector2Array()
	for k in 10:
		var a := TAU * float(k) / 10.0
		hp.append(Vector2(cos(a), sin(a)) * 6.0 + Vector2(0, -34))
	head.polygon = hp
	_npc_vis.add_child(head)
	_npc_prompt = Label.new()
	_npc_prompt.text = "[E]"
	_npc_prompt.position = Vector2(-10, -56)
	_npc_prompt.visible = false
	_npc_vis.add_child(_npc_prompt)
	_npc_area = Area2D.new()
	_npc_area.collision_layer = 0
	_npc_area.collision_mask = 2
	_npc_area.position = pos
	add_child(_npc_area)
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(60, 70)
	cs.shape = sh
	cs.position = Vector2(0, -30)
	_npc_area.add_child(cs)
	_npc_area.body_entered.connect(_on_npc_entered)
	_npc_area.body_exited.connect(_on_npc_exited)
	if bool(SaveManager.current.get("story_flags", {}).get("npc_survivor_met", false)):
		_npc_talked = true
		_npc_vis.modulate.a = 0.35       # đã gặp ở lần trước → nằm im

func _on_npc_entered(b: Node) -> void:
	if b.is_in_group("player"):
		_npc_in_range = true
		_npc_prompt.visible = not _npc_talked

func _on_npc_exited(b: Node) -> void:
	if b.is_in_group("player"):
		_npc_in_range = false
		_npc_prompt.visible = false

func _talk_npc() -> void:
	if _npc_talked:
		return
	_npc_talked = true
	_npc_prompt.visible = false
	var flags: Dictionary = SaveManager.current.get("story_flags", {})
	flags["npc_survivor_met"] = true
	SaveManager.current["story_flags"] = flags
	# Nhánh theo Huyết Nhiễm: cao (≥50) → sợ hãi; thấp → tin tưởng.
	var high := CorruptionManager.get_value() >= 50.0
	_play_cutscene(["NPC_SURVIVOR_HIGH" if high else "NPC_SURVIVOR_LOW", "NPC_SURVIVOR_DEATH"])
	# Nhật ký Harker LUÔN rơi để nhặt (theo quyết định §5.4) — kể cả nếu sau này giết NPC.
	_journal("harker", "JOURNAL_HARKER_TITLE", "JOURNAL_HARKER_BODY", _npc_vis.position + Vector2(34, -6))
	create_tween().tween_property(_npc_vis, "modulate:a", 0.4, 0.8)
	SaveManager.autosave()

# ---------------------------------------------------------------- thông báo nổi
func _build_message_overlay() -> void:
	_msg_layer = CanvasLayer.new()
	_msg_layer.layer = 16
	add_child(_msg_layer)
	_msg_label = Label.new()
	_msg_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_msg_label.offset_top = 60.0
	_msg_label.offset_left = -260.0
	_msg_label.offset_right = 260.0
	_msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg_label.modulate = Color(0.92, 0.95, 1.0, 0.0)
	_msg_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_msg_layer.add_child(_msg_label)

func _flash_message(text: String) -> void:
	_msg_label.text = text
	var tw := create_tween()
	tw.tween_property(_msg_label, "modulate:a", 1.0, 0.3)
	tw.tween_interval(2.0)
	tw.tween_property(_msg_label, "modulate:a", 0.0, 0.6)

# ---------------------------------------------------------------- đấu trường boss
func _setup_boss_arena() -> void:
	_build_boss_gate()
	_boss = preload("res://scenes/bosses/pale_warg.tscn").instantiate()
	_boss.position = Vector2(BOSS_X, FLOOR_Y - 60)
	_boss.set("story_flag", &"boss_pale_warg_defeated")    # cờ riêng — KHÔNG dùng chung Ải 1
	add_child(_boss)
	if _boss.has_signal("defeated"):
		_boss.defeated.connect(_on_boss_defeated)

func _build_boss_gate() -> void:
	_gate_body = StaticBody2D.new()
	add_child(_gate_body)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 260)
	cs.shape = rect
	cs.position = Vector2(GATE_X, FLOOR_Y - 120)
	cs.disabled = true
	_gate_body.add_child(cs)

	_gate_fog = Polygon2D.new()
	_gate_fog.color = Color(0.65, 0.05, 0.12, 0.0)
	_gate_fog.polygon = PackedVector2Array([Vector2(-14, -210), Vector2(14, -210), Vector2(14, 30), Vector2(-14, 30)])
	_gate_fog.position = Vector2(GATE_X, FLOOR_Y)
	_gate_fog.z_index = 8
	add_child(_gate_fog)

	var trig := Area2D.new()
	trig.collision_layer = 0
	trig.collision_mask = 2
	trig.position = Vector2(GATE_X + 36, FLOOR_Y - 60)
	add_child(trig)
	var tcs := CollisionShape2D.new()
	var trect := RectangleShape2D.new()
	trect.size = Vector2(28, 170)
	tcs.shape = trect
	trig.add_child(tcs)
	trig.body_entered.connect(_on_arena_entered)

func _boss_defeated_flag() -> bool:
	return bool(SaveManager.current.get("story_flags", {}).get(BOSS_FLAG, false))

func _on_arena_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	if _arena_started or _boss_defeated_flag() or not is_instance_valid(_boss):
		return
	_arena_started = true
	GameManager.set_checkpoint(Vector2(CHECKPOINT_X, FLOOR_Y - 20), "checkpoint_boss_deo")
	_close_gate()
	_boss_intro_cinematic()

func _boss_intro_cinematic() -> void:
	if not is_instance_valid(_boss):
		return
	_cinematic = true
	if is_instance_valid(_player):
		_player.set("control_locked", true)
	for e in get_tree().get_nodes_in_group("enemy"):
		if not e.is_in_group("boss"):
			e.queue_free()
	var focus: Vector2 = (_boss as Node2D).global_position + Vector2(0, -28)
	var tw := create_tween()
	tw.tween_property(_camera, "global_position", focus, 0.9).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(_camera, "zoom", Vector2(1.8, 1.8), 0.9)
	tw.tween_callback(func():
		if is_instance_valid(_boss) and _boss.has_method("engage"):
			_boss.engage())
	tw.tween_interval(3.0)
	tw.tween_property(_camera, "zoom", Vector2(1.0, 1.0), 0.6)
	tw.tween_callback(func():
		_cinematic = false
		if is_instance_valid(_player):
			_player.set("control_locked", false))

func _close_gate() -> void:
	(_gate_body.get_child(0) as CollisionShape2D).set_deferred("disabled", false)
	create_tween().tween_property(_gate_fog, "color:a", 0.55, 0.4)

func _open_gate() -> void:
	(_gate_body.get_child(0) as CollisionShape2D).set_deferred("disabled", true)
	create_tween().tween_property(_gate_fog, "color:a", 0.0, 0.6)

func _on_boss_defeated() -> void:
	_open_gate()
	var shortcuts: Array = SaveManager.current.get("unlocked_shortcuts", [])
	if not shortcuts.has("deo_huyet_tuyet_boss_gate"):
		shortcuts.append("deo_huyet_tuyet_boss_gate")
	var flags: Dictionary = SaveManager.current.get("story_flags", {})
	if not bool(flags.get("ai2_outro_seen", false)):
		flags["ai2_outro_seen"] = true
		SaveManager.current["story_flags"] = flags
		await get_tree().create_timer(2.0).timeout
		var cs := preload("res://scenes/ui/cutscene.tscn").instantiate()
		add_child(cs)
		cs.play(["STAGE_CLEAR", "CUT_AI2_OUTRO_1", "CUT_AI2_OUTRO_2"])
		await cs.finished
		# Outro xong → fade đen → sang Ải 3 (giữ Huyết Nhiễm/Ichor/nhật ký/năng lực).
		await _advance_to_next_level()

## Chuyển sang ải kế: đặt level + reset vị trí (vào từ đầu màn mới), giữ runtime state.
func _advance_to_next_level() -> void:
	if _fade:
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.6)
		await tw.finished
	SaveManager.current["current_level"] = NEXT_LEVEL_ID
	SaveManager.current["player_position"] = {"x": 0.0, "y": 0.0}
	SaveManager.current["last_sanctuary"] = ""
	SaveManager.autosave()
	get_tree().change_scene_to_file(NEXT_LEVEL)

func _on_player_respawned() -> void:
	if _boss_defeated_flag() or not is_instance_valid(_boss):
		return
	_arena_started = false
	_open_gate()
	if _boss.has_method("reset_arena_state"):
		_boss.reset_arena_state()

# ---------------------------------------------------------------- camera
func _setup_camera() -> void:
	_camera = Camera2D.new()
	_camera.position = Vector2(VIEW_W * 0.5, VIEW_H * 0.5)
	_camera.limit_left = 0
	_camera.limit_right = int(LEVEL_W)
	_camera.limit_top = 0
	_camera.limit_bottom = int(VIEW_H)
	add_child(_camera)
	_camera.make_current()
	_add_snow(_camera)

## Tuyết rơi (bám camera) — thay ember đỏ của Ải 1.
func _add_snow(cam: Camera2D) -> void:
	var p := CPUParticles2D.new()
	p.amount = 40
	p.lifetime = 6.0
	p.preprocess = 4.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(360, 220)
	p.direction = Vector2(0.4, 1.0)          # rơi xuống + lệch gió
	p.spread = 18.0
	p.gravity = Vector2(14, 30)
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 34.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.color = Color(0.92, 0.95, 1.0, 0.7)
	p.z_index = 11
	cam.add_child(p)

# ---------------------------------------------------------------- zone & process
func _zone_index(x: float) -> int:
	for i in ZONES.size():
		if x < float(ZONES[i]["x1"]):
			return i
	return ZONES.size() - 1

func _update_zone() -> void:
	if _transitioning or not is_instance_valid(_player):
		return
	var idx := _zone_index(_player.global_position.x)
	if idx != _cur_zone:
		_do_zone_transition(idx)

func _do_zone_transition(idx: int) -> void:
	_transitioning = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.35)
	tw.tween_callback(func():
		_cur_zone = idx
		for i in _backdrops.size():
			_backdrops[i].modulate.a = (1.0 if i == idx else 0.0)
		_zone_label.text = tr(ZONES[idx]["name"])
		var zs: float = float(ZONE_PLAYER_SCALE[idx])
		if is_instance_valid(_player):
			_player.set("zone_scale_mul", zs)
		for e in get_tree().get_nodes_in_group("enemy"):
			if "zone_scale_mul" in e:
				e.set("zone_scale_mul", zs)
		if _boss != null and is_instance_valid(_boss) and "zone_scale_mul" in _boss:
			_boss.set("zone_scale_mul", zs))
	tw.tween_property(_zone_label, "modulate:a", 1.0, 0.25)
	tw.tween_interval(0.8)
	tw.tween_property(_zone_label, "modulate:a", 0.0, 0.4)
	tw.tween_property(_fade, "color:a", 0.0, 0.45)
	tw.tween_callback(func(): _transitioning = false)

func _unhandled_input(event: InputEvent) -> void:
	if _npc_in_range and not _npc_talked and event.is_action_pressed("interact"):
		_talk_npc()
		get_viewport().set_input_as_handled()

## Fall-guard cho khe vực (game chưa có kill-plane): rơi xuống quá sâu → đưa về
## mốc đất an toàn gần nhất + dừng đà. Không reset checkpoint/boss.
func _fall_guard() -> void:
	if not is_instance_valid(_player):
		return
	var px: float = _player.global_position.x
	var py: float = _player.global_position.y
	var over_gap := px > BAT_GAP_X1 - 30.0 and px < BAT_GAP_X2 + 30.0
	if py < FLOOR_Y + 10.0 and not over_gap:
		_safe_x = px
	if py > FLOOR_Y + 240.0:
		_player.global_position = Vector2(_safe_x, FLOOR_Y - 40.0)
		_player.set("velocity", Vector2.ZERO)

func _process(delta: float) -> void:
	_update_zone()
	_update_blizzard(delta)
	_fall_guard()
	if _cinematic or not (is_instance_valid(_player) and _camera):
		return
	var lo: float
	var hi: float
	if _cur_zone == 0:
		lo = ZONE_CAM_LEFT[0] + VIEW_W * 0.5
		hi = maxf(lo, float(ZONES[0]["x1"]) - VIEW_W * 0.5)
	else:
		lo = ZONE_CAM_LEFT[_cur_zone] + VIEW_W * 0.5
		hi = maxf(lo, float(ZONES[_cur_zone]["x1"]) - VIEW_W * 0.5)
	var tx := clampf(_player.global_position.x, lo, hi)
	_camera.global_position.x = lerpf(_camera.global_position.x, tx, clampf(delta * 6.0, 0.0, 1.0))
	_camera.global_position.y = VIEW_H * 0.5
