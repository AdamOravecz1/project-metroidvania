extends GroundEnemy

func _physics_process(delta: float) -> void:
	velocity.x = direction * speed
	velocity.y += gravity * delta

	move_and_slide()
