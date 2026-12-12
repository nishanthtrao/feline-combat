class_name BlockState
extends FighterState
## Holding Block stops all damage except chip. While in blockstun the fighter
## must keep blocking, even if the button is released.
## Tapping Block just before a hit lands is a counter (see Fighter.receive).


func enter(fighter) -> void:
	fighter.vel.x = 0.0


func tick(fighter, buffer: InputBuffer, _t: int) -> String:
	if fighter.stun_ticks > 0:
		fighter.stun_ticks -= 1
		return ""
	if not buffer.is_held(Cmd.BLOCK):
		return "idle"
	# Block held, then back pressed: hop away.
	var back := Cmd.LEFT if fighter.facing > 0 else Cmd.RIGHT
	if buffer.consume(back, 4):
		return "backhop"
	return ""
