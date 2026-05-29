extends Node
## Smoke test: cắt cảnh tạm dừng game khi chiếu, chạy hết các dòng, phát finished, bỏ tạm dừng.

var cs: Node
var paused_after_play := false
var got_finished := false
var step := 0
var done := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS      # chạy được cả khi cắt cảnh tạm dừng game
	SaveManager.new_game()
	cs = load("res://scenes/ui/cutscene.tscn").instantiate()
	add_child(cs)
	cs.finished.connect(func(): got_finished = true)
	cs.play(["CUT_AI1_INTRO_1", "CUT_AI1_INTRO_2"])
	paused_after_play = get_tree().paused

func _physics_process(_d: float) -> void:
	if done:
		return
	step += 1
	if step == 2:
		cs._next_line()              # sang dòng 2
	elif step == 4:
		cs._next_line()              # hết -> finish
	elif step == 8:
		_report()

func _report() -> void:
	done = true
	var unpaused := not get_tree().paused
	print("[TEST] paused while playing = ", paused_after_play, " (expect true)")
	print("[TEST] finished emitted = ", got_finished, " (expect true)")
	print("[TEST] unpaused after = ", unpaused, " (expect true)")
	var ok := paused_after_play and got_finished and unpaused
	print("[TEST] RESULT = ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
