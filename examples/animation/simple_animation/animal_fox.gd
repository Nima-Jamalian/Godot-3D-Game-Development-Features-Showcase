extends Node3D

@onready var animation_player = %AnimationPlayer



func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				animation_player.get_animation("dance").loop_mode = Animation.LOOP_LINEAR
				animation_player.play("dance")
			KEY_2:
				animation_player.get_animation("eat").loop_mode = Animation.LOOP_LINEAR
				animation_player.play("eat")
			KEY_3:
				animation_player.get_animation("gesture-negative").loop_mode = Animation.LOOP_LINEAR
				animation_player.play("gesture-negative")
			KEY_4:
				animation_player.get_animation("gesture-positive").loop_mode = Animation.LOOP_LINEAR
				animation_player.play("gesture-positive")
			KEY_5:
				animation_player.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
				animation_player.play("idle")
			KEY_6:
				animation_player.get_animation("run").loop_mode = Animation.LOOP_LINEAR
				animation_player.play("run")
			KEY_7:
				animation_player.get_animation("static").loop_mode = Animation.LOOP_LINEAR
				animation_player.play("static")
			KEY_8:
				animation_player.get_animation("walk").loop_mode = Animation.LOOP_LINEAR
				animation_player.play("walk")
