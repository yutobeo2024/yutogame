extends Node
## Smoke test: cơ chế slot lưu mà Menu chính/Pause dùng (save/has/load + giữ vị trí).

func _ready() -> void:
	SaveManager.new_game()
	SaveManager.current["ichor"] = 77
	SaveManager.current["player_position"] = {"x": 1480.0, "y": 300.0}
	SaveManager.current["current_level"] = "lang_bien_ai"
	var ok_save := SaveManager.save_game(1)
	var has := SaveManager.has_save(1)
	SaveManager.new_game()                       # xoá runtime
	var ichor_after_new := int(SaveManager.current.get("ichor", 0))
	var ok_load := SaveManager.load_game(1)
	var pp: Dictionary = SaveManager.current.get("player_position", {})
	var ichor := int(SaveManager.current.get("ichor", 0))
	print("[TEST] save_ok=", ok_save, " has_save=", has, " load_ok=", ok_load)
	print("[TEST] ichor after new_game=", ichor_after_new, " (expect 0)")
	print("[TEST] ichor after load=", ichor, " (expect 77)")
	print("[TEST] pos after load=", pp, " (expect x=1480,y=300)")
	var ok := ok_save and has and ok_load and ichor_after_new == 0 and ichor == 77 \
		and absf(float(pp.get("x", 0)) - 1480.0) < 0.5 and absf(float(pp.get("y", 0)) - 300.0) < 0.5
	print("[TEST] RESULT = ", "PASS" if ok else "FAIL")
	SaveManager.delete_save(1)                   # dọn slot test
	get_tree().quit(0 if ok else 1)
