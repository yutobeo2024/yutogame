extends Node
## SaveManager — đọc/ghi file lưu (PRD FR-4.4–4.6).
##
## Một save ghi: vị trí, máu/tài nguyên, Huyết Nhiễm, cờ cốt truyện, nhật ký đã nhặt,
## đường tắt/Sanctuary đã mở, cây kỹ năng. Lưu dạng JSON trong user://.
## 3 slot thủ công (1..3) + slot 0 dành cho auto-save.
##
## Prototype giữ tối giản; mở rộng dần khi có nội dung thật.

signal saved(slot: int)
signal loaded(slot: int)

const SAVE_DIR := "user://saves"
const AUTOSAVE_SLOT := 0
const MANUAL_SLOTS := 3

## Trạng thái đang chơi — nguồn sự thật chạy trong RAM. GameManager cập nhật vào đây.
var current := _default_data()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func _default_data() -> Dictionary:
	return {
		"version": 1,
		"player_position": {"x": 0.0, "y": 0.0},
		"current_level": "",
		"last_sanctuary": "",          # id Sanctuary respawn gần nhất
		"health": 100.0,
		"max_health": 100.0,
		"ichor": 0,                    # tiền tệ — Phương án A: giữ khi chết
		"corruption": 0.0,             # mức Huyết Nhiễm
		"story_flags": {},             # cờ cốt truyện
		"journals": [],                # id trang nhật ký đã nhặt
		"unlocked_shortcuts": [],
		"unlocked_sanctuaries": [],
		"skill_tree": {},
		"playtime_sec": 0.0,
	}

func _slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]

## Đồng bộ Huyết Nhiễm hiện tại vào `current` trước khi ghi.
func _sync_runtime_state() -> void:
	current["corruption"] = CorruptionManager.get_value()

## Ghi `current` ra file một slot.
func save_game(slot: int) -> bool:
	_sync_runtime_state()
	var f := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if f == null:
		push_error("SaveManager: không mở được file để ghi slot %d" % slot)
		return false
	f.store_string(JSON.stringify(current, "\t"))
	f.close()
	saved.emit(slot)
	return true

## Auto-save (tại Sanctuary + checkpoint trước boss).
func autosave() -> bool:
	return save_game(AUTOSAVE_SLOT)

## Nạp một slot vào `current` và áp các giá trị runtime (vd Huyết Nhiễm).
func load_game(slot: int) -> bool:
	if not has_save(slot):
		return false
	var f := FileAccess.open(_slot_path(slot), FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("SaveManager: slot %d hỏng" % slot)
		return false
	# Hợp nhất lên mặc định để an toàn khi thêm trường mới sau này.
	current = _default_data()
	current.merge(parsed, true)
	CorruptionManager.set_value(float(current.get("corruption", 0.0)))
	loaded.emit(slot)
	return true

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot))

func delete_save(slot: int) -> void:
	if has_save(slot):
		DirAccess.remove_absolute(_slot_path(slot))

## Bắt đầu game mới — xóa trạng thái runtime.
func new_game() -> void:
	current = _default_data()
	CorruptionManager.set_value(0.0)
