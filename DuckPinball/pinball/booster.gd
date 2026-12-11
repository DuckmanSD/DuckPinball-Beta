extends Area2D

@export var boost_strength: float = 400.0
@export var target_layer: int = 2
@export var target_z_index: int = 10

# Add a Marker2D child named "BoostDirection" and position it in the direction of the ramp
@onready var boost_marker: Marker2D = $BoostDirection

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not (body is RigidBody2D and body.is_in_group("ball")):
		return

	# Switch to ramp layer
	body.collision_layer = target_layer
	body.collision_mask = target_layer
	body.z_index = target_z_index

	# Calculate normalized direction from the Area2D center to the Marker2D
	var boost_dir: Vector2 = (boost_marker.global_position - global_position).normalized()
	
	# Apply an instant, mass-scaled impulse
	body.apply_central_impulse(boost_dir * boost_strength)
