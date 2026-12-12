class_name KoState
extends FighterState
## Knocked out. Stays here until the round is reset.


func enter(fighter) -> void:
	fighter.vel.x = 0.0
