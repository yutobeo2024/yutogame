# -*- coding: utf-8 -*-
"""Ghép môi trường Ải 1: parallax (resize) + sanctuary + 6 prop (tách nền trắng + cắt).
Chạy: python tools/process_env_sprites.py
"""
import os
import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC = os.path.join(ROOT, "assets/concept/environment")
DST = os.path.join(ROOT, "assets/sprites/environment")
WHITE = 246
VIEW_H = 360

def key_white(path):
	a = np.array(Image.open(path).convert("RGBA"))
	rgb = a[:, :, :3].astype(np.int32)
	bg = (rgb[:, :, 0] > WHITE) & (rgb[:, :, 1] > WHITE) & (rgb[:, :, 2] > WHITE)
	a[:, :, 3] = np.where(bg, 0, a[:, :, 3])
	return a

def key_black(path):
	a = np.array(Image.open(path).convert("RGBA"))
	rgb = a[:, :, :3].astype(np.int32)
	bg = (rgb[:, :, 0] < 30) & (rgb[:, :, 1] < 30) & (rgb[:, :, 2] < 30)
	a[:, :, 3] = np.where(bg, 0, a[:, :, 3])
	return a

def do_vfx():
	"""Cắt 4 hiệu ứng kỹ năng: bolt, blood burst (4f), bat swarm (4f), grapple hook + chain."""
	vfx_dst = os.path.join(ROOT, "assets/sprites/vfx")
	os.makedirs(vfx_dst, exist_ok=True)
	src = os.path.join(ROOT, "assets/concept/vfx")
	out = []
	# Bolt — 1 frame
	a = key_white(os.path.join(src, "vfx_bolt.png"))
	bb = bbox(a[:, :, 3])
	c = a[bb[1]:bb[3], bb[0]:bb[2], :]
	Image.fromarray(c, "RGBA").save(os.path.join(vfx_dst, "bolt.png"))
	out.append(f"   bolt.png {c.shape[1]}x{c.shape[0]}")
	# Burst — 4 frame, segment cột
	a = key_white(os.path.join(src, "vfx_blood_burst.png"))
	for i, (x0, x1) in enumerate(seg_cols(a[:, :, 3], 4)[:4]):
		seg = a[:, x0:x1, :]
		b2 = bbox(seg[:, :, 3])
		c2 = seg[b2[1]:b2[3], b2[0]:b2[2], :]
		Image.fromarray(c2, "RGBA").save(os.path.join(vfx_dst, f"burst_{i}.png"))
	out.append("   burst_0..3 x4")
	# Bat swarm — 4 frame
	a = key_white(os.path.join(src, "vfx_bat_swarm.png"))
	for i, (x0, x1) in enumerate(seg_cols(a[:, :, 3], 4)[:4]):
		seg = a[:, x0:x1, :]
		b2 = bbox(seg[:, :, 3])
		c2 = seg[b2[1]:b2[3], b2[0]:b2[2], :]
		Image.fromarray(c2, "RGBA").save(os.path.join(vfx_dst, f"swarm_{i}.png"))
	out.append("   swarm_0..3 x4")
	# Grapple — 2 vật: hook + chain segment
	a = key_white(os.path.join(src, "vfx_grapple_hook.png"))
	runs = seg_cols(a[:, :, 3], 2)
	names = ["grapple_hook.png", "grapple_chain.png"]
	for i, (x0, x1) in enumerate(runs[:2]):
		seg = a[:, x0:x1, :]
		b2 = bbox(seg[:, :, 3])
		c2 = seg[b2[1]:b2[3], b2[0]:b2[2], :]
		Image.fromarray(c2, "RGBA").save(os.path.join(vfx_dst, names[i]))
	out.append(f"   grapple hook+chain ({len(runs)} segs)")
	# Cực kỹ Bình Minh — 4 frame hào quang vàng (nền trắng).
	p = os.path.join(src, "vfx_ult_dawn_aura.png")
	if os.path.exists(p):
		_save_n_frames(p, 4, vfx_dst, "dawn_aura", out)
	# Cực kỹ Ngai Huyết — 4 frame cột máu-cánh dơi (nền trắng).
	p = os.path.join(src, "vfx_ult_crimson_wings.png")
	if os.path.exists(p):
		_save_n_frames(p, 4, vfx_dst, "crimson_wings", out)
	# Hit splash — 4 frame tia máu spawn khi sabre chạm quái.
	p = os.path.join(src, "vfx_hit_splash.png")
	if os.path.exists(p):
		_save_n_frames(p, 4, vfx_dst, "hit_splash", out)
	return out

