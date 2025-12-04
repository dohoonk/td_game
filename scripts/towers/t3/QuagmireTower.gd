extends TowerBase
class_name QuagmireTower

## Tier 3 Quagmire Tower - Extreme CC: roots + massive slow aura (Mud + Steam fusion)

@export var aura_radius: float = 150.0
@export var aura_slow: float = 0.15  # 85% slow
@export var root_chance: float = 0.25
@export var root_duration: float = 2.0

func _ready():
	tower_name = "Quagmire Tower"
	tier = TowerTier.TIER_3
	element = ElementType.WATER
	max_level = 10
	fusion_unlock_level = 10
	base_cost = 600
	base_damage = 30.0
	base_range = 280.0
	base_fire_rate = 0.8
	
	super._ready()

func _process(delta):
	super._process(delta)
	
	# Passive aura effect
	_apply_aura_effect()

func _apply_aura_effect():
	for enemy in enemies_in_range:
		if enemy and is_instance_valid(enemy):
			var distance = global_position.distance_to(enemy.global_position)
			if distance <= aura_radius:
				# Apply slow aura
				if "slow_multiplier" in enemy:
					enemy.slow_multiplier = min(enemy.slow_multiplier, aura_slow)

func _shoot_at_target(target: Node2D):
	if not target or not is_instance_valid(target):
		return
	
	# Direct attack with root chance
	if target.has_method("take_damage"):
		target.take_damage(damage, ElementType.WATER)
	
	# Root chance
	if randf() < root_chance:
		if "is_rooted" in target:
			target.is_rooted = true
			get_tree().create_timer(root_duration).timeout.connect(func():
				if is_instance_valid(target) and "is_rooted" in target:
					target.is_rooted = false
			)

func get_tower_type() -> String:
	return "Quagmire"

