extends CharacterBody2D

@export var move_speed: float = 1200.0
@export var rotation_speed: float = 2.5
@export var max_health: int = 3

var health: int
var dead := false
var keys: Array[String] = []

signal health_changed(current_health: int)
signal player_died

@onready var tank_visual: Node2D = $Tank_Visuals


# ===================================
# CHECKPOINT SYSTEM (LEGACY WRAPPER)
# ===================================
# Optional: still called by old checkpoints, but now forwards to GameStates

func set_checkpoint(new_checkpoint: Vector2, checkpoint_node: Node = null) -> void:
	GameStates.current_checkpoint_position = new_checkpoint

	# deactivate previous checkpoint if needed
	if GameStates.current_checkpoint != null and GameStates.current_checkpoint != checkpoint_node:
		if GameStates.current_checkpoint.has_method("deactivated"):
			GameStates.current_checkpoint.deactivated()

	GameStates.current_checkpoint = checkpoint_node

	print("📍 Checkpoint Updated:", new_checkpoint)


# ===================================
# KEY LOGIC
# ===================================

func add_key(key_id: String) -> void:
	if !keys.has(key_id):
		keys.append(key_id)

	print("🔑 Picked up:", key_id)


func has_key(key_id: String) -> bool:
	return keys.has(key_id)


func use_key(key_id: String) -> bool:
	if has_key(key_id):
		keys.erase(key_id)
		return true

	return false


# ==============================
# READY
# ==============================

func _ready() -> void:
	add_to_group("Player")

	health = max_health

	# ensure checkpoint exists
	if GameStates.current_checkpoint_position == Vector2.ZERO:
		GameStates.current_checkpoint_position = global_position

	emit_signal("health_changed", health)


# ==============================
# MOVEMENT
# ==============================

func _physics_process(delta: float) -> void:

	if dead:
		return

	if Input.is_action_pressed("A-Press!TurnLeft!") or Input.is_action_pressed("Left-Key"):
		if GameStates.input_locked:
			return
		tank_visual.rotation -= rotation_speed * delta

	if Input.is_action_pressed("D-Press!TurnRight!") or Input.is_action_pressed("Right-Key"):
		if GameStates.input_locked:
			return
		tank_visual.rotation += rotation_speed * delta

	var move_direction := Vector2.ZERO

	if Input.is_action_pressed("W-Press!Forward!") or Input.is_action_pressed("Up-Key"):
		if GameStates.input_locked:
			return
		move_direction = Vector2.UP.rotated(tank_visual.rotation)

	if Input.is_action_pressed("S-Press!Backward!") or Input.is_action_pressed("Down-Key"):
		if GameStates.input_locked:
			return
		move_direction = Vector2.DOWN.rotated(tank_visual.rotation)

	velocity = move_direction * move_speed
	move_and_slide()


# =========================
# HEALTH SYSTEM
# =========================

func take_damage(amount: int) -> void:

	if dead:
		return

	health -= amount
	health = max(health, 0)

	print("💔 Player took damage:", amount, "Health:", health)

	emit_signal("health_changed", health)

	if health <= 0:
		die()


func die() -> void:

	if dead:
		return

	dead = true

	print("☠ Player destroyed!")

	velocity = Vector2.ZERO

	emit_signal("player_died")


func respawn() -> void:

	print("🔄 Respawning player")

	dead = false
	velocity = Vector2.ZERO

	# 🔥 IMPORTANT CHANGE: use GameStates checkpoint
	global_position = GameStates.current_checkpoint_position

	health = max_health

	emit_signal("health_changed", health)


# ===========================
# HEAL PICKUP
# ===========================

func heal(amount: int) -> void:
	health = min(health + amount, max_health)

	print("Healed! HP:", health)

	emit_signal("health_changed", health)
