extends CharacterBody3D

@export var speed := 5.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.3
@export var rotation_speed := 10.0
@export var push_force := 2.0
#var is_attacking := false
var just_jumped := false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var character_model: Node3D = $"character-robot"
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var footstep_sound: AudioStreamPlayer3D = $FootstepSound
@onready var jump_sound: AudioStreamPlayer3D = $JumpSound
@onready var coin_collection_sound: AudioStreamPlayer3D = $CoinCollectionSound


func _ready() -> void:
	# Capture the mouse
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# Prevent the spring arm from colliding with the player
	spring_arm.add_excluded_object(get_rid())

func _unhandled_input(event: InputEvent) -> void:
	# Rotate the camera using mouse movement
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			camera_pivot.rotation_degrees.y -= event.relative.x * mouse_sensitivity
			camera_pivot.rotation_degrees.x -= event.relative.y * mouse_sensitivity
			# Limit vertical camera rotation
			camera_pivot.rotation_degrees.x = clamp(camera_pivot.rotation_degrees.x, -60.0, 60.0)
	# Release or capture the mouse
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	# Apply gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jumping
	#if Input.is_action_just_pressed("jump") and is_on_floor():
	just_jumped = Input.is_action_just_pressed("jump") and is_on_floor()
	if just_jumped:
		velocity.y = jump_velocity
		
	# Get movement input
	var input_dir := Input.get_vector("move_left", "move_right","move_forward", "move_backward")
	# Calculate movement relative to the camera's horizontal rotation.
	# Convert the 2D input direction into a 3D direction vector.
	# input_dir.x represents left and right movement.
	# input_dir.y represents forward and backward movement.
	# The Y component is set to 0 because we only want horizontal movement.
	var direction := Vector3(input_dir.x, 0, input_dir.y)
	# Rotate the direction vector around the Y axis (Vector3.UP)
	# using the camera's horizontal rotation.
	# This ensures that the character moves in the direction the camera is facing,
	# rather than using the world's fixed forward and backward directions.
	direction = direction.rotated(Vector3.UP, camera_pivot.rotation.y)

	if direction != Vector3.ZERO:
		# Move the player
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed

		# Calculate the direction the character should face.
		# signed_angle_to() calculates the angle between two direction vectors
		# around the Y axis (Vector3.UP).
		# Vector3.FORWARD represents the character's default forward direction,
		# while direction represents the direction the player wants to move.
		var target_angle := Vector3.FORWARD.signed_angle_to(direction, Vector3.UP)
		# An alternative way to achieve the same result as the code above.
		# atan2() calculates an angle from the X and Z components of the direction vector.
		#var target_angle = atan2(-direction.x, -direction.z)
		
		# Smoothly rotate the character model towards the target angle.
		# lerp_angle() interpolates between the current rotation and the target rotation.
		# rotation_speed controls how quickly the character turns.
		# delta makes the rotation independent of the frame rate.
		# clampf() ensures the interpolation weight stays between 0.0 and 1.0.
		character_model.rotation.y = lerp_angle(
			character_model.rotation.y,
			target_angle,
			clampf(rotation_speed * delta, 0.0, 1.0)
		)
	else:
		# Stop horizontal movement
		velocity.x = 0
		velocity.z = 0
	
	# Do not move the chracter if attacking
	#if is_attacking:
		#velocity.x = 0
		#velocity.z = 0
	
	# Move the character
	move_and_slide()  
	
	handle_collisions()
	handle_animations()
	handle_sounds()

# Checks for collisions with other physics bodies and pushes any RigidBody3D objects.
func handle_collisions() -> void:
	# get_slide_collision_count() returns the number of collisions detected during the current movement.
	for i in get_slide_collision_count():
		# Get collision information
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		# Check if the collided object is a RigidBody3D
		if collider is RigidBody3D:
			print("Player Collider hit: ",collider.name)
			# Get the direction to push the object
			var push_direction = -collision.get_normal()
			# Apply an impulse to push the object
			collider.apply_central_impulse(push_direction * push_force)

# Handles character animations based on player input and movement.
func handle_animations() -> void:
	## Check if the player wants to attack
	#if Input.is_action_just_pressed("attack") and not is_attacking:
		#is_attacking = true
		#animation_player.play("attack-melee-right")
		## Stop horizontal movement while attacking
		#velocity.x = 0
		#velocity.z = 0
	## Don't interrupt the attack animation
	#if is_attacking:
		#return
	# Play jump animation when the character is in the air
	if not is_on_floor():
		if animation_player.current_animation != "jump":
			animation_player.play("jump")
	# Play sprint animation when the character is moving
	elif Vector2(velocity.x, velocity.z).length() > 0.1:
		if animation_player.current_animation != "sprint":
			animation_player.play("sprint")
	# Play idle animation when the character is not moving
	else:
		if animation_player.current_animation != "idle":
			animation_player.play("idle")

#func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	#if anim_name == "attack-melee-right":
		#is_attacking = false

func handle_sounds() -> void:
	# Play jump sound when the player jumps
	if just_jumped:
		jump_sound.play()

	# Check if the character is moving on the ground
	if is_on_floor() and Vector2(velocity.x, velocity.z).length() > 0.1:
		# Play footsteps if they aren't already playing
		if not footstep_sound.playing:
			footstep_sound.play()
	else:
		# Stop footsteps when the character stops or jumps
		footstep_sound.stop()
		
func play_pick_up_coin_sound() -> void:
	coin_collection_sound.play()
