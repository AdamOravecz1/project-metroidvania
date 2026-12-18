extends RigidBody2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var light_circle: PointLight2D = $LightCircle
@onready var floor_checker: RayCast2D = $FloorChecker

var falling := false

func _process(delta: float) -> void:
	if falling and floor_checker.is_colliding():
		animated_sprite.play("destroy")

func destroy():
	sleeping = false
	falling = true
	
func hit():
	light_circle.position.y -= 1
	animated_sprite.play("hit")


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "hit":
		animated_sprite.play("default")
		light_circle.position.y += 1
	if animated_sprite.animation == "destroy":
		queue_free()
