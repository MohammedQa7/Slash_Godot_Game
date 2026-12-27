extends Collectible
@export var health_amount := 25
func apply(player: Player) -> void:
	print('player collected ' , self.name)
