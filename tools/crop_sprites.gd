extends SceneTree
## Tool chạy 1 lần: cắt viền trong suốt thừa quanh nhân vật + lưu bản gọn.
## Chạy: godot --headless --path "<dự án>" --script res://tools/crop_sprites.gd

func _init() -> void:
	_trim("res://assets/sprites/player/wren_concept.png.png", "res://assets/sprites/player/wren_player.png")
	_trim("res://assets/sprites/player/wren_side.png.png", "res://assets/sprites/player/wren_side_trim.png")
	quit()

func _trim(src: String, dst: String) -> void:
	var path := ProjectSettings.globalize_path(src)
	var img := Image.load_from_file(path)
	if img == null:
		print("FAIL load: ", src)
		return
	var used := img.get_used_rect()
	print(src, " | full=", img.get_size(), " | used=", used)
	var cropped := img.get_region(used)
	var out := ProjectSettings.globalize_path(dst)
	var err := cropped.save_png(out)
	print("  -> saved ", dst, " size=", cropped.get_size(), " err=", err)
