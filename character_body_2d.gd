extends CharacterBody2D

signal died
var alive = true

var speed = 200.0
const JUMP_VELOCITY = -300.0

var started = false


func _physics_process(delta: float) -> void:
	speed = 200.0 + (main.score * 10)
	if not alive:
		return
	
	# Handle jump.
	if Input.is_action_just_pressed("Jump"):
		velocity.y = JUMP_VELOCITY
		started = true
	
	if not started:
		return
	
	velocity.x = speed
	velocity += get_gravity() * delta
	
	$Icon.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8)
	
	move_and_slide()
	
	if get_slide_collision_count() > 0:
		die()

func die() -> void:
	died.emit()
	alive = false
