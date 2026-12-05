extends Node2D

var bullet_scene = preload("res://Scenes/bullet.tscn")

@onready var projectiles: Node2D = $Projectiles


func create_bullet(dir, pos, against):
	call_deferred("_create_bullet", dir, pos, against)


func _create_bullet(dir, pos, against):
	var bullet = bullet_scene.instantiate()
	projectiles.add_child(bullet)
	bullet.setup(dir, pos, against)
