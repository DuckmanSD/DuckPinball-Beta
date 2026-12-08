
extends Node2D

# --------------------------------
# PLUNGER SETTINGS
# --------------------------------

@export var launch_direction: Vector2 = Vector2.UP

@export var min_launch_power: float = 800.0
@export var max_launch_power: float = 2700.0

@export var max_charge_time: float = 1.2
@export var pull_distance: float = 150.0
@export var return_speed: float = 5000.0

# --------------------------------
# NODES
# --------------------------------

@onready var ball_detector: Area2D = $BallDetector
@onready var plunger_sprite: Sprite2D = $PlungerSprite

# --------------------------------
# VARIABLES
# --------------------------------

var ball: RigidBody2D = null

var ball_loaded: bool = false
var is_pulling: bool = false

var charge_time: float = 0.0
var charge_amount: float = 0.0

var sprite_rest_position: Vector2


# --------------------------------
# INITIALIZE
# --------------------------------

func _ready() -> void:

	sprite_rest_position = plunger_sprite.position

	ball_detector.body_entered.connect(_on_ball_entered)
	ball_detector.body_exited.connect(_on_ball_exited)


# --------------------------------
# MAIN UPDATE
# --------------------------------

func _process(delta: float) -> void:

	if ball_loaded and is_pulling:

		charge_time += delta

		charge_time = min(charge_time, max_charge_time)

		charge_amount = charge_time / max_charge_time

	update_plunger_visual(delta)


# --------------------------------
# INPUT
# --------------------------------

func _input(event: InputEvent) -> void:

	if event.is_action_pressed("Plunger"):
		start_pull()

	if event.is_action_released("Plunger"):
		release_plunger()


# --------------------------------
# START PULLING
# --------------------------------

func start_pull() -> void:

	if not ball_loaded:
		return

	if is_pulling:
		return

	is_pulling = true

	charge_time = 0.0
	charge_amount = 0.0

	print("Plunger pulled")


# --------------------------------
# RELEASE PLUNGER
# --------------------------------

func release_plunger() -> void:

	if not is_pulling:
		return

	is_pulling = false

	if ball_loaded and is_instance_valid(ball):

		var launch_power = lerp(
			min_launch_power,
			max_launch_power,
			charge_amount
		)

		launch_ball(launch_power)

	charge_time = 0.0
	charge_amount = 0.0


# --------------------------------
# LAUNCH BALL
# --------------------------------

func launch_ball(power: float) -> void:

	if not is_instance_valid(ball):
		return

	var direction = launch_direction.normalized()

	ball.apply_central_impulse(direction * power)

	print("Ball launched! Power: ", power)
	Juice.shake(6.0)

	ball = null
	ball_loaded = false


# --------------------------------
# BALL DETECTION
# --------------------------------

func _on_ball_entered(body: Node2D) -> void:

	if body.is_in_group("ball"):

		if body is RigidBody2D:

			ball = body as RigidBody2D
			ball_loaded = true

			print("Ball loaded on plunger")


func _on_ball_exited(body: Node2D) -> void:

	if body == ball:

		ball = null
		ball_loaded = false

		is_pulling = false

		charge_time = 0.0
		charge_amount = 0.0

		print("Ball left plunger")


# --------------------------------
# PLUNGER VISUAL ANIMATION
# --------------------------------

func update_plunger_visual(delta: float) -> void:

	var target_position = sprite_rest_position

	if is_pulling:

		target_position -= launch_direction.normalized() * (
			pull_distance * charge_amount
		)

	plunger_sprite.position = plunger_sprite.position.move_toward(
		target_position,
		return_speed * delta
	)
