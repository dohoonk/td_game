extends CharacterBody2D
class_name EnemyBase

## Base class for all enemies
## Handles movement along path, health, death, rewards

signal enemy_died(enemy: EnemyBase)
signal enemy_reached_end(enemy: EnemyBase)

enum ElementType {
	FIRE,
	WATER,
	EARTH,
	NONE
}

enum EnemyType {
	NORMAL,
	FAST,
	SWARM,
	TANK,
	REGENERATING,
	SHIELDED
}

@export var enemy_name: String = "Enemy"
@export var element: ElementType = ElementType.NONE
@export var enemy_type: EnemyType = EnemyType.NORMAL
@export var base_hp: float = 100.0
@export var base_speed: float = 50.0
@export var base_gold_reward: int = 10
@export var wave_number: int = 1

var max_hp: float
var current_hp: float
var speed: float
var gold_reward: int
var path_progress: float = 0.0
var path_curve: Curve2D = null
var path_length: float = 0.0

# Status effects
var burn_stacks: int = 0
var slow_multiplier: float = 1.0
var is_rooted: bool = false
var stun_timer: float = 0.0

@onready var health_bar: ProgressBar = $HealthBar
@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	# Calculate stats based on wave
	max_hp = base_hp * pow(1.15, wave_number - 1)
	current_hp = max_hp
	speed = base_speed
	gold_reward = base_gold_reward
	
	_update_health_bar()
	_update_visuals()

func _process(delta):
	# Apply status effects
	_apply_status_effects(delta)
	
	# Move along path
	if path_curve and not is_rooted and stun_timer <= 0.0:
		_move_along_path(delta)
	
	# Update visuals
	_update_visuals()

func _move_along_path(delta: float):
	if not path_curve or path_length <= 0:
		return
	
	var effective_speed = speed * slow_multiplier
	path_progress += effective_speed * delta
	
	# Get position on curve
	if path_progress < path_length:
		global_position = path_curve.sample_baked(path_progress)
	else:
		# Reached end
		enemy_reached_end.emit(self)
		# Notify game manager
		var game_manager = get_tree().get_first_node_in_group("game_manager")
		if game_manager and game_manager.has_method("enemy_reached_end"):
			game_manager.enemy_reached_end()
		queue_free()

func _apply_status_effects(delta: float):
	# Burn damage
	if burn_stacks > 0:
		take_damage(burn_stacks * 5.0 * delta, ElementType.FIRE, false)
		# Decay burn stacks slowly
		if randf() < delta * 0.5:
			burn_stacks = max(0, burn_stacks - 1)
	
	# Stun timer
	if stun_timer > 0.0:
		stun_timer -= delta
	
	# Slow decay
	slow_multiplier = lerp(slow_multiplier, 1.0, delta * 0.5)
	
	# Regeneration (for regenerating enemies)
	if enemy_type == EnemyType.REGENERATING:
		current_hp = min(max_hp, current_hp + max_hp * 0.02 * delta)
		_update_health_bar()

func take_damage(amount: float, damage_element: ElementType = ElementType.NONE, apply_element_effects: bool = true):
	# Apply elemental weakness
	var multiplier = 1.0
	if element != ElementType.NONE and damage_element != ElementType.NONE:
		multiplier = _get_element_multiplier(damage_element, element)
	
	var final_damage = amount * multiplier
	current_hp -= final_damage
	
	# Apply status effects based on element
	if apply_element_effects:
		match damage_element:
			ElementType.FIRE:
				burn_stacks = min(10, burn_stacks + 1)
			ElementType.WATER:
				slow_multiplier = max(0.3, slow_multiplier * 0.7)
			ElementType.EARTH:
				if randf() < 0.1:  # 10% stun chance
					stun_timer = 0.5
	
	_update_health_bar()
	
	if current_hp <= 0:
		_die()

func apply_stun(duration: float):
	stun_timer = max(stun_timer, duration)

func _get_element_multiplier(attack_element: ElementType, defense_element: ElementType) -> float:
	match attack_element:
		ElementType.FIRE:
			match defense_element:
				ElementType.FIRE: return 1.0
				ElementType.WATER: return 0.8
				ElementType.EARTH: return 1.2
		ElementType.WATER:
			match defense_element:
				ElementType.FIRE: return 1.2
				ElementType.WATER: return 1.0
				ElementType.EARTH: return 0.8
		ElementType.EARTH:
			match defense_element:
				ElementType.FIRE: return 0.8
				ElementType.WATER: return 1.2
				ElementType.EARTH: return 1.0
	
	return 1.0

func _die():
	# Award gold
	ResourceManager.add_gold(gold_reward)
	
	# Emit death signal
	enemy_died.emit(self)
	
	# Spawn death effect
	_spawn_death_effect()
	
	queue_free()

func _spawn_death_effect():
	# TODO: Create particle effect for death
	pass

func _update_health_bar():
	if health_bar:
		health_bar.value = (current_hp / max_hp) * 100.0

func _update_visuals():
	# Update sprite color based on element
	if sprite:
		match element:
			ElementType.FIRE:
				sprite.modulate = Color(1.0, 0.5, 0.5)
			ElementType.WATER:
				sprite.modulate = Color(0.5, 0.5, 1.0)
			ElementType.EARTH:
				sprite.modulate = Color(0.8, 0.6, 0.4)
			_:
				sprite.modulate = Color.WHITE

func set_path(curve: Curve2D):
	path_curve = curve
	if curve:
		path_length = curve.get_baked_length()
	path_progress = 0.0

func get_enemy_type() -> EnemyType:
	return enemy_type
