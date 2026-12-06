extends Node2D

@onready var box: RigidBody2D = $ball

@export var ball: RigidBody2D

@export var min_power := 500.0
@export var max_power := 2200.0
@export var charge_speed := 2200.0

var current_power := 0.0
var charging := false
var launched := false

func _process(delta):
	if launched:
		return

	# Start charging
	if Input.is_action_just_pressed("Plunger"):
		charging = true
		current_power = min_power

	# Increase power while held
	if charging and Input.is_action_pressed("Plunger"):
		current_power += charge_speed * delta
		current_power = clamp(current_power, min_power, max_power)

	# Launch ball
if ball_on_plunger and Input.is_action_just_pressed("Plunger"):
		launch_ball()


func launch_ball():
	charging = false
	launched = true

#	ball.sleeping = false

	# Upward impulse
	var impulse = Vector2.UP * current_power

	$ball.apply_impulse(impulse)

	print("Launch Power:", current_power)
	 Input.is_action_just_pressed("launch"):
	launch_ball()
