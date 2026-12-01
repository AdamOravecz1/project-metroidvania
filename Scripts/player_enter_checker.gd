extends Area2D

@onready var fg_tile_map = get_parent()

var fade_tween: Tween
var rectangle_tween: Tween
var transition_id := 0


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return

	transition_id += 1

	if fade_tween and fade_tween.is_running():
		fade_tween.kill()

	if rectangle_tween and rectangle_tween.is_running():
		rectangle_tween.kill()

	fade_tween = get_tree().create_tween()
	fade_tween.tween_property(fg_tile_map, "self_modulate", Color(0, 0, 0, 0), 0.5)

	for black_rectangle in fg_tile_map.get_children():
		black_rectangle.modulate = Color(0, 0, 0, 0)
		black_rectangle.visible = false


func _on_body_exited(body: Node2D) -> void:
	if body.name != "Player":
		return

	transition_id += 1
	var current_transition = transition_id


	if fade_tween and fade_tween.is_running():
		fade_tween.kill()

	if rectangle_tween and rectangle_tween.is_running():
		rectangle_tween.kill()

	fade_tween = get_tree().create_tween()
	fade_tween.tween_property(fg_tile_map, "self_modulate", Color(1, 1, 1, 1), 0.5)

	await get_tree().create_timer(0.25).timeout

	if current_transition != transition_id:
		return

	rectangle_tween = get_tree().create_tween()

	for black_rectangle in fg_tile_map.get_children():
		black_rectangle.visible = true
		rectangle_tween.parallel().tween_property(black_rectangle, "modulate", Color(1, 1, 1, 1), 0.5)
