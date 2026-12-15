extends AnimatedSprite2D

@export var health := 5

func _on_hit_checker_area_entered(area: Area2D) -> void:
	if health > 0:
		stop()
		play("hit")
		health -= 1
		if health <= 0:
			play("break")
