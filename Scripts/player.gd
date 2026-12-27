class_name Player
extends CharacterBody2D


const SPEED = 130.0
const JUMP_VELOCITY = -250.0
const DASH_SPEED =400;
const DASH_DURATION = 0.1
const ATTACK_1_COLLIDE_FRAMES = [2,3,4,5,6]
const ATTACK_ANIMATION_KEYS =['Attack_1' ,'Attack_2' ,'Attack_3_Super_Smash' , 'Ability_Phantom_Slash']
const WALL_RAYCAST_LENGTH = 9;
const WALL_GRAVITY := 8.5
const WALL_CLIMB_COLLISION_EXTENDED_POSITION := 5.0
const KNOCK_BACK_ON_HIT := 10.5
var is_climing_wall = false
var is_invincible = false
var dash_timer = 0
var current_facing_direction = 1
var current_state :State
@export var invincibility_time: float = 2.0
@onready var animated_sprite = $AnimatedSprite2D;
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var wall_ray_cast: RayCast2D = $WallRayCast
@onready var weapon: Node2D = $Weapon
@onready var hitbox: Area2D = $Weapon/Hitbox
@onready var hitbox_collision_shape_2d: CollisionShape2D = $Weapon/Hitbox/CollisionShape2D
@onready var weapon_offset_x: float = abs($Weapon.position.x)


enum State { IDLE ,MOVING, ATTACKING, DASHING, CLIMBING, HURT }

func _ready()->void:
	hitbox_collision_shape_2d.set_deferred("disabled", true)
	current_state = State.IDLE
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")

	# Flip the player
	FlipPlayer(direction)

#  not is_attacking and not is_dashing and not is_climing_wall and not is_taking_damage : 
	# Play Animations	
	if current_state not in [State.DASHING, State.ATTACKING, State.CLIMBING, State.HURT]:
		PlayMovementAnimations(direction)

	# Applies the movement on the player
	MovePlayer(direction)

	# Apply Attack Animation
	Attack() 
	SpecialAttack()
	
	# Dash Ability
	Dash()
	if current_state == State.DASHING and current_state != State.HURT:
		HandleDash(delta)

	WallClimb()
	
	move_and_slide() 

func PlayMovementAnimations(player_direction) -> void:
	if is_on_floor():
		if player_direction == 0:
			animated_sprite.play('Idle')
		else:
			animated_sprite.play('Run')
	else:
		if velocity.y > 50.0:
			animated_sprite.play('Fall')
		else:
			animated_sprite.play('Jump')

func FlipPlayer(player_direction) -> void:
	if player_direction > 0:
		current_facing_direction = 1
		weapon.position.x = weapon_offset_x
		animated_sprite.flip_h = false
	elif player_direction < 0:
		current_facing_direction = -1
		weapon.position.x = -weapon_offset_x
		animated_sprite.flip_h = true

func MovePlayer(current_player_direction) -> void:
	if current_player_direction:
		velocity.x = current_player_direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

func Attack() -> void:
	if Input.is_action_pressed("left_click") and current_state != State.ATTACKING:
		current_state = State.ATTACKING
		animated_sprite.play("Attack_1")

func SpecialAttack()->void:
	if Input.is_action_pressed("special_ability_1") and current_state != State.ATTACKING:
		current_state = State.ATTACKING
		animated_sprite.play("Ability_Phantom_Slash")
	elif Input.is_action_pressed("special_ability_2") and current_state != State.ATTACKING:
		current_state = State.ATTACKING
		animated_sprite.play("Attack_3_Super_Smash")
	

func Dash() -> void:
	if Input.is_action_just_pressed('dash') and current_state not in [State.DASHING , State.ATTACKING]:
		current_state = State.DASHING
		dash_timer = DASH_DURATION
		animated_sprite.play('Dash')

func HandleDash(delta) -> void:
	velocity.x = DASH_SPEED * current_facing_direction
	dash_timer -= delta
	if dash_timer <= 0 :
		current_state = State.MOVING
		animated_sprite.stop()

func WallClimb() -> void:
	if velocity.x:
		wall_ray_cast.target_position.x = WALL_RAYCAST_LENGTH * sign(velocity.x)
		var onWall:bool = wall_ray_cast.is_colliding() and wall_ray_cast.get_collider() is TileMapLayer
		var onWallInAir = onWall and not is_on_floor()

		if onWallInAir and velocity.y > 0:
			is_climing_wall = true
			animated_sprite.play('Climb')
			velocity.y = WALL_GRAVITY

func TakeDamage(body: Node2D) -> void:
	if is_invincible:
		return
		
	if body.is_in_group('enemy'):
		current_state = State.HURT
		velocity = Vector2((global_position.x + KNOCK_BACK_ON_HIT) * body.direction, -150.0)  
		animated_sprite.play("Hurt")
		PlayHitAnimation()
	
func PlayHitAnimation()->void:
	is_invincible = true
	var tween := create_tween().set_loops(int(invincibility_time / 0.2))
	tween.tween_property(animated_sprite, "modulate:a", 0.3, 0.1)
	tween.tween_property(animated_sprite, "modulate:a", 1.0, 0.1)
	
#	Start a timer for the invincibility
	await get_tree().create_timer(invincibility_time).timeout
	
#	This runs after the timer above
	ResetHitAnimation()
	
func ResetHitAnimation()->void:
	current_state = State.MOVING
	is_invincible = false
	animated_sprite.modulate.a = 1.0
	animated_sprite.stop()
	
func _on_animated_sprite_2d_animation_finished() -> void:
	if not is_node_ready():
		return
		
	if animated_sprite.animation in ATTACK_ANIMATION_KEYS:
			current_state = State.MOVING
			hitbox_collision_shape_2d.set_deferred("disabled", true)
			print("animation: ", animated_sprite.animation, " is finished from PLAYER")
	else:
		match animated_sprite.animation:
			'Hurt':
				if current_state == State.HURT:
					current_state = State.MOVING
				

func _on_animated_sprite_2d_frame_changed() -> void:
	if not is_node_ready():
		return
	if animated_sprite.animation == "Attack_1" and  animated_sprite.frame in ATTACK_1_COLLIDE_FRAMES:
		hitbox_collision_shape_2d.set_deferred("disabled", false)
	else:
		hitbox_collision_shape_2d.set_deferred("disabled", true)
