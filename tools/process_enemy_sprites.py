# -*- coding: utf-8 -*-
"""Cắt + ghép sprite cho quái/boss (villager, bat, boss) từ ảnh AI.
- Tách nền trắng, cắt dải thành frame, chuẩn hoá kích thước theo dải, neo điểm.
- Ground unit (villager/boss): neo CHÂN (đáy-giữa). Bay (bat): neo TÂM.
- Xuất frame + poses.json cho từng thực thể.
Chạy: python tools/process_enemy_sprites.py
"""
import os, json
import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
WHITE = 244
TARGET_SRC = 600.0

# (file, key, n_frames, flip, fps, loop)
ENTITIES = {
	"villager": {
		"src": "assets/concept/enemies",
		"dst": "assets/sprites/enemies/villager",
		"json": "villager_poses.json",
		"anchor": "foot",
		"strips": [
			("villager_idle.png",    "idle",    2, False, 4.0,  False),
			("villager_walk.png",    "walk",    6, False, 8.0,  True),
			("villager_windup.png",  "windup",  2, False, 1.0,  False),
			("villager_strike.png",  "strike",  3, False, 12.0, False),
			("villager_recover.png", "recover", 2, False, 6.0,  False),
			("villager_hurt.png",    "hurt",    1, False, 1.0,  False),
			("villager_death.png",   "death",   3, False, 6.0,  False),
			# Xác + bộ xương: 1-frame ground prop, không cần loop, không neo chân
			# (sẽ ghi đè anchor sau khi process bằng tâm-bbox để swap mượt giữa 2 ảnh).
			("enemy_villager_corpse.png",   "corpse",   1, False, 1.0, False),
			("enemy_villager_skeleton.png", "skeleton", 1, False, 1.0, False),
		],
	},
	"bat": {
		"src": "assets/concept/enemies",
		"dst": "assets/sprites/enemies/bat",
		"json": "bat_poses.json",
		"anchor": "center",
		"strips": [
			("bat_fly.png",   "fly",   4, False, 12.0, True),
			("bat_swoop.png", "swoop", 2, False, 10.0, False),
			("bat_hurt.png",  "hurt",  1, False, 1.0,  False),
			("bat_death.png", "death", 3, False, 6.0,  False),
			("enemy_bat_corpse.png",   "corpse",   1, False, 1.0, False),
			("enemy_bat_skeleton.png", "skeleton", 1, False, 1.0, False),
		],
	},
	"boss": {
		"src": "assets/concept/bosses",
		"dst": "assets/sprites/bosses/first_tainted",
		"json": "first_tainted_poses.json",
		"anchor": "foot",
		"strips": [
			("first_tainted_dormant.png","dormant",2, False, 2.0,  False),
			("first_tainted_rise.png",   "rise",   4, False, 3.5,  False),
			("first_tainted_enrage.png", "enrage", 2, False, 4.0,  False),
			("first_tainted_roar.png",   "roar",   2, False, 4.0,  False),
			("first_tainted_idle.png",   "idle",   2, False, 3.0,  False),
			("first_tainted_walk.png",   "walk",   4, False, 7.0,  True),
			("first_tainted_windup.png", "windup", 2, False, 1.0,  False),
			("first_tainted_slam.png",   "slam",   3, False, 12.0, False),
			("first_tainted_lunge.png",  "lunge",  3, False, 10.0, False),
			("GROUND POUND.png",         "pound",  4, False, 10.0, False),
			("first_tainted_death.png",  "death",  3, False, 6.0,  False),
		],
	},
}

def load_keyed(path):
	a = np.array(Image.open(path).convert("RGBA"))
	rgb = a[:, :, :3].astype(np.int32)
	bg = (rgb[:, :, 0] > WHITE) & (rgb[:, :, 1] > WHITE) & (rgb[:, :, 2] > WHITE)
	a[:, :, 3] = np.where(bg, 0, a[:, :, 3])
	return a

def content_cols(alpha):
	H = alpha.shape[0]
	return (alpha > 16).sum(axis=0) > max(3, int(0.004 * H))

def segment(alpha, n):
	W = alpha.shape[1]
	mask = content_cols(alpha)
	gap_min = max(3, int(0.012 * W))
	min_w = max(6, int(0.02 * W))
	runs = []
	x = 0
	while x < W:
		if mask[x]:
			x0 = x
			while x < W and mask[x]:
				x += 1
			if runs and x0 - runs[-1][1] < gap_min:
				runs[-1] = (runs[-1][0], x)
			else:
				runs.append((x0, x))
		else:
			x += 1
	runs = [r for r in runs if r[1] - r[0] >= min_w]
	if len(runs) == n:
		return runs, "gaps"
	xs = np.where(mask)[0]
	if len(xs) == 0:
		return [(0, W)], "empty"
	lo, hi = xs.min(), xs.max() + 1
	step = (hi - lo) / n
	return [(int(lo + i * step), int(lo + (i + 1) * step)) for i in range(n)], "equal"

