class_name IdleState
extends FighterState


func enter(fighter) -> void:
	fighter.vel.x = 0.0


func tick(fighter, buffer: InputBuffer, _t: int) -> String:
	return fighter.neutral_choice(buffer)
