extends TowerBase
class_name LavaTower

## Tier 2 Lava Tower - Burst AoE + burn (Fire + Earth fusion)

@export var burst_radius: float = 60.0
@export var burn_stacks: int = 3

func _ready():
	tower_name = "Lava Tower"
	tier = TowerTier.TIER_2
	element = ElementType.FIRE  # Primary element
	max_level = 6
	fusion_unlock_level = 6
	base_cost = 280
	base_damage = 35.0
	base_range = 180.0
	base_fire_rate = 0.7
	
	super._ready()

func _shoot_at_target(target: Node2D):
	if not target or not is_instance_valid(target):
		return
	
	# Lava burst AoE
	_create_lava_burst(target.global_position)

func _create_lava_burst(center: Vector2):
	# Apply burst damage to all enemies in range
	for enemy in enemies_in_range:
		if enemy and is_instance_valid(enemy):
			var distance = center.distance_to(enemy.global_position)
			if distance <= burst_radius:
				if enemy.has_method("take_damage"):
					# Full damage at center, reduced at edges
					var damage_mult = 1.0 - (distance / burst_radius) * 0.5
					enemy.take_damage(damage * damage_mult, ElementType.FIRE)
				# Apply burn stacks
				if "burn_stacks" in enemy:
					enemy.burn_stacks += burn_stacks

func get_tower_type() -> String:
	return "Lava"

