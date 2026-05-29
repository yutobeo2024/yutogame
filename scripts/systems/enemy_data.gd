extends Resource
class_name EnemyData
## Chỉ số một loại quái, định nghĩa bằng file .tres (PRD NFR-3 — data-driven).
## Thêm quái mới = tạo .tres mới.

@export var id: StringName = &""
@export var display_key: String = ""        ## key localization (FR-7.4)

@export_group("Stats")
@export var max_health: float = 30.0
@export var contact_damage: float = 8.0
@export var move_speed: float = 40.0

@export_group("Rewards")
@export var ichor_drop: int = 5             ## tiền tệ rơi khi chết (FR-5.1)
## Phần thưởng "đòn kết liễu" khi quái HP thấp (FR-1.5).
@export var execute_health_ratio: float = 0.2
@export var execute_ichor_bonus: int = 3

@export_group("Tainted Blood")
@export var is_npc: bool = false            ## giết NPC làm tăng Huyết Nhiễm (FR-3.2)
@export var corruption_on_kill: float = 0.0
