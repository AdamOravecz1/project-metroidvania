extends CharacterBody2D

@export var speed := 300.0
@export var gravity := 400.0

var amount_splattered := 0

func setup(angle: float) -> void:

	velocity = Vector2.RIGHT.rotated(angle) * speed


func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta

	var collision = move_and_collide(velocity * delta)

	if collision:
		queue_free()


func _on_timer_timeout() -> void:
	get_tree().current_scene.add_blood_hit(global_position)
	amount_splattered += 1
	if amount_splattered >= 4:
		queue_free()
