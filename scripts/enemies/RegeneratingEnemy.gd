extends EnemyBase
class_name RegeneratingEnemy

## Regenerating enemy - heals over time

@export var regen_rate: float = 0.02  # 2% max HP per second

func _ready():
	enemy_name = "Regenerating"
	enemy_type = EnemyType.REGENERATING
	base_hp = 150.0
	base_speed = 40.0
	base_gold_reward = 15
	
	super._ready()

# Note: Regeneration is handled in EnemyBase._apply_status_effects()

