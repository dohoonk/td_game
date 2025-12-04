extends EnemyBase
class_name ShieldedEnemy

## Shielded enemy - has damage reduction shield

@export var shield_amount: float = 50.0
@export var damage_reduction: float = 0.5  # 50% damage reduction while shielded

var current_shield: float

func _ready():
	enemy_name = "Shielded"
	enemy_type = EnemyType.SHIELDED
	base_hp = 120.0
	base_speed = 35.0
	base_gold_reward = 20
	
	super._ready()
	current_shield = shield_amount

func take_damage(amount: float, damage_element: ElementType = ElementType.NONE, apply_element_effects: bool = true):
	var final_amount = amount
	
	# Shield absorbs damage with reduction
	if current_shield > 0:
		final_amount = amount * damage_reduction
		current_shield -= amount * 0.5  # Shield takes partial damage
		if current_shield < 0:
			current_shield = 0
	
	# Call parent take_damage
	super.take_damage(final_amount, damage_element, apply_element_effects)

func _update_visuals():
	super._update_visuals()
	
	# Update shield visual
	if has_node("Shield"):
		var shield_node = get_node("Shield")
		shield_node.visible = current_shield > 0
		if current_shield > 0:
			shield_node.modulate.a = current_shield / shield_amount

