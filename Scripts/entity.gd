class_name Entity
extends CharacterBody2D

@onready var main := get_tree().current_scene

@export var health := 5
@export var speed := 100
@export var gravity := 1000

func death():
	pass
	
	
