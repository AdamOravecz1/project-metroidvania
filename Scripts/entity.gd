class_name Entity
extends CharacterBody2D

@onready var main := get_tree().current_scene

@export var health := 5
@export var speed := 100
@export var gravity := 1000

var knockback_velocity := Vector2.ZERO

func hit(damage, knockback := Vector2.ZERO):
	print(self)
	health -= damage
	knockback_velocity = knockback
	if health <= 0:
		death()

func death():
	speed = 0
	collision_layer = 0


func apply_entity_movement(delta: float, target_velocity_x: float) -> void:
	if knockback_velocity != Vector2.ZERO:
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, 1500 * delta)
	else:
		velocity.x = target_velocity_x

	move_and_slide()
