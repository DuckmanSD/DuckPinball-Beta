extends Node
## ShipKit Juice (autoload as "Juice"). Free game-feel helpers for Godot 4.
##
##   Juice.shake(6.0)                          # camera shake (current Camera2D)
##   Juice.hitstop(0.06)                       # freeze the game for a moment
##   Juice.flash($Sprite2D)                    # white hit flash on any CanvasItem
##   Juice.punch($Sprite2D)                    # squash & stretch scale punch
##   Juice.number(global_position, 42)         # floating damage number
##   Juice.hit($Enemy, 42)                     # all of the above, tuned for a hit
##
## Everything is safe to call every frame: shakes don't stack into chaos, hitstops
## don't nest, flashes and punches restore the original values.

## Turn all effects off (for a settings menu).
var enabled: bool = true
## 0..1 multiplier for camera shake. Set to 0 for a "reduce motion" option.
var shake_scale: float = 1.0
## Maximum floating numbers alive at once (oldest is recycled).
var number_limit: int = 48

## How fast shake fades, in trauma per second.
var shake_decay: float = 1.6
## Shake offset in pixels at full trauma.
var shake_max_offset: float = 14.0
## Shake rotation in radians at full trauma.
var shake_max_rotation: float = 0.04

var _trauma: float = 0.0
var _shake_time: float = 0.0
var _shaken_camera: Camera2D
var _base_offset := Vector2.ZERO
var _base_rotation: float = 0.0

var _hitstop_left: float = 0.0
var _saved_time_scale: float = 1.0

var _last_tick: int = 0
var _numbers: Array = []
var _flash_tweens := {}
var _punch_tweens := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	# Wall-clock time: delta is 0 while time_scale is 0 (hitstop), so it can't drive our timers.
	var now := Time.get_ticks_usec()
	var real := 0.0 if _last_tick == 0 else minf((now - _last_tick) / 1000000.0, 0.1)
	_last_tick = now
	_update_hitstop(real)
	_update_shake(real)


## Adds camera shake. `amount` is roughly pixels of offset (1-20 is a sensible range).
func shake(amount: float = 6.0) -> void:
	if not enabled or shake_scale <= 0.0:
		return
	_trauma = clampf(maxf(_trauma, amount / shake_max_offset), 0.0, 1.0)


## Current shake strength 0..1 (useful for tests and UI).
func get_trauma() -> float:
	return _trauma


## Freezes the game (Engine.time_scale = 0) for `seconds` of real time.
## Calling it again while frozen extends to the longer of the two, never stacks.
func hitstop(seconds: float = 0.06) -> void:
	if not enabled or seconds <= 0.0:
		return
	if _hitstop_left <= 0.0:
		_saved_time_scale = Engine.time_scale
	_hitstop_left = maxf(_hitstop_left, seconds)
	Engine.time_scale = 0.0


func is_hitstopped() -> bool:
	return _hitstop_left > 0.0


## Flashes a CanvasItem (Sprite2D, Control, Polygon2D...) bright, then fades back.
func flash(item: CanvasItem, color: Color = Color(4, 4, 4), time: float = 0.12) -> void:
	if not enabled or not is_instance_valid(item):
		return
	var id := item.get_instance_id()
	var original: Color = item.get_meta(&"_juice_modulate", item.self_modulate)
	item.set_meta(&"_juice_modulate", original)
	if _flash_tweens.has(id) and _flash_tweens[id].is_valid():
		_flash_tweens[id].kill()
	item.self_modulate = color
	var tween: Tween = item.create_tween()
	if tween.has_method(&"set_ignore_time_scale"):  # Godot 4.4+; on 4.3 it simply resumes after hitstop
		tween.call(&"set_ignore_time_scale", true)
	tween.tween_property(item, "self_modulate", original, time)
	tween.finished.connect(func() -> void:
		if is_instance_valid(item):
			item.self_modulate = original
			item.remove_meta(&"_juice_modulate")
		_flash_tweens.erase(id))
	_flash_tweens[id] = tween