def _save_n_frames(path, n, dst, prefix, out):
	"""Cắt ảnh thành ĐÚNG n frame: thử gap-based trước, không thì chia đều."""
	a = key_white(path)
	runs = seg_cols(a[:, :, 3], n)
	if len(runs) != n:
		# Particles trải qua gap → fallback chia đều theo bbox tổng.
		full_bb = bbox(a[:, :, 3])
		if full_bb is None:
			out.append(f"   {prefix}: EMPTY")
			return
		lo, hi = full_bb[0], full_bb[2]
		step = (hi - lo) / float(n)
		runs = [(int(lo + i * step), int(lo + (i + 1) * step)) for i in range(n)]
	for i, (x0, x1) in enumerate(runs[:n]):
		seg = a[:, x0:x1, :]
		b2 = bbox(seg[:, :, 3])
		if b2 is None:
			continue
		c2 = seg[b2[1]:b2[3], b2[0]:b2[2], :]
		Image.fromarray(c2, "RGBA").save(os.path.join(dst, f"{prefix}_{i}.png"))
	out.append(f"   {prefix}_0..{n-1} x{n}")

def do_boss_extras():
	out = []
	# Cổng đá (nền đen)
	a = key_black(os.path.join(SRC, "env_boss_gate.png"))
	bb = bbox(a[:, :, 3])
	crop = a[bb[1]:bb[3], bb[0]:bb[2], :]
	Image.fromarray(crop, "RGBA").save(os.path.join(DST, "boss_gate.png"))
	out.append(f"   boss_gate.png {crop.shape[1]}x{crop.shape[0]}")
	# Đuốc (nền trắng, 4 frame)
	a = key_white(os.path.join(SRC, "env_torch.png"))
	runs = seg_cols(a[:, :, 3], 4)
	for i, (x0, x1) in enumerate(runs[:4]):
		seg = a[:, x0:x1, :]
		b2 = bbox(seg[:, :, 3])
		c2 = seg[b2[1]:b2[3], b2[0]:b2[2], :]
		Image.fromarray(c2, "RGBA").save(os.path.join(DST, f"torch_{i}.png"))
	out.append(f"   torch x{min(4, len(runs))}")
	return out

def bbox(alpha):
	ys, xs = np.where(alpha > 16)
	if len(xs) == 0:
		return None
	return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1

def seg_cols(alpha, n):
	H, W = alpha.shape
	mask = (alpha > 16).sum(axis=0) > max(3, int(0.004 * H))
	gap = max(4, int(0.01 * W))
	runs = []
	x = 0
	while x < W:
		if mask[x]:
			x0 = x
			while x < W and mask[x]:
				x += 1
			if runs and x0 - runs[-1][1] < gap:
				runs[-1] = (runs[-1][0], x)
			else:
				runs.append((x0, x))
		else:
			x += 1
	runs = [r for r in runs if r[1] - r[0] >= max(8, int(0.02 * W))]
	return runs

def do_parallax():
	out = []
	for src, dst in [("env_parallax_far.png", "bg_far_hd.png"),
					 ("env_parallax_mid.png", "bg_mid_hd.png"),
					 ("env_parallax_near.png", "bg_near_hd.png")]:
		im = Image.open(os.path.join(SRC, src)).convert("RGBA")
		scl = VIEW_H / im.height
		im = im.resize((max(1, round(im.width * scl)), VIEW_H), Image.LANCZOS)
		im.save(os.path.join(DST, dst))
		out.append(f"   {dst} {im.size}")
	return out

