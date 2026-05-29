extends Node
## Smoke test tạm: dơi (AI + combat + thưởng Ichor) và nhật ký (lưu + toast).

var bat: Node
var page: Node
var fp: Node2D
var elapsed := 0.0
var phase := 0
var bat_reacted := false
var ichor_before := 0
var ichor_after := 0
var journal_ok := false
var done := false

func _ready() -> void:
	SaveManager.current["journals"] = []
	SaveManager.current["ichor"] = 0

	fp = Node2D.new()
	fp.set_script(load("res://scripts/tests/fake_player.gd"))
	add_child(fp)
	fp.global_position = Vector2(600, 300)

	bat = load("res://scenes/enemies/bat.tscn").instantiate()
	bat.position = Vector2(580, 150)          # cách player ~150 < detect_range
	add_child(bat)

	add_child(load("res://scenes/ui/journal_toast.tscn").instantiate())
	page = load("res://scenes/systems/journal_page.tscn").instantiate()
	page.page_id = "test_pg"
	page.title_key = "JOURNAL_LANG_1_TITLE"
	page.body_key = "JOURNAL_LANG_1_BODY"
	page.total_in_chapter = 3
	add_child(page)

func _physics_process(delta: float) -> void:
	if done:
		return
	elapsed += delta
	if is_instance_valid(bat) and bat._state != 0:    # 0 = HOVER
		bat_reacted = true

	if phase == 0 and elapsed > 0.9:
		phase = 1
		ichor_before = int(SaveManager.current.get("ichor", 0))
		bat.take_hit(50.0, 1, self)                   # > 22 HP ⇒ chết
		page._on_body_entered(fp)                     # nhặt nhật ký
		ichor_after = int(SaveManager.current.get("ichor", 0))
		journal_ok = SaveManager.current.get("journals", []).has("test_pg")

	if elapsed > 1.4:
		_report()

func _report() -> void:
	done = true
	print("[TEST] BAT_REACTED = ", bat_reacted)
	print("[TEST] ICHOR ", ichor_before, " -> ", ichor_after)
	print("[TEST] BAT_REWARD_OK = ", ichor_after > ichor_before)
	print("[TEST] JOURNAL_SAVED = ", journal_ok)
	var ok := bat_reacted and ichor_after > ichor_before and journal_ok
	print("[TEST] RESULT = ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
