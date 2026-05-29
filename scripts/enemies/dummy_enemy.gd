extends CharacterBody2D
class_name DummyEnemy
## Quái tập bắn (prototype) — nhận sát thương, hất lùi, rơi Ichor, có "đòn kết liễu"
## khi HP thấp (FR-1.5). Hồi lại sau ít giây để test combat liên tục (quái thường
## respawn kiểu Souls — FR-4.2).

@export var data: EnemyData
@export var respawn_delay: float = 3.0
@export var gravity: float = 1100.0

@onready var body: Polygon2D = $Body
@onready var health_bar: ProgressBar = $HealthBar
@onready var hit_flash: Timer = $HitFlash

var _health: float = 0.0
var _dead := false
var _spawn_pos := Vector2.ZERO

func _ready() -> void:
	add_to_group("enemy")
	_spawn_pos = global_position
	_reset()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 600.0)
	velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
	move_and_slide()

## Gọi bởi đòn đánh của player (player.gd → _process_attack_hits / _do_lifesteal).
func take_hit(damage: float, from_dir: int = 0, _source: Object = null) -> void:
	if _dead:
		return
	var max_hp := data.max_health if data else 60.0
	var was_executable := _is_executable()
	_health = maxf(0.0, _health - damage)
	_update_bar(max_hp)
	_spawn_damage_number(damage)
	velocity.x = from_dir * 120.0
	velocity.y = -80.0
	_flash()

	if _health <= 0.0:
		var bonus := was_executable
		_die(bonus)

func _is_executable() -> bool:
	if data == null:
		return false
	return _health <= data.max_health * data.execute_health_ratio

func _die(execute_bonus: bool) -> void:
	_dead = true
	# Rơi Ichor (Phương án A — tiền tệ tích lũy bền vững).
	if data:
		var drop := data.ichor_drop + (data.execute_ichor_bonus if execute_bonus else 0)
		SaveManager.current["ichor"] = int(SaveManager.current.get("ichor", 0)) + drop
		# Giết NPC làm tăng Huyết Nhiễm (FR-3.2).
		if data.is_npc and data.corruption_on_kill > 0.0:
			CorruptionManager.add(data.corruption_on_kill)
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	if respawn_delay > 0.0:
		await get_tree().create_timer(respawn_delay).timeout
		_respawn()

func _respawn() -> void:
	global_position = _spawn_pos
	$CollisionShape2D.set_deferred("disabled", false)
	visible = true
	_reset()

func _reset() -> void:
	_dead = false
	_health = data.max_health if data else 60.0
	_update_bar(data.max_health if data else 60.0)

func _update_bar(max_hp: float) -> void:
	health_bar.max_value = max_hp
	health_bar.value = _health
	health_bar.visible = _health < max_hp and _health > 0.0

func _flash() -> void:
	body.modulate = Color(2.0, 1.6, 1.6)
	hit_flash.start()

func _on_hit_flash_timeout() -> void:
	body.modulate = Color.WHITE

func _spawn_damage_number(amount: float) -> void:
	var lbl := Label.new()
	lbl.text = str(int(round(amount)))
	lbl.modulate = Color(1, 0.85, 0.85)
	lbl.position = Vector2(-6, -40)
	lbl.z_index = 50
	add_child(lbl)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", -64.0, 0.5)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.5)
	tw.chain().tween_callback(lbl.queue_free)
