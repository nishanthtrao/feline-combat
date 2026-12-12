class_name HitResolver
## Checks both fighters' hitboxes against each other's bodies once per tick.
## Both hitboxes are read before anything is applied, so two attacks that
## connect on the same tick both land (a "trade").


## Returns a list of event dictionaries, e.g. {"attacker": 0, "result": "hit"}.
static func resolve(a: Fighter, b: Fighter, clock: FightClock) -> Array:
	var events := []
	var pairs := [[a, b, 0], [b, a, 1]]
	var hits := []
	for p in pairs:
		var attacker: Fighter = p[0]
		var defender: Fighter = p[1]
		var hb := attacker.hitbox_rect()
		if hb.has_area() and hb.intersects(defender.body_rect()) and defender.state_name() != "ko" and not defender.invincible:
			hits.append(p)
	for p in hits:
		var attacker: Fighter = p[0]
		var defender: Fighter = p[1]
		var move := attacker.current_move
		attacker.move_has_hit = true
		var result := defender.receive(move, attacker.facing, attacker.charge_bonus_damage())
		if result == "counter":
			attacker.get_countered()
		clock.add_hitstop(move.hitstop)
		events.append({"attacker": p[2], "move": move.move_name, "result": result})
	return events


## Fighters are solid: if their bodies overlap, push them apart equally.
static func separate(a: Fighter, b: Fighter) -> void:
	var ra := a.body_rect()
	var rb := b.body_rect()
	var vertical := ra.position.y < rb.end.y and rb.position.y < ra.end.y
	if not vertical:
		return
	var dx := b.pos.x - a.pos.x
	var min_dist := (ra.size.x + rb.size.x) / 2.0
	if absf(dx) >= min_dist:
		return
	var dir := 1.0 if dx >= 0.0 else -1.0
	var shove := (min_dist - absf(dx)) / 2.0
	a.pos.x -= dir * shove
	b.pos.x += dir * shove
	a.clamp_to_stage()
	b.clamp_to_stage()
	# If a wall stopped one of them, move the other the rest of the way.
	var gap := absf(b.pos.x - a.pos.x)
	if gap < min_dist - 0.01:
		if is_equal_approx(a.pos.x, a.stage_left + ra.size.x / 2.0) or is_equal_approx(a.pos.x, a.stage_right - ra.size.x / 2.0):
			b.pos.x = a.pos.x + dir * min_dist
			b.clamp_to_stage()
		else:
			a.pos.x = b.pos.x - dir * min_dist
			a.clamp_to_stage()
