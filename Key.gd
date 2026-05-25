extends Area2D

@export var key_id: String = "segment_1"

# =====================================================
# STATE
# =====================================================

var collected := false


# =====================================================
# READY
# =====================================================

func _ready() -> void:

	# Add to reset system
	add_to_group("Resettable")


# =====================================================
# KEY PICKUP
# =====================================================

func _on_key_body_entered(body: Node2D) -> void:

	if collected:
		return

	if body.is_in_group("Player"):

		body.add_key(key_id)

		collected = true

		print("🗝 Key collected:", key_id)

		# Hide instead of deleting
		visible = false

		monitoring = false


# =====================================================
# RESET SYSTEM
# =====================================================

func reset_object() -> void:

	collected = false

	visible = true

	monitoring = true

	print("🔄 Key reset:", name)
