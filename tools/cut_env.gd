extends SceneTree
## Xóa nền ca-rô cho ảnh môi trường cần trong suốt (flood-fill từ viền), cắt sát,
## thu nhỏ vừa phải. bg_far & ground_tile để đặc nên KHÔNG xử lý ở đây.

const MAXDIM := 900.0
# global=true: xóa TẤT CẢ pixel nền (kể cả kẹt trong khe) — chỉ dùng cho lớp bóng đen thuần.
var files := [
	{"f": "bg_mid.png", "g": true}, {"f": "bg_near.png", "g": true},
	{"f": "platform.png", "g": false}, {"f": "sanctuary.png", "g": false},
	{"f": "prop_barrel.png", "g": false}, {"f": "prop_deadtree.png", "g": false},
	{"f": "prop_fence.png", "g": false}, {"f": "prop_gravestone.png", "g": false},
	{"f": "prop_lantern.png", "g": false}, {"f": "prop_well.png", "g": false},
]

func _init() -> void:
	var dir := "res://assets/sprites/environment/"
	for e in files:
		var fn: String = e["f"]
		_cut(dir + fn, dir + fn.get_basename() + "_cut.png", e["g"])
	quit()

func _is_bg(c: Color) -> bool:
	if c.a < 0.5:
		return true
	var mx: float = max(c.r, max(c.g, c.b))
	var mn: float = min(c.r, min(c.g, c.b))
	return (c.r + c.g + c.b) / 3.0 > 0.62 and (mx - mn) < 0.14

func _cut(src: String, dst: String, global: bool = false) -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(src))
	if img == null:
		print("FAIL ", src); return
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var visited := PackedByteArray()
	visited.resize(w * h)
	var stack: Array[int] = []
	for x in range(w):
		for y in [0, h - 1]:
			var i: int = y * w + x
			if visited[i] == 0 and _is_bg(img.get_pixel(x, y)):
				visited[i] = 1; stack.append(i)
	for y in range(h):
		for x in [0, w - 1]:
			var i: int = y * w + x
			if visited[i] == 0 and _is_bg(img.get_pixel(x, y)):
				visited[i] = 1; stack.append(i)
	while not stack.is_empty():
		var idx: int = stack.pop_back()
		var x: int = idx % w
		var y: int = idx / w
		img.set_pixel(x, y, Color(0, 0, 0, 0))
		for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var nx: int = x + int(d[0])
			var ny: int = y + int(d[1])
			if nx < 0 or ny < 0 or nx >= w or ny >= h:
				continue
			var ni: int = ny * w + nx
			if visited[ni] == 0 and _is_bg(img.get_pixel(nx, ny)):
				visited[ni] = 1; stack.append(ni)
	# Lớp bóng đen thuần: xóa luôn pixel nền kẹt trong khe (cửa sổ/lỗ kín).
	if global:
		for y in range(h):
			for x in range(w):
				var c := img.get_pixel(x, y)
				if c.a > 0.5 and _is_bg(c):
					img.set_pixel(x, y, Color(0, 0, 0, 0))
	var used := img.get_used_rect()
	if used.size.x <= 0:
		print("EMPTY ", src); return
	var cropped := img.get_region(used)
	var md: float = max(cropped.get_width(), cropped.get_height())
	if md > MAXDIM:
		var f := MAXDIM / md
		cropped.resize(int(cropped.get_width() * f), int(cropped.get_height() * f), Image.INTERPOLATE_LANCZOS)
	cropped.save_png(ProjectSettings.globalize_path(dst))
	print("CUT ", dst, " ", cropped.get_size())
