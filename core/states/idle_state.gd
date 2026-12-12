class_name IdleState
extends FighterState


func enter(fighter) -> void:
	fighter.vel.x = 0.0


func tick(fighter, buffer: InputBuffer, _t: int) -> String:
	if buffer.consume(Cmd.UP, 4):
		return "jump"
	if buffer.is_held(Cmd.DOWN):
		return "crouch"
	if fighter.walk_direction(buffer) != 0:
		return "walk"
	return ""
