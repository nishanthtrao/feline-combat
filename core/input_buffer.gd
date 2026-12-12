class_name InputBuffer
extends RefCounted
## Remembers the last few ticks of commands for one fighter.
##
## On a touch screen players press slightly early. If they tap Swipe 6 ticks
## before their current move ends, we still want the swipe to come out. The
## buffer keeps a short history so the state machine can ask
## "was LIGHT pressed in the last 12 ticks?" and consume that press once used.

const DEFAULT_WINDOW := 12  # 12 ticks = 200 ms at 60 Hz

var size: int
var _history: PackedInt32Array   # held commands per tick, newest at _head
var _consumed: PackedInt32Array  # presses already used, per tick
var _head := -1
var _count := 0


func _init(buffer_size: int = 30) -> void:
	size = maxi(buffer_size, 2)
	_history.resize(size)
	_consumed.resize(size)


## Record the commands held during this tick. Call exactly once per tick.
func push(held: int) -> void:
	_head = (_head + 1) % size
	_history[_head] = held
	_consumed[_head] = 0
	_count = mini(_count + 1, size)


## Commands held on the newest tick.
func held() -> int:
	return _history[_head] if _count > 0 else Cmd.NONE


## True if `cmd` is held on the newest tick.
func is_held(cmd: int) -> bool:
	return (held() & cmd) == cmd


## True if `cmd` went from released to pressed within the last `window` ticks
## and that press has not been consumed yet.
func was_pressed(cmd: int, window: int = DEFAULT_WINDOW) -> bool:
	return _find_press(cmd, window) >= 0


## Like was_pressed, but marks the press as used so it can't fire twice.
func consume(cmd: int, window: int = DEFAULT_WINDOW) -> bool:
	var idx := _find_press(cmd, window)
	if idx < 0:
		return false
	_consumed[idx] |= cmd
	return true


func clear() -> void:
	_head = -1
	_count = 0


## Returns the ring index of the newest unconsumed press, or -1.
func _find_press(cmd: int, window: int) -> int:
	var n := mini(window, _count)
	for age in n:
		var idx := posmod(_head - age, size)
		var now := _history[idx]
		if (now & cmd) != cmd or (_consumed[idx] & cmd) == cmd:
			continue
		# A press is an edge: held now, not held the tick before.
		var before := Cmd.NONE
		if age + 1 < _count:
			before = _history[posmod(idx - 1, size)]
		if (before & cmd) != cmd:
			return idx
	return -1
