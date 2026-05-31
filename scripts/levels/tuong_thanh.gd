extends Node2D
## Ải 3 — "Tường Thành Lâu Đài" (Castle Ramparts) — PRODUCTION.
##
## Layout 4 cảnh + cơ chế mới (đã code đầy đủ) với ART THẬT (Nano Banana Pro):
##   • backdrop = bg_gatehouse/ramparts/cells/belfry.png — ColorRect tím chỉ là fallback
##   • thạch quái = gargoyle.tscn · cuồng đồ = thrall.tscn · boss = renfield.tscn
##     (reskin bat/villager/first_tainted qua poses_json_path + art_faces_override=1)
##   • sanctuary = sanctuary_rampart_cut.png ; props lâu đài (torch/crate/statue/skulls…)
## Hai hook MỚI là PROCEDURAL (không cần art):
##   • Giông sét tím theo đợt  → _build_storm / _update_storm (lằn chớp tím-trắng + nền tối)
##   • Bầy sâu bọ của Renfield → _build_swarm_nests / _update_swarm (vùng hại chip)
##
## Thiết kế: docs/STORY.md §6. Localization: ZONE_GATEHOUSE/RAMPARTS/CELLS/BELFRY,
## CUT_AI3_*, JOURNAL_WALL_*/SEWARD_*, BOSS_RENFIELD, NPC_PRISONER_* trong strings.csv.

const VIEW_W := 640.0
const VIEW_H := 360.0
const LEVEL_W := 3600.0
const FLOOR_Y := 322.0

# ----- gate di chuyển (cảnh 2 — Thành Lũy) : tái dùng năng lực Ải 2 -----
const BAT_GAP_X1 := 1500.0      # mép gần khe gió (bay qua bằng Hóa Dơi)
const BAT_GAP_X2 := 1760.0      # mép xa (260px)
const GRAPPLE_X := 2060.0       # alcove thưởng trên cao (móc đu lên)

# ----- đấu trường boss (cảnh 4 — Tháp Chuông) -----
const GATE_X := 2920.0
const BOSS_X := 3340.0
const CHECKPOINT_X := 2860.0

const LEVEL_ID := "tuong_thanh"
const BOSS_FLAG := "boss_renfield_defeated"

# Props lâu đài (đã cắt nền từ env_props_castle) — vẽ nguyên màu (Color.WHITE).
const TEX := {
	"ground": "res://assets/sprites/environment/ground_strip.png",
	"platform": "res://assets/sprites/environment/platform_hd.png",
	"torch": "res://assets/sprites/environment/prop_torch_cut.png",
	"crate": "res://assets/sprites/environment/prop_crate_cut.png",
	"barrel": "res://assets/sprites/environment/prop_ironbarrel_cut.png",
	"statue": "res://assets/sprites/environment/prop_statue_cut.png",
	"skulls": "res://assets/sprites/environment/prop_skulls_cut.png",
}

# ---------------------------------------------------------------- zone (cảnh)
const ZONES := [
	{"name": "ZONE_GATEHOUSE", "x1": 900.0,  "color": Color(0.08, 0.05, 0.12)},
	{"name": "ZONE_RAMPARTS",  "x1": 2200.0, "color": Color(0.10, 0.07, 0.16)},
	{"name": "ZONE_CELLS",     "x1": 2850.0, "color": Color(0.06, 0.04, 0.09)},
	{"name": "ZONE_BELFRY",    "x1": LEVEL_W, "color": Color(0.09, 0.05, 0.14)},
]
const ZONE_CAM_LEFT := [0.0, 900.0, 2200.0, 2850.0]
const ZONE_PLAYER_SCALE := [1.35, 1.35, 1.35, 1.5]
# Nền thật theo cảnh — art Nano Banana Pro (chưa generate); fallback ColorRect tím khi thiếu.
const ZONE_BG := [
	"res://assets/sprites/environment/bg_gatehouse.png",
	"res://assets/sprites/environment/bg_ramparts.png",
	"res://assets/sprites/environment/bg_cells.png",
	"res://assets/sprites/environment/bg_belfry.png",
]

var _backdrops: Array = []
var _cur_zone := 0
var _transitioning := false
var _cinematic := false
var _fade: ColorRect
var _zone_label: Label

# ---------------------------------------------------------------- giông sét tím (hook #1)
var _storm_layer: ColorRect      # lằn chớp tím-trắng loé nhanh
var _storm_dim: ColorRect        # nền tối-tím hằng định giữa hai lằn chớp
var _storm_t := 0.0
const STORM_PERIOD := 13.0
const STORM_FLASH_PEAK := 0.55

