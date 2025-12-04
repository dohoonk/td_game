extends Node2D
class_name GameManager

## Main game manager - coordinates all systems

signal game_over(victory: bool)
signal lives_changed(lives: int)

@export var starting_lives: int = 20
@export var starting_gold: int = 500

var lives: int = 20
var selected_tower: TowerBase = null
var towers: Array[TowerBase] = []
var build_zones: Array[Polygon2D] = []
var selected_tower_type: String = ""
var is_placing_tower: bool = false
var fusion_mode: bool = false
var fusion_tower1: TowerBase = null

@onready var level: Node2D = $Level
@onready var enemy_container: Node2D = $EnemyContainer
@onready var tower_container: Node2D = $TowerContainer
@onready var placement_preview: Node2D = $PlacementPreview

# UI References
@onready var hud: Control = $UI/HUD
@onready var tower_panel: Control = $UI/TowerPanel
@onready var fusion_ui: Control = $UI/FusionUI

var tower_scenes: Dictionary = {}

func _ready():
	# Load tower scenes
	tower_scenes = {
		"Fire": load("res://scenes/towers/t1/FireTower.tscn"),
		"Water": load("res://scenes/towers/t1/WaterTower.tscn"),
		"Earth": load("res://scenes/towers/t1/EarthTower.tscn"),
		"Steam": load("res://scenes/towers/t2/SteamTower.tscn"),
		"Mud": load("res://scenes/towers/t2/MudTower.tscn"),
		"Lava": load("res://scenes/towers/t2/LavaTower.tscn"),
		"Tar": load("res://scenes/towers/t3/TarTower.tscn"),
		"Quagmire": load("res://scenes/towers/t3/QuagmireTower.tscn"),
		"MagmaBurst": load("res://scenes/towers/t3/MagmaBurstTower.tscn")
	}
	
	lives = starting_lives
	ResourceManager.gold = starting_gold
	
	# Set up wave manager
	WaveManager.set_game_scene(enemy_container)
	
	# Find build zones
	_find_build_zones()
	
	# Set up path follows for wave manager
	_setup_paths()
	
	# Connect UI signals
	_connect_ui_signals()
	
	# Connect wave manager signals
	WaveManager.wave_completed.connect(_on_wave_completed)
	WaveManager.wave_started.connect(_on_wave_started)
	WaveManager.boss_wave_started.connect(_on_boss_wave)
	
	# Connect resource manager signals
	ResourceManager.gold_changed.connect(_on_gold_changed)
	ResourceManager.essence_changed.connect(_on_essence_changed)
	
	# Update UI
	_update_all_ui()
	
	print("Game Manager Ready!")

func _find_build_zones():
	if level and level.has_node("BuildZones"):
		for child in level.get_node("BuildZones").get_children():
			if child is Polygon2D:
				build_zones.append(child)
	print("Found ", build_zones.size(), " build zones")

func _setup_paths():
	var path_follows: Array[PathFollow2D] = []
	if level:
		for child in level.get_children():
			if child is Path2D:
				var path_follow = child.get_node_or_null("PathFollow2D")
				if path_follow:
					path_follows.append(path_follow)
				else:
					path_follow = PathFollow2D.new()
					path_follow.loop = false
					child.add_child(path_follow)
					path_follows.append(path_follow)
	
	WaveManager.set_path_follows(path_follows)
	print("Set up ", path_follows.size(), " paths")

