extends Node2D

var bullet_scene = preload("res://Scenes/bullet.tscn")


@export var light_scene: PackedScene
@export var target_source_id: int = 0
@export var target_atlas_coords: Vector2i = Vector2i(0, 0)

@onready var projectiles: Node2D = $Projectiles
@onready var bg_tile_map: TileMapLayer = $BGTileMap

func _ready():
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
