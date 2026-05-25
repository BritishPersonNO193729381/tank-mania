extends Node2D

@export var rotation_speed: float = 8.0

# Adjust based on sprite direction
@export var sprite_rotation_offset: float = PI / 2

var player: Node2D = null


func _process(delta):

	# If no target, do nothing
	if player == null:
		return

	var direction = player.global_position - global_position

	# Prevent jitter when extremely close
	if direction.length() < 0.01:
		return

	var target_rotation = direction.angle() + sprite_rotation_offset

	rotation = lerp_angle(
		rotation,
		target_rotation,
		rotation_speed * delta
	)
