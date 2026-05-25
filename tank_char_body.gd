extends CharacterBody2D

@export var move_speed := 120.0
@export var rotation_speed := 3.0

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var turret_pivot: Node2D = $Tank_Body/TurretPivot

var player: Node2D = null


func _physics_process(delta):

	# No player detected
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Update navigation target every frame
	nav_agent.target_position = player.global_position

	# Debug (optional but useful)
	# print(nav_agent.is_target_reachable(), nav_agent.is_navigation_finished())

	# If we reached the destination, stop moving
	if nav_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Get next path position from NavigationAgent
	var next_position = nav_agent.get_next_path_position()

	# Calculate movement direction
	var direction = (next_position - global_position).normalized()

	# Apply movement
	velocity = direction * move_speed

	# IMPORTANT: feed velocity into navigation agent (fixes many "not moving" issues)
	nav_agent.set_velocity(velocity)

	# Smooth body rotation toward movement direction
	if velocity.length() > 0.01:
		rotation = lerp_angle(
			rotation,
			velocity.angle(),
			rotation_speed * delta
		)

	# Rotate turret toward player
	if player:
		turret_pivot.look_at(player.global_position)

	# Move character
	move_and_slide()


func _on_player_detection_body_entered(body):
	print("DETECTED:", body.name)

	if body.is_in_group("player"):
		print("PLAYER ASSIGNED INTO PLAYER GROUP")
		player = body


func _on_player_detection_body_exited(body):

	if body == player:
		player = null
