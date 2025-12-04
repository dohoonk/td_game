extends TowerBase
class_name FireTower

## Tier 1 Fire Tower - Burn DPS

@export var burn_damage_per_second: float = 5.0
@export var burn_duration: float = 3.0

var projectile_scene: PackedScene

func _ready():
	tower_name = "Fire Tower"
	tier = TowerTier.TIER_1
	element = ElementType.FIRE
	max_level = 3
	fusion_unlock_level = 3
	base_cost = 100
	base_damage = 15.0
	base_range = 200.0
	base_fire_rate = 1.0
	
	# Try to load projectile scene
	projectile_scene = load("res://scenes/projectiles/FireProjectile.tscn")
	
	super._ready()

func _shoot_at_target(target: Node2D):
	if not target or not is_instance_valid(target):
		return
	
	# Create projectile
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		if projectile:
			projectile.global_position = global_position
			projectile.setup(target, damage, element)
			get_tree().current_scene.add_child(projectile)
	else:
		# Direct damage if no projectile scene
		if target.has_method("take_damage"):
			target.take_damage(damage, element)

func get_tower_type() -> String:
	return "Fire"
