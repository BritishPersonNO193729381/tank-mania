extends Area2D

@export var explosion_delay: float = 0.6
@export var damage: int = 1

@onready var explosion_area: Area2D = $Explosion_Area

var triggered := false


# =====================================================
# READY
# =====================================================

func _ready() -> void:

	add_to_group("Resettable")

	print("🟢 Mine _ready() called")

	explosion_area.monitoring = false
	monitoring = true

	# PLAYER TRIGGER
	body_entered.connect(_on_body_entered)

	# BULLET TRIGGER
	area_entered.connect(_on_bullet_trigger_mine)

# =========================
# Re-arm Logic
# =========================

func reset_object() -> void:

	triggered = false

	visible = true

	monitoring = true

	explosion_area.monitoring = false

	print("🔄 Mine reset:", name)

# =====================================================
# PLAYER TRIGGER (BODY)
# =====================================================

func _on_body_entered(body: Node2D) -> void:

	if triggered:
		return

	if body.is_in_group("Player"):
		print("⚡ Mine triggered by PLAYER:", body.name)
		trigger_mine()


# =====================================================
# BULLET TRIGGER (AREA)
# =====================================================

func _on_bullet_trigger_mine(area: Area2D) -> void:

	if triggered:
		return

	if area.is_in_group("Bullet"):
		print("💥 Mine triggered by BULLET:", area.name)

		trigger_mine()

		# optional: destroy bullet
		area.queue_free()


# =====================================================
# CORE TRIGGER FUNCTION
# =====================================================

func trigger_mine() -> void:

	if triggered:
		return

	triggered = true

	print("💣 Mine armed")

	monitoring = false

	await get_tree().create_timer(explosion_delay).timeout

	explode()


# =====================================================
# EXPLOSION
# =====================================================

func explode() -> void:
	print("💥 EXPLODE FUNCTION CALLED")

	explosion_area.monitoring = true
	await get_tree().process_frame
	await get_tree().physics_frame

	var bodies = explosion_area.get_overlapping_bodies()

	for body in bodies:
		if body.is_in_group("Player"):
			if body.has_method("take_damage"):
				body.take_damage(damage)

	# ❌ REMOVE THIS
	# queue_free()

	visible = false
	monitoring = false
	explosion_area.monitoring = false
