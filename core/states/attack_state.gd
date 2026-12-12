class_name AttackState
extends FighterState
## Plays fighter.current_move through startup, active and recovery.
## Keeps its own tick counter so a cancel can restart it with a new move.

var _t := 0


func enter(fighter) -> void:
	_t = 0
	fighter.vel.x = 0.0
	fighter.move_has_hit = false


func tick(fighter, buffer: InputBuffer, _ticks: int) -> String:
	var move: MoveData = fighter.current_move
	# Cancel: after a hit lands, a buffered press of an allowed move starts it now.
	if fighter.move_has_hit and _t >= move.startup:
		for next_name in move.cancels_into:
			var next: MoveData = fighter.moves[next_name]
			if buffer.consume(fighter.button_for(next_name)):
				fighter.current_move = next
				enter(fighter)
				move = next
				break
	var lunging := move.lunge_speed > 0.0 and _t < move.startup + move.active
	var speed: float = move.lunge_speed * (1.0 + fighter.stats.charge_lunge_bonus * fighter.charge)
	fighter.vel.x = fighter.facing * speed if lunging else 0.0
	fighter.attack_tick = _t
	_t += 1
	if _t >= move.total():
		return "idle"
	return ""


func exit(fighter) -> void:
	fighter.vel.x = 0.0
	fighter.attack_tick = -1
	fighter.charge = 0.0
