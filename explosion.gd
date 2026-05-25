extends Area2D

@export var explosion_delay: float = 0.6
@export var damage: int = 50

@onready var trigger_area: Area2D = $Trigger_Area
@onready var explosion_area: Area2D = $Explosion_Area

var triggered := false


func _ready() -> void:
	explosion_area.monitoring = false


func _on_trigger_area_body_entered(body: Node2D) -> void:
	if triggered:
		return

	if body.is_in_group("player"):
		triggered = true
		print("Mine triggered!")

		await get_tree().create_timer(explosion_delay).timeout
		explode()


func explode() -> void:
	print("BOOM!")

	explosion_area.monitoring = true

	await get_tree().physics_frame

	for body in explosion_area.get_overlapping_bodies():
		if body.is_in_group("player"):
			print("Player damaged!")
			# body.take_damage(damage)

	await get_tree().create_timer(0.05).timeout
	queue_free()