def do_sanctuary():
	a = key_white(os.path.join(SRC, "env_sanctuary.png"))
	bb = bbox(a[:, :, 3])
	crop = a[bb[1]:bb[3], bb[0]:bb[2], :]
	Image.fromarray(crop, "RGBA").save(os.path.join(DST, "sanctuary_cut.png"))
	return [f"   sanctuary_cut.png {crop.shape[1]}x{crop.shape[0]}"]

def do_props():
	# thứ tự trái→phải trong sheet
	names = ["prop_deadtree_cut.png", "prop_gravestone_cut.png", "prop_fence_cut.png",
			 "prop_lantern_cut.png", "prop_well_cut.png", "prop_barrel_cut.png"]
	a = key_white(os.path.join(SRC, "env_props.png"))
	alpha = a[:, :, 3]
	H, W = alpha.shape
	# Cột là "VẬT" chỉ khi có nhiều pixel theo chiều dọc (>14% H) → bỏ qua bóng đổ mỏng
	# nối liền các prop, nhờ đó tách đúng theo khe trắng.
	col = (alpha > 16).sum(axis=0)
	solid = col > (0.07 * H)               # thân vật cao > bóng đổ mỏng
	gap = max(4, int(0.008 * W))
	runs = []
	x = 0
	while x < W:
		if solid[x]:
			x0 = x
			while x < W and solid[x]:
				x += 1
			if runs and x0 - runs[-1][1] < gap:
				runs[-1] = (runs[-1][0], x)
			else:
				runs.append((x0, x))
		else:
			x += 1
	runs = [r for r in runs if r[1] - r[0] >= max(10, int(0.02 * W))]
	out = [f"   props: {len(runs)} runs (expect {len(names)})"]
	for i, (x0, x1) in enumerate(runs[:len(names)]):
		# nới mỗi bên để không xén bóng/cạnh
		pad = int((x1 - x0) * 0.05)
		seg = a[:, max(0, x0 - pad):min(W, x1 + pad), :]
		bb = bbox(seg[:, :, 3])
		if bb is None:
			continue
		crop = seg[bb[1]:bb[3], bb[0]:bb[2], :]
		Image.fromarray(crop, "RGBA").save(os.path.join(DST, names[i]))
		out.append(f"      {names[i]} {crop.shape[1]}x{crop.shape[0]}")
	return out

def do_zones():
	out = []
	for src, dst in [("env_bg_house.png", "bg_house.png"), ("env_bg_street.png", "bg_street.png"),
					 ("env_bg_graveyard.png", "bg_graveyard.png"), ("env_bg_square.png", "bg_square.png")]:
		im = Image.open(os.path.join(SRC, src)).convert("RGBA")
		scl = VIEW_H / im.height
		im = im.resize((max(1, round(im.width * scl)), VIEW_H), Image.LANCZOS)
		im.save(os.path.join(DST, dst))
		out.append(f"   {dst} {im.size}")
	# cửa nhà
	a = key_white(os.path.join(SRC, "env_door.png"))
	bb = bbox(a[:, :, 3])
	crop = a[bb[1]:bb[3], bb[0]:bb[2], :]
	Image.fromarray(crop, "RGBA").save(os.path.join(DST, "door_cut.png"))
	out.append(f"   door_cut.png {crop.shape[1]}x{crop.shape[0]}")
	# dải đất liền mạch — cắt bỏ 2 đầu thon để lát đỡ hụt
	a = key_white(os.path.join(SRC, "env_ground_strip.png"))
	bb = bbox(a[:, :, 3])
	crop = a[bb[1]:bb[3], bb[0]:bb[2], :]
	w = crop.shape[1]
	trim = int(w * 0.18)
	crop = crop[:, trim:w - trim, :]
	Image.fromarray(crop, "RGBA").save(os.path.join(DST, "ground_strip.png"))
	out.append(f"   ground_strip.png {crop.shape[1]}x{crop.shape[0]}")
	return out

def main():
	os.makedirs(DST, exist_ok=True)
	print("[sanctuary]")
	print("\n".join(do_sanctuary()))
	print("[props]")
	print("\n".join(do_props()))
	print("[zones]")
	print("\n".join(do_zones()))
	print("[boss extras]")
	print("\n".join(do_boss_extras()))
	print("[vfx]")
	print("\n".join(do_vfx()))

if __name__ == "__main__":
	main()
