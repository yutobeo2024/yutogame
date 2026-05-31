extends Node2D
## Ải 1 — Làng Biên Ải. Dựng bằng code: nền parallax 3 lớp, đất lát, bệ, prop,
## Sanctuary (checkpoint), spawn player + quái, camera bám theo.

const VIEW_W := 640.0
const VIEW_H := 360.0
const LEVEL_W := 3200.0
const FLOOR_Y := 322.0          # mặt đất (đỉnh va chạm)

# Đấu trường boss ở cuối ải (dời ra xa để đường tới boss dài hơn).
const GATE_X := 2480.0          # cổng sương đỏ (đóng sau lưng khi vào trận)
const BOSS_X := 2900.0          # vị trí boss
const CHECKPOINT_X := 2400.0    # respawn ngay trước cổng (auto-save trước boss)

const TEX := {
	"bg_house": "res://assets/sprites/environment/bg_house.png",
	"bg_street": "res://assets/sprites/environment/bg_street.png",
	"bg_graveyard": "res://assets/sprites/environment/bg_graveyard.png",
	"bg_square": "res://assets/sprites/environment/bg_square.png",
	"door": "res://assets/sprites/environment/door_cut.png",
	"ground": "res://assets/sprites/environment/ground_strip.png",
	"platform": "res://assets/sprites/environment/platform_hd.png",
	"tree": "res://assets/sprites/environment/prop_deadtree_cut.png",
	"grave": "res://assets/sprites/environment/prop_gravestone_cut.png",
	"fence": "res://assets/sprites/environment/prop_fence_cut.png",
	"lantern": "res://assets/sprites/environment/prop_lantern_cut.png",
	"well": "res://assets/sprites/environment/prop_well_cut.png",
	"barrel": "res://assets/sprites/environment/prop_barrel_cut.png",
	"sanctuary": "res://assets/sprites/environment/sanctuary_cut.png",
}

const BOSS_FLAG := "boss_first_tainted_defeated"

# Ải kế tiếp — chuyển màn sau khi hạ boss + xem outro.
const NEXT_LEVEL := "res://scenes/levels/deo_huyet_tuyet.tscn"
const NEXT_LEVEL_ID := "deo_huyet_tuyet"

var _camera: Camera2D
var _player: Node2D
var _boss: Node = null
var _gate_body: StaticBody2D
var _gate_fog: Polygon2D
var _arena_started := false

func _ready() -> void:
	AudioManager.play_music_path("res://assets/audio/music/lang_bien_ai.ogg", -8.0)
	_build_backdrops()
	_build_ground()
	_build_boundaries()
	_build_platforms()
	_scatter_props()
	_place_sanctuary(Vector2(760, FLOOR_Y))
	_spawn_actors()
	_add_corruption_veil()
	_spawn_bats()
	_place_journals()
	_setup_boss_arena()
	_setup_camera()
	_add_hud()
	GameManager.player_respawned.connect(_on_player_respawned)
	_maybe_play_intro.call_deferred()

# ---------------------------------------------------------------- cắt cảnh (FR-6.1)
func _play_cutscene(keys: Array) -> void:
	var cs := preload("res://scenes/ui/cutscene.tscn").instantiate()
	add_child(cs)
	cs.play(keys)

func _maybe_play_intro() -> void:
	var flags: Dictionary = SaveManager.current.get("story_flags", {})
	if bool(flags.get("ai1_intro_seen", false)):
		return
	flags["ai1_intro_seen"] = true
	SaveManager.autosave()
	_play_cutscene(["CUT_AI1_INTRO_1", "CUT_AI1_INTRO_2", "CUT_AI1_INTRO_3"])

# ---------------------------------------------------------------- nền parallax
# Các khu cảnh (x-range trên màn) — backdrop đổi/crossfade khi đi qua.
const OUTDOOR_START := 700.0    # cảnh 2 trở đi bắt đầu từ đây (ngoài khung nhà 0–640)
const ZONES := [
	{"tex": "bg_house",     "x1": 600.0,    "flip": true},   # lật: cửa vẽ sang phải, khớp hướng ra
	{"tex": "bg_street",    "x1": 1500.0},
	{"tex": "bg_graveyard", "x1": 2400.0},
	{"tex": "bg_square",    "x1": LEVEL_W},
]
const ZONE_NAMES := ["ZONE_HOUSE", "ZONE_STREET", "ZONE_GRAVEYARD", "ZONE_SQUARE"]
const ZONE_CAM_LEFT := [0.0, OUTDOOR_START, 1500.0, 2400.0]   # biên trái camera mỗi khu (cô lập cảnh)
const ZONE_PLAYER_SCALE := [3.5, 1.35, 1.35, 1.5]             # tất cả zones bump lên — backdrops painterly to nên character cần to theo
var _backdrops: Array = []
var _cur_zone := 0
var _transitioning := false
var _cinematic := false
var _torch_frames: Array = []
var _torch_sprites: Array = []
var _flicker_sprites: Array = []   # đèn lồng nhấp nháy
var _fade: ColorRect
var _zone_label: Label

