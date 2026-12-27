extends Node2D

var direction = 1
var health:float
var is_dead = false
var is_hit = false
const ATTACK_ACTIVE_FRAMES:Array[int] = [2,3,4,5]   # change to your swing frames
const COLLIDER_DEFAULT_COLOR = '#0099b36b'
const COLLIDER_DEBUG_COLOR = '#f331385a'
@export var SPEED := 17.5
@export var CHASE_SPEED := 50.0
@export var MAX_HEALTH := 100.0
@export var player = CharacterBody2D
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var line_of_sight_ray: RayCast2D = $LineOfSightRay
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var hurtbox: Area2D = $Hurtbox
@onready var chase_player_collision_shape_2d: CollisionShape2D = $ChaseDetectionArea/ChasePlayerCollisionShape2D
@onready var collision_shape_2d: CollisionShape2D = $Hurtbox/CollisionShape2D
@onready var timer: Timer = $Timer
enum States { WANDER, CHASE }
var current_state := States.WANDER
	
func _ready() -> void:
	health = MAX_HEALTH
	health_bar.max_value = MAX_HEALTH
	health_bar.value = health
	timer.wait_time = 5.0
	player = get_tree().get_first_node_in_group('player')
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not is_dead and not is_hit :
		HandleMovement(delta)
		IsPlayerOnSight()
	
func HandleMovement(delta:float) -> void:
	match current_state:
		States.WANDER:
			WanderMovement(delta)
		States.CHASE:
			ChaseMovement(delta)

	animated_sprite_2d.play("Walk")

func LookForPlayer(body:Node2D) -> void:
	if IsPlayerOnSight():
		chase_player_collision_shape_2d.debug_color = COLLIDER_DEBUG_COLOR
		StartChasing()
		print('player entered')
	else:
		print('player left')
		StopChasing()

func StartChasing() -> void :
		timer.stop()
		current_state = States.CHASE
	
func StopChasing() -> void :
	if timer.time_left <= 0:
		timer.start()
	
func WanderMovement(delta: float) -> void:
	CheckWallCollision()
	
	animated_sprite_2d.flip_h = direction < 0
	position.x += direction * SPEED * delta
	
func ChaseMovement(delta : float) -> void:
	var player_offset = player.position.x - self.position.x
	if abs(player_offset) < 20.0:
		return
	
	var enemy_player_distance: Vector2 = (player.position - self.position).normalized()
	animated_sprite_2d.flip_h = sign(enemy_player_distance.x) < 0
	direction = sign(enemy_player_distance.x)
	position.x += sign(enemy_player_distance.x) * CHASE_SPEED * delta
	
	if CheckWallCollision():
		current_state = States.WANDER
	
func takeDamage(damage)->void:
	health -= damage
	health_bar.value = health
	
	if health <= 0:
		is_dead = true
		health_bar.queue_free()
		collision_shape_2d.set_deferred('disabled', true)
		Die()
		
func Die() -> void:
	animated_sprite_2d.play("Die")

func CheckWallCollision()->bool:
	if ray_cast_right.is_colliding():
		direction = -1
		return true
	elif ray_cast_left.is_colliding():
		direction = 1;
		return true
	return false
	
func IsPlayerOnSight()-> bool:
	line_of_sight_ray.target_position = line_of_sight_ray.to_local(player.global_position)
	line_of_sight_ray.force_raycast_update()
	return not line_of_sight_ray.is_colliding() or line_of_sight_ray.get_collider() == player



func _on_hurtbox_area_entered(area: Area2D) -> void:
	#if  area is Hitbox and not is_dead:
	is_hit = true
	animated_sprite_2d.play("Hurt")

func _on_hurtbox_area_exited(area: Area2D) -> void:
	is_hit = false
	if not is_dead:
		animated_sprite_2d.stop()

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if  body.is_in_group('player'):
		body.TakeDamage(self)

func _on_chase_detection_area_body_entered(body: Node2D) -> void:
	if body == player and body.is_in_group('player'):
		LookForPlayer(body)

func _on_chase_detection_area_body_exited(body: Node2D) -> void:
	if body == player and body.is_in_group('player'):
		chase_player_collision_shape_2d.debug_color = COLLIDER_DEFAULT_COLOR
		StopChasing()
	
func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite_2d.animation == 'Die' and is_dead:
		queue_free()
		print(animated_sprite_2d.animation, " animation is finished ")

func _on_timer_timeout() -> void:
	print('timeout')
	current_state = States.WANDER
