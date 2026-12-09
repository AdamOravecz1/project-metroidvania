class_name GroundEnemy
extends Entity

@onready var player := get_tree().get_first_node_in_group("Player")


@onready var left_chasm: RayCast2D = $MovementRays/LeftChasm
@onready var right_chasm: RayCast2D = $MovementRays/RightChasm
@onready var left_wall: RayCast2D = $MovementRays/LeftWall
@onready var right_wall: RayCast2D = $MovementRays/RightWall

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_layer: AnimatedSprite2D = $DamageLayer


var direction := -1

func _process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if health <= 0:
		return
	if direction == -1 and not left_chasm.is_colliding():
		direction = 1
		animated_sprite.flip_h = true
		damage_layer.flip_h = true
	elif direction == 1 and not right_chasm.is_colliding():
		direction = -1
		damage_layer.flip_h = false
		animated_sprite.flip_h = false
		
	if direction == -1 and left_wall.is_colliding():
		direction = 1
		damage_layer.flip_h = true
		animated_sprite.flip_h = true
	elif direction == 1 and right_wall.is_colliding():
		direction = -1
		damage_layer.flip_h = false
		animated_sprite.flip_h = false
		
func add_damage_layer():
	damage_layer.visible = true


func death():
	super.death()
	animated_sprite.play("death")

	
	left_chasm.queue_free()
	right_chasm.queue_free()
	left_wall.queue_free()
	right_wall.queue_free()
