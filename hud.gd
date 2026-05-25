extends CanvasLayer

@onready var cogs: Array[TextureRect] = [
	$UI/Life_1,
	$UI/Life_2,
	$UI/Life_3
]


func _ready() -> void:
	# Make HUD respond immediately to global UI state
	apply_ui_state()

	# Optional: if GameStates ever changes dynamically
	if GameStates.has_signal("hide_ui_changed"):
		GameStates.hide_ui_changed.connect(_on_hide_ui_changed)


func update_health(current_health: int) -> void:
	for i in range(cogs.size()):
		cogs[i].visible = i < current_health


# =====================================================
# GLOBAL UI CONTROL
# =====================================================

func apply_ui_state() -> void:
	visible = not GameStates.hide_ui


func _process(_delta: float) -> void:
	# lightweight safety sync (ensures consistency even if something changes state)
	if visible == GameStates.hide_ui:
		visible = not GameStates.hide_ui


func _on_hide_ui_changed(value: bool) -> void:
	visible = not value
