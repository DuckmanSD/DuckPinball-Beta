extends Node2D

@onready var ball = $ball
@onready var lives_label = $UI/lives
@onready var plunger_spawn: Marker2D = $PlungerSpawn

var max_balls: int = 3
var current_balls: int = 3

func _ready() -> void:
	current_balls = max_balls
	update_ui()
	ball.ball_lost.connect(_on_ball_lost)

func _on_ball_lost() -> void:
	current_balls -= 1
	update_ui()

	if current_balls > 0:
		# Wait a moment for visual effect before resetting
		await get_tree().create_timer(1.5).timeout
		respawn_ball(ball)
	else:
		game_over()

func update_ui() -> void:
	lives_label.text = "Balls Left: " + str(current_balls)

func game_over() -> void:
	print("Game Over!")
	# Trigger your game over screen here
	set_process_input(false)

func _on_drain_body_entered(body: Node2D) -> void:
	if body.is_in_group("ball") and body is RigidBody2D:
		# Park or hide the ball during the delay if needed, then notify the round manager
		if body.has_signal("ball_lost"):
			body.ball_lost.emit()
		else:
			_on_ball_lost()

func respawn_ball(target_ball: RigidBody2D) -> void:
	# Defer the physics state reset to avoid engine errors during collision callbacks
	call_deferred("_apply_ball_reset", target_ball)

func _apply_ball_reset(target_ball: RigidBody2D) -> void:
	# Reset linear and angular velocity so the ball doesn't retain downward momentum
	target_ball.linear_velocity = Vector2.ZERO
	target_ball.angular_velocity = 0.0

	# Safely teleport the RigidBody2D using PhysicsServer2D
	var new_transform := Transform2D(0.0, plunger_spawn.global_position)
	PhysicsServer2D.body_set_state(
		target_ball.get_rid(),
		PhysicsServer2D.BODY_STATE_TRANSFORM,
		new_transform
	)
