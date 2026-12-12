class_name CrouchState
extends FighterState
## Crouching lowers the hurtbox (later: dodges high attacks). No movement.


func enter(fighter) -> void:
	fighter.vel.x = 0.0
	fighter.crouching = true


func tick(_fighter, buffer: InputBuffer, _t: int) -> String:
	if not buffer.is_held(Cmd.DOWN):
		return "idle"
	return ""


func exit(fighter) -> void:
	fighter.crouching = false
