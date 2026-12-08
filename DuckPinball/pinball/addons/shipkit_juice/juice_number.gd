class_name JuiceNumber
extends Label
## A floating number that pops up, drifts and fades. Spawned by Juice.number().

## Seconds on screen.
var life: float = 0.7
## Pixels it rises over its life.
var rise: float = 36.0

var _age: float = 0.0
var _start := Vector2.ZERO
var _drift: float = 0.0


func _init() -> void:
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 100
	add_theme_constant_override("outline_size", 6)
	add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))


func start(world_position: Vector2, value: String, color: Color, big: bool) -> void:
	text = value
	_age = 0.0
	_drift = randf_range(-14.0, 14.0)
	add_theme_font_size_override("font_size", 30 if big else 20)
	add_theme_color_override("font_color", color)
	reset_size()
	_start = world_position - size * 0.5
	position = _start
	pivot_offset = size * 0.5
	scale = Vector2.ONE * (1.6 if big else 1.3)
	modulate.a = 1.0
	show()
	set_process(true)


func _process(delta: float) -> void:
	_age += delta
	var t := clampf(_age / life, 0.0, 1.0)
	position = _start + Vector2(_drift * t, -rise * (1.0 - (1.0 - t) * (1.0 - t)))
	scale = scale.lerp(Vector2.ONE, minf(1.0, delta * 18.0))
	modulate.a = 1.0 - maxf(0.0, (t - 0.55) / 0.45)
	if t >= 1.0:
		set_process(false)
		queue_free()
