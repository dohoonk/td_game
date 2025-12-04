extends TowerBase
class_name MagmaBurstTower

## Tier 3 Magma Burst Tower - Massive explosions + heavy DoT (Steam + Lava fusion)

@export var explosion_radius: float = 120.0
@export var burn_damage_multiplier: float = 2.0
@export var explosion_damage_multiplier: float = 1.5

func _ready():
	tower_name = "Magma Burst Tower"
	tier = TowerTier.TIER_3
	element = ElementType.FIRE
	max_level = 10
	fusion_unlock_level = 10
	base_cost = 650
	base_damage = 55.0
	base_range = 240.0
	base_fire_rate = 0.5
	
	super._ready()

func _shoot_at_target(target: Node2D):
	if not target or not is_instance_valid(target):
		return
	
	# Massive explosion
	_create_magma_explosion(target.global_position)

func _create_magma_explosion(center: Vector2):
	for enemy in enemies_in_range:
		if enemy and is_instance_valid(enemy):
			var distance = center.distance_to(enemy.global_position)
			if distance <= explosion_radius:
				if enemy.has_method("take_damage"):
					# Explosion damage with falloff
					var falloff = 1.0 - (distance / explosion_radius) * 0.6
					var total_damage = damage * explosion_damage_multiplier * falloff
					enemy.take_damage(total_damage, ElementType.FIRE)
				# Heavy burn
				if "burn_stacks" in enemy:
					enemy.burn_stacks += int(5 * burn_damage_multiplier)

func get_tower_type() -> String:
	return "MagmaBurst"

