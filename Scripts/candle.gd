extends RigidBody2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func destroy():
	sleeping = false
	
func hit():
	animated_sprite.play("hit")


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "hit":
		animated_sprite.play("default")
