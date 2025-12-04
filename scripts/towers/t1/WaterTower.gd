extends TowerBase
class_name WaterTower

## Tier 1 Water Tower - Slow & Splash

@export var slow_amount: float = 0.5  # 50% slow
@export var splash_radius: float = 50.0

var projectile_scene: PackedScene

func _ready():
	tower_name = "Water Tower"
	tier = TowerTier.TIER_1
	element = ElementType.WATER
	max_level = 3
	fusion_unlock_level = 3
	base_cost = 100
	base_damage = 12.0
	base_range = 220.0
	base_fire_rate = 1.2
	slow_amount = 0.5
	
	# Try to load projectile scene
	projectile_scene = load("res://scenes/projectiles/WaterProjectile.tscn")
	
	super._ready()

func _shoot_at_target(target: Node2D):
	if not target or not is_instance_valid(target):
		return
	
	# Create projectile
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		if projectile:
			projectile.global_position = global_position
			projectile.setup(target, damage, element, splash_radius)
			get_tree().current_scene.add_child(projectile)
	else:
		# Direct damage with slow
		if target.has_method("take_damage"):
			target.take_damage(damage, element)

func get_tower_type() -> String:
	return "Water"
