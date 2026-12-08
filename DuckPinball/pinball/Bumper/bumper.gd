extends StaticBody2D

@export var kick_force: float = 1200.0
@export var kick_area: Area2D
@export var animation_player: AnimationPlayer
@export var audio_player: AudioStreamPlayer2D

# here is the point value
@export var point_value: int = 100

func _ready():
	# Connect the body_entered signal from the Area2D
	kick_area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	# This is where you put the score  in code 
	if body.is_in_group("ball"): # Assuming your ball is in a "ball" group
		ScoreManager.add_points(point_value)
		# Trigger bounce physics / sound / animation here
	# Check if the object that hit us is the ball
	# (Make sure your Ball node is in a group called "ball")
	if body is RigidBody2D and body != self:
		kick_ball(body)

func kick_ball(ball: RigidBody2D):
	# 1. Calculate the direction from the bumper center to the ball
	var direction = (ball.global_position - global_position).normalized()
	
	# 2. Apply the impulse
	# We use apply_central_impulse to give it that "pop" feel
	ball.apply_central_impulse(direction * kick_force)
	Juice.flash($RightBumper)
	Juice.shake(6.0)
	
	# 3. Visual and Audio Feedback
	if animation_player:
		animation_player.play("kick_flash")
	
	if audio_player:
		audio_player.play()
