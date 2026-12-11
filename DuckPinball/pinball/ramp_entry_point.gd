extends Area2D

@export var target_layer: int = 2 # Set to 2 for entrance, 1 for exit
@export var target_z_index: int = 10 # Set to 10 for ramp, 0 for main playfield
@export var min_entry_speed: float = 0.0 # Optional: require speed to climb ramp

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Ensure it's the pinball and check if it's moving fast enough
	if not body.is_in_group("ball"):
		return
		
	
		
		
	if body is RigidBody2D and body.linear_velocity.length() < min_entry_speed:
		return
		

	# switch to ramp

	# Switch collision layer and mask
	# Layer 1 = bit 1 (value 1), Layer 2 = bit 2 (value 2)
	body.collision_layer = target_layer
	body.collision_mask = target_layer
	
	# Update visual sorting so the ball renders over playfield walls
	body.z_index = target_z_index
