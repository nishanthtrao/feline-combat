class_name CrouchState
extends FighterState
## Crouching lowers the body box, so high attacks can whiff over it.


func enter(fighter) -> void:
	fighter.vel.x = 0.0
	fighter.crouching = true


func tick(fighter, buffer: InputBuffer, _t: int) -> String:
	if buffer.is_held(Cmd.BLOCK):
		return "block"
	if fighter.start_attack_if_pressed(buffer):
		return "attack"
	if not buffer.is_held(Cmd.DOWN):
		return "idle"
	return ""


func exit(fighter) -> void:
	fighter.crouching = false
