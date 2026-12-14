
@tool
extends StaticBody2D

const CHAIN_LINK_SCENE = preload("res://Scenes/chain_link.tscn")
const HANGING_LAMP_SCENE = preload("res://Scenes/hanging_lamp.tscn")

@export_range(0, 100, 1) var chain_length: int = 5:
	set(value):
		chain_length = value
		if is_inside_tree():
			generate_chain()
			
@export var lamp : bool = false:
	set(value):
		lamp = value
		if is_inside_tree():
			generate_chain()


func _ready():
	generate_chain()


func generate_chain():
	# Remove previously generated links and joints
	for child in get_children():
		if child.name.begins_with("GeneratedLink_") or child.name.begins_with("GeneratedJoint_"):
			remove_child(child)
			child.free()

	var links: Array[RigidBody2D] = []

	# Generate chainlinks
	for i in range(chain_length + (1 if lamp else 0)):
		var link: RigidBody2D

		# Spawn lamp as the last link
		if lamp and i == chain_length:
			link = HANGING_LAMP_SCENE.instantiate() as RigidBody2D
			link.mass = 8
			link.collision_mask = 65

		else:
			link = CHAIN_LINK_SCENE.instantiate() as RigidBody2D

			if i % 2 == 0:
				link.starting_frame = 11 # Front
			else:
				link.starting_frame = 3 # Back

			# Make the last chain link heavier if there's no lamp
			if i == chain_length - 1 and not lamp:
				link.mass = 8
				link.collision_mask = 65

		link.name = "GeneratedLink_%02d" % i
		link.position = Vector2(0, i * 4)
		link.chain_index = i

		add_child(link)

		if Engine.is_editor_hint():
			link.owner = get_tree().edited_scene_root

		links.append(link)

	# Generate pinjoints only at runtime
	if Engine.is_editor_hint():
		return

	for i in range(links.size()):
		var joint = PinJoint2D.new()

		joint.name = "GeneratedJoint_%02d" % i
		joint.position = Vector2(0, i * 4)
		joint.angular_limit_enabled = true
		joint.angular_limit_lower = -180
		joint.angular_limit_upper = 180

		add_child(joint)

		if i == 0:
			joint.node_a = joint.get_path_to(self)
		else:
			joint.node_a = joint.get_path_to(links[i - 1])

		joint.node_b = joint.get_path_to(links[i])
