extends TowerBase
class_name EarthTower

## Tier 1 Earth Tower - Impact, armor break, stun chance

@export var stun_chance: float = 0.15  # 15% stun chance
@export var armor_break_amount: float = 0.2  # 20% armor reduction

var projectile_scene: PackedScene

func _ready():
	tower_name = "Earth Tower"
	tier = TowerTier.TIER_1
	element = ElementType.EARTH
	max_level = 3
	fusion_unlock_level = 3
	base_cost = 120
	base_damage = 18.0
	base_range = 180.0
	base_fire_rate = 0.8
	stun_chance = 0.15
	
	# Try to load projectile scene
	projectile_scene = load("res://scenes/projectiles/EarthProjectile.tscn")
	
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
		# Direct damage
		if target.has_method("take_damage"):
			target.take_damage(damage, element)
			# Apply stun chance
			if randf() < stun_chance:
				if target.has_method("apply_stun"):
					target.apply_stun(0.5)

func get_tower_type() -> String:
	return "Earth"
