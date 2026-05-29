extends Resource
class_name WeaponData
## Dữ liệu một vũ khí, định nghĩa bằng file .tres (PRD NFR-3 — data-driven).
## Thêm vũ khí mới = tạo .tres mới, không sửa code lõi.

## Nhóm vũ khí (PRD FR-1.1 / FR-1.2).
enum Category {
	BLADE,      ## kiếm/dao — nhanh, cân bằng
	WHIP,       ## roi — tầm xa
	HEAVY,      ## búa/rìu — chậm, sát thương cao
	RANGED,     ## nỏ, dao ném
	HOLY,       ## nước thánh — giảm Huyết Nhiễm
}

@export var id: StringName = &""
@export var display_key: String = ""      ## key localization, KHÔNG hard-code chữ (FR-7.4)
@export var category: Category = Category.BLADE

@export_group("Combat")
@export var damage: float = 10.0
@export var attack_duration: float = 0.35  ## thời lượng một đòn (giây)
@export var combo_count: int = 3            ## số đòn trong chuỗi combo
@export var combo_window: float = 0.45      ## thời gian được phép nối đòn kế
@export var knockback: float = 120.0
@export var hitbox_size: Vector2 = Vector2(28, 20)
@export var hitbox_offset: Vector2 = Vector2(20, 0)

@export_group("Ranged")
@export var projectile_speed: float = 360.0   ## tốc độ đạn (px/s) — chỉ dùng cho RANGED/HOLY
@export var projectile_lifetime: float = 1.2  ## giây trước khi đạn tự biến mất
@export var ranged_cooldown: float = 0.45     ## giãn cách giữa hai lần ném
@export var projectile_texture: Texture2D     ## texture riêng cho viên đạn (tuỳ chọn)
## Gravity áp lên đạn (px/s²). 0 = bay thẳng (default). Dao ném ~350, bolt nỏ ~60.
@export var projectile_gravity: float = 0.0
## Vận tốc Y khởi điểm (px/s). Âm = bay chếch lên (offset cho gravity arc).
@export var projectile_initial_y: float = 0.0
## Scale hiển thị sprite. Pixel target trên màn hình ~32px width cho dao, 44 cho bolt.
@export var projectile_display_width: float = 32.0

@export_group("Tainted Blood")
## > 0: dùng vũ khí làm TĂNG Huyết Nhiễm (vũ khí ma cà rồng)
## < 0: làm GIẢM (vũ khí/đạo cụ con người, nước thánh — FR-1.2)
@export var corruption_per_hit: float = 0.0
