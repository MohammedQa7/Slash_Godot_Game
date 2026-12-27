extends ProgressBar

@onready var health_bar: ProgressBar = $"."
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health_bar.value = 100