# ---------------------------------------------------------------- bầy sâu bọ (hook #3)
var _swarm_nests: Array = []     # [{vis, inside}]
var _swarm_acc := 0.0
const SWARM_DMG := 4.0
const SWARM_TICK := 0.7

# ---------------------------------------------------------------- gate (hook #4)
var _wards := {}                 # flag -> {body, vis}

var _camera: Camera2D
var _player: Node2D
var _boss: Node = null
var _gate_body: StaticBody2D
var _gate_fog: Polygon2D
var _arena_started := false

# NPC tù nhân sống sót (cảnh 3)
var _npc_area: Area2D
var _npc_vis: Node2D
var _npc_prompt: Label
var _npc_in_range := false
var _npc_talked := false

var _safe_x := 90.0

var _msg_layer: CanvasLayer
var _msg_label: Label

func _ready() -> void:
	if SaveManager.current.get("current_level", "") != LEVEL_ID:
		if String(SaveManager.current.get("current_level", "")) == "":
			SaveManager.new_game()
	var mpath := "res://assets/audio/music/tuong_thanh.ogg"
	if FileAccess.file_exists(mpath):
		AudioManager.play_music_path(mpath, -8.0)
	_build_backdrops()
	_build_ground()
	_build_boundaries()
	_build_platforms()
	_build_gates()
	_build_swarm_nests()
	_scatter_props()
	_place_sanctuary(Vector2(1180, FLOOR_Y))
	_spawn_actors()
	_add_corruption_veil()
	_spawn_gargoyles()
	_place_journals()
	_build_npc()
	_setup_boss_arena()
	_setup_camera()
	_build_message_overlay()
	_add_hud()
	GameManager.player_respawned.connect(_on_player_respawned)
	create_tween().tween_property(_fade, "color:a", 0.0, 0.6)
	_maybe_play_intro.call_deferred()

# ---------------------------------------------------------------- cutscene
func _play_cutscene(keys: Array) -> void:
	var cs := preload("res://scenes/ui/cutscene.tscn").instantiate()
	add_child(cs)
	cs.play(keys)

func _maybe_play_intro() -> void:
	var flags: Dictionary = SaveManager.current.get("story_flags", {})
	if bool(flags.get("ai3_intro_seen", false)):
		return
	flags["ai3_intro_seen"] = true
	SaveManager.current["story_flags"] = flags
	SaveManager.autosave()
	_play_cutscene(["CUT_AI3_INTRO_1", "CUT_AI3_INTRO_2", "CUT_AI3_INTRO_3"])

# ---------------------------------------------------------------- nền (art lâu đài / fallback)
func _build_backdrops() -> void:
	# Lớp gameplay ngả TỐI + TÍM (đối lập ấm-Ải1 / sáng-lạnh-Ải2).
	var cm := CanvasModulate.new()
	cm.color = Color(0.94, 0.86, 1.05)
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
		node.modulate = Color(1, 1, 1, 0.0)
		cl.add_child(node)
		_backdrops.append(node)
	if not _backdrops.is_empty():
		_backdrops[0].modulate.a = 1.0
	# Trăng huyết mờ góc trên — lớp Gothic vẽ thêm, chồng trên nền.
	var moon := Polygon2D.new()
	moon.color = Color(0.55, 0.08, 0.12, 0.5)
	var pts := PackedVector2Array()
	for k in 18:
		var a := TAU * float(k) / 18.0
		pts.append(Vector2(cos(a), sin(a)) * 32.0 + Vector2(520, 66))
	moon.polygon = pts
	cl.add_child(moon)
	_make_fade_overlay()

func _make_fade_overlay() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 15
	add_child(cl)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_fade)
	_zone_label = Label.new()
	_zone_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zone_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_zone_label.modulate = Color(0.90, 0.86, 1.0, 0)
	_zone_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_zone_label)

# ---------------------------------------------------------------- giông sét tím (hook #1)
func _build_storm() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 14                      # dưới fade(15), trên gameplay
	add_child(cl)
	_storm_dim = ColorRect.new()
	_storm_dim.color = Color(0.04, 0.02, 0.08, 0.30)   # tối-tím hằng định
	_storm_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_storm_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_storm_dim)
	_storm_layer = ColorRect.new()
	_storm_layer.color = Color(0.72, 0.66, 0.96, 0.0)  # chớp tím-trắng
	_storm_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_storm_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_storm_layer)

