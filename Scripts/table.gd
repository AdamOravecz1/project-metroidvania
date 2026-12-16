
@tool
extends AnimatedSprite2D

const TABLE = preload("res://Sprites/Table.png")
const TABLEWITHCLOTH = preload("res://Sprites/TableWithCloth.png")

enum TableSkin {
	TABLE,
	TABLE_WITH_CLOTH
}

@export var skin: TableSkin = TableSkin.TABLE:
	set(value):
		skin = value
		change_skin()

@export var health := 5

var broken := false
var player_inside := false

var original_frames: SpriteFrames

@onready var static_body: StaticBody2D = $StaticBody2D
@onready var fall_checker: Area2D = $FallChecker
@onready var hit_checker: Area2D = $HitChecker


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	original_frames = sprite_frames.duplicate(true)
	change_skin()


func change_skin() -> void:
	if not is_inside_tree():
		return

	var new_texture: Texture2D

	match skin:
		TableSkin.TABLE:
			new_texture = TABLE
		TableSkin.TABLE_WITH_CLOTH:
			new_texture = TABLEWITHCLOTH

	var source_frames: SpriteFrames

	if Engine.is_editor_hint():
		source_frames = sprite_frames
	else:
		if original_frames == null:
			return
		source_frames = original_frames

	var new_frames = source_frames.duplicate(true)

	for animation in new_frames.get_animation_names():
		for i in range(new_frames.get_frame_count(animation)):
			var old_frame = new_frames.get_frame_texture(animation, i)

			if old_frame is AtlasTexture:
				var new_frame = old_frame.duplicate()
				new_frame.atlas = new_texture
				new_frames.set_frame(animation, i, new_frame)

	sprite_frames = new_frames


func _on_fall_checker_body_entered(body: Node2D) -> void:
	if body.get_collision_mask_value(2):
		if body.velocity.y > 400:
			player_inside = true
			await get_tree().create_timer(0.15, false).timeout
			if player_inside:
				destroy()


func _on_fall_checker_body_exited(body: Node2D) -> void:
	player_inside = false


func _on_hit_checker_area_entered(area: Area2D) -> void:
	if health > 0:
		stop()
		play("hit")
		for i in get_children():
			if i.has_method("hit"):
				i.hit()
		health -= 1
		if health <= 0:
			destroy()


func destroy() -> void:
	play("crack")
	await animation_finished
	static_body.call_deferred("queue_free")
	for i in get_children():
		if i.has_method("destroy"):
			i.destroy()
	fall_checker.queue_free()
	hit_checker.queue_free()
	play("break")
