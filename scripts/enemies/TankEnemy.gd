extends EnemyBase
class_name TankEnemy

## Tank enemy - very high HP, slow

func _ready():
	enemy_name = "Tank"
	enemy_type = EnemyType.TANK
	base_hp = 400.0
	base_speed = 25.0
	base_gold_reward = 30
	
	super._ready()

