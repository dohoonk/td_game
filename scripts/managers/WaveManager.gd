extends Node

## Manages wave spawning, enemy generation, and wave progression

signal wave_started(wave_number: int)
signal wave_completed(wave_number: int)
signal boss_wave_started(wave_number: int)
signal all_waves_completed()

@export var current_wave: int = 0
@export var max_waves: int = 50
@export var enemies_per_wave_base: int = 8
@export var wave_spawn_delay: float = 0.6

var enemies_remaining: int = 0
var is_wave_active: bool = false
var spawn_timer: float = 0.0
var enemies_to_spawn: Array[Dictionary] = []
var current_spawn_index: int = 0

var path_curves: Array[Curve2D] = []
var game_scene: Node2D = null

var enemy_scenes: Dictionary = {}

func _ready():
	_load_enemy_scenes()

func _process(delta):
	if is_wave_active:
		spawn_timer += delta
		
		if spawn_timer >= wave_spawn_delay and current_spawn_index < enemies_to_spawn.size():
			_spawn_next_enemy()
			spawn_timer = 0.0
		
		if enemies_remaining <= 0 and current_spawn_index >= enemies_to_spawn.size():
			_complete_wave()

func start_wave(wave_number: int = -1):
	if wave_number > 0:
		current_wave = wave_number
	else:
		current_wave += 1
	
	if current_wave > max_waves:
		all_waves_completed.emit()
		return
	
	_generate_wave_composition()
	
	if current_wave % 10 == 0:
		boss_wave_started.emit(current_wave)
		_add_boss_to_wave()
	
	is_wave_active = true
	enemies_remaining = enemies_to_spawn.size()
	current_spawn_index = 0
	spawn_timer = wave_spawn_delay
	
	wave_started.emit(current_wave)

func _generate_wave_composition():
	enemies_to_spawn.clear()
	
	var total_enemies = enemies_per_wave_base + (current_wave - 1) * 2
	total_enemies = min(total_enemies, 50)
	
	for i in range(total_enemies):
		var enemy_type = _get_enemy_type_for_wave()
		var element = _get_element_for_wave()
		
		enemies_to_spawn.append({
			"type": enemy_type,
			"element": element,
			"wave": current_wave,
			"is_boss": false
		})

func _get_enemy_type_for_wave() -> int:
	var rand = randi() % 100
	
	if current_wave <= 5:
		if rand < 80:
			return 0  # NORMAL
		elif rand < 95:
			return 1  # FAST
		else:
			return 2  # SWARM
	elif current_wave <= 15:
		if rand < 50:
			return 0
		elif rand < 70:
			return 1
		elif rand < 85:
			return 2
		elif rand < 95:
			return 3  # TANK
		else:
			return 4  # REGENERATING
	else:
		return randi() % 6

func _get_element_for_wave() -> int:
	var rand = randi() % 4
	return rand  # 0-2 = elements, 3 = none

func _add_boss_to_wave():
	enemies_to_spawn.append({
		"type": 3,  # TANK
		"element": _get_boss_element(),
		"wave": current_wave,
		"is_boss": true
	})

func _get_boss_element() -> int:
	return (current_wave / 10 - 1) % 3

func _spawn_next_enemy():
	if current_spawn_index >= enemies_to_spawn.size():
		return
	
	var enemy_data = enemies_to_spawn[current_spawn_index]
	current_spawn_index += 1
	
	var enemy_scene = _get_enemy_scene(enemy_data.type)
	if not enemy_scene:
		enemies_remaining -= 1
		return
	
	var enemy = enemy_scene.instantiate()
	if not enemy:
		enemies_remaining -= 1
		return
	
	enemy.wave_number = current_wave
	enemy.element = enemy_data.element
	
	if enemy_data.is_boss:
		enemy.base_hp *= 5.0
		enemy.base_gold_reward *= 10
		enemy.scale = Vector2(1.5, 1.5)
	
	if not path_curves.is_empty():
		var curve = path_curves[randi() % path_curves.size()]
		enemy.set_path(curve)
		if curve:
			enemy.global_position = curve.get_point_position(0)
	
	if game_scene:
		game_scene.add_child(enemy)
	
	enemy.enemy_died.connect(_on_enemy_died)
	enemy.enemy_reached_end.connect(_on_enemy_reached_end)

func _on_enemy_died(enemy):
	enemies_remaining -= 1
	
	var is_boss = enemy.scale.x > 1.0
	if is_boss:
		_drop_boss_essences(enemy.element)
	elif randi() % 100 < 8:
		_drop_random_essence()

func _on_enemy_reached_end(_enemy):
	enemies_remaining -= 1

func _drop_boss_essences(element: int):
	match element:
		0:  # FIRE
			ResourceManager.add_essence(TowerBase.ElementType.FIRE, 3)
		1:  # WATER
			ResourceManager.add_essence(TowerBase.ElementType.WATER, 3)
		2:  # EARTH
			ResourceManager.add_essence(TowerBase.ElementType.EARTH, 3)
		_:
			ResourceManager.add_essence(TowerBase.ElementType.FIRE, 1)
			ResourceManager.add_essence(TowerBase.ElementType.WATER, 1)
			ResourceManager.add_essence(TowerBase.ElementType.EARTH, 1)

func _drop_random_essence():
	var elements = [
		TowerBase.ElementType.FIRE,
		TowerBase.ElementType.WATER,
		TowerBase.ElementType.EARTH
	]
	var element = elements[randi() % elements.size()]
	ResourceManager.add_essence(element, 1)

func _complete_wave():
	is_wave_active = false
	wave_completed.emit(current_wave)

func _load_enemy_scenes():
	enemy_scenes[0] = load("res://scenes/enemies/NormalEnemy.tscn")
	enemy_scenes[1] = load("res://scenes/enemies/FastEnemy.tscn")
	enemy_scenes[2] = load("res://scenes/enemies/SwarmEnemy.tscn")
	enemy_scenes[3] = load("res://scenes/enemies/TankEnemy.tscn")
	enemy_scenes[4] = load("res://scenes/enemies/RegeneratingEnemy.tscn")
	enemy_scenes[5] = load("res://scenes/enemies/ShieldedEnemy.tscn")

func _get_enemy_scene(enemy_type: int) -> PackedScene:
	return enemy_scenes.get(enemy_type)

func set_path_follows(paths: Array[PathFollow2D]):
	path_curves.clear()
	for path_follow in paths:
		var path2d = path_follow.get_parent() as Path2D
		if path2d and path2d.curve:
			path_curves.append(path2d.curve)

func set_game_scene(scene: Node2D):
	game_scene = scene
