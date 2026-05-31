extends Node2D
## Sân tập combat (GĐ 1) — không phải màn chơi thật, chỉ để trả lời câu hỏi
## "combat có sướng không" (GDD §17). Có: nền + bệ + tường (test wall-slide),
## quái dummy, một bẫy gai (test chết/hồi sinh), và một checkpoint kiểu Sanctuary.

func _ready() -> void:
	# Sân tập (F6 dev): mở sẵn các năng lực relic Ải 2 để test bat-form / grapple.
	# Chỉ set trong bộ nhớ (KHÔNG autosave) → không ghi đè save thật.
	if String(SaveManager.current.get("current_level", "")) == "":
		SaveManager.new_game()
	var flags: Dictionary = SaveManager.current.get("story_flags", {})
	flags["ability_bat_form"] = true
	flags["ability_grapple"] = true
	SaveManager.current["story_flags"] = flags

func _on_hazard_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_hit"):
		body.take_hit(40.0, 0)

func _on_checkpoint_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		GameManager.set_checkpoint($Checkpoint.global_position, "sanctuary_test")
