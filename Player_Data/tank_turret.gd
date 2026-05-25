extends Node2D

@export var projectile: PackedScene
@export var fire_rate: float = 0.15

@onready var muzzle = $Muzzle

var can_shoot: bool = true


func _process(_delta: float) -> void:
	if GameStates.input_locked:
		return

	if Input.is_action_pressed("shoot"):
		try_shoot()


func try_shoot() -> void:
	if not can_shoot:
		return

	shoot()
	can_shoot = false

	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true


func shoot() -> void:
	if projectile == null:
		print("No projectile assigned!")
		return
		
	if GameStates.input_locked:
		return

	var bullet = projectile.instantiate()
	get_tree().current_scene.add_child(bullet)

	bullet.global_position = muzzle.global_position

	# ✅ correct muzzle forward direction
	var dir: Vector2 = muzzle.global_transform.x.normalized()

	bullet.direction = dir
	bullet.rotation = dir.angle()
