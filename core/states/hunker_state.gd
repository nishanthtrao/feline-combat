class_name HunkerState
extends FighterState
## Stick down: the cat flattens low, ears back, the pre-pounce stance.
## - The lower body ducks high attacks like Swipe.
## - Holding it charges the next Pounce (up to stats.hunker_charge_ticks).


func enter(fighter) -> void:
	fighter.vel.x = 0.0
	fighter.hunkering = true
	fighter.charge = 0.0


func tick(fighter, buffer: InputBuffer, t: int) -> String:
	fighter.charge = minf(float(t) / fighter.stats.hunker_charge_ticks, 1.0)
	if buffer.is_held(Cmd.BLOCK):
		fighter.charge = 0.0
		return "block"
	if fighter.start_attack_if_pressed(buffer):
		return "attack"  # keeps fighter.charge for the attack to use
	if not buffer.is_held(Cmd.DOWN):
		fighter.charge = 0.0
		return "idle"
	return ""


func exit(fighter) -> void:
	fighter.hunkering = false
