extends Node2D

@export var rotation_speed: float = 8.0

# Adjust this if your turret sprite is not facing RIGHT by default
@export var sprite_rotation_offset: float = 0.0


func _process(delta: float) -> void:

	# =========================
	# MOUSE AIMING
	# =========================

	var mouse_position = get_global_mouse_position()

	# World-space direction to mouse
	var direction = mouse_position - global_position

	# Prevent tiny jitter near center
	if direction.length_squared() < 0.0001:
		return


	# =========================
	# TARGET ROTATION
	# =========================

	var target_rotation = (
		direction.angle()
		+ sprite_rotation_offset
	)

	# Frame-rate independent smoothing
	var t = 1.0 - exp(-rotation_speed * delta)


	# =========================
	# GLOBAL ROTATION FIX
	# =========================
	#
	# Using global_rotation prevents
	# parent tank rotation from
	# interfering with turret aim.
	#

	global_rotation = lerp_angle(
		global_rotation,
		target_rotation,
		t
	)
