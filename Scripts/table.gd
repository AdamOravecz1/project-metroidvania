extends AnimatedSprite2D

@export var health := 5

var broken := false
var player_inside := false

@onready var static_body: StaticBody2D = $StaticBody2D
@onready var fall_checker: Area2D = $FallChecker
@onready var hit_checker: Area2D = $HitChecker


func _on_fall_checker_body_entered(body: Node2D) -> void:
	print(body.velocity.y)
	if body.velocity.y > 400:
		player_inside = true
		await get_tree().create_timer(0.15).timeout

		if player_inside:
			destroy()


func _on_fall_checker_body_exited(body: Node2D) -> void:
	player_inside = false


func _on_hit_checker_area_entered(area: Area2D) -> void:
	if health > 0:
		stop()
		play("hit")
		health -= 1
		if health <= 0:
			destroy()

func destroy():
	play("crack")
	await animation_finished
	static_body.queue_free()
	fall_checker.queue_free()
	hit_checker.queue_free()
	play("break")
