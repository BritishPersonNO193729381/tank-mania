extends Area2D

@export var victory_ui_path: NodePath

var activated := false


func _on_end_flag_body_entered(body: Node2D) -> void:

	if activated:
		return

	if body.is_in_group("Player"):

		activated = true

		var victory_ui = get_node(victory_ui_path)

		victory_ui.show_victory_screen()
