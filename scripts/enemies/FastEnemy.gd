extends EnemyBase
class_name FastEnemy

## Fast enemy - low HP, high speed

func _ready():
	enemy_name = "Fast"
	enemy_type = EnemyType.FAST
	base_hp = 60.0
	base_speed = 100.0
	base_gold_reward = 8
	
	super._ready()

