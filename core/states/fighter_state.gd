class_name FighterState
extends RefCounted
## Base class for one thing a fighter can be doing (idle, walking, jumping...).
## Subclasses override the three hooks. `fighter` is untyped here only to avoid
## a circular class reference; it is always a Fighter.

## Called once when the state starts.
func enter(_fighter) -> void:
	pass


## Called every tick. Return the next state's name, or "" to stay.
func tick(_fighter, _buffer: InputBuffer, _ticks_in_state: int) -> String:
	return ""


## Called once when leaving the state.
func exit(_fighter) -> void:
	pass
