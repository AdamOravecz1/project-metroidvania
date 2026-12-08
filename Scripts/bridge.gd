extends Node2D

var bullet_scene = preload("res://Scenes/bullet.tscn")


@export var light_scene: PackedScene
@export var target_source_id: int = 0
@export var target_atlas_coords: Vector2i = Vector2i(0, 0)

@onready var projectiles: Node2D = $Projectiles
@onready var bg_tile_map: TileMapLayer = $BGTileMap
@onready var tile_map: TileMapLayer = $TileMapLayer

var background_material: ShaderMaterial
var ground_material: ShaderMaterial

var background_positions: PackedVector2Array = []
var background_seeds: PackedFloat32Array = []

var ground_positions: PackedVector2Array = []
var ground_seeds: PackedFloat32Array = []

func _ready():
	print()
	background_material = bg_tile_map.material as ShaderMaterial
	ground_material = tile_map.material as ShaderMaterial
	for cell in bg_tile_map.get_used_cells():
		if bg_tile_map.get_cell_source_id(cell) == target_source_id and bg_tile_map.get_cell_atlas_coords(cell) == target_atlas_coords:
			var light = light_scene.instantiate()
			add_child(light)
			light.position = bg_tile_map.map_to_local(cell)
		
func create_bullet(dir, pos, against):
	call_deferred("_create_bullet", dir, pos, against)



func _create_bullet(dir, pos, against):
	var bullet = bullet_scene.instantiate()
	projectiles.add_child(bullet)
	bullet.setup(dir, pos, against)


func add_blood(position: Vector2) -> void:
	add_layer_blood(background_material, background_positions, background_seeds, position)
	add_layer_blood(ground_material, ground_positions, ground_seeds, position)


func add_layer_blood(material: ShaderMaterial, positions: PackedVector2Array, seeds: PackedFloat32Array, position: Vector2) -> void:
	positions.append(position)
	seeds.append(randf() * 1000.0)

	if positions.size() > 1024:
		positions.remove_at(0)
		seeds.remove_at(0)

	material.set_shader_parameter("hit_count", positions.size())
	material.set_shader_parameter("hit_positions", positions)
	material.set_shader_parameter("hit_seeds", seeds)
