extends Node2D

@export var projectile: PackedScene
@export var fire_rate: float = 0.8  # enemies usually shoot slower than players

@onready var muzzle = $Muzzle

var can_shoot: bool = true
var player: Node2D = null


func _process(_delta):

	# Only shoot if we have a target
	if player == null:
		return

	try_shoot()


func try_shoot():

	if not can_shoot:
		return

	shoot()

	can_shoot = false

	await get_tree().create_timer(fire_rate).timeout

	can_shoot = true


func shoot():

	if projectile == null:
		print("No projectile assigned!")
		return

	var bullet = projectile.instantiate()
	get_tree().current_scene.add_child(bullet)

	bullet.global_position = muzzle.global_position

	# Shoot toward player instead of fixed UP direction
	var dir = (player.global_position - muzzle.global_position).normalized()

	bullet.direction = dir

	bullet.rotation = dir.angle()