func _update_storm(delta: float) -> void:
	if _storm_layer == null:
		return
	_storm_t += delta
	var phase := fmod(_storm_t, STORM_PERIOD) / STORM_PERIOD
	# Tối dài → hai lằn chớp nhanh gần cuối chu kỳ → tối lại.
	var a := 0.0
	if phase > 0.80 and phase < 0.86:
		a = sin((phase - 0.80) / 0.06 * PI) * STORM_FLASH_PEAK
	elif phase > 0.88 and phase < 0.92:
		a = sin((phase - 0.88) / 0.04 * PI) * STORM_FLASH_PEAK * 0.7
	_storm_layer.color.a = a

# ---------------------------------------------------------------- bầy sâu bọ (hook #3)
func _build_swarm_nests() -> void:
	# Ổ bọ ở các góc khuất đuốc (Cảnh 2-3) — đứng trong = mất máu chip.
	for x in [1340.0, 1900.0, 2620.0]:
		_make_swarm_nest(Vector2(x, FLOOR_Y - 6))

func _make_swarm_nest(pos: Vector2) -> void:
	var vis := Polygon2D.new()
	vis.color = Color(0.12, 0.02, 0.07, 0.55)
	vis.polygon = PackedVector2Array([Vector2(-50, -8), Vector2(50, -8), Vector2(64, 6), Vector2(-64, 6)])
	vis.position = pos
	vis.z_index = 4
	add_child(vis)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	area.position = pos
	add_child(area)
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(124, 30)
	cs.shape = sh
	cs.position = Vector2(0, -8)
	area.add_child(cs)
	var nest := {"vis": vis, "inside": false}
	area.body_entered.connect(func(b: Node): if b.is_in_group("player"): nest["inside"] = true)
	area.body_exited.connect(func(b: Node): if b.is_in_group("player"): nest["inside"] = false)
	_swarm_nests.append(nest)

func _update_swarm(delta: float) -> void:
	var any := false
	for nest in _swarm_nests:
		if is_instance_valid(nest["vis"]):
			nest["vis"].modulate.a = 0.7 + 0.3 * sin(_storm_t * 4.0)   # bò lúc nhúc
		if nest["inside"]:
			any = true
	if not any or not is_instance_valid(_player):
		return
	_swarm_acc += delta
	if _swarm_acc >= SWARM_TICK:
		_swarm_acc = 0.0
		if _player.has_method("take_hit"):
			_player.take_hit(SWARM_DMG, 0)

# ---------------------------------------------------------------- đất (có khe gió)
func _build_ground() -> void:
	_floor_segment(-200.0, BAT_GAP_X1)
	_floor_segment(BAT_GAP_X2, LEVEL_W + 200.0)
	var tex: Texture2D = load(TEX["ground"])
	var th := 78.0
	var gscale := th / tex.get_height()
	var step := tex.get_width() * gscale * 0.97
	var n := int(ceil(LEVEL_W / step)) + 2
	for i in n:
		var x := i * step
		if x > BAT_GAP_X1 - step and x < BAT_GAP_X2:
			continue
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.scale = Vector2(gscale, gscale)
		s.flip_h = (i % 2 == 1)
		s.modulate = Color(0.55, 0.50, 0.62)            # tint đá lạnh-tím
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

# ---------------------------------------------------------------- bệ (leo tháp)
func _build_platforms() -> void:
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
	spr.modulate = Color(0.58, 0.52, 0.66)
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

