extends Area2D

@export var speed: float = 200.0
@export var point_a: NodePath
@export var point_b: NodePath
@export var start_at_b: bool = false
@export var damage: int = 1
@export var damage_interval: float = 0.5

var a_pos: Vector2
var b_pos: Vector2
var target_position: Vector2

var bodies_in_saw: Array = []
var damage_timer: float = 0.0


func _ready() -> void:
	a_pos = get_node(point_a).global_position
	b_pos = get_node(point_b).global_position

	target_position = b_pos if start_at_b else a_pos

	# IMPORTANT: ensure signals are connected
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	# =========================
	# MOVEMENT
	# =========================
	var dir = (target_position - global_position).normalized()
	global_position += dir * speed * delta

	if global_position.distance_to(target_position) < 5.0:
		_switch_target()

	# =========================
	# DAMAGE OVER TIME
	# =========================
	if bodies_in_saw.size() > 0:
		damage_timer -= delta

		if damage_timer <= 0.0:
			for body in bodies_in_saw:
				if body.has_method("take_damage"):
					body.take_damage(damage)

			damage_timer = damage_interval


func _switch_target() -> void:
	if target_position == a_pos:
		target_position = b_pos
	else:
		target_position = a_pos


# =========================
# AREA DETECTION
# =========================

func _on_body_entered(body: Node) -> void:
	if body.has_method("take_damage"):
		bodies_in_saw.append(body)

		# immediate hit on contact
		body.take_damage(damage)
		damage_timer = damage_interval


func _on_body_exited(body: Node) -> void:
	bodies_in_saw.erase(body)
