extends SceneTree
## Xử lý animation cho nhiều nhân vật (player + villager):
##  - flood-fill xóa nền ca-rô từ viền, cắt sát, chừa đệm cho outline
##  - thu theo một tỉ lệ cố định (giữ kích thước tương đối), tính điểm-neo-chân
##  - ghi <dir>/<out_json>

const SCALE := 0.44
const RF := 0.22

# mỗi nhân vật: thư mục, file json, và bảng anim {files, fps, loop}
var characters := [
	{
		"dir": "res://assets/sprites/player/",
		"out": "poses.json",
		"anims": {
			"idle":    {"files": ["wren_idle_1.png", "wren_idle_2.png", "wren_idle_3.png"], "fps": 2.5, "loop": true},
			"run":     {"files": ["wren_run_1.png", "wren_run_5.png", "wren_run_2.png", "wren_run_6.png", "wren_run_3.png", "wren_run_7.png", "wren_run_4.png", "wren_run_8.png"], "fps": 13.0, "loop": true},
			"jump":    {"files": ["wren_jump.png", "wren_jump_2.png"], "fps": 7.0, "loop": false},
			"fall":    {"files": ["wren_fall.png", "wren_fall_2.png"], "fps": 6.0, "loop": false},
			"land":    {"files": ["wren_land.png"], "fps": 1.0, "loop": false},
			"wallslide": {"files": ["wren_wallslide_1.png", "wren_wallslide_2.png"], "fps": 4.0, "loop": true},
			"attack1": {"files": ["wren_attack1_1.png", "wren_attack1_2.png", "wren_attack1_3.png"], "fps": 0.0, "loop": false},
			"attack2": {"files": ["wren_attack2_1.png", "wren_attack2_2.png", "wren_attack2_3.png"], "fps": 0.0, "loop": false},
			"attack3": {"files": ["wren_attack3_1.png", "wren_attack3_2.png", "wren_attack3_3.png"], "fps": 0.0, "loop": false},
			"dash":    {"files": ["wren_dash.png", "wren_dash_2.png"], "fps": 10.0, "loop": false},
			"roll":    {"files": ["wren_roll.png", "wren_roll_2.png", "wren_roll_3.png"], "fps": 9.0, "loop": false},
			"hurt":    {"files": ["wren_hurt_2.png", "wren_hurt.png"], "fps": 9.0, "loop": false},
			"death":   {"files": ["wren_death.png", "wren_death_2.png", "wren_death_3.png", "wren_death_4.png"], "fps": 5.0, "loop": false},
		},
	},
	{
		"dir": "res://assets/sprites/enemies/villager/",
		"out": "villager_poses.json",
		"anims": {
			"idle":    {"files": ["villager_walk_1.png"], "fps": 1.0, "loop": false},
			"walk":    {"files": ["villager_walk_1.png", "villager_walk_2.png", "villager_walk_3.png", "villager_walk_4.png"], "fps": 7.0, "loop": true},
			"windup":  {"files": ["villager_attack_1.png"], "fps": 1.0, "loop": false},
			"strike":  {"files": ["villager_attack_2.png"], "fps": 1.0, "loop": false},
			"recover": {"files": ["villager_attack_3.png"], "fps": 1.0, "loop": false},
			"hurt":    {"files": ["villager_hurt.png"], "fps": 1.0, "loop": false},
			"death":   {"files": ["villager_death_1.png", "villager_death_2.png"], "fps": 4.0, "loop": false},
		},
	},
]

func _init() -> void:
	for ch in characters:
		var dir: String = ch["dir"]
		var poses := {}
		for anim in ch["anims"]:
			var def: Dictionary = ch["anims"][anim]
			var frames := []
			var idx := 0
			for src in def["files"]:
				var dst: String = dir + str(anim) + "_" + str(idx) + "_cut.png"
				var fr := _cut(dir + str(src), dst)
				if not fr.is_empty():
					frames.append(fr)
				idx += 1
			if not frames.is_empty():
				poses[anim] = {"fps": def["fps"], "loop": def["loop"], "frames": frames}
		var f := FileAccess.open(dir + str(ch["out"]), FileAccess.WRITE)
		f.store_string(JSON.stringify({"scale": SCALE, "poses": poses}, "\t"))
		f.close()
		print("WROTE ", dir, ch["out"], ": ", poses.size(), " anims")
	quit()

func _is_bg(c: Color) -> bool:
	if c.a < 0.5:
		return true
	var mx: float = max(c.r, max(c.g, c.b))
	var mn: float = min(c.r, min(c.g, c.b))
	return (c.r + c.g + c.b) / 3.0 > 0.66 and (mx - mn) < 0.12

func _cut(src: String, dst: String) -> Dictionary:
	var img := Image.load_from_file(ProjectSettings.globalize_path(src))
	if img == null:
		print("FAIL load ", src)
		return {}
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

	var used := img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		print("EMPTY ", src); return {}
	var ay: int = used.position.y + used.size.y - 1
	var band: int = max(2, int(used.size.y * 0.08))
	var sx := 0
	var cnt := 0
	for yy in range(ay - band, ay + 1):
		for xx in range(used.position.x, used.position.x + used.size.x):
			if img.get_pixel(xx, yy).a > 0.5:
				sx += xx; cnt += 1
	var ax: int = (sx / cnt) if cnt > 0 else (used.position.x + used.size.x / 2)
	var pad := 30
	var reg := Rect2i(used.position.x - pad, used.position.y - pad, used.size.x + pad * 2, used.size.y + pad * 2)
	reg = reg.intersection(Rect2i(0, 0, w, h))
	var cropped := img.get_region(reg)
	var rax := ax - reg.position.x
	var ray := ay - reg.position.y
	cropped.resize(maxi(1, int(round(cropped.get_width() * RF))), maxi(1, int(round(cropped.get_height() * RF))), Image.INTERPOLATE_LANCZOS)
	rax = int(round(rax * RF))
	ray = int(round(ray * RF))
	cropped.save_png(ProjectSettings.globalize_path(dst))
	return {"file": dst, "ax": rax, "ay": ray, "w": cropped.get_width(), "h": cropped.get_height()}
