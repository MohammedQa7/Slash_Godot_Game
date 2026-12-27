class_name Collectible
extends Area2D
var player_in_range : Player = null
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	print('item init')
	animated_sprite_2d.play('Idle')


func apply(player: Player) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed('interact'):
			get_viewport().set_input_as_handled()
			apply(player_in_range)
			queue_free()
			
func _on_body_entered(body: Node2D) -> void:
	if  body is Player:
		print('body has entered the interactable range')
		player_in_range = body
		

func _on_body_exited(body: Node2D) -> void:
	if  body is Player:
		print('body has exited the interactable range')
		player_in_range = null
