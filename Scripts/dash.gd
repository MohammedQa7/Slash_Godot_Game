extends Area2D
@export var amplitude := 2.0
@export var duration := 1.6
@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready() -> void:
	var base_y := sprite_2d.offset.y  # remember wherever it starts

	var tween := create_tween().set_loops()
	tween.tween_method(func(angle: float) -> void:
		sprite_2d.offset.y = base_y + sin(angle) * amplitude,
		0.0, TAU, duration)
	
	
func _on_body_entered(body: Node2D) -> void:
	print(' took ability');
	queue_free();
	
