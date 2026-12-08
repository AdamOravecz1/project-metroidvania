
extends Node2D

@export var world_origin := Vector2.ZERO
@export var base_radius := 4.0
@export_range(0, 20) var droplet_count := 5

@onready var mask_viewport: SubViewport = get_parent() as SubViewport

var pending_stamps: Array[Dictionary] = []



func _ready() -> void:
	position = Vector2.ZERO
	mask_viewport.transparent_bg = true

	mask_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	mask_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func add_hit(world_position: Vector2, seed_value: int = -1) -> void:
	var rng := RandomNumberGenerator.new()

	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value

	var polygon := PackedVector2Array()
	var point_count := 16

	for i in range(point_count):
		var angle := TAU * float(i) / float(point_count)
		var radius := base_radius * rng.randf_range(0.65, 1.2)

		polygon.append(Vector2(cos(angle), sin(angle)) * radius)

	var droplets := PackedVector3Array()

	for i in range(droplet_count):
		var angle := rng.randf_range(0.0, TAU)
		var distance := rng.randf_range(base_radius * 0.8, base_radius * 2.0)
		var radius := rng.randf_range(0.5, 1.5)

		var position := Vector2(cos(angle), sin(angle)) * distance
		

		droplets.append(Vector3(position.x, position.y, radius))
		
	var local_position := world_position - world_origin
	pending_stamps.append({
		"position": local_position,
		"rotation": rng.randf_range(0.0, TAU),
		"scale": rng.randf_range(0.8, 1.25),
		"polygon": polygon,
		"droplets": droplets
	})

	queue_redraw()

	mask_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func _draw() -> void:
	for stamp in pending_stamps:
		var position: Vector2 = stamp["position"]
		var rotation: float = stamp["rotation"]
		var scale: float = stamp["scale"]

		draw_set_transform(position, rotation, Vector2.ONE * scale)

		draw_colored_polygon(stamp["polygon"], Color.WHITE)

		for droplet in stamp["droplets"]:
			draw_circle(
				Vector2(droplet.x, droplet.y),
				droplet.z,
				Color.WHITE
			)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	pending_stamps.clear()