def bbox(alpha):
	ys, xs = np.where(alpha > 16)
	if len(xs) == 0:
		return None
	return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1

def anchor_of(alpha, mode):
	h, w = alpha.shape
	if mode == "center":
		return round(w / 2.0, 1), round(h / 2.0, 1)
	band = max(1, int(h * 0.18))
	ys, xs = np.where(alpha[h - band:h, :] > 16)
	ax = float(xs.mean()) if len(xs) else w / 2.0
	return round(ax, 1), float(h)

def process_entity(name, cfg):
	src = os.path.join(ROOT, cfg["src"])
	dst = os.path.join(ROOT, cfg["dst"])
	os.makedirs(dst, exist_ok=True)
	poses = {}
	report = [f"[{name}] -> {cfg['dst']}"]
	tallest = 0.0
	for fname, key, n, flip, fps, loop in cfg["strips"]:
		p = os.path.join(src, fname)
		if not os.path.exists(p):
			report.append(f"   MISSING {fname}")
			continue
		a = load_keyed(p)
		runs, method = segment(a[:, :, 3], n)
		frames_raw = []
		if cfg["anchor"] == "foot":
			# Ground unit: ĐƯỜNG CHÂN CHUNG cho cả dải (không nảy dọc) + neo TÂM-X cố định
			# theo bề rộng ô (không giật ngang). Mượt hơn nhiều cho boss to.
			gbb = bbox(a[:, :, 3])
			gtop = gbb[1] if gbb else 0
			gbot = gbb[3] if gbb else a.shape[0]
			for (x0, x1) in runs:
				crop = a[gtop:gbot, x0:x1, :]
				if flip:
					crop = crop[:, ::-1, :]
				frames_raw.append(crop)
		else:
			# Bay (bat): cắt sát từng frame, neo tâm.
			for (x0, x1) in runs:
				seg = a[:, x0:x1, :]
				bb = bbox(seg[:, :, 3])
				if bb is None:
					continue
				crop = seg[bb[1]:bb[3], bb[0]:bb[2], :]
				if flip:
					crop = crop[:, ::-1, :]
				frames_raw.append(crop)
		# Pose nằm ngang (corpse/skeleton) — body LENGTH = width. Nếu normalize theo
		# HEIGHT, ảnh thành rất rộng → display khổng lồ. Phải normalize WIDTH ≈ height
		# khi đứng để cả 2 trạng thái cùng "kích cỡ nhân vật" trên màn hình.
		if key in ("corpse", "skeleton"):
			max_w = max((c.shape[1] for c in frames_raw), default=1)
			norm = TARGET_SRC / max_w
		else:
			max_h = max((c.shape[0] for c in frames_raw), default=1)
			norm = TARGET_SRC / max_h
		files = []
		for i, crop in enumerate(frames_raw):
			im = Image.fromarray(crop, "RGBA").resize(
				(max(1, round(crop.shape[1] * norm)), max(1, round(crop.shape[0] * norm))), Image.LANCZOS)
			arr = np.array(im)
			if cfg["anchor"] == "foot":
				ax, ay = round(arr.shape[1] / 2.0, 1), float(arr.shape[0])   # tâm-x, đáy
			else:
				ax, ay = anchor_of(arr[:, :, 3], cfg["anchor"])
			out = f"{key}_{i}.png"
			im.save(os.path.join(dst, out))
			files.append({"file": "res://%s/%s" % (cfg["dst"], out), "ax": ax, "ay": ay,
						  "h": float(arr.shape[0]), "w": float(arr.shape[1])})
			tallest = max(tallest, float(arr.shape[0]))
		poses[key] = {"fps": fps, "loop": loop, "frames": files}
		report.append(f"   {key:8s} {len(files)} frame ({method})")
	with open(os.path.join(dst, cfg["json"]), "w", encoding="utf-8") as f:
		json.dump({"poses": poses}, f, ensure_ascii=False, indent="\t")
	report.append("   keys: " + ", ".join(poses.keys()))
	return "\n".join(report)

def main():
	for name, cfg in ENTITIES.items():
		print(process_entity(name, cfg))
		print()

if __name__ == "__main__":
	main()
