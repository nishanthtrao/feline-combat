class_name TouchControls
extends Control
## On-screen virtual stick (left) and four buttons (right), with multitouch.
##
## Each finger is tracked by its index. A finger that starts on the left half
## drives the stick; a finger on a button holds that button and can slide onto
## a neighbour. `held()` returns the combined Cmd mask for this instant.
## Drawing uses _draw(), so there are no image assets yet.

## true: the stick appears wherever the thumb lands on the left half.
@export var floating_stick := false
@export var stick_radius := 110.0
@export var dead_zone := 0.3
@export var button_radius := 62.0

const BUTTONS := [
	{"cmd": Cmd.LIGHT, "label": "Swipe", "offset": Vector2(-150, 0)},
	{"cmd": Cmd.HEAVY, "label": "Pounce", "offset": Vector2(0, 0)},
	{"cmd": Cmd.SPECIAL, "label": "Special", "offset": Vector2(-75, -130)},
	{"cmd": Cmd.BLOCK, "label": "Block", "offset": Vector2(75, -130)},
]

var _stick_finger := -1
var _stick_center := Vector2.ZERO
var _stick_vector := Vector2.ZERO       # -1..1 on each axis
var _button_fingers := {}               # finger index -> Cmd flag


func _ready() -> void:
	# Fill the screen. set_anchors_preset alone leaves the size at zero, which
	# put the stick off-screen; this version also sets the offsets.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_on_resized)
	_on_resized()


func _on_resized() -> void:
	if _stick_finger == -1:
		_stick_center = _default_stick_center()
	queue_redraw()


func held() -> int:
	var mask := Cmd.NONE
	if _stick_vector.length() >= dead_zone:
		var v := _stick_vector.normalized()
		if v.x < -0.38: mask |= Cmd.LEFT
		if v.x > 0.38: mask |= Cmd.RIGHT
		if v.y < -0.5: mask |= Cmd.UP
		if v.y > 0.5: mask |= Cmd.DOWN
	for cmd in _button_fingers.values():
		mask |= cmd
	return mask


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_on_press(event.index, event.position)
		else:
			_on_release(event.index)
		queue_redraw()
	elif event is InputEventScreenDrag:
		_on_drag(event.index, event.position)
		queue_redraw()


func _on_press(finger: int, at: Vector2) -> void:
	var cmd := _button_at(at)
	if cmd != Cmd.NONE:
		_button_fingers[finger] = cmd
	elif at.x < size.x * 0.5 and _stick_finger == -1:
		_stick_finger = finger
		if floating_stick:
			_stick_center = at
		_update_stick(at)


func _on_drag(finger: int, at: Vector2) -> void:
	if finger == _stick_finger:
		_update_stick(at)
	elif _button_fingers.has(finger):
		var cmd := _button_at(at)
		if cmd != Cmd.NONE:
			_button_fingers[finger] = cmd  # slide between buttons


func _on_release(finger: int) -> void:
	if finger == _stick_finger:
		_stick_finger = -1
		_stick_vector = Vector2.ZERO
		_stick_center = _default_stick_center()
	_button_fingers.erase(finger)


func _update_stick(at: Vector2) -> void:
	_stick_vector = ((at - _stick_center) / stick_radius).limit_length(1.0)


func _button_center(i: int) -> Vector2:
	var anchor := Vector2(size.x - 165, size.y - 100)
	return anchor + BUTTONS[i]["offset"]


func _button_at(at: Vector2) -> int:
	for i in BUTTONS.size():
		# Hit area is 20% larger than the drawn circle: fingers are imprecise.
		if at.distance_to(_button_center(i)) <= button_radius * 1.2:
			return BUTTONS[i]["cmd"]
	return Cmd.NONE


func _default_stick_center() -> Vector2:
	return Vector2(190, size.y - 170)


func _draw() -> void:
	var ring := Color(1, 1, 1, 0.35)
	draw_arc(_stick_center, stick_radius, 0, TAU, 48, ring, 3.0)
	draw_circle(_stick_center + _stick_vector * stick_radius, 44, Color(1, 1, 1, 0.45))
	var pressed := held()
	var font := get_theme_default_font()
	for i in BUTTONS.size():
		var b: Dictionary = BUTTONS[i]
		var c := _button_center(i)
		var on: bool = (pressed & b["cmd"]) != 0
		draw_circle(c, button_radius, Color(1, 1, 1, 0.55 if on else 0.2))
		draw_arc(c, button_radius, 0, TAU, 40, ring, 2.0)
		var text: String = b["label"]
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, 18).x
		draw_string(font, c + Vector2(-w / 2.0, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