# ---------------------------------------------------------------- 2 GATE (tái dùng năng lực Ải 2)
func _build_gates() -> void:
	_build_storm()
	# GATE A — Hóa Dơi (lối chính): khe gió ngang 260px. Ward chặn tới khi có năng lực.
	_make_ward("ability_bat_form", Vector2(BAT_GAP_X1 - 18.0, FLOOR_Y - 100.0),
			Vector2(14, 220), Color(0.5, 0.2, 0.62, 0.5))
	_make_relic("ability_bat_form", Vector2(1360, FLOOR_Y - 22.0),
			"SKILL_UNLOCK_BAT", Color(0.7, 0.3, 0.85))

	# GATE B — Móc Đu (nhánh thưởng): xà gỗ tháp trên cao → kéo lên alcove nhặt nhật ký #8.
	var beam := StaticBody2D.new()
	add_child(beam)
	var bcs := CollisionShape2D.new()
	var br := RectangleShape2D.new()
	br.size = Vector2(300, 14)
	bcs.shape = br
	bcs.position = Vector2(GRAPPLE_X, FLOOR_Y - 178)
	beam.add_child(bcs)
	var bvis := Polygon2D.new()
	bvis.color = Color(0.34, 0.30, 0.40)
	bvis.polygon = PackedVector2Array([Vector2(-150, -7), Vector2(150, -7), Vector2(150, 7), Vector2(-150, 7)])
	bvis.position = Vector2(GRAPPLE_X, FLOOR_Y - 178)
	bvis.z_index = 4
	add_child(bvis)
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
	avis.color = Color(0.36, 0.32, 0.44)
	avis.polygon = PackedVector2Array([Vector2(-70, -6), Vector2(70, -6), Vector2(70, 6), Vector2(-70, 6)])
	avis.position = Vector2(GRAPPLE_X, FLOOR_Y - 150)
	avis.z_index = 4
	add_child(avis)
	_make_relic("ability_grapple", Vector2(1980, FLOOR_Y - 22.0),
			"SKILL_UNLOCK_GRAPPLE", Color(0.85, 0.75, 0.35))

## "Ward" = rào chắn, biến mất khi có năng lực tương ứng.
func _make_ward(flag: String, pos: Vector2, size: Vector2, col: Color) -> void:
	if bool(SaveManager.current.get("story_flags", {}).get(flag, false)):
		return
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

## Relic dự phòng (cho ai vào thẳng F6 chưa có năng lực Ải 2): nhặt → set cờ + hạ ward.
func _make_relic(flag: String, pos: Vector2, msg_key: String, col: Color) -> void:
	if bool(SaveManager.current.get("story_flags", {}).get(flag, false)):
		return
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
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

# ---------------------------------------------------------------- prop (placeholder)
func _scatter_props() -> void:
	# Cảnh 1-2: đuốc tường + thùng rải dọc thành (chỉ trên đất đặc, tránh khe gió).
	for x in [240, 760, 1300]:
		_prop(TEX["torch"], Vector2(x, FLOOR_Y + 2), 92, -2, false, false, Color.WHITE)
	_prop(TEX["crate"], Vector2(480, FLOOR_Y), 56, 4, false, false, Color.WHITE)
	_prop(TEX["barrel"], Vector2(1080, FLOOR_Y), 54, 4, false, false, Color.WHITE)
	# Cảnh 3 — Ngục tối: tượng quái gãy + thùng + đống sọ.
	_prop(TEX["statue"], Vector2(2380, FLOOR_Y), 86, 3, false, false, Color.WHITE)
	_prop(TEX["barrel"], Vector2(2470, FLOOR_Y), 50, 4, true, false, Color.WHITE)
	_prop(TEX["skulls"], Vector2(2700, FLOOR_Y), 40, 4, false, false, Color.WHITE)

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
	s.sanctuary_id = &"sanctuary_rampart"
	s.sprite_tex_path = "res://assets/sprites/environment/sanctuary_rampart_cut.png"
	s.z_index = 3
	add_child(s)

func _add_corruption_veil() -> void:
	add_child(preload("res://scenes/ui/corruption_veil.tscn").instantiate())

# ---------------------------------------------------------------- actors (placeholder)
func _spawn_actors() -> void:
	var spawn := _player_spawn()
	SaveManager.current["current_level"] = LEVEL_ID
	_player = preload("res://scenes/player/player.tscn").instantiate()
	_player.position = spawn
	add_child(_player)
	_player.set("zone_scale_mul", float(ZONE_PLAYER_SCALE[_cur_zone]))
	# Cảnh 1: 1 thạch quái đơn lẻ đậu trên cổng — dạy né bổ nhào.
	var intro := preload("res://scenes/enemies/gargoyle.tscn").instantiate()
	intro.position = Vector2(640, FLOOR_Y - 130)
	add_child(intro)
	# Cuồng đồ ngục tối — cảnh 2-3.
	for x in [1240, 2380, 2600]:
		var t := preload("res://scenes/enemies/thrall.tscn").instantiate()
		t.position = Vector2(x, FLOOR_Y - 20)
		if "zone_scale_mul" in t:
			t.set("zone_scale_mul", float(ZONE_PLAYER_SCALE[_zone_index(float(x))]))
		add_child(t)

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

# ---------------------------------------------------------------- thạch quái bay
func _spawn_gargoyles() -> void:
	# Đậu trên trụ/lan can rồi bổ nhào xuống khi player vào tầm.
	for nest in [Vector2(820, 140), Vector2(1450, 120), Vector2(1980, 140), Vector2(2520, 130)]:
		var g := preload("res://scenes/enemies/gargoyle.tscn").instantiate()
		g.position = nest
		add_child(g)

