# Quy ước đặt tên ảnh từ AI (Crimson Veil)

`assets/concept/` = **ảnh thô từ Gemini/AI** (chưa cắt nền, chưa tách frame).
Sau khi cắt/tách nền xong, sprite dùng-trong-game mới chuyển sang `assets/sprites/...`.

## Quy tắc tên file
- chữ thường, ngăn bằng `_`, KHÔNG dấu tiếng Việt, KHÔNG khoảng trắng.
- mẫu: `<đối tượng>_<nội dung>[_<biến thể/khung>].png`

## Bỏ ảnh vào đâu + đặt tên gì

| Loại ảnh | Thư mục | Ví dụ tên file |
|---|---|---|
| Nhân vật chính | `assets/concept/player/` | `player_design_sheet.png`, `player_idle.png`, `player_run_0.png`, `player_attack1_0.png`, `player_parry.png` |
| Quái thường | `assets/concept/enemies/` | `villager_walk_0.png`, `bat_fly_0.png`, `hound_run_0.png` |
| Boss | `assets/concept/bosses/` | `first_tainted_idle.png`, `first_tainted_slam.png`, `wolf_pounce.png`, `dracula_phase2.png` |
| Vũ khí (icon) | `assets/concept/weapons/` | `sabre_icon.png`, `whip_icon.png`, `crossbow_icon.png` |
| Hiệu ứng VFX | `assets/concept/vfx/` | `slash_arc.png`, `hit_spark.png`, `corruption_overlay.png` |
| Môi trường (tile/nền/prop/moodboard) | `assets/concept/environment/` | `tileset_village.png`, `parallax_far.png`, `prop_deadtree.png`, `moodboard_stage2.png` |
| UI / logo / title / ending | `assets/concept/ui/` | `hud_frame.png`, `boss_bar.png`, `logo.png`, `title_screen.png`, `ending_dawn.png` |

## Mẹo
- Nhiều phiên bản cùng một thứ → thêm `_v1`, `_v2`: `player_design_sheet_v2.png`.
- Chuỗi khung hoạt ảnh → đánh số từ 0: `player_run_0.png … player_run_7.png`.
- Khi bạn báo "đã bỏ ảnh vào concept/player", mình sẽ tìm theo đúng tên trên và xử lý (cắt nền, tách frame, tạo poses.json, gắn vào scene).
