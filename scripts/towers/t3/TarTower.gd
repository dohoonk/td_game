extends TowerBase
class_name TarTower

## Tier 3 Tar Tower - Sticky fire: slow + stacking burn (Lava + Mud fusion)

@export var tar_slow: float = 0.2  # 80% slow
@export var burn_stack_rate: int = 2
@export var tar_radius: float = 100.0

func _ready():
	tower_name = "Tar Tower"
	tier = TowerTier.TIER_3
	element = ElementType.FIRE
	max_level = 10
	fusion_unlock_level = 10  # No further fusion
	base_cost = 600
	base_damage = 45.0
	base_range = 220.0
	base_fire_rate = 1.2
	
	super._ready()

func _shoot_at_target(target: Node2D):
	if not target or not is_instance_valid(target):
		return
	
	# Tar pool attack
	_create_tar_pool(target.global_position)

func _create_tar_pool(center: Vector2):
	for enemy in enemies_in_range:
		if enemy and is_instance_valid(enemy):
			var distance = center.distance_to(enemy.global_position)
			if distance <= tar_radius:
				if enemy.has_method("take_damage"):
					enemy.take_damage(damage, ElementType.FIRE)
				# Apply heavy slow
				if "slow_multiplier" in enemy:
					enemy.slow_multiplier = min(enemy.slow_multiplier, tar_slow)
				# Stack burn
				if "burn_stacks" in enemy:
					enemy.burn_stacks += burn_stack_rate

func get_tower_type() -> String:
	return "Tar"

