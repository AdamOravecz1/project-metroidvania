extends PointLight2D

#@export var min_energy: float = 0.5
#@export var max_energy: float = 1.0
#@export var twinkle_speed: float = 5.0
#
#var target_energy: float
#
#func _ready():
	#target_energy = randf_range(min_energy, max_energy)
#
#func _process(delta):
	#if randf() < twinkle_speed * delta:
		#target_energy = randf_range(min_energy, max_energy)
#
	#energy = lerpf(energy, target_energy, delta * 5.0)