func _build_backdrops() -> void:
	# Làm sáng lớp gameplay (nhân vật/prop/đất). CanvasModulate KHÔNG chạm CanvasLayer.
	var cm := CanvasModulate.new()
	cm.color = Color(1.3, 1.27, 1.33)
	add_child(cm)
	# Backdrop nằm trong CanvasLayer phía sau thế giới; crossfade bằng alpha theo vị trí.
	var cl := CanvasLayer.new()
	cl.layer = -5
	add_child(cl)
	for i in ZONES.size():
		var z: Dictionary = ZONES[i]
		var tex: Texture2D = load(TEX[z["tex"]])
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = true
		spr.position = Vector2(VIEW_W * 0.5, VIEW_H * 0.5)
		var cover: float = maxf(VIEW_W / tex.get_width(), VIEW_H / tex.get_height())
		spr.scale = Vector2(cover, cover)
		spr.flip_h = bool(z.get("flip", false))
		spr.modulate = Color(1.22, 1.2, 1.26, 0.0)        # sáng nhẹ + bắt đầu trong suốt
		cl.add_child(spr)
		_backdrops.append({"spr": spr, "x1": float(z["x1"])})
	if not _backdrops.is_empty():
		_backdrops[0]["spr"].modulate.a = 1.0      # khu mở đầu (nhà) hiện sẵn
	_make_fade_overlay()

func _make_fade_overlay() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 15                                  # trên gameplay/HUD, dưới pause(20)/cutscene(30)
	add_child(cl)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_fade)
	_zone_label = Label.new()
	_zone_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zone_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_zone_label.modulate = Color(0.92, 0.86, 0.82, 0)
	_zone_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_zone_label)

# Chuyển khu: fade-đen + hiện TÊN KHU (thay vì blend backdrop giữa lúc đang đi).
func _update_zone() -> void:
	if _transitioning or not is_instance_valid(_player):
		return
	var idx := _zone_index(_player.global_position.x)
	if idx != _cur_zone:
		_do_zone_transition(idx)

func _zone_index(x: float) -> int:
	for i in ZONES.size():
		if x < float(ZONES[i]["x1"]):
			return i
	return ZONES.size() - 1

func _do_zone_transition(idx: int) -> void:
	_transitioning = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.35)
	tw.tween_callback(func():
		var from_house: bool = (_cur_zone == 0 and idx == 1)
		_cur_zone = idx
		for i in _backdrops.size():
			_backdrops[i]["spr"].modulate.a = (1.0 if i == idx else 0.0)
		_zone_label.text = tr(ZONE_NAMES[idx])
		# Đổi cỡ player + broadcast cho quái — quái cao bằng player ở mọi zone
		# (xem docs/SCALE_RULES.md). Boss cũng nhận để cập nhật scale_mul.
		var zs: float = float(ZONE_PLAYER_SCALE[idx])
		if is_instance_valid(_player):
			_player.set("zone_scale_mul", zs)
		for e in get_tree().get_nodes_in_group("enemy"):
			if "zone_scale_mul" in e:
				e.set("zone_scale_mul", zs)
		if _boss != null and is_instance_valid(_boss) and "zone_scale_mul" in _boss:
			_boss.set("zone_scale_mul", zs)
		# Ra khỏi cửa nhà → bước vào lối đường làng (phòng mới), không quay lui được.
		if from_house and is_instance_valid(_player):
			_player.global_position = Vector2(OUTDOOR_START + 40.0, FLOOR_Y - 20)
			_player.velocity = Vector2.ZERO)
	tw.tween_property(_zone_label, "modulate:a", 1.0, 0.25)
	tw.tween_interval(0.8)
	tw.tween_property(_zone_label, "modulate:a", 0.0, 0.4)
	tw.tween_property(_fade, "color:a", 0.0, 0.45)
	tw.tween_callback(func(): _transitioning = false)

