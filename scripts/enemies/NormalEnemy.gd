extends EnemyBase
class_name NormalEnemy

## Normal enemy - balanced stats

func _ready():
	enemy_name = "Normal"
	enemy_type = EnemyType.NORMAL
	base_hp = 100.0
	base_speed = 50.0
	base_gold_reward = 10
	
	super._ready()