## Squash & stretch punch on a Node2D or Control's scale, then springs back.
func punch(node: CanvasItem, strength: float = 0.25, time: float = 0.18) -> void:
	if not enabled or not is_instance_valid(node) or not ("scale" in node):
		return
	var id := node.get_instance_id()
	var original: Vector2 = node.get_meta(&"_juice_scale", node.scale)
	node.set_meta(&"_juice_scale", original)
	if _punch_tweens.has(id) and _punch_tweens[id].is_valid():
		_punch_tweens[id].kill()
	node.scale = original * Vector2(1.0 + strength, 1.0 - strength * 0.6)
	var tween: Tween = node.create_tween()
	if tween.has_method(&"set_ignore_time_scale"):  # Godot 4.4+; on 4.3 it simply resumes after hitstop
		tween.call(&"set_ignore_time_scale", true)
	tween.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", original, time)
	tween.finished.connect(func() -> void:
		if is_instance_valid(node):
			node.scale = original
			node.remove_meta(&"_juice_scale")
		_punch_tweens.erase(id))
	_punch_tweens[id] = tween


## Spawns a floating number (or any short text) at a world position in the current scene.
## Returns the JuiceNumber so you can tweak it.
func number(world_position: Vector2, value: Variant, color: Color = Color.WHITE, big: bool = false) -> JuiceNumber:
	if not enabled:
		return null
	var host := _host()
	if host == null:
		return null
	_prune_numbers()
	var label: JuiceNumber
	if _numbers.size() >= number_limit:
		label = _numbers.pop_front()
		if label.get_parent():
			label.get_parent().remove_child(label)
	else:
		label = JuiceNumber.new()
	host.add_child(label)
	label.start(world_position, str(value), color, big)
	_numbers.append(label)
	return label


## One call for a typical hit: flash + punch + number, plus shake and hitstop on big hits.
func hit(target: CanvasItem, amount: int = 0, big: bool = false) -> void:
	if not enabled or not is_instance_valid(target):
		return
	flash(target)
	punch(target, 0.3 if big else 0.18)
	if amount != 0 and target is Node2D:
		number((target as Node2D).global_position + Vector2(0, -24), amount, Color(1, 0.85, 0.3) if big else Color.WHITE, big)
	if big:
		shake(8.0)
		hitstop(0.07)
	else:
		shake(2.5)


## Number of floating numbers currently alive.
func active_numbers() -> int:
	_prune_numbers()
	return _numbers.size()


func _prune_numbers() -> void:
	var alive: Array = []
	for n in _numbers:
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			alive.append(n)
	_numbers = alive


func _host() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.current_scene if tree.current_scene != null else tree.root


func _update_hitstop(real_delta: float) -> void:
	if _hitstop_left <= 0.0:
		return
	_hitstop_left -= real_delta
	if _hitstop_left <= 0.0:
		_hitstop_left = 0.0
		Engine.time_scale = _saved_time_scale


func _update_shake(real_delta: float) -> void:
	var camera := get_viewport().get_camera_2d() if get_viewport() else null
	if camera != _shaken_camera:
		_restore_camera()
		_shaken_camera = camera
		if camera:
			_base_offset = camera.offset
			_base_rotation = camera.rotation
	if _trauma <= 0.0:
		return
	_trauma = maxf(0.0, _trauma - shake_decay * real_delta)
	_shake_time += real_delta
	if camera == null:
		return
	var power := _trauma * _trauma * shake_scale
	var offset := Vector2(sin(_shake_time * 71.0), cos(_shake_time * 53.0 + 1.3)) * shake_max_offset * power
	camera.offset = _base_offset + offset
	camera.rotation = _base_rotation + sin(_shake_time * 37.0) * shake_max_rotation * power
	if _trauma <= 0.0:
		_restore_camera()


func _restore_camera() -> void:
	if is_instance_valid(_shaken_camera):
		_shaken_camera.offset = _base_offset
		_shaken_camera.rotation = _base_rotation
