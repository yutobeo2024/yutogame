extends Node
## Smoke test tạm: Sanctuary (thanh tẩy / nâng cấp / nghỉ-hồi sinh) + wiring màn đỏ.

var s: Node
var player: Node
var villager: Node
var veil: Node
var step := 0
var done := false

# kết quả
var purify_ichor := -1
var purify_corr := -1.0
var upg_ichor := -1
var upg_save_mx := -1.0
var upg_player_mx := -1.0
var rest_player_hp := -1.0
var rest_villager_visible := false
var rest_villager_hp := -1.0
var rest_villager_x := -1.0
var veil_target := -1.0

func _ready() -> void:
	SaveManager.current["ichor"] = 200
	SaveManager.current["max_health"] = 100.0
	CorruptionManager.set_value(60.0)

	s = load("res://scenes/systems/sanctuary.tscn").instantiate()
	s.position = Vector2(230, 322)
	add_child(s)
	player = load("res://scenes/player/player.tscn").instantiate()
	player.position = Vector2(230, 300)
	add_child(player)
	villager = load("res://scenes/enemies/villager.tscn").instantiate()
	villager.position = Vector2(500, 300)
	add_child(villager)
	veil = load("res://scenes/ui/corruption_veil.tscn").instantiate()
	add_child(veil)

	s._player = player
	s._in_range = true

func _physics_process(_d: float) -> void:
	if done:
		return
	step += 1
	if step == 2:
		s._on_purify()
		purify_ichor = int(SaveManager.current.get("ichor", 0))
		purify_corr = CorruptionManager.get_value()
	elif step == 3:
		s._on_upgrade()
		upg_ichor = int(SaveManager.current.get("ichor", 0))
		upg_save_mx = float(SaveManager.current.get("max_health", 0.0))
		upg_player_mx = player.max_health
	elif step == 4:
		player._health = 10.0
		villager.visible = false
		villager._health = 1.0
		villager.global_position = Vector2(700, 300)
		s._on_rest()
		rest_player_hp = player._health
		rest_villager_visible = villager.visible
		rest_villager_hp = villager._health
		rest_villager_x = villager.global_position.x
	elif step == 5:
		CorruptionManager.set_value(50.0)
		veil_target = veil._target
	elif step >= 7:
		_report()

func _report() -> void:
	done = true
	get_tree().paused = false
	print("[TEST] purify: ichor=", purify_ichor, " (expect 170), corr=", purify_corr, " (expect 35)")
	print("[TEST] upgrade: ichor=", upg_ichor, " (expect 120), save_mx=", upg_save_mx, " player_mx=", upg_player_mx, " (expect 120)")
	print("[TEST] rest: player_hp=", rest_player_hp, " (expect 120), villager visible=", rest_villager_visible, " hp=", rest_villager_hp, " (expect 45) x=", rest_villager_x, " (expect ~500)")
	print("[TEST] veil target=", veil_target, " (expect 0.5)")
	var ok := purify_ichor == 170 and absf(purify_corr - 35.0) < 0.5 \
		and upg_ichor == 120 and absf(upg_save_mx - 120.0) < 0.5 and absf(upg_player_mx - 120.0) < 0.5 \
		and absf(rest_player_hp - 120.0) < 0.5 and rest_villager_visible and absf(rest_villager_hp - 45.0) < 0.5 \
		and absf(rest_villager_x - 500.0) < 1.0 \
		and absf(veil_target - 0.5) < 0.01
	print("[TEST] RESULT = ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
