extends Node
## Smoke test: dao ném bay trúng quái → trừ máu, giảm Huyết Nhiễm (vũ khí con người), đạn biến mất.

var villager: Node
var proj: Node
var hp0 := 0.0
var step := 0
var done := false
var hp_after := -1.0
var corr_after := -1.0
var proj_gone := false

func _ready() -> void:
	CorruptionManager.set_value(50.0)
	villager = load("res://scenes/enemies/villager.tscn").instantiate()
	villager.position = Vector2(320, 300)
	add_child(villager)
	hp0 = villager._health
	proj = load("res://scenes/systems/projectile.tscn").instantiate()
	add_child(proj)
	proj.global_position = Vector2(255, 300)
	proj.setup(1, load("res://resources/weapon_throwing_knife.tres"), self)

func _physics_process(_dt: float) -> void:
	if done:
		return
	step += 1
	if step == 14:
		hp_after = villager._health
		corr_after = CorruptionManager.get_value()
		proj_gone = not is_instance_valid(proj)
		_report()

func _report() -> void:
	done = true
	print("[TEST] villager hp ", hp0, " -> ", hp_after, " (expect -9 = ", hp0 - 9.0, ")")
	print("[TEST] corruption 50 -> ", corr_after, " (expect 49)")
	print("[TEST] projectile freed = ", proj_gone, " (expect true)")
	var ok := absf(hp_after - (hp0 - 9.0)) < 0.5 and absf(corr_after - 49.0) < 0.5 and proj_gone
	print("[TEST] RESULT = ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
