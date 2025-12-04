extends Node2D
class_name TowerBase

## Base class for all towers in the game
## Handles common functionality: targeting, shooting, upgrades, fusion eligibility

signal tower_upgraded(tower: TowerBase, new_level: int)
signal tower_selected(tower: TowerBase)
signal fusion_ready(tower: TowerBase)

enum ElementType {
	FIRE,
	WATER,
	EARTH
}

enum TowerTier {
	TIER_1,
	TIER_2,
	TIER_3
}

@export var tower_name: String = "Tower"
@export var tier: TowerTier = TowerTier.TIER_1
@export var element: ElementType = ElementType.FIRE
@export var level: int = 1
@export var max_level: int = 3
@export var base_cost: int = 100
@export var base_damage: float = 10.0
@export var base_range: float = 200.0
@export var base_fire_rate: float = 1.0  # attacks per second
@export var fusion_unlock_level: int = 3

var current_target: Node2D = null
var enemies_in_range: Array[Node2D] = []
var last_shot_time: float = 0.0

var damage: float:
	get:
		return base_damage * pow(1.2, level - 1)

var range_radius: float:
	get:
		return base_range * (1.0 + (level - 1) * 0.1)

var fire_rate: float:
	get:
		return base_fire_rate * (1.0 + (level - 1) * 0.15)

var upgrade_cost: int:
	get:
		return int(base_cost * pow(level, 1.5))

var is_fusion_ready: bool:
	get:
		return level >= fusion_unlock_level

@onready var range_area: Area2D = $RangeArea
@onready var range_collision: CollisionShape2D = $RangeArea/CollisionShape2D

func _ready():
	# Set up range detection
	_update_range_collision()
	
	# Connect signals
	if range_area:
		range_area.body_entered.connect(_on_enemy_entered_range)
		range_area.body_exited.connect(_on_enemy_exited_range)
	
	_update_visuals()

func _update_range_collision():
	if range_collision and range_collision.shape is CircleShape2D:
		range_collision.shape.radius = range_radius

func _process(delta):
	last_shot_time += delta
	
	# Clean up invalid enemies
	enemies_in_range = enemies_in_range.filter(func(e): return e and is_instance_valid(e))
	
	if enemies_in_range.is_empty():
		current_target = null
		return
	
	# Find best target
	_select_target()
	
	# Shoot if ready
	if current_target and _can_shoot():
		_shoot_at_target(current_target)
		last_shot_time = 0.0

func _select_target():
	if enemies_in_range.is_empty():
		current_target = null
		return
	
	# Target enemy furthest along path (highest path_progress)
	var best_target: Node2D = null
	var best_progress: float = -1.0
	
	for enemy in enemies_in_range:
		if enemy and is_instance_valid(enemy):
			var progress = enemy.path_progress if "path_progress" in enemy else 0.0
			if progress > best_progress:
				best_progress = progress
				best_target = enemy
	
	current_target = best_target

func _can_shoot() -> bool:
	return last_shot_time >= (1.0 / fire_rate)

func _shoot_at_target(target: Node2D):
	# Override in child classes for specific attack behavior
	# Default: direct damage
	if target and target.has_method("take_damage"):
		target.take_damage(damage, element)

func _on_enemy_entered_range(body: Node2D):
	if body.has_method("get_enemy_type") or body is EnemyBase:
		if not enemies_in_range.has(body):
			enemies_in_range.append(body)

func _on_enemy_exited_range(body: Node2D):
	enemies_in_range.erase(body)
	if current_target == body:
		current_target = null

func upgrade() -> bool:
	if level >= max_level:
		return false
	
	var cost = upgrade_cost
	if not ResourceManager.spend_gold(cost):
		return false
	
	level += 1
	_update_range_collision()
	_update_visuals()
	tower_upgraded.emit(self, level)
	
	# Check if fusion is now available
	if is_fusion_ready:
		fusion_ready.emit(self)
	
	return true

func _update_visuals():
	# Update range circle
	_update_range_collision()
	
	# Scale tower slightly with level
	var scale_bonus = 1.0 + (level - 1) * 0.05
	scale = Vector2(scale_bonus, scale_bonus)

func get_dps() -> float:
	return damage * fire_rate

func get_element_multiplier_against(enemy_element) -> float:
	# Elemental weakness table
	# Convert enemy element if needed
	var enemy_elem = enemy_element
	if enemy_element is int:
		pass  # Already an enum value
	
	match element:
		ElementType.FIRE:
			match enemy_elem:
				0: return 1.0  # Fire vs Fire
				1: return 0.8  # Fire vs Water
				2: return 1.2  # Fire vs Earth
		ElementType.WATER:
			match enemy_elem:
				0: return 1.2  # Water vs Fire
				1: return 1.0  # Water vs Water
				2: return 0.8  # Water vs Earth
		ElementType.EARTH:
			match enemy_elem:
				0: return 0.8  # Earth vs Fire
				1: return 1.2  # Earth vs Water
				2: return 1.0  # Earth vs Earth
	
	return 1.0

func get_tower_type() -> String:
	return tower_name