# ---------------------------------------------------------------- đất
func _build_ground() -> void:
	# va chạm: một dải đặc dọc toàn màn
	var body := StaticBody2D.new()
	add_child(body)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(LEVEL_W + 400, 200)
	cs.shape = rect
	cs.position = Vector2(LEVEL_W * 0.5, FLOOR_Y + 100)
	body.add_child(cs)
	# hình: lát đất đá NGOÀI TRỜI từ đường làng trở đi. Khu NHÀ (0–460) dùng sàn gỗ
	# của backdrop nội thất → không vẽ đất đá ở đó (giữ cảnh 1 thuần "trong nhà").
	var tex: Texture2D = load(TEX["ground"])
	var th := 78.0
	var gscale := th / tex.get_height()
	var tile_w := tex.get_width() * gscale
	var step := tile_w * 0.97
	var start_x := OUTDOOR_START                     # đất ngoài trời bắt đầu sau cửa nhà
	var n := int(ceil((LEVEL_W - start_x) / step)) + 2
	for i in n:
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.scale = Vector2(gscale, gscale)
		s.flip_h = (i % 2 == 1)
		s.position = Vector2(start_x + i * step, FLOOR_Y - 10)
		s.z_index = 5
		add_child(s)

# ---------------------------------------------------------------- bệ
func _build_platforms() -> void:
	for p in [Vector2(820, 200), Vector2(1180, 235), Vector2(1500, 195),
			Vector2(1780, 240), Vector2(2050, 200), Vector2(2300, 235)]:
		_platform(p)

func _platform(pos: Vector2) -> void:
	var tex: Texture2D = load(TEX["platform"])
	var pw := 150.0
	var ph := 44.0                                  # ép khối đá vuông thành slab đá
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = true
	spr.scale = Vector2(pw / tex.get_width(), ph / tex.get_height())
	spr.position = pos
	spr.z_index = 6
	add_child(spr)
	var body := StaticBody2D.new()
	add_child(body)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(pw * 0.92, 10)
	cs.shape = rect
	cs.position = pos + Vector2(0, -ph * 0.5 + 5)   # mặt va chạm ở đỉnh bệ
	body.add_child(cs)

# ---------------------------------------------------------------- prop trang trí
# Kích thước theo CHIỀU CAO thực tế (px). Nhân vật ~50px làm chuẩn.
func _scatter_props() -> void:
	# Vật chắc (thùng/giếng) = solid (đứng lên được). Cây/đèn/hàng rào = trang trí.
	# Khu NHÀ (0–600): chỉ nội thất vẽ sẵn (đã có cửa/tường) — không thêm cửa rời cho khỏi cấn.
	_prop(TEX["barrel"], Vector2(160, FLOOR_Y), 44, 4, false, true)
	# Khu ĐƯỜNG LÀNG (>700): đèn, giếng, thùng, hàng rào.
	_flicker_sprites.append(_prop(TEX["lantern"], Vector2(820, FLOOR_Y), 92, 4))
	_prop(TEX["fence"], Vector2(1000, FLOOR_Y), 30, 4)
	_prop(TEX["well"], Vector2(1150, FLOOR_Y), 70, 4, false, true)
	_prop(TEX["barrel"], Vector2(1300, FLOOR_Y), 44, 4, false, true)
	_flicker_sprites.append(_prop(TEX["lantern"], Vector2(1430, FLOOR_Y), 92, 4))
	# Khu NGHĨA ĐỊA (1500–2400): cây chết, bia mộ, hàng rào.
	_prop(TEX["tree"], Vector2(1560, FLOOR_Y), 190, -2)
	_prop(TEX["grave"], Vector2(1700, FLOOR_Y), 46, 4)
	_prop(TEX["grave"], Vector2(1830, FLOOR_Y), 42, 4)
	_prop(TEX["fence"], Vector2(1960, FLOOR_Y), 30, 4)
	_prop(TEX["grave"], Vector2(2090, FLOOR_Y), 48, 4)
	_prop(TEX["tree"], Vector2(2240, FLOOR_Y), 200, -2)
	_prop(TEX["grave"], Vector2(2350, FLOOR_Y), 44, 4)
	# Khu QUẢNG TRƯỜNG (2400+): để TRỐNG cho boss (không prop cảnh khác).

