class_name BackhopState
extends FighterState
## Block + back: the startled leap backwards.
## The first `backhop_invincible_ticks` can't be hit; the landing after that
## is vulnerable, so spamming hops gets punished.


func enter(fighter) -> void:
	fighter.vel.x = -fighter.facing * fighter.stats.backhop_speed
	fighter.invincible = true


func tick(fighter, _buffer: InputBuffer, t: int) -> String:
	var s: FighterStats = fighter.stats
	fighter.invincible = t < s.backhop_invincible_ticks
	if t >= s.backhop_air_ticks:
		fighter.vel.x = 0.0  # landed, now recovering
	if t >= s.backhop_air_ticks + s.backhop_recovery_ticks:
		return "idle"
	return ""


func exit(fighter) -> void:
	fighter.vel.x = 0.0
	fighter.invincible = false
