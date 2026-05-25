extends Node2D

@onready var player = $Player_Tank/TankCharBody
@onready var hud = $HUD
@onready var death_screen = $death_screen
@onready var input_locked := false


func _ready() -> void:

	print("🧠 Game Manager ready")

	# =========================
	# HEALTH → HUD
	# =========================
	player.health_changed.connect(hud.update_health)

	# =========================
	# PLAYER DEATH → DEATH SCREEN
	# =========================
	player.player_died.connect(_on_player_died)

	# =========================
	# DEBUG PRINTS
	# =========================
	print("✔ Player connected:", player.name)
	print("✔ HUD connected:", hud.name)
	print("✔ Death screen connected")


func _on_player_died() -> void:

	print("☠ Player death signal received")

	death_screen.show_death_screen(player)
