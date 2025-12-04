extends Area2D
class_name ProjectileBase

## Base class for all projectiles

@export var speed: float = 300.0
@export var damage: float = 10.0
@export var element: TowerBase.ElementType = TowerBase.ElementType.FIRE

var target: Node2D = null
var has_hit: bool = false

func setup(target_node: Node2D, dmg: float, elem: TowerBase.ElementType, splash_radius: float = 0.0):
	target = target_node
	damage = dmg
	element = elem

func _ready():
	# Set up collision
	var collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 5.0
	collision.shape = circle
	add_child(collision)
	
	# Connect signals
	body_entered.connect(_on_body_entered)

func _process(delta):
	if has_hit:
		return
	
	if not target or not is_instance_valid(target):
		queue_free()
		return
	
	# Move towards target
	var direction = (target.global_position - global_position).normalized()
	global_position += direction * speed * delta
	
	# Check if reached target
	if global_position.distance_to(target.global_position) < 10.0:
		_hit_target(target)

func _on_body_entered(body: Node2D):
	if body == target and not has_hit:
		_hit_target(body)

func _hit_target(hit_target: Node2D):
	if has_hit:
		return
	
	has_hit = true
	
	# Apply damage
	if hit_target.has_method("take_damage"):
		hit_target.take_damage(damage, element)
	
	# Spawn hit effect
	_spawn_hit_effect()
	
	queue_free()

func _spawn_hit_effect():
	# Override in child classes for specific effects
	pass
