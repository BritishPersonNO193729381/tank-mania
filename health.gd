extends Area2D

@export var heal_amount: int = 1

var collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if collected:
		return

	if body.has_method("heal"):
		body.heal(heal_amount)

		collected = true
		visible = false
		monitoring = false  # stops further body detection


func reset_object() -> void:
	collected = false

	visible = true
	monitoring = true

	print("🔄 Heal pickup reset:", name)
