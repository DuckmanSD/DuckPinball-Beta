extends AnimatableBody2D

@export var rest_angle_deg: float = -30.0
@export var active_angle_deg: float = 30.0
@export var flip_speed: float = 18.0 # Radians per second
@export var input_action: String = "flip_right"

func _physics_process(delta: float) -> void:
	var target_deg = active_angle_deg if Input.is_action_pressed(input_action) else rest_angle_deg
	var target_rad = deg_to_rad(target_deg)
	
	# Smoothly rotate toward the target angle within physics step
	rotation = move_toward(rotation, target_rad, flip_speed * delta)
