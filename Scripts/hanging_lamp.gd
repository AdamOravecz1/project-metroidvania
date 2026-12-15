@tool
extends RigidBody2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var chain_index := 0

func _process(_delta):
	animated_sprite.global_rotation = 0.0
	

	var angle = rad_to_deg(rotation)

	if angle > -22.5 and angle < 22.5:
		animated_sprite.play("default")
	elif angle < 67.5 and angle > 22.5:
		animated_sprite.play("45")
	elif angle > -67.5 and angle < -22.5:
		animated_sprite.play("-45")
	elif angle < 112.5 and angle > 67.5:
		animated_sprite.play("90")
	elif angle > -112.5 and angle < -67.5:
		animated_sprite.play("-90")
	elif angle < 157.5 and angle > 112.5:
		animated_sprite.play("135")
	elif angle > -157.5 and angle < -112.5:
		animated_sprite.play("-135")
	elif angle < -157.5 or angle > 157.5:
		animated_sprite.play("180")
		
	var expected_distance = chain_index * 4
	var distance = position.length()

	if distance > expected_distance + .1 or distance < expected_distance - .5:
		collision_mask = 1
	else:
		collision_mask = 65
		
func push(direction):
	linear_velocity = Vector2.ZERO
	apply_central_impulse(direction)



func _on_push_area_area_entered(area: Area2D) -> void:
	var dir = -1 if area.global_position > global_position else 1
	push(Vector2(dir*1500, 0))
	
