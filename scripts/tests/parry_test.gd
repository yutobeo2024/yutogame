extends Node
## Smoke test tạm cho kỹ năng parry/đỡ đòn.
## - Parry hoàn hảo (trong cửa sổ): 0 sát thương + địch bị on_parried + giảm Huyết Nhiễm + sẵn đòn phản công.
## - Đỡ trễ (hết cửa sổ): chỉ ăn block_damage_mult sát thương, địch KHÔNG bị parry.

var player: Node
var atk1: Node
var atk2: Node
var step := 0

# kết quả
var hp_after_parry := -1.0
var parried1 := false
var corruption_after := -1.0
var counter_ready := false
var hp_after_block := -1.0
var parried2 := true
var done := false

func _ready() -> void:
	player = load("res://scenes/player/player.tscn").instantiate()
	add_child(player)
	atk1 = Node.new(); atk1.set_script(load("res://scripts/tests/fake_attacker.gd")); add_child(atk1)
	atk2 = Node.new(); atk2.set_script(load("res://scripts/tests/fake_attacker.gd")); add_child(atk2)
	CorruptionManager.set_value(40.0)

func _physics_process(_d: float) -> void:
	if done:
		return
	step += 1
	if step == 2:
		# Parry hoàn hảo: vào thế thủ rồi trúng đòn ngay trong cửa sổ.
		player._do_block()
		player.take_hit(20.0, 1, atk1)
		hp_after_parry = player._health
		parried1 = atk1.parried
		corruption_after = CorruptionManager.get_value()
		counter_ready = player._counter_t > 0.0
	elif step == 4:
		# Đỡ trễ: vào thủ nhưng cửa sổ parry đã hết.
		player._health = player.max_health
		player._invincible = false
		player._do_block()
		player._parry_window_t = 0.0
		player.take_hit(20.0, 1, atk2)
		hp_after_block = player._health
		parried2 = atk2.parried
	elif step >= 6:
		_report()

func _report() -> void:
	done = true
	Engine.time_scale = 1.0
	var max_hp: float = player.max_health
	print("[TEST] perfect parry HP = ", hp_after_parry, " (expect ", max_hp, ")")
	print("[TEST] enemy on_parried = ", parried1, " (expect true)")
	print("[TEST] corruption 40 -> ", corruption_after, " (expect ~37)")
	print("[TEST] counter armed = ", counter_ready, " (expect true)")
	print("[TEST] late block HP = ", hp_after_block, " (expect ", max_hp - 6.0, ")")
	print("[TEST] late block NOT parried = ", not parried2, " (expect true)")
	var ok := is_equal_approx(hp_after_parry, max_hp) \
		and parried1 \
		and absf(corruption_after - 37.0) < 0.5 \
		and counter_ready \
		and absf(hp_after_block - (max_hp - 6.0)) < 0.5 \
		and not parried2
	print("[TEST] RESULT = ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
