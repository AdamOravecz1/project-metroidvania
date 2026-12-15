@tool
extends RigidBody2D
@onready var sprite: Sprite2D = $Sprite2D

var chain_index := 0

@export_enum("Back:3", "Front:11") var starting_frame: int = 11:
	set(value):
		starting_frame = value
		if is_inside_tree():
			$Sprite2D.frame = starting_frame
		z_index = 1 if starting_frame == 3 else 2

func _ready():
	sprite.frame = starting_frame
	z_index = 1 if starting_frame == 3 else 2

func _process(_delta):

	sprite.global_rotation = 0.0

	var angle = rad_to_deg(rotation)

	if angle > -22.5 and angle < 22.5:
		sprite.frame = starting_frame
	elif angle < 67.5 and angle > 22.5:
		sprite.frame = starting_frame - 1
	elif angle > -67.5 and angle < -22.5:
		sprite.frame = starting_frame + 1
	elif angle < 112.5 and angle > 67.5:
		sprite.frame = starting_frame - 2
	elif angle > -112.5 and angle < -67.5:
		sprite.frame = starting_frame + 2
	elif angle < 157.5 and angle > 112.5:
		sprite.frame = starting_frame - 3
	elif angle > -157.5 and angle < -112.5:
		sprite.frame = starting_frame + 3
	elif angle < -157.5 or angle > 157.5:
		sprite.frame = starting_frame + 4

	var expected_distance = chain_index * 4
	var distance = position.length()

	if chain_index + 1 == get_parent().chain_length:
		if distance > expected_distance + .1 or distance < expected_distance - .5:
			collision_mask = 1
		else:
			collision_mask = 65
		
