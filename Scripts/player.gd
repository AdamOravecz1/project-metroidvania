extends Entity

@onready var spark_scene = preload("res://Scenes/spark.tscn")

@export var jump_velocity: float = 450.0
@export var jump_cut_multiplier: float = 0.4
@export var coyote_time: float = 0.12
@export var sabre_move: float = 15.0 
@export var sabre_knockback: float = 150.0

var coyote_timer: float = 0.0

var cutting: bool = false
var cutting_animation: bool = false
var next_cut_right: bool = true

var cut_push_timer: float = 0.0
var cut_push_duration: float = 0.0
var cut_push_direction: float = 0.0

@onready var upper_body: AnimatedSprite2D = $UpperBody
@onready var lower_body: AnimatedSprite2D = $LowerBody
@onready var cape_front: AnimatedSprite2D = $CapeFront
@onready var camera: Camera2D = $Camera2D
@onready var sabre_area: CollisionShape2D = $SabreHitBox/CollisionShape2D


func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Coyote time
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

	# Horizontal movement
	var direction := Input.get_axis("left", "right")
	var target_velocity_x = direction * speed
	apply_entity_movement(delta, target_velocity_x)

	# Jump
	if Input.is_action_just_pressed("up") and coyote_timer > 0.0:
		velocity.y = -jump_velocity
		coyote_timer = 0.0

	# Variable jump height
	if Input.is_action_just_released("up") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier
		
	# Drop down
	if Input.is_action_pressed("down"):
		set_collision_mask_value(2, false)
	else:
		set_collision_mask_value(2, true)

	# Cut
	if Input.is_action_just_pressed("cut") and not cutting:
		cutting = true
		sabre_area.disabled = false
		cutting_animation = true
		var next_animation = "cut_left" if next_cut_right else "cut_right"
		upper_body.play(next_animation)
		cape_front.play(next_animation)
		if velocity == Vector2.ZERO:
			lower_body.play(next_animation)
			if is_on_floor():
				cut_push_direction = 1.0 if not upper_body.flip_h else -1.0
				cut_push_duration = 1.0 / upper_body.sprite_frames.get_animation_speed(next_animation)
				cut_push_timer = cut_push_duration
		next_cut_right = not next_cut_right

	# Cut movement
	if cut_push_timer > 0.0:
		var push_speed = sabre_move / cut_push_duration
		var cut_velocity_x = cut_push_direction * push_speed
		apply_entity_movement(delta, cut_velocity_x)
		cut_push_timer -= delta
		
		
	if cut_push_timer <= 0.0:
		cut_push_timer = 0.0

	# Sprite direction
	if direction != 0.0:
		upper_body.flip_h = direction < 0.0
		lower_body.flip_h = direction < 0.0
		cape_front.flip_h = direction < 0.0
	
	sabre_area.position.x = abs(sabre_area.position.x) * (-1 if upper_body.flip_h else 1)


	# Movement animations
	if not is_on_floor():
		if velocity.y < 0.0:
			animate("jump_up")
		elif lower_body.animation != "jump_down":
			animate("jump_down")

	elif direction != 0.0:
		if lower_body.animation == "jump_up" or lower_body.animation == "jump_down":
			animate("run")
		elif lower_body.animation != "run_start" and lower_body.animation != "run":
			animate("run_start")

	elif lower_body.animation != "cut_right" and lower_body.animation != "cut_left":
		animate("idle")
		
	#Interactive environment
	if velocity == Vector2.ZERO:
		set_collision_layer_value(7, false)
	else:
		set_collision_layer_value(7, true)


func _on_upper_body_animation_finished() -> void:
	if upper_body.animation == "cut_right" or upper_body.animation == "cut_left":
		cutting_animation = false


		if velocity.x != 0.0 and is_on_floor():
			upper_body.play("run")
			cape_front.play("run")
			lower_body.play("run")

			upper_body.set_frame_and_progress(lower_body.frame, lower_body.frame_progress)
			cape_front.set_frame_and_progress(lower_body.frame, lower_body.frame_progress)
		else:
			upper_body.play("idle")
			cape_front.play("idle")
			lower_body.play("idle")

			lower_body.set_frame_and_progress(upper_body.frame, upper_body.frame_progress)
			cape_front.set_frame_and_progress(upper_body.frame, upper_body.frame_progress)

		next_cut_right = true
		
func _on_lower_body_animation_finished() -> void:
	if lower_body.animation == "run_start":
		animate("run")

func _on_upper_body_frame_changed() -> void:
	if upper_body.animation == "cut_right" or upper_body.animation == "cut_left":
		if upper_body.frame == 2:
			cutting = false
		if upper_body.frame == 1:
			sabre_area.disabled = true
			
func animate(animation: String) -> void:
	if not cutting_animation:
		upper_body.play(animation)
		cape_front.play(animation)
	lower_body.play(animation)


func _on_sabre_hit_box_body_entered(body: Node2D) -> void:
	
	if body.has_method("hit"):
		var dir = 1 if body.global_position > global_position else -1
		body.hit(1, Vector2(dir*sabre_knockback, -1*sabre_knockback), sabre_area.global_position)

		
func _on_sabre_hit_box_area_entered(area: Area2D) -> void:
	if area.has_method("ricochet"):
		area.ricochet(4)
		var spark = spark_scene.instantiate()
		get_parent().add_child(spark)
		spark.global_position = area.global_position



	
