extends Area2D

@export var speed: float = 900.0
@export var damage: int = 1
@export var max_bounces: int = 2

enum Team { PLAYER, ENEMY }
@export var team: Team = Team.ENEMY

var direction: Vector2 = Vector2.ZERO
var shooter: Node = null

var bounce_count: int = 0
var hit_cooldown := false


func _ready() -> void:

	print("Bullet layer:", collision_layer)
	print("Bullet mask:", collision_mask)

	direction = direction.normalized()

	# ✅ ensure sprite starts aligned with direction
	rotation = direction.angle()

	print("Bullet spawned at:", global_position)


func _physics_process(delta: float) -> void:
	var space_state = get_world_2d().direct_space_state

	var from = global_position
	var to = global_position + direction * speed * delta

	var query = PhysicsRayQueryParameters2D.create(from, to)
	query.exclude = [self, shooter]

	var result = space_state.intersect_ray(query)

	# =========================
	# NO COLLISION → MOVE
	# =========================
	if result.is_empty():
		global_position = to
		return

	var collider = result["collider"]
	global_position = result["position"]

	# =========================
	# WALL BOUNCE
	# =========================
	if collider.is_in_group("Walls"):
		bounce_count += 1

		if bounce_count > max_bounces:
			queue_free()
			return

		var normal: Vector2 = result["normal"]

		# 🔁 bounce physics direction
		direction = direction.bounce(normal).normalized()

		# 🎯 IMPORTANT FIX: rotate sprite to match new direction
		rotation = direction.angle()

		return

	# =========================
	# HIT COOLDOWN
	# =========================
	if hit_cooldown:
		return

	hit_cooldown = true
	await get_tree().process_frame
	hit_cooldown = false

	# =========================
	# DAMAGE LOGIC
	# =========================
	if team == Team.PLAYER:
		if collider.is_in_group("Enemies") and collider.has_method("take_damage"):
			collider.take_damage(damage)
			queue_free()

	elif team == Team.ENEMY:
		if collider.is_in_group("Player") and collider.has_method("take_damage"):
			collider.take_damage(damage)
			queue_free()
