extends Area2D

@export var speed := 600
@export var damage := 1

@onready var sprite: Sprite2D = $Sprite
@onready var timer: Timer = $Timer


var direction = 0

func setup(dir, pos, against):
	set_collision_mask_value(against, true)
	direction = dir
	global_position = pos
	if dir == 1:
		sprite.flip_h = true
		
	
func _physics_process(delta: float) -> void:
	position.x += speed*delta*direction
	
	

func _on_timer_timeout() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("hit"):
		var dir = 1 if body.global_position > global_position else -1
		body.hit(damage, Vector2(dir*100, -100))
	queue_free()
	
func ricochet(against):
	collision_mask = 0
	set_collision_mask_value(1, true)
	set_collision_mask_value(against, true)
	direction *= -1
	sprite.flip_h = !sprite.flip_h
	timer.start()
