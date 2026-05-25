extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var exit_button: Button = $CenterContainer/Panel/VBoxContainer/Close_Game

var victory_active := false

@export var debug_input := true

func dprint(msg: String) -> void:
	if debug_input:
		print(msg)


func _ready() -> void:

	dprint("🏆 Victory screen loaded")
	dprint("Button connections: " + str(exit_button.pressed.get_connections()))

	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

	exit_button.disabled = false
	exit_button.mouse_filter = Control.MOUSE_FILTER_STOP

	if not exit_button.pressed.is_connected(_on_close_game_button_pressed):
		exit_button.pressed.connect(_on_close_game_button_pressed)


func show_victory_screen() -> void:

	if victory_active:
		return
	
	GameStates.hide_ui = true

	victory_active = true

	dprint("🏆 Showing victory screen")

	visible = true

	GameStates.input_locked = true

	exit_button.disabled = false

	process_mode = Node.PROCESS_MODE_ALWAYS

	animation_player.play("Fade_In")


func _on_close_game_button_pressed() -> void:

	if not victory_active:
		return

	dprint("🚪 Exit button pressed")

	exit_button.disabled = true

	animation_player.play("Fade_Out")

	await animation_player.animation_finished

	dprint("🏁 Quitting game")

	GameStates.hide_ui = false

	get_tree().quit()
