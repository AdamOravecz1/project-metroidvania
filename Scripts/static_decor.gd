
class_name StaticDecor
extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var health := 4

@export var fliped := false:
	set(value):
		fliped = value
		if is_node_ready():
			animated_sprite.flip_h = fliped

func _ready() -> void:
	animated_sprite.flip_h = fliped

func _on_area_entered(area: Area2D) -> void:
	if health > 0:
		animated_sprite.stop()
		animated_sprite.play("hit_left") if area.global_position > global_position else animated_sprite.play("hit_right")
		health -= 1
		if health <= 0:
			animated_sprite.play("destroy")
