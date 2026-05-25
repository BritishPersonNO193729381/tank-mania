extends Node2D

@export var bullet_scene: PackedScene
@export var fire_rate: float = 1.0
@export var detection_range: float = 600.0
@export var rotation_speed: float = 4.0


# =====================================================
# DEBUG TOGGLE
# =====================================================

@export var debug_mode: bool = true

func dprint(msg) -> void:
	if debug_mode:
		print(msg)


# =====================================================
# ROTATION OFFSETS
# =====================================================

@export var sprite_rotation_offset: float = 0.0
@export var bullet_rotation_offset: float = 0.0


# =====================================================
# PATROL SETTINGS
# =====================================================

@export var point_a: NodePath
@export var point_b: NodePath
@export var patrol_speed: float = 100.0


# =====================================================
# HEALTH SYSTEM
# =====================================================

@export var max_health: int = 3

var health: int
var dead := false


# =====================================================
# NODE REFERENCES
# =====================================================

@onready var head: Node2D = $Turret_Head
@onready var muzzle: Node2D = $Turret_Head/Muzzle
@onready var los_ray: RayCast2D = $Turret_Head/CheckWalls
@onready var hurtbox: Area2D = $Turret_Hurtbox


# =====================================================
# STATE
# =====================================================

var player: Node2D = null
var can_shoot := true

var a_pos: Vector2
var b_pos: Vector2
var target_position: Vector2
var has_patrol := false

# save original spawn position
var start_position: Vector2


# =====================================================
# READY
# =====================================================

func _ready() -> void:

	print("Hurtbox monitoring:", hurtbox.monitoring)
	print("Hurtbox monitorable:", hurtbox.monitorable)
	print("Hurtbox layer:", hurtbox.collision_layer)
	print("Hurtbox mask:", hurtbox.collision_mask)

	dprint("🟢 TURRET READY: " + str(name))

	health = max_health

	# Save original position for resets
	start_position = global_position

	# =================================================
	# RESETTABLE GROUP
	# =================================================

	add_to_group("Resettable")

	# =================================================
	# CONNECT HURTBOX
	# =================================================

	if hurtbox and not hurtbox.area_entered.is_connected(_on_hurtbox_area_entered):
		hurtbox.area_entered.connect(_on_hurtbox_area_entered)

	# =================================================
	# FIND PLAYER
	# =================================================

	_find_player()

	# =================================================
	# PATROL SETUP
	# =================================================

	has_patrol = (
		point_a != NodePath("")
		and point_b != NodePath("")
	)

	if has_patrol and has_node(point_a) and has_node(point_b):

		a_pos = get_node(point_a).global_position
		b_pos = get_node(point_b).global_position

		target_position = b_pos


# =====================================================
# RESET / RE-ARM LOGIC
# =====================================================

func reset_object() -> void:

	dead = false

	health = max_health

	visible = true

	set_process(true)

	hurtbox.monitoring = true

	can_shoot = true

	# Reset position
	global_position = start_position

	# Reset patrol target
	if has_patrol:
		target_position = b_pos

	dprint("🔄 Turret reset: " + str(name))


# =====================================================
# MAIN LOOP
# =====================================================

func _process(delta: float) -> void:

	if dead:
		return

	if player == null or !is_instance_valid(player):

		_find_player()

		if player == null:
			return

	if has_patrol:
		_patrol(delta)

	var distance = global_position.distance_to(player.global_position)
	var sees_player = has_line_of_sight()

	if distance <= detection_range and sees_player:

		_aim_head(delta)

		if can_shoot:
			_shoot()


# =====================================================
# PLAYER FINDING
# =====================================================

func _find_player() -> void:

	player = get_tree().get_first_node_in_group("Player") as Node2D


# =====================================================
# LINE OF SIGHT
# =====================================================

func has_line_of_sight() -> bool:

	if player == null:
		return false

	los_ray.target_position = los_ray.to_local(player.global_position)
	los_ray.force_raycast_update()

	if !los_ray.is_colliding():
		return true

	return los_ray.get_collider() == player


# =====================================================
# PATROL
# =====================================================

func _patrol(delta: float) -> void:

	var dir = (target_position - global_position).normalized()

	global_position += dir * patrol_speed * delta

	if global_position.distance_to(target_position) < 5.0:

		target_position = (
			a_pos if target_position == b_pos else b_pos
		)


# =====================================================
# AIMING
# =====================================================

func _aim_head(delta: float) -> void:

	var direction = player.global_position - head.global_position

	var target_angle = direction.angle()

	target_angle += sprite_rotation_offset

	head.global_rotation = lerp_angle(
		head.global_rotation,
		target_angle,
		rotation_speed * delta
	)


# =====================================================
# SHOOTING
# =====================================================

func _shoot() -> void:

	if bullet_scene == null:
		return

	can_shoot = false

	var bullet = bullet_scene.instantiate()

	get_tree().current_scene.add_child(bullet)

	bullet.global_position = muzzle.global_position

	var fire_direction = Vector2.RIGHT.rotated(
		head.global_rotation + bullet_rotation_offset
	)

	bullet.direction = fire_direction.normalized()

	bullet.rotation = fire_direction.angle()

	await get_tree().create_timer(fire_rate).timeout

	can_shoot = true


# =====================================================
# DAMAGE SYSTEM
# =====================================================

func take_damage(amount: int) -> void:

	if dead:
		return

	health -= amount

	dprint("💥 Turret hit! HP: " + str(health))

	if health <= 0:
		die()


func die() -> void:

	if dead:
		return

	dead = true

	dprint("☠ TURRET DESTROYED: " + str(name))

	visible = false

	set_process(false)

	hurtbox.monitoring = false


# =====================================================
# GROUP-BASED HURTBOX DETECTION
# =====================================================

func _on_hurtbox_area_entered(area: Area2D) -> void:

	print("🔥 HIT DETECTED:", area.name)

	if dead:
		return

	if area.is_in_group("Bullet"):

		if "damage" in area:
			take_damage(area.damage)

		# destroy bullet on impact
		area.queue_free()