func _connect_ui_signals():
	# Tower shop buttons
	if hud:
		var shop = hud.get_node_or_null("TowerShop")
		if shop:
			var fire_btn = shop.get_node_or_null("FireButton")
			var water_btn = shop.get_node_or_null("WaterButton")
			var earth_btn = shop.get_node_or_null("EarthButton")
			var start_btn = shop.get_node_or_null("StartWaveButton")
			
			if fire_btn:
				fire_btn.pressed.connect(_on_fire_tower_selected)
			if water_btn:
				water_btn.pressed.connect(_on_water_tower_selected)
			if earth_btn:
				earth_btn.pressed.connect(_on_earth_tower_selected)
			if start_btn:
				start_btn.pressed.connect(_on_start_wave_pressed)
	
	# Tower panel buttons
	if tower_panel:
		var vbox = tower_panel.get_node_or_null("VBox")
		if vbox:
			var upgrade_btn = vbox.get_node_or_null("UpgradeButton")
			var sell_btn = vbox.get_node_or_null("SellButton")
			var fuse_btn = vbox.get_node_or_null("FuseButton")
			
			if upgrade_btn:
				upgrade_btn.pressed.connect(_on_upgrade_pressed)
			if sell_btn:
				sell_btn.pressed.connect(_on_sell_pressed)
			if fuse_btn:
				fuse_btn.pressed.connect(_on_fuse_pressed)
	
	# Fusion UI buttons
	if fusion_ui:
		var panel = fusion_ui.get_node_or_null("PreviewPanel")
		if panel:
			var vbox = panel.get_node_or_null("VBox")
			if vbox:
				var hbox = vbox.get_node_or_null("HBox")
				if hbox:
					var confirm_btn = hbox.get_node_or_null("ConfirmButton")
					var cancel_btn = hbox.get_node_or_null("CancelButton")
					
					if confirm_btn:
						confirm_btn.pressed.connect(_on_fusion_confirmed)
					if cancel_btn:
						cancel_btn.pressed.connect(_on_fusion_cancelled)

func _process(_delta):
	if is_placing_tower and placement_preview:
		placement_preview.global_position = get_global_mouse_position()
		
		var valid = _is_valid_placement(placement_preview.global_position)
		for child in placement_preview.get_children():
			if child is Polygon2D:
				child.color = Color(0, 1, 0, 0.5) if valid else Color(1, 0, 0, 0.5)

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_handle_left_click(event.global_position)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_cancel_placement()
	
	if event.is_action_pressed("ui_cancel"):
		_cancel_placement()

func _handle_left_click(_position: Vector2):
	var world_pos = get_global_mouse_position()
	
	if is_placing_tower:
		_try_place_tower(world_pos)
	elif fusion_mode:
		_handle_fusion_click(world_pos)
	else:
		var clicked_tower = _get_tower_at_position(world_pos)
		if clicked_tower:
			_select_tower(clicked_tower)
		else:
			_deselect_tower()

func _try_place_tower(position: Vector2):
	if not _is_valid_placement(position):
		print("Invalid placement location")
		return
	
	var cost = _get_tower_cost(selected_tower_type)
	if not ResourceManager.spend_gold(cost):
		print("Not enough gold")
		return
	
	var tower_scene = tower_scenes.get(selected_tower_type)
	if tower_scene:
		var tower = tower_scene.instantiate()
		tower.global_position = position
		tower_container.add_child(tower)
		towers.append(tower)
		tower.tower_upgraded.connect(_on_tower_upgraded)
		print("Placed ", selected_tower_type, " tower at ", position)
	
	_cancel_placement()

func _is_valid_placement(position: Vector2) -> bool:
	for zone in build_zones:
		if _point_in_polygon(position, zone.polygon, zone.global_position):
			for tower in towers:
				if tower.global_position.distance_to(position) < 60:
					return false
			return true
	return false

func _point_in_polygon(point: Vector2, polygon: PackedVector2Array, offset: Vector2) -> bool:
	var local_point = point - offset
	var n = polygon.size()
	var inside = false
	
	var j = n - 1
	for i in range(n):
		var pi = polygon[i]
		var pj = polygon[j]
		
		if ((pi.y > local_point.y) != (pj.y > local_point.y)) and \
		   (local_point.x < (pj.x - pi.x) * (local_point.y - pi.y) / (pj.y - pi.y) + pi.x):
			inside = not inside
		j = i
	
	return inside

func _get_tower_cost(tower_type: String) -> int:
	match tower_type:
		"Fire": return 100
		"Water": return 100
		"Earth": return 120
		_: return 100

func _get_tower_at_position(position: Vector2) -> TowerBase:
	for tower in towers:
		if tower and is_instance_valid(tower):
			if position.distance_to(tower.global_position) < 50:
				return tower
	return null

func _select_tower(tower: TowerBase):
	selected_tower = tower
	if tower_panel:
		tower_panel.visible = true
		_update_tower_panel()

func _deselect_tower():
	selected_tower = null
	if tower_panel:
		tower_panel.visible = false

