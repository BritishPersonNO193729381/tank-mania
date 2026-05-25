extends Area2D

var activated := false

func _on_checkpoint_body_entered(body: Node2D) -> void:

	if not body.is_in_group("Player"):
		return

	# If another checkpoint was already active, deactivate it
	if GameStates.current_checkpoint != null:
		GameStates.current_checkpoint.deactivated()

	# Activate this one
	GameStates.current_checkpoint = self
	GameStates.current_checkpoint_position = global_position

	activated = true

	print("✅ Checkpoint Activated:", name)

func deactivated() -> void:
	activated = false
	print("❌ Checkpoint deactivated:", name)
