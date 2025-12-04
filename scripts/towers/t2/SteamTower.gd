extends TowerBase
class_name SteamTower

## Tier 2 Steam Tower - AoE slow + heat DoT (Fire + Water fusion)

@export var slow_aoe_radius: float = 80.0
@export var heat_dot: float = 8.0
@export var slow_amount: float = 0.4

func _ready():
	tower_name = "Steam Tower"
	tier = TowerTier.TIER_2
	element = ElementType.FIRE  # Primary element
	max_level = 6
	fusion_unlock_level = 6
	base_cost = 250
	base_damage = 25.0
	base_range = 250.0
	base_fire_rate = 1.5
	
	super._ready()

func _shoot_at_target(target: Node2D):
	if not target or not is_instance_valid(target):
		return
	
	# Steam cloud AoE attack
	_create_steam_cloud(target.global_position)

func _create_steam_cloud(center: Vector2):
	# Apply damage and slow to all enemies in AoE
	for enemy in enemies_in_range:
		if enemy and is_instance_valid(enemy):
			var distance = center.distance_to(enemy.global_position)
			if distance <= slow_aoe_radius:
				if enemy.has_method("take_damage"):
					enemy.take_damage(damage, ElementType.FIRE)
				# Apply slow
				if enemy.has_property("slow_multiplier"):
					enemy.slow_multiplier = min(enemy.slow_multiplier, slow_amount)

func get_tower_type() -> String:
	return "Steam"

