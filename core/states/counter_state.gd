class_name CounterState
extends FighterState
## A successful counter: a quick paw parry. Short, then back to neutral,
## while the attacker is still staggered, so there's time to punish.

const DURATION := 10


func enter(fighter) -> void:
	fighter.vel.x = 0.0


func tick(_fighter, _buffer: InputBuffer, t: int) -> String:
	return "idle" if t >= DURATION else ""
