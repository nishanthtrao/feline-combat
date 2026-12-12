class_name JumpState
extends FighterState
## A committed arc: horizontal speed is chosen at take-off and can't change
## mid-air. That makes jumps readable and punishable, which fighters rely on.

const PRE_JUMP_TICKS := 3  # crouch before leaving the ground (anticipation)

var _air_dir := 0


func enter(fighter) -> void:
	_air_dir = 0
	fighter.vel.x = 0.0


func tick(fighter, buffer: InputBuffer, t: int) -> String:
	if t < PRE_JUMP_TICKS:
		# Direction held at the end of the pre-jump decides the arc.
		_air_dir = fighter.walk_direction(buffer)
		return ""
	if t == PRE_JUMP_TICKS:
		fighter.vel.y = fighter.stats.jump_velocity
		fighter.vel.x = _air_dir * fighter.stats.jump_forward_speed
		fighter.on_floor = false
		return ""
	if fighter.on_floor:
		return "idle"
	return ""


func exit(fighter) -> void:
	fighter.vel.x = 0.0
