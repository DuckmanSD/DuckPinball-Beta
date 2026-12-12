extends Area2D

#@onready var plunger_spawn: Marker2D = $PlungerSpawn
@export var plunger_spawn: Marker2D


func _on_drain_body_entered(body: Node2D) -> void:
	if body.is_in_group("ball") and body is RigidBody2D:
		reset_ball(body)



func reset_ball(ball: RigidBody2D) -> void:
	# Defer the physics state reset to avoid engine errors during collision callbacks
	call_deferred("_apply_ball_reset", ball)

func _apply_ball_reset(ball: RigidBody2D) -> void:
	# Reset linear and angular velocity so the ball doesn't retain downward momentum
	ball.linear_velocity = Vector2.ZERO
	ball.angular_velocity = 0.0
	
	# Safely teleport the RigidBody2D using PhysicsServer2D
	var new_transform := Transform2D(0.0, plunger_spawn.global_position)
	PhysicsServer2D.body_set_state(
		ball.get_rid(),
		PhysicsServer2D.BODY_STATE_TRANSFORM,
		new_transform
	)