func _update_tower_panel():
	if not selected_tower or not tower_panel:
		return
	
	var vbox = tower_panel.get_node_or_null("VBox")
	if not vbox:
		return
	
	var name_label = vbox.get_node_or_null("TowerNameLabel")
	var tier_label = vbox.get_node_or_null("TierLabel")
	var level_label = vbox.get_node_or_null("LevelLabel")
	var dps_label = vbox.get_node_or_null("DPSLabel")
	var fusion_badge = vbox.get_node_or_null("FusionBadge")
	var upgrade_btn = vbox.get_node_or_null("UpgradeButton")
	var fuse_btn = vbox.get_node_or_null("FuseButton")
	
	if name_label:
		name_label.text = selected_tower.tower_name
	if tier_label:
		tier_label.text = "Tier " + str(selected_tower.tier + 1)
	if level_label:
		level_label.text = "Level: " + str(selected_tower.level) + "/" + str(selected_tower.max_level)
	if dps_label:
		dps_label.text = "DPS: " + str(int(selected_tower.get_dps()))
	if fusion_badge:
		fusion_badge.visible = selected_tower.is_fusion_ready
	if upgrade_btn:
		upgrade_btn.text = "⬆ Upgrade (" + str(selected_tower.upgrade_cost) + "g)"
		upgrade_btn.disabled = selected_tower.level >= selected_tower.max_level
	if fuse_btn:
		fuse_btn.visible = selected_tower.is_fusion_ready

func _on_fire_tower_selected():
	_start_tower_placement("Fire")

func _on_water_tower_selected():
	_start_tower_placement("Water")

func _on_earth_tower_selected():
	_start_tower_placement("Earth")

func _start_tower_placement(tower_type: String):
	var cost = _get_tower_cost(tower_type)
	if ResourceManager.get_gold() < cost:
		print("Not enough gold for ", tower_type)
		return
	
	selected_tower_type = tower_type
	is_placing_tower = true
	_deselect_tower()
	
	if placement_preview:
		for child in placement_preview.get_children():
			child.queue_free()
		
		var preview = Polygon2D.new()
		preview.color = Color(0, 1, 0, 0.5)
		preview.polygon = PackedVector2Array([
			Vector2(-25, 25), Vector2(25, 25), Vector2(20, -35), Vector2(-20, -35)
		])
		placement_preview.add_child(preview)
		placement_preview.visible = true
	
	print("Placing ", tower_type, " tower...")

func _cancel_placement():
	is_placing_tower = false
	selected_tower_type = ""
	fusion_mode = false
	fusion_tower1 = null
	
	if placement_preview:
		placement_preview.visible = false
		for child in placement_preview.get_children():
			child.queue_free()
	
	if fusion_ui:
		fusion_ui.visible = false
	
	# Clear highlights
	for tower in towers:
		if tower and tower.has_node("Highlight"):
			tower.get_node("Highlight").visible = false

func _on_upgrade_pressed():
	if selected_tower:
		if selected_tower.upgrade():
			_update_tower_panel()
			print("Upgraded to level ", selected_tower.level)

func _on_sell_pressed():
	if selected_tower:
		var refund = int(selected_tower.base_cost * selected_tower.level * 0.5)
		ResourceManager.add_gold(refund)
		towers.erase(selected_tower)
		selected_tower.queue_free()
		_deselect_tower()
		print("Sold tower for ", refund, " gold")

func _on_fuse_pressed():
	if selected_tower and selected_tower.is_fusion_ready:
		fusion_mode = true
		fusion_tower1 = selected_tower
		_highlight_fusion_targets()
		print("Select another tower to fuse with")

func _highlight_fusion_targets():
	for tower in towers:
		if tower != fusion_tower1 and FusionManager.can_fuse(fusion_tower1, tower):
			if tower.has_node("Highlight"):
				tower.get_node("Highlight").visible = true

func _handle_fusion_click(position: Vector2):
	var clicked_tower = _get_tower_at_position(position)
	
	if clicked_tower and clicked_tower != fusion_tower1:
		if FusionManager.can_fuse(fusion_tower1, clicked_tower):
			_show_fusion_preview(fusion_tower1, clicked_tower)
		else:
			print("Cannot fuse these towers")
			_cancel_placement()
	else:
		_cancel_placement()