func _prop(tex_path: String, foot: Vector2, target_h: float, z: int, flip: bool = false, solid: bool = false) -> Sprite2D:
	var tex: Texture2D = load(tex_path)
	var scl: float = target_h / tex.get_height()          # quy theo chiều cao thật
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.scale = Vector2(scl, scl)
	spr.centered = false
	spr.flip_h = flip
	# neo chân: đáy-giữa của ảnh đặt tại foot
	spr.position = foot - Vector2(tex.get_width() * scl * 0.5, tex.get_height() * scl)
	spr.z_index = z
	add_child(spr)
	# Vật chắc (thùng/giếng/bia mộ): thêm mặt va chạm trên → đứng/nhảy lên được.
	if solid:
		var body := StaticBody2D.new()
		add_child(body)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(tex.get_width() * scl * 0.55, 8)
		cs.shape = rect
		cs.position = foot + Vector2(0, -target_h + 4)    # đỉnh prop
		cs.one_way_collision = true                       # bệ 1 chiều: nhảy lên được, không chặn ngang
		body.add_child(cs)
	return spr

# ---------------------------------------------------------------- Sanctuary
func _place_sanctuary(foot: Vector2) -> void:
	# Sanctuary đầy đủ (lưu/hồi/thanh tẩy/nâng cấp) — scene tái dùng được.
	var s := preload("res://scenes/systems/sanctuary.tscn").instantiate()
	s.position = foot
	s.sanctuary_id = &"sanctuary_lang"
	s.z_index = 3
	add_child(s)

func _add_corruption_veil() -> void:
	add_child(preload("res://scenes/ui/corruption_veil.tscn").instantiate())

# ---------------------------------------------------------------- actors
const LEVEL_ID := "lang_bien_ai"

func _spawn_actors() -> void:
	var spawn := _player_spawn()                       # đọc save TRƯỚC khi ghi đè
	SaveManager.current["current_level"] = LEVEL_ID
	_player = preload("res://scenes/player/player.tscn").instantiate()
	_player.position = spawn
	add_child(_player)
	_player.set("zone_scale_mul", float(ZONE_PLAYER_SCALE[_cur_zone]))
	# Cảnh 1: ĐÚNG 1 quái trong nhà — đánh một lần là hết, KHÔNG hồi sinh (độc lập cảnh 2).
	var intro := preload("res://scenes/enemies/villager.tscn").instantiate()
	intro.position = Vector2(310, FLOOR_Y - 20)
	intro.respawn_delay = 0.0
	# Quái trong nhà phải cao bằng player ở zone đó — set scale theo x spawn.
	intro.zone_scale_mul = float(ZONE_PLAYER_SCALE[_zone_index(310.0)])
	add_child(intro)
	# Quái ngoài trời (sau cửa nhà: đường làng → nghĩa địa).
	for x in [900, 1150, 1380, 1620, 1880, 2160, 2380]:
		var v := preload("res://scenes/enemies/villager.tscn").instantiate()
		v.position = Vector2(x, FLOOR_Y - 20)
		v.zone_scale_mul = float(ZONE_PLAYER_SCALE[_zone_index(float(x))])
		add_child(v)

func _broadcast_zone_scale(zs: float) -> void:
	for e in get_tree().get_nodes_in_group("enemy"):
		if "zone_scale_mul" in e:
			e.set("zone_scale_mul", zs)
	if _boss != null and is_instance_valid(_boss) and "zone_scale_mul" in _boss:
		_boss.set("zone_scale_mul", zs)

## Vị trí xuất hiện: khôi phục từ save (Continue/Load) nếu đúng ải; không thì điểm đầu màn.
func _player_spawn() -> Vector2:
	var default_pos := Vector2(90, FLOOR_Y - 20)   # bắt đầu trong nhà (khu 1)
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
	add_child(preload("res://scenes/ui/tutorial_overlay.tscn").instantiate())

# ---------------------------------------------------------------- dơi nhiễm độc
func _spawn_bats() -> void:
	# Bay quanh "tổ" trên cao, lượn xuống bổ nhào player.
	for nest in [Vector2(950, 150), Vector2(1250, 130), Vector2(1550, 160), Vector2(1850, 140), Vector2(2150, 150), Vector2(2350, 135)]:
		var b := preload("res://scenes/enemies/bat.tscn").instantiate()
		b.position = nest
		add_child(b)

