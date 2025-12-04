extends TowerBase
class_name MudTower

## Tier 2 Mud Tower - Heavy slow + root chance (Water + Earth fusion)

@export var heavy_slow: float = 0.3  # 70% slow
@export var root_chance: float = 0.15
@export var root_duration: float = 1.5

func _ready():
	tower_name = "Mud Tower"
	tier = TowerTier.TIER_2
	element = ElementType.EARTH  # Primary element
	max_level = 6
	fusion_unlock_level = 6
	base_cost = 250
	base_damage = 20.0
	base_range = 200.0
	base_fire_rate = 1.0
	
	super._ready()

func _shoot_at_target(target: Node2D):
	if not target or not is_instance_valid(target):
		return
	
	# Apply damage
	if target.has_method("take_damage"):
		target.take_damage(damage, ElementType.EARTH)
	
	# Apply heavy slow
	if "slow_multiplier" in target:
		target.slow_multiplier = min(target.slow_multiplier, heavy_slow)
	
	# Root chance
	if randf() < root_chance:
		if "is_rooted" in target:
			target.is_rooted = true
			# Create timer to unroot
			get_tree().create_timer(root_duration).timeout.connect(func(): 
				if is_instance_valid(target) and "is_rooted" in target:
					target.is_rooted = false
			)

func get_tower_type() -> String:
	return "Mud"

