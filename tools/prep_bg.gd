extends SceneTree
## Tạo bg_far_tiled.png = [bg_far | bg_far lật ngang] để lặp liền mạch (mirror tiling).
func _init() -> void:
	var p := "res://assets/sprites/environment/"
	var src := Image.load_from_file(ProjectSettings.globalize_path(p + "bg_far.png"))
	if src == null:
		print("FAIL"); quit(); return
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
	var out := Image.create(w * 2, h, false, Image.FORMAT_RGBA8)
	out.blit_rect(src, Rect2i(0, 0, w, h), Vector2i(0, 0))
	var flip := src.duplicate()
	flip.flip_x()
	out.blit_rect(flip, Rect2i(0, 0, w, h), Vector2i(w, 0))
	out.save_png(ProjectSettings.globalize_path(p + "bg_far_tiled.png"))
	print("WROTE bg_far_tiled ", out.get_size())
	quit()
