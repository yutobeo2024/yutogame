# Crimson Veil (*Màn Huyết*)

2D Gothic action-platformer / Soulslike-Metroidvania, làm bằng **Godot 4.x (GDScript)**.
Combat mượt kiểu Dead Cells nhưng **giữ tiến trình khi chết** (checkpoint kiểu Blasphemous), với chỉ số **Huyết Nhiễm** quyết định 1 trong 3 kết thúc.

> Tài liệu: [GDD](docs/GDD.md) · [PRD](prd.md) · [Task](task.md) · [Hướng dẫn cho Claude](CLAUDE.md)

## Quyết định đã chốt (bản dựng đầu)

| Hạng mục | Lựa chọn |
|---|---|
| Engine / ngôn ngữ | Godot 4.x · GDScript |
| Độ phân giải nội bộ | 640×360 (16:9, scale lên 1280×720) |
| Phong cách art | Pixel HD (đang dùng placeholder hình khối) |
| Tài nguyên khi chết | Phương án A (giữ Ichor, chết chỉ tốn thời gian đi lại) |

## Chạy thử

1. Cài [Godot 4.x](https://godotengine.org/download) (bản standard, không cần .NET vì dùng GDScript).
2. Mở Godot → *Import* → trỏ tới `project.godot` trong thư mục này.
3. Nhấn **F5** (Run). Scene chính là sân tập combat `scenes/levels/test_arena.tscn`.

## Điều khiển (sân tập)

| Hành động | Phím |
|---|---|
| Di chuyển | A / D hoặc ← / → |
| Nhảy (2 tầng) | Space |
| Đánh (combo) | J hoặc chuột trái |
| Lướt máu (dash) | L hoặc Shift |
| Lăn né (i-frame) | K hoặc Ctrl |
| Hút sinh lực | F |

> Dùng năng lực ma cà rồng (dash/hút sinh lực) làm **tăng Huyết Nhiễm**; đánh thường không đổi.

## Cấu trúc thư mục

Theo GDD §12.3 — `scenes/`, `scripts/` (gồm `autoload/`), `resources/` (.tres), `assets/`, `localization/`, `docs/`.

## Trạng thái

Tiền sản xuất → đang dựng **prototype combat** (GĐ 1 trong [task.md](task.md)). Mục tiêu giai đoạn này: combat *có cảm giác sướng*.
