extends StaticBody2D

@export var required_key: String = "segment_1"

# save original state
var unlocked := false


# =====================================================
# READY
# =====================================================

func _ready() -> void:

	# add to reset system
	add_to_group("Resettable")


# =====================================================
# UNLOCK LOGIC
# =====================================================

func _on_unlocking_body_entered(body: Node2D) -> void:

	# already unlocked
	if unlocked:
		return

	if body.is_in_group("Player"):

		if body.use_key(required_key):

			print("🚪 Unlocked:", required_key)

			unlocked = true

			# hide instead of queue_free
			visible = false

			# disable collisions
			process_mode = Node.PROCESS_MODE_DISABLED

			if has_node("CollisionShape2D"):
				$CollisionShape2D.disabled = true


# =====================================================
# RESET SYSTEM
# =====================================================

func reset_object() -> void:

	unlocked = false

	visible = true

	process_mode = Node.PROCESS_MODE_INHERIT

	# re-enable collision
	if has_node("CollisionShape2D"):
		$CollisionShape2D.disabled = false

	print("🔄 Door reset:", name)
