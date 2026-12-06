extends RigidBody2D

signal ball_lost 

# The starting position of your plunger (adjust these coordinates!)
@export var start_position: Vector2 = Vector2(200, 500)

func reset_ball():
	# 1. Move the ball back to the start
	global_position = start_position
	
	# 2. IMPORTANT: Reset velocities so it doesn't "keep" its falling speed
	linear_velocity = Vector2.ZERO
	angular_velocity = 0
	
	# 3. Optional: If you use 'freeze' to keep it in the launcher
	# freeze = true 

# This function triggers when the ball enters the Drain area
func _on_drain_body_entered(body: Node2D) -> void:
	print("ball hit drain")
	# Check if the object that entered the drain is actually the ball
	# Using "ball" (lowercase) because that's what you used in your previous code
	if body.name == "ball":
		ball_lost.emit() # <--- THIS IS THE MISSING LINE
