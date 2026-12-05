extends GroundEnemy

@onready var smoke_particles_scene = preload("res://Scenes/smoke_particles.tscn")

@onready var SPEED := speed
var sees_player := false
var player_in_shooting_range := false
var can_shoot := true

@onready var player_checker: Area2D = $PlayerChecker
@onready var shoot_range: Area2D = $ShootRange
@onready var shooting_point: Node2D = $ShootingPoint

@onready var shooting_point_x = shooting_point.position.x


func _physics_process(delta: float) -> void:
	#print("march: ", march, "\nsees_player: ", sees_player, "\nplayer_in_shooting_range: ", player_in_shooting_range)
	var current_animation = animated_sprite.animation
	var is_aiming = current_animation == "aim" or current_animation == "aim_from_loading"

	if player_in_shooting_range and can_shoot:
		if is_aiming:
			animated_sprite.play("shoot")
			_shoot()
			can_shoot = false

	elif sees_player:
		if current_animation == "march":
			animated_sprite.play("aim")

	else:
		if is_aiming:
			animated_sprite.play("cancel_aim")

	# Turning logic
	if player_in_shooting_range:
		_face_player()

	elif sees_player and current_animation != "shoot" and current_animation != "turn":
		if _get_player_direction() != direction:
			animated_sprite.play("turn")


	velocity.x = direction * speed
	velocity.y += gravity * delta
	move_and_slide()
	
	


func _get_player_direction() -> int:
	return 1 if player.global_position.x > global_position.x else -1


func _face_player() -> void:
	direction = _get_player_direction()
	animated_sprite.flip_h = direction == 1
	
func _resume_marching() -> void:
	if sees_player:
		speed = 0
		animated_sprite.play("aim")
	else:
		animated_sprite.play("march")
		speed = SPEED
		
func _shoot():
	shooting_point.position.x = abs(shooting_point_x) * direction
	main.create_bullet(direction, shooting_point.global_position, 3)
	var smoke = smoke_particles_scene.instantiate()
	get_parent().add_child(smoke)
	smoke.global_position = shooting_point.global_position
	smoke.emitting = true


func _on_player_checker_body_entered(body: Node2D) -> void:
	if body == player:
		sees_player = true
		speed = 0


func _on_player_checker_body_exited(body: Node2D) -> void:
	if body == player:
		sees_player = false


func _on_animated_sprite_2d_animation_finished() -> void:
	match animated_sprite.animation:
		"turn":
			_face_player()

			if sees_player:
				animated_sprite.play("aim_from_loading")
			else:
				_resume_marching()

		"aim_from_loading":
			if player_in_shooting_range:
				animated_sprite.play("shoot")
				_shoot()
			else:
				can_shoot = true

		"cancel_aim":
			_resume_marching()

		"shoot":
			if sees_player:
				animated_sprite.play("aim_from_loading")
			else:
				_resume_marching()
		"death":
			set_collision_mask_value(2, false)


func _on_shoot_range_body_entered(body: Node2D) -> void:
	if body == player:
		player_in_shooting_range = true


func _on_shoot_range_body_exited(body: Node2D) -> void:
	if body == player:
		player_in_shooting_range = false
		can_shoot = true

func death():
	super.death()
	player_checker.queue_free()
	shoot_range.queue_free()
