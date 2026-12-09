class_name Entity
extends CharacterBody2D

@onready var blood_particle_scene = preload("res://Scenes/blood_particle.tscn")

@onready var main := get_tree().current_scene

@export var health := 5
@export var speed := 100
@export var gravity := 1000

var knockback_velocity := Vector2.ZERO



func hit(damage, knockback := Vector2.ZERO, hit_pos := Vector2.ZERO):
	add_damage_layer()
	health -= damage
	knockback_velocity = knockback

	call_deferred("add_blood_particle", hit_pos, knockback.x)

	if health <= 0:
		death()
		
func add_blood_particle(pos: Vector2, direction: float) -> void:
	var base_angle = 0.0 if direction >= 0.0 else PI

	for i in range(3):
		var blood_particle = blood_particle_scene.instantiate()
		get_parent().add_child(blood_particle)
		blood_particle.global_position = pos

		var angle_offset = randf_range(-25.0, 25.0)

		blood_particle.setup(base_angle + deg_to_rad(angle_offset))
		
func add_damage_layer():
	pass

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
