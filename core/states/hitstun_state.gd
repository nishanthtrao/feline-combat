class_name HitstunState
extends FighterState
## Reeling from a hit: no control until stun_ticks runs out.


func enter(fighter) -> void:
	fighter.vel.x = 0.0


func tick(fighter, _buffer: InputBuffer, _t: int) -> String:
	if fighter.health <= 0:
		return "ko"
	fighter.stun_ticks -= 1
	if fighter.stun_ticks <= 0:
		return "idle"
	return ""
