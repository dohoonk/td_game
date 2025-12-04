extends Node

## Manages game resources: Gold and Element Essences

signal gold_changed(new_amount: int)
signal essence_changed(element, new_amount: int)

var gold: int = 500  # Starting gold
var essences: Dictionary = {
	TowerBase.ElementType.FIRE: 0,
	TowerBase.ElementType.WATER: 0,
	TowerBase.ElementType.EARTH: 0
}

func _ready():
	pass

func add_gold(amount: int):
	gold += amount
	gold_changed.emit(gold)

func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		gold_changed.emit(gold)
		return true
	return false

func get_gold() -> int:
	return gold

func add_essence(element, amount: int = 1):
	if essences.has(element):
		essences[element] += amount
		essence_changed.emit(element, essences[element])

func spend_essence(element, amount: int = 1) -> bool:
	if essences.has(element) and essences[element] >= amount:
		essences[element] -= amount
		essence_changed.emit(element, essences[element])
		return true
	return false

func get_essence(element) -> int:
	if essences.has(element):
		return essences[element]
	return 0

func has_essence_for_tier1_fusion(fire_tower: bool, water_tower: bool, earth_tower: bool) -> bool:
	var required: Dictionary = {
		TowerBase.ElementType.FIRE: 0,
		TowerBase.ElementType.WATER: 0,
		TowerBase.ElementType.EARTH: 0
	}
	
	if fire_tower:
		required[TowerBase.ElementType.FIRE] += 1
	if water_tower:
		required[TowerBase.ElementType.WATER] += 1
	if earth_tower:
		required[TowerBase.ElementType.EARTH] += 1
	
	for element in required:
		if essences[element] < required[element]:
			return false
	
	return true

func has_essence_for_tier2_fusion(tier2_type: String) -> bool:
	match tier2_type:
		"Steam":
			return essences[TowerBase.ElementType.FIRE] >= 2 and essences[TowerBase.ElementType.WATER] >= 2
		"Mud":
			return essences[TowerBase.ElementType.WATER] >= 2 and essences[TowerBase.ElementType.EARTH] >= 2
		"Lava":
			return essences[TowerBase.ElementType.FIRE] >= 2 and essences[TowerBase.ElementType.EARTH] >= 2
	
	return false