# ---------------------------------------------------------------- nhật ký (FR-6.2)
func _place_journals() -> void:
	# 3 trang: lối chính, trên bệ cao (thưởng khám phá), gần đấu trường boss.
	_journal("lang_1", "JOURNAL_LANG_1_TITLE", "JOURNAL_LANG_1_BODY", Vector2(330, FLOOR_Y - 24))
	_journal("lang_2", "JOURNAL_LANG_2_TITLE", "JOURNAL_LANG_2_BODY", Vector2(820, 168))
	_journal("lang_3", "JOURNAL_LANG_3_TITLE", "JOURNAL_LANG_3_BODY", Vector2(2360, FLOOR_Y - 24))

func _journal(id: String, title_key: String, body_key: String, pos: Vector2) -> void:
	var p := preload("res://scenes/systems/journal_page.tscn").instantiate()
	p.page_id = id
	p.title_key = title_key
	p.body_key = body_key
	p.total_in_chapter = 3
	p.position = pos
	add_child(p)

# ---------------------------------------------------------------- biên màn
func _build_boundaries() -> void:
	# Tường hai đầu ải + tường ngăn quay lui vào nhà (sau khi đã ra cửa sang cảnh 2).
	for x in [-8.0, OUTDOOR_START - 12.0, LEVEL_W + 8.0]:
		var body := StaticBody2D.new()
		add_child(body)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(16, 600)
		cs.shape = rect
		cs.position = Vector2(x, FLOOR_Y - 200)
		body.add_child(cs)

# ---------------------------------------------------------------- đấu trường boss
func _setup_boss_arena() -> void:
	_build_boss_gate()
	# Boss tự biến mất trong _ready nếu đã hạ ở lần chơi trước (cờ lưu).
	_boss = preload("res://scenes/bosses/first_tainted.tscn").instantiate()
	_boss.position = Vector2(BOSS_X, FLOOR_Y - 60)
	add_child(_boss)
	if _boss.has_signal("defeated"):
		_boss.defeated.connect(_on_boss_defeated)

# Tường/cổng đá chia khu boss (hình nền) + đuốc cháy hai bên.
func _build_boss_gate() -> void:
	var tex: Texture2D = load("res://assets/sprites/environment/boss_gate.png")
	var gh := 300.0
	var gscl := gh / tex.get_height()
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = false
	spr.scale = Vector2(gscl, gscl)
	spr.position = Vector2(GATE_X - tex.get_width() * gscl * 0.5, FLOOR_Y - gh + 22)
	spr.z_index = 1                                  # sau player, trước backdrop
	add_child(spr)
	# nạp frame đuốc + gắn 2 bên cổng (lửa lập lòe trong _process).
	for i in 4:
		var p := "res://assets/sprites/environment/torch_%d.png" % i
		var t := load(p)
		if t:
			_torch_frames.append(t)
	_add_torch(Vector2(GATE_X - 150, FLOOR_Y - 96))
	_add_torch(Vector2(GATE_X + 150, FLOOR_Y - 96))
	_add_torch(Vector2(BOSS_X - 200, FLOOR_Y - 96))

func _add_torch(foot: Vector2) -> void:
	if _torch_frames.is_empty():
		return
	var tex: Texture2D = _torch_frames[0]
	var th := 64.0
	var scl := th / tex.get_height()
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.scale = Vector2(scl, scl)
	s.position = foot - Vector2(tex.get_width() * scl * 0.5, tex.get_height() * scl)
	s.z_index = 5
	add_child(s)
	_torch_sprites.append(s)

	# Cổng sương đỏ — thân chặn (layer 1) + lớp sương (Polygon2D), mặc định mở.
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

	# Trigger vào trận (ngay trong cổng).
	var trig := Area2D.new()
	trig.collision_layer = 0
	trig.collision_mask = 2          # bắt player (layer 2)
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
	# Auto-save checkpoint trước boss; respawn ngay ngoài cổng.
	GameManager.set_checkpoint(Vector2(CHECKPOINT_X, FLOOR_Y - 20), "checkpoint_boss_lang")
	_close_gate()
	_boss_intro_cinematic()

