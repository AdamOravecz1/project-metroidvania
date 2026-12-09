
extends Node2D

var bullet_scene = preload("res://Scenes/bullet.tscn")

@export var light_scene: PackedScene
@export var target_source_id: int = 0
@export var target_atlas_coords: Vector2i = Vector2i(0, 0)

@onready var projectiles: Node2D = $Projectiles

@onready var bg_tile_map: TileMapLayer = $BGTileMap
@onready var tile_map: TileMapLayer = $TileMapLayer

@onready var blood_viewport: SubViewport = $BloodMaskViewport
@onready var blood_painter: Node2D = $BloodMaskViewport/BloodMaskPainter

@onready var protection_viewport: SubViewport = $BloodProtectionViewport
@onready var blood_protection_painter: Node2D = $BloodProtectionViewport/BloodProtectionPainter

@onready var bounds_top_left: Marker2D = $MapBoundsTopLeft
@onready var bounds_bottom_right: Marker2D = $MapBoundsBottomRight

var background_material: ShaderMaterial
var ground_material: ShaderMaterial

var map_origin: Vector2
var map_size: Vector2


func _ready() -> void:
	setup_map_bounds()
	setup_blood_shader()
	setup_blood_protection()

	background_material = bg_tile_map.material as ShaderMaterial
	ground_material = tile_map.material as ShaderMaterial

	setup_lights()


func setup_map_bounds() -> void:
	map_origin = bounds_top_left.global_position
	map_size = bounds_bottom_right.global_position - map_origin

	if map_size.x <= 0.0 or map_size.y <= 0.0:
		push_error("Invalid map boundaries! Bottom-right must be below and right of top-left.")
		return

	blood_viewport.size = Vector2i(
		ceil(map_size.x),
		ceil(map_size.y)
	)

	blood_painter.world_origin = map_origin
	
	protection_viewport.size = blood_viewport.size
	blood_protection_painter.world_origin = map_origin
	

	print("Blood map origin: ", map_origin)
	print("Blood map size: ", map_size)
	print("Blood map end: ", map_origin + map_size)


func setup_blood_shader() -> void:
	var blood_texture: Texture2D = blood_viewport.get_texture()

	var materials: Array[ShaderMaterial] = [
		bg_tile_map.material as ShaderMaterial,
		tile_map.material as ShaderMaterial
	]

	for material in materials:
		if material == null:
			push_warning("A TileMapLayer is missing its ShaderMaterial!")
			continue

		material.set_shader_parameter("blood_mask", blood_texture)
		material.set_shader_parameter("blood_origin", map_origin)
		material.set_shader_parameter("blood_size", map_size)
		
		

func setup_blood_protection() -> void:
	for cell in bg_tile_map.get_used_cells():
		var tile_data = bg_tile_map.get_cell_tile_data(cell)

		if tile_data == null:
			continue

		var polygon_count = tile_data.get_collision_polygons_count(1)

		for i in range(polygon_count):
			var polygon = tile_data.get_collision_polygon_points(1, i)


			var world_polygon := PackedVector2Array()
			var tile_center = bg_tile_map.map_to_local(cell)
			
			print("Tile center: ", tile_center)
			print("Polygon: ", polygon)
			print("Tile size: ", bg_tile_map.tile_set.tile_size)

			for point in polygon:
				var world_point = bg_tile_map.to_global(tile_center + point)
				world_polygon.append(world_point)

			blood_protection_painter.add_polygon(world_polygon)

	var materials: Array[ShaderMaterial] = [
		bg_tile_map.material as ShaderMaterial,
		tile_map.material as ShaderMaterial
	]

	for mat in materials:
		if mat == null:
			continue

		mat.set_shader_parameter(
			"protection_mask",
			protection_viewport.get_texture()
		)


func setup_lights() -> void:
	if light_scene == null:
		return

	for cell in bg_tile_map.get_used_cells():
		if bg_tile_map.get_cell_source_id(cell) == target_source_id:
			if bg_tile_map.get_cell_atlas_coords(cell) == target_atlas_coords:
				var light = light_scene.instantiate()
				add_child(light)
				light.position = bg_tile_map.map_to_local(cell)


func create_bullet(dir, pos, against) -> void:
	call_deferred("_create_bullet", dir, pos, against)


func _create_bullet(dir, pos, against) -> void:
	var bullet = bullet_scene.instantiate()
	projectiles.add_child(bullet)
	bullet.setup(dir, pos, against)


func add_blood_hit(hit_position: Vector2) -> void:
	blood_painter.add_hit(hit_position)


func add_blood_hit_with_seed(hit_position: Vector2, seed_value: int) -> void:
	blood_painter.add_hit(hit_position, seed_value)
