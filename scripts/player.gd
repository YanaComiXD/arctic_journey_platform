extends CharacterBody2D
@export var gravity = 750
@export var run_speed = 150
@export var jump_speed = -500
enum {IDLE, RUN, JUMP, HURT, DEAD, CLIMB}
var state = IDLE
@export var climb_speed = 50
var is_on_ladder = false
signal life_changed
signal died
@export var max_jumps = 2
@export var double_jump_factor = 1.5
var jump_count = 0
var joystick_jump = false
var joystick_move_vector = Vector2(0,0)
var using_joystick = false
var joystick_jump_just_pressed = false

func _ready():
	change_state(IDLE)

func change_state(new_state):
	state = new_state
	match state:
		IDLE:
			$AnimationPlayer.play("idle");
		RUN:
			$AnimationPlayer.play("run");
		HURT:
			$AnimationPlayer.play("hurt");
			$HurtSound.play()
			velocity.y = -200
			velocity.x = -100 *sign(velocity.x)
			await  get_tree().create_timer(0.8).timeout
			change_state(IDLE)
		JUMP:
			$AnimationPlayer.play("jump");
			jump_count = 1
		DEAD:
			died.emit()
			hide()
		CLIMB:
			$AnimationPlayer.play("climb")

func get_input():
	if state == HURT:
		return
	var rightk = Input.is_action_pressed("right")
	var leftk = Input.is_action_pressed("left")
	var jumpk = Input.is_action_just_pressed("jump")
	var upk = Input.is_action_pressed("up")
	var downk = Input.is_action_pressed("down")
	
	var up_from_joystick = false
	var down_from_joystick = false
	if using_joystick and joystick_move_vector.y != 0:
		if joystick_move_vector.y < 0:
			up_from_joystick = true
		elif joystick_move_vector.y > 0:
			down_from_joystick = true
	
	var up = upk or up_from_joystick
	var down = downk or down_from_joystick
	
	if up and state != CLIMB and is_on_ladder:
		change_state(CLIMB)
	if state == CLIMB:
		if up:
			velocity.y = - climb_speed
			$AnimationPlayer.play("climb")
		elif down:
			velocity.y = climb_speed
			$AnimationPlayer.play("climb")
		else:
			velocity.y = 0
			$AnimationPlayer.stop()
	
	if state == CLIMB and not is_on_ladder:
		change_state(IDLE)
	velocity.x = 0
	
	var left_from_joystick = false
	var right_from_joystick = false
	if using_joystick and joystick_move_vector.x != 0:
		if joystick_move_vector.x > 0:
			right_from_joystick = true
		elif joystick_move_vector.x < 0:
			left_from_joystick = true
	
	if state != CLIMB:
		var right = rightk or right_from_joystick
		var left = leftk or left_from_joystick
		
		if right:
			velocity.x += run_speed
			$Sprite2D.flip_h = false
		if left:
			velocity.x -= run_speed
			$Sprite2D.flip_h = true
	else:
		velocity.x = 0
	
	var jump = jumpk or joystick_jump_just_pressed
	if joystick_jump_just_pressed:
		joystick_jump_just_pressed = false
	
	if jump and is_on_floor():
		change_state(JUMP)
		velocity.y = jump_speed
		jump_count = 1
	elif jump and state == JUMP and jump_count < max_jumps:
		velocity.y = jump_speed / double_jump_factor
		jump_count += 1
		$AnimationPlayer.play("jump")
	
	if state == IDLE and velocity.x != 0:
		change_state(RUN)
	if state == RUN and velocity.x == 0:
		change_state(IDLE)
	if state in [IDLE, RUN] and !is_on_floor():
		change_state(JUMP)
	
	if using_joystick:
		using_joystick = false

func _physics_process(delta):
	velocity.y += gravity * delta
	if position.y > 1024 and state != DEAD:
		change_state(DEAD)
	
	get_input()
	move_and_slide()
	
	if state == HURT:
		return
	
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().is_in_group("danger"):
			hurt()
		if collision.get_collider().is_in_group("enemies"):
			if position.y < collision.get_collider().position.y:
				collision.get_collider().take_damage()
				velocity.y = -200
			else:
				hurt()
	
	if state == JUMP and is_on_floor():
		change_state(IDLE)
		jump_count = 0
		$Dust.emitting = true
		$JumpSound.play()
	
	# Применяем гравитацию только если не на лестнице
	if state != CLIMB:
		velocity.y += gravity * delta

func reset(_position):
	position = _position
	show()
	change_state(IDLE)

func hurt():
	if state != HURT:
		GameState.current_lives -= 1
		life_changed.emit(GameState.current_lives)
		if GameState.current_lives <= 0:
			$Sprite2D.hide()
			$dead.show()
			$AnimationPlayer.play("died")
			await  get_tree().create_timer(0.8).timeout
			change_state(DEAD)
		if GameState.current_lives > 0:
			change_state(HURT)

func _on_ladders_body_entered(body: Node2D) -> void:
	is_on_ladder = true

func _on_ladders_body_exited(body: Node2D) -> void:
	is_on_ladder = false

func _on_jump_say_jump(yes_no) -> void:
	joystick_jump = yes_no
	if yes_no:
		joystick_jump_just_pressed = true
