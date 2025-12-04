extends Node

## Manages tower fusion logic
## Handles fusion rules, validation, and execution

signal fusion_completed(tower1, tower2, result)

const FUSION_RECIPES: Dictionary = {
	# Tier 1 -> Tier 2
	"Fire+Water": "Steam",
	"Water+Fire": "Steam",
	"Water+Earth": "Mud",
	"Earth+Water": "Mud",
	"Fire+Earth": "Lava",
	"Earth+Fire": "Lava",
	
	# Tier 2 -> Tier 3
	"Lava+Mud": "Tar",
	"Mud+Lava": "Tar",
	"Mud+Steam": "Quagmire",
	"Steam+Mud": "Quagmire",
	"Steam+Lava": "MagmaBurst",
	"Lava+Steam": "MagmaBurst"
}

func can_fuse(tower1: TowerBase, tower2: TowerBase) -> bool:
	if not tower1 or not tower2:
		return false
	
	# Must be same tier
	if tower1.tier != tower2.tier:
		return false
	
	# Must be same level
	if tower1.level != tower2.level:
		return false
	
	# Must be fusion ready
	if not tower1.is_fusion_ready or not tower2.is_fusion_ready:
		return false
	
	# Check essence requirements
	if not _has_required_essences(tower1, tower2):
		return false
	
	# Check if fusion recipe exists
	var recipe_key = _get_recipe_key(tower1, tower2)
	if not FUSION_RECIPES.has(recipe_key):
		return false
	
	return true

func get_fusion_result(tower1: TowerBase, tower2: TowerBase) -> String:
	var recipe_key = _get_recipe_key(tower1, tower2)
	return FUSION_RECIPES.get(recipe_key, "")

func get_fusion_essence_cost(tower1: TowerBase, tower2: TowerBase) -> Dictionary:
	var cost: Dictionary = {
		TowerBase.ElementType.FIRE: 0,
		TowerBase.ElementType.WATER: 0,
		TowerBase.ElementType.EARTH: 0
	}
	
	if tower1.tier == TowerBase.TowerTier.TIER_1:
		# Tier 1 fusion: 1 essence per element
		if tower1.element == TowerBase.ElementType.FIRE:
			cost[TowerBase.ElementType.FIRE] += 1
		elif tower1.element == TowerBase.ElementType.WATER:
			cost[TowerBase.ElementType.WATER] += 1
		elif tower1.element == TowerBase.ElementType.EARTH:
			cost[TowerBase.ElementType.EARTH] += 1
		
		if tower2.element == TowerBase.ElementType.FIRE:
			cost[TowerBase.ElementType.FIRE] += 1
		elif tower2.element == TowerBase.ElementType.WATER:
			cost[TowerBase.ElementType.WATER] += 1
		elif tower2.element == TowerBase.ElementType.EARTH:
			cost[TowerBase.ElementType.EARTH] += 1
	elif tower1.tier == TowerBase.TowerTier.TIER_2:
		# Tier 2 fusion: 2 essences per element used
		var result_name = get_fusion_result(tower1, tower2)
		match result_name:
			"Tar":
				cost[TowerBase.ElementType.FIRE] = 2
				cost[TowerBase.ElementType.WATER] = 2
				cost[TowerBase.ElementType.EARTH] = 4
			"Quagmire":
				cost[TowerBase.ElementType.FIRE] = 2
				cost[TowerBase.ElementType.WATER] = 4
				cost[TowerBase.ElementType.EARTH] = 2
			"MagmaBurst":
				cost[TowerBase.ElementType.FIRE] = 4
				cost[TowerBase.ElementType.WATER] = 2
				cost[TowerBase.ElementType.EARTH] = 2
	
	return cost

func fuse_towers(tower1: TowerBase, tower2: TowerBase) -> TowerBase:
	if not can_fuse(tower1, tower2):
		return null
	
	# Spend essences
	var cost = get_fusion_essence_cost(tower1, tower2)
	for element in cost:
		if cost[element] > 0:
			if not ResourceManager.spend_essence(element, cost[element]):
				return null
	
	# Get fusion result
	var result_name = get_fusion_result(tower1, tower2)
	
	# Calculate spawn position (between the two towers)
	var spawn_position = (tower1.global_position + tower2.global_position) / 2.0
	
	# Determine new tier
	var new_tier = tower1.tier + 1
	
	# Create new tower
	var new_tower = _create_fused_tower(result_name, new_tier, spawn_position, tower1.level)
	
	# Remove old towers
	tower1.queue_free()
	tower2.queue_free()
	
	# Emit signal
	fusion_completed.emit(tower1, tower2, new_tower)
	
	return new_tower

func _get_recipe_key(tower1: TowerBase, tower2: TowerBase) -> String:
	var name1 = _get_tower_name(tower1)
	var name2 = _get_tower_name(tower2)
	return name1 + "+" + name2

func _get_tower_name(tower: TowerBase) -> String:
	if tower.tier == TowerBase.TowerTier.TIER_1:
		match tower.element:
			TowerBase.ElementType.FIRE: return "Fire"
			TowerBase.ElementType.WATER: return "Water"
			TowerBase.ElementType.EARTH: return "Earth"
	elif tower.tier == TowerBase.TowerTier.TIER_2:
		if tower.has_method("get_tower_type"):
			return tower.get_tower_type()
		return tower.tower_name
	
	return ""

func _has_required_essences(tower1: TowerBase, tower2: TowerBase) -> bool:
	var cost = get_fusion_essence_cost(tower1, tower2)
	for element in cost:
		if cost[element] > 0:
			if ResourceManager.get_essence(element) < cost[element]:
				return false
	return true

func _create_fused_tower(tower_name: String, tier, position: Vector2, level: int) -> TowerBase:
	var scene_path = _get_tower_scene_path(tower_name, tier)
	if scene_path == "":
		push_error("No scene found for tower: " + tower_name)
		return null
	
	var tower_scene = load(scene_path)
	if not tower_scene:
		push_error("Failed to load tower scene: " + scene_path)
		return null
	
	var tower_instance = tower_scene.instantiate()
	if not tower_instance:
		return null
	
	tower_instance.global_position = position
	tower_instance.level = level
	
	return tower_instance

func _get_tower_scene_path(tower_name: String, tier) -> String:
	match tier:
		TowerBase.TowerTier.TIER_1:
			match tower_name:
				"Fire": return "res://scenes/towers/t1/FireTower.tscn"
				"Water": return "res://scenes/towers/t1/WaterTower.tscn"
				"Earth": return "res://scenes/towers/t1/EarthTower.tscn"
		TowerBase.TowerTier.TIER_2:
			match tower_name:
				"Steam": return "res://scenes/towers/t2/SteamTower.tscn"
				"Mud": return "res://scenes/towers/t2/MudTower.tscn"
				"Lava": return "res://scenes/towers/t2/LavaTower.tscn"
		TowerBase.TowerTier.TIER_3:
			match tower_name:
				"Tar": return "res://scenes/towers/t3/TarTower.tscn"
				"Quagmire": return "res://scenes/towers/t3/QuagmireTower.tscn"
				"MagmaBurst": return "res://scenes/towers/t3/MagmaBurstTower.tscn"
	
	return ""
