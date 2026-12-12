class_name M0Input
extends RefCounted
## Temporary input for M0: keyboard on PC, simple touch zones on a phone.
## M1 replaces the touch part with the real on-screen stick and buttons.
## Either way the output is a Cmd bit mask, the only thing combat reads.

var _touches := {}  # finger index -> screen position


func handle_event(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touches[event.index] = event.position
		else:
			_touches.erase(event.index)
	elif event is InputEventScreenDrag:
		_touches[event.index] = event.position


## Read the commands held right now.
func sample(viewport_size: Vector2) -> int:
	var mask := Cmd.NONE
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		mask |= Cmd.LEFT
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		mask |= Cmd.RIGHT
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		mask |= Cmd.UP
	if Input.is_physical_key_pressed(KEY_J):
		mask |= Cmd.LIGHT
	# Touch zones: left quarter = left, second quarter = right, right half = jump.
	for pos in _touches.values():
		var x: float = pos.x / viewport_size.x
		if x < 0.25:
			mask |= Cmd.LEFT
		elif x < 0.5:
			mask |= Cmd.RIGHT
		else:
			mask |= Cmd.UP
	return mask
