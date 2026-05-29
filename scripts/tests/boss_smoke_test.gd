extends Node
## Smoke test tạm cho boss Kẻ Nhiễm Đầu Tiên — chạy headless, tự thoát.
## Kiểm tra trọn vòng: engage → trúng đòn → đổi pha (50%) → chết → đặt cờ cốt truyện.
## Dùng thời gian sim (delta) thay frame để ổn định khi headless chạy không giới hạn.

var boss: Node
var elapsed := 0.0
var hit_acc := 0.0
var engaged_key := ""
var got_phase2 := false
var got_defeated := false
var done := false

func _ready() -> void:
	SaveManager.current["story_flags"] = {}      # bắt đầu sạch
	boss = load("res://scenes/bosses/first_tainted.tscn").instantiate()
	boss.position = Vector2(400, 300)
	add_child(boss)
	boss.engaged.connect(func(k): engaged_key = k)
	boss.phase_changed.connect(func(p): if p == 2: got_phase2 = true)
	boss.defeated.connect(func(): got_defeated = true)
	boss.engage()
	print("[TEST] boss engaged, max_hp=", boss._max_hp())

func _physics_process(delta: float) -> void:
	if done:
		return
	elapsed += delta
	hit_acc += delta
	if hit_acc >= 0.05 and is_instance_valid(boss):    # ~20 đòn/giây
		hit_acc = 0.0
		boss.take_hit(20.0, 1, self)
	# Thoát khi đã chết (chờ thêm cho cờ ghi xong) hoặc hết 10s sim.
	if (got_defeated and elapsed > 0.5) or elapsed > 10.0:
		_report()

func _report() -> void:
	done = true
	var flag: bool = bool(SaveManager.current.get("story_flags", {}).get("boss_first_tainted_defeated", false))
	print("[TEST] sim_time = ", "%.2f" % elapsed, "s")
	print("[TEST] ENGAGED_KEY = ", engaged_key)
	print("[TEST] PHASE2_REACHED = ", got_phase2)
	print("[TEST] DEFEATED_EMITTED = ", got_defeated)
	print("[TEST] STORY_FLAG_SET = ", flag)
	print("[TEST] ICHOR = ", SaveManager.current.get("ichor", 0))
	var ok := engaged_key == "BOSS_FIRST_TAINTED" and got_phase2 and got_defeated and flag
	print("[TEST] RESULT = ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
