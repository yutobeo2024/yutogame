extends Node2D
## Player giả cho test headless — chỉ cần ở nhóm "player" và có take_hit().
var hits := 0
func _ready() -> void:
	add_to_group("player")
func take_hit(_dmg: float, _dir: int = 0, _src: Object = null) -> void:
	hits += 1