func _show_fusion_preview(tower1: TowerBase, tower2: TowerBase):
	if not fusion_ui:
		return
	
	var result = FusionManager.get_fusion_result(tower1, tower2)
	var cost = FusionManager.get_fusion_essence_cost(tower1, tower2)
	
	var panel = fusion_ui.get_node_or_null("PreviewPanel")
	if panel:
		var vbox = panel.get_node_or_null("VBox")
		if vbox:
			var result_label = vbox.get_node_or_null("ResultLabel")
			var cost_label = vbox.get_node_or_null("CostLabel")
			
			if result_label:
				result_label.text = "Result: " + result + " Tower"
			
			if cost_label:
				var cost_parts: Array[String] = []
				if cost[TowerBase.ElementType.FIRE] > 0:
					cost_parts.append(str(cost[TowerBase.ElementType.FIRE]) + " 🔥")
				if cost[TowerBase.ElementType.WATER] > 0:
					cost_parts.append(str(cost[TowerBase.ElementType.WATER]) + " 💧")
				if cost[TowerBase.ElementType.EARTH] > 0:
					cost_parts.append(str(cost[TowerBase.ElementType.EARTH]) + " 🪨")
				cost_label.text = "Cost: " + ", ".join(cost_parts)
	
	fusion_ui.set_meta("tower2", tower2)
	fusion_ui.visible = true

func _on_fusion_confirmed():
	if not fusion_tower1 or not fusion_ui.has_meta("tower2"):
		_cancel_placement()
		return
	
	var tower2 = fusion_ui.get_meta("tower2")
	var new_tower = FusionManager.fuse_towers(fusion_tower1, tower2)
	
	if new_tower:
		tower_container.add_child(new_tower)
		towers.append(new_tower)
		towers.erase(fusion_tower1)
		towers.erase(tower2)
		new_tower.tower_upgraded.connect(_on_tower_upgraded)
		print("Fusion successful! Created ", new_tower.tower_name)
	
	_cancel_placement()
	_deselect_tower()

func _on_fusion_cancelled():
	_cancel_placement()

func _on_start_wave_pressed():
	if not WaveManager.is_wave_active:
		WaveManager.start_wave()
		print("Starting wave ", WaveManager.current_wave)

func _on_tower_upgraded(tower: TowerBase, new_level: int):
	if tower == selected_tower:
		_update_tower_panel()

func _on_wave_started(wave: int):
	_update_wave_display()

func _on_wave_completed(wave: int):
	ResourceManager.add_gold(50 + wave * 10)
	print("Wave ", wave, " complete! Bonus gold awarded.")

func _on_boss_wave(wave: int):
	print("⚠️ BOSS WAVE ", wave, " ⚠️")

func _on_gold_changed(_new_amount: int):
	_update_gold_display()

func _on_essence_changed(_element, _new_amount: int):
	_update_essence_display()

func enemy_reached_end():
	lives -= 1
	lives_changed.emit(lives)
	_update_lives_display()
	print("Enemy reached end! Lives: ", lives)
	
	if lives <= 0:
		_game_over(false)

func _update_all_ui():
	_update_gold_display()
	_update_essence_display()
	_update_wave_display()
	_update_lives_display()

func _update_gold_display():
	if hud:
		var label = hud.get_node_or_null("TopBar/GoldPanel/GoldLabel")
		if label:
			label.text = "Gold: " + str(ResourceManager.get_gold())

func _update_essence_display():
	if hud:
		var fire_label = hud.get_node_or_null("TopBar/FirePanel/FireEssenceLabel")
		var water_label = hud.get_node_or_null("TopBar/WaterPanel/WaterEssenceLabel")
		var earth_label = hud.get_node_or_null("TopBar/EarthPanel/EarthEssenceLabel")
		
		if fire_label:
			fire_label.text = "🔥 " + str(ResourceManager.get_essence(TowerBase.ElementType.FIRE))
		if water_label:
			water_label.text = "💧 " + str(ResourceManager.get_essence(TowerBase.ElementType.WATER))
		if earth_label:
			earth_label.text = "🪨 " + str(ResourceManager.get_essence(TowerBase.ElementType.EARTH))

func _update_wave_display():
	if hud:
		var label = hud.get_node_or_null("TopBar/WavePanel/WaveLabel")
		if label:
			label.text = "Wave: " + str(WaveManager.current_wave)

func _update_lives_display():
	if hud:
		var label = hud.get_node_or_null("LivesLabel")
		if label:
			label.text = "❤️ Lives: " + str(lives)

func _game_over(victory: bool):
	game_over.emit(victory)
	print("GAME OVER - ", "Victory!" if victory else "Defeat!")