## Cutscene boss: lia + zoom vào boss (boss gầm) → zoom ra → vào trận.
func _boss_intro_cinematic() -> void:
	if not is_instance_valid(_boss):
		return
	_cinematic = true
	if is_instance_valid(_player):
		_player.set("control_locked", true)          # khóa điều khiển — không lao vào sớm
	# Cảnh boss: dọn sạch quái thường, chỉ còn boss.
	for e in get_tree().get_nodes_in_group("enemy"):
		if not e.is_in_group("boss"):
			e.queue_free()
	var focus: Vector2 = (_boss as Node2D).global_position + Vector2(0, -28)
	var tw := create_tween()
	tw.tween_property(_camera, "global_position", focus, 0.9).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(_camera, "zoom", Vector2(1.8, 1.8), 0.9)
	tw.tween_callback(func():
		if is_instance_valid(_boss) and _boss.has_method("engage"):
			_boss.engage())                          # gục → trỗi dậy → gầm
	tw.tween_interval(3.0)                            # giữ trọn chuỗi thức tỉnh boss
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
	# Đường tắt mở vĩnh viễn (cờ cốt truyện do boss đặt + auto-save). (FR-4.2)
	_open_gate()
	var shortcuts: Array = SaveManager.current.get("unlocked_shortcuts", [])
	if not shortcuts.has("lang_bien_ai_boss_gate"):
		shortcuts.append("lang_bien_ai_boss_gate")
	# Cắt cảnh cuối ải (một lần) — chờ boss diễn xong hoạt ảnh gục.
	var flags: Dictionary = SaveManager.current.get("story_flags", {})
	if not bool(flags.get("ai1_outro_seen", false)):
		flags["ai1_outro_seen"] = true
		SaveManager.current["story_flags"] = flags
		await get_tree().create_timer(2.0).timeout
		var cs := preload("res://scenes/ui/cutscene.tscn").instantiate()
		add_child(cs)
		cs.play(["STAGE_CLEAR", "CUT_AI1_OUTRO_1", "CUT_AI1_OUTRO_2"])
		await cs.finished
	# Outro xong → fade đen → sang Ải 2 (giữ Huyết Nhiễm/Ichor/nhật ký).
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
	# Chết khi đang đánh boss → reset trận, mở lại cổng cho vào lần nữa.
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
	_add_embers(_camera)

## Tàn lửa/bụi đỏ bay lơ lửng đầy màn (bám camera) — tăng không khí Gothic.
func _add_embers(cam: Camera2D) -> void:
	var p := CPUParticles2D.new()
	p.amount = 26
	p.lifetime = 7.0
	p.preprocess = 4.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(340, 200)
	p.direction = Vector2(0, -1)
	p.spread = 40.0
	p.gravity = Vector2(8, -12)              # trôi nhẹ lên + lệch
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 16.0
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.6
	p.color = Color(1.0, 0.42, 0.22, 0.55)   # ember đỏ-cam mờ
	p.z_index = 11
	cam.add_child(p)

func _process(delta: float) -> void:
	_update_zone()
	if not _torch_frames.is_empty():
		var f := int(Time.get_ticks_msec() / 110.0) % _torch_frames.size()
		for t in _torch_sprites:
			t.texture = _torch_frames[f]
	# Đèn lồng nhấp nháy ấm.
	var ts := Time.get_ticks_msec() / 1000.0
	for i in _flicker_sprites.size():
		var s: Sprite2D = _flicker_sprites[i]
		if is_instance_valid(s):
			var b := 0.85 + 0.15 * sin(ts * 6.0 + i * 2.1) + (randf() - 0.5) * 0.06
			s.modulate = Color(b * 1.12, b, b * 0.82)
	if _cinematic or not (is_instance_valid(_player) and _camera):
		return
	# Camera chỉ lia TRONG phạm vi khu hiện tại → cảnh này không lộ prop cảnh khác.
	var lo: float
	var hi: float
	if _cur_zone == 0:
		lo = VIEW_W * 0.5
		hi = VIEW_W * 0.5                                  # khoá khung phòng nhà
	else:
		lo = ZONE_CAM_LEFT[_cur_zone] + VIEW_W * 0.5
		hi = maxf(lo, float(ZONES[_cur_zone]["x1"]) - VIEW_W * 0.5)
	var tx := clampf(_player.global_position.x, lo, hi)
	_camera.global_position.x = lerpf(_camera.global_position.x, tx, clampf(delta * 6.0, 0.0, 1.0))
	_camera.global_position.y = VIEW_H * 0.5