# ---------------------------------------------------------------- nhật ký
func _place_journals() -> void:
	# #7 lối chính (cảnh 1-2), #8 trên alcove (sau gate móc đu). #9 (Seward) do NPC trao.
	_journal("wall_1", "JOURNAL_WALL_1_TITLE", "JOURNAL_WALL_1_BODY", Vector2(1120, FLOOR_Y - 24))
	_journal("wall_2", "JOURNAL_WALL_2_TITLE", "JOURNAL_WALL_2_BODY", Vector2(GRAPPLE_X, FLOOR_Y - 172))

func _journal(id: String, title_key: String, body_key: String, pos: Vector2) -> void:
	var p := preload("res://scenes/systems/journal_page.tscn").instantiate()
	p.page_id = id
	p.title_key = title_key
	p.body_key = body_key
	p.total_in_chapter = 3
	p.position = pos
	add_child(p)

# ---------------------------------------------------------------- NPC tù nhân (cảnh 3)
func _build_npc() -> void:
	var pos := Vector2(2520, FLOOR_Y - 18)
	_npc_vis = Node2D.new()
	_npc_vis.position = pos
	_npc_vis.z_index = 8
	add_child(_npc_vis)
	var body := Polygon2D.new()
	body.color = Color(0.5, 0.46, 0.5)
	body.polygon = PackedVector2Array([Vector2(-7, -28), Vector2(7, -28), Vector2(9, 0), Vector2(-9, 0)])
	_npc_vis.add_child(body)
	var head := Polygon2D.new()
	head.color = Color(0.68, 0.6, 0.56)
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
	if bool(SaveManager.current.get("story_flags", {}).get("npc_prisoner_met", false)):
		_npc_talked = true
		_npc_vis.modulate.a = 0.35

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
	flags["npc_prisoner_met"] = true
	SaveManager.current["story_flags"] = flags
	var high := CorruptionManager.get_value() >= 50.0
	_play_cutscene(["NPC_PRISONER_HIGH" if high else "NPC_PRISONER_LOW", "NPC_PRISONER_DEATH"])
	# Nhật ký Seward LUÔN rơi để nhặt (theo quyết định §5.4/§6.4) — kể cả nếu giết NPC.
	_journal("seward", "JOURNAL_SEWARD_TITLE", "JOURNAL_SEWARD_BODY", _npc_vis.position + Vector2(34, -6))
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
	_msg_label.modulate = Color(0.92, 0.88, 1.0, 0.0)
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
	_boss = preload("res://scenes/bosses/renfield.tscn").instantiate()
	_boss.position = Vector2(BOSS_X, FLOOR_Y - 60)
	_boss.set("story_flag", &"boss_renfield_defeated")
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
	GameManager.set_checkpoint(Vector2(CHECKPOINT_X, FLOOR_Y - 20), "checkpoint_boss_tuong")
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
	if not shortcuts.has("tuong_thanh_boss_gate"):
		shortcuts.append("tuong_thanh_boss_gate")
	var flags: Dictionary = SaveManager.current.get("story_flags", {})
	if not bool(flags.get("ai3_outro_seen", false)):
		flags["ai3_outro_seen"] = true
		SaveManager.current["story_flags"] = flags
		await get_tree().create_timer(2.0).timeout
		# Ải 4 chưa dựng → dừng ở outro (không advance scene).
		_play_cutscene(["STAGE_CLEAR", "CUT_AI3_OUTRO_1", "CUT_AI3_OUTRO_2"])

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
	_add_rain(_camera)

## Mưa giông (bám camera) — thay tuyết của Ải 2.
func _add_rain(cam: Camera2D) -> void:
	var p := CPUParticles2D.new()
	p.amount = 60
	p.lifetime = 1.4
	p.preprocess = 2.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(360, 30)
	p.position = Vector2(0, -210)
	p.direction = Vector2(0.25, 1.0)
	p.spread = 4.0
	p.gravity = Vector2(40, 900)
	p.initial_velocity_min = 280.0
	p.initial_velocity_max = 360.0
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.0
	p.color = Color(0.62, 0.6, 0.78, 0.5)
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

## Fall-guard cho khe gió (chưa có kill-plane): rơi quá sâu → về mốc đất an toàn.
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
	_update_storm(delta)
	_update_swarm(delta)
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
