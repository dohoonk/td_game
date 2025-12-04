extends EnemyBase
class_name SwarmEnemy

## Swarm enemy - very low HP, comes in groups

func _ready():
	enemy_name = "Swarm"
	enemy_type = EnemyType.SWARM
	base_hp = 30.0
	base_speed = 70.0
	base_gold_reward = 3
	
	super._ready()

