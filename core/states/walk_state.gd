class_name WalkState
extends FighterState


func tick(fighter, buffer: InputBuffer, _t: int) -> String:
	var choice: String = fighter.neutral_choice(buffer)
	if choice != "walk":
		return choice
	var dir: int = fighter.walk_direction(buffer)
	# Walking backwards (away from the opponent) is a little slower,
	# a common fighting-game convention that makes retreating a choice.
	var speed: float = fighter.stats.walk_speed
	if dir != fighter.facing:
		speed *= fighter.stats.back_walk_factor
	fighter.vel.x = dir * speed
	return ""


func exit(fighter) -> void:
	fighter.vel.x = 0.0
