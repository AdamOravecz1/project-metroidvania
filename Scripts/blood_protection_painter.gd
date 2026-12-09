
extends Node2D

@export var world_origin := Vector2.ZERO

@onready var protection_viewport: SubViewport = get_parent()

var pending_polygons: Array[PackedVector2Array] = []

func add_polygon(world_polygon: PackedVector2Array) -> void:
	var local_polygon := PackedVector2Array()

	for point in world_polygon:
		local_polygon.append(point - world_origin)

	pending_polygons.append(local_polygon)
	queue_redraw()

	protection_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _draw() -> void:
	for polygon in pending_polygons:
		draw_colored_polygon(polygon, Color.WHITE)

	pending_polygons.clear()
