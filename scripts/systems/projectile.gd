extends Area2D
class_name Projectile
## Đạn bay tầm xa (FR-1.2) — dao ném/bolt nỏ. Bay thẳng theo hướng, trúng quái đầu tiên
## thì gây sát thương + áp Huyết Nhiễm của vũ khí, rồi biến mất. Chạm tường cũng biến mất.

@onready var visual: Node2D = $Visual

var _vel := Vector2.ZERO
var _gravity := 0.0
var _damage := 9.0
var _corruption := 0.0
var _life := 1.1
var _source: Object = null

## dir: -1/1 hướng bay. data: WeaponData. source: ai ném. zone_scale: scale theo cảnh
## (chỉ ảnh hưởng VISUAL + HITBOX size, KHÔNG ảnh hưởng tốc độ world).
func setup(dir: int, data: WeaponData, source: Object, zone_scale: float = 1.0) -> void:
	var speed: float = data.projectile_speed if data else 400.0
	var init_y: float = data.projectile_initial_y if data else 0.0
	# Speed + gravity ở world-coord, KHÔNG scale theo zone (zone chỉ scale visual).
	_vel = Vector2(float(dir) * speed, init_y)
	_gravity = data.projectile_gravity if data else 0.0
	_damage = data.damage if data else 9.0
	_corruption = data.corruption_per_hit if data else 0.0
	_life = data.projectile_lifetime if data else 1.1
	_source = source
	# Nếu vũ khí có texture đạn riêng → tắt polygon mặc định, hiện sprite.
	if data and data.projectile_texture:
		for c in visual.get_children():
			c.visible = false
		var spr := Sprite2D.new()
		spr.texture = data.projectile_texture
		var target_w: float = data.projectile_display_width if data.projectile_display_width > 0.0 else 44.0
		var sw: float = (target_w * zone_scale) / float(spr.texture.get_width())
		spr.scale = Vector2(sw, sw)
		spr.centered = true
		visual.add_child(spr)
	# Hitbox theo weapon (knife 26x10, bolt 36x12). KHÔNG scale theo zone vì
	# spawn near walls in close zone → hitbox to → immediate `_on_body_entered` (wall) → queue_free.
	# Giữ world-fixed như sword attack hitbox (gameplay nhất quán mọi zone).
	if data and data.hitbox_size.length_squared() > 0.0:
		var coll_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
		if coll_shape:
			var new_shape := RectangleShape2D.new()
			new_shape.size = data.hitbox_size
			coll_shape.shape = new_shape
	# Visual quay theo vector vận tốc (mũi đạn luôn chỉ về phía đang bay).
	visual.rotation = _vel.angle()

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	if _gravity != 0.0:
		_vel.y += _gravity * delta
	global_position += _vel * delta
	# Cập nhật rotation theo vận tốc — đạn nghiêng dần xuống khi rơi (arc tự nhiên).
	if _gravity != 0.0 and _vel.length_squared() > 1.0:
		visual.rotation = _vel.angle()

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("enemy") and body.has_method("take_hit"):
		body.take_hit(_damage, signi(int(_vel.x)), _source)
		if not is_zero_approx(_corruption):
			CorruptionManager.set_value(CorruptionManager.get_value() + _corruption)
		queue_free()
	elif not body.is_in_group("player"):
		queue_free()                 # chạm tường/đất → biến mất
