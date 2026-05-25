extends CanvasLayer

@onready var restart_button: Button = $CenterContainer/Panel/VBoxContainer/restart_button
@onready var animation_player: AnimationPlayer = $Death_Animations

var player: CharacterBody2D


# =====================================================
# DEBUG INPUTS
# =====================================================

@export var debug_input := true

func dprint(msg: String) -> void:
	if debug_input:
		print(msg)


func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:
		dprint("GLOBAL CLICK DETECTED")


# =====================================================
# READY
# =====================================================

func _ready() -> void:

	dprint("Button connections: " + str(restart_button.pressed.get_connections()))
	dprint("UI SCRIPT LOADED")

	visible = false

	# IMPORTANT: UI must still process even when paused/locked
	process_mode = Node.PROCESS_MODE_ALWAYS

	restart_button.disabled = false
	restart_button.mouse_filter = Control.MOUSE_FILTER_STOP

	if not restart_button.pressed.is_connected(_on_restart_button_pressed):
		restart_button.pressed.connect(_on_restart_button_pressed)


# =====================================================
# SHOW DEATH SCREEN
# =====================================================

func show_death_screen(target_player: CharacterBody2D) -> void:

	dprint("☠ Showing death screen")

	player = target_player

	visible = true

	# 🔥 GLOBAL LOCK: stops shooting / gameplay input
	GameStates.input_locked = true

	process_mode = Node.PROCESS_MODE_ALWAYS

	animation_player.play("fade_in")


# =====================================================
# INPUT CHECK
# =====================================================

func _process(delta: float) -> void:

	if visible and Input.is_action_just_pressed("R-Press!Restart"):
		restart_game()


# =====================================================
# BUTTON
# =====================================================

func _on_restart_button_pressed() -> void:

	dprint("🔥 Restart Button Pressed!")
	dprint("Button signal successfully fired")

	restart_game()


# =====================================================
# RESTART LOGIC
# =====================================================

func restart_game() -> void:

	dprint("🔄 Restarting game")

	# =================================================
	# RESET ALL RESETTABLE OBJECTS
	# =================================================

	get_tree().call_group("Resettable", "reset_object")

	# =================================================
	# RESPAWN PLAYER
	# =================================================

	if player:
		player.respawn()

	# =================================================
	# UI / ANIMATION
	# =================================================

	animation_player.play("fade_out")

	await animation_player.animation_finished

	# =================================================
	# RESTORE GAME INPUT
	# =================================================

	GameStates.input_locked = false

	GameStates.hide_ui = false

	visible = false
