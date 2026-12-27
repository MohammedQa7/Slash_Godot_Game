extends Node2D

@export var damage := 20
@onready var hitbox: Area2D = $Hitbox


func _ready()->void:
	print('weapon initialized')
	hitbox.monitoring = true

func _on_hitbox_area_entered(area: Area2D) -> void:
	print(area.get_parent())
	print(area)
