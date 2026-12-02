extends Node3D

@export var rotation_speed: float = 3.0
@export var float_speed: float = 3.0
@export var float_height: float = 0.1
var start_position: Vector3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_position = position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Rotate continuously
	rotate_y(rotation_speed * delta)
	
	# Move the object up and down using a sine wave.
	# Time.get_ticks_msec() returns the total time elapsed since the engine started, in milliseconds.
	# Dividing by 1000.0 converts milliseconds into seconds.
	# Multiplying by float_speed controls how quickly the object moves up and down.
	# sin() produces a smooth oscillating value between -1.0 and 1.0.
	# Multiplying by float_height controls the distance the object moves from its starting position.
	# Adding start_position.y ensures the object floats around its original Y position
	# rather than moving relative to its current position.
	position.y = start_position.y + sin(Time.get_ticks_msec() / 1000.0 * float_speed) * float_height


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		#print("Coin Collected!");
		body.get_node("CoinCollectionSound").play()
		queue_free()
