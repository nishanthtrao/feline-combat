extends TestCase
## Hunker, back-hop and counter.

const SWIPE_HIT_TICK := 6   # press tick + swipe startup (see test_combat.gd)
const POUNCE_HIT_TICK := 13


func _close_fight() -> Fight:
	var fight := Fight.new(500.0, 1280.0)
	fight.fighters[0].pos.x = 600
	fight.fighters[1].pos.x = 715
	return fight


func _run(fight: Fight, p1: int, p2: int, n: int) -> void:
	for i in n:
		fight.tick(p1, p2)


func test_hunker_ducks_swipe() -> void:
	var fight := _close_fight()
	_run(fight, Cmd.NONE, Cmd.DOWN, 2)
	assert_eq(fight.fighters[1].state_name(), "hunker")
	fight.tick(Cmd.LIGHT, Cmd.DOWN)
	_run(fight, Cmd.NONE, Cmd.DOWN, 30)
	assert_eq(fight.fighters[1].health, 100, "swipe went over")


func test_pounce_hits_hunker() -> void:
	var fight := _close_fight()
	_run(fight, Cmd.NONE, Cmd.DOWN, 2)
	fight.tick(Cmd.HEAVY, Cmd.DOWN)
	_run(fight, Cmd.NONE, Cmd.DOWN, 30)
	assert_eq(fight.fighters[1].health, 86)


func test_charged_pounce_does_more_damage() -> void:
	var fight := _close_fight()
	fight.fighters[1].pos.x = 950  # out of range unless the lunge is charged
	var me := fight.fighters[0]
	_run(fight, Cmd.DOWN, Cmd.NONE, me.stats.hunker_charge_ticks + 2)
	assert_eq(me.charge, 1.0, "fully charged")
	fight.tick(Cmd.DOWN | Cmd.HEAVY, Cmd.NONE)
	_run(fight, Cmd.NONE, Cmd.NONE, 60)
	assert_eq(fight.fighters[1].health, 100 - 14 - me.stats.charge_damage_bonus)
	assert_eq(me.charge, 0.0, "charge spent")


func test_uncharged_pounce_from_far_whiffs() -> void:
	var fight := _close_fight()
	fight.fighters[1].pos.x = 950
	fight.tick(Cmd.HEAVY, Cmd.NONE)
	_run(fight, Cmd.NONE, Cmd.NONE, 40)
	assert_eq(fight.fighters[1].health, 100, "charge is what gives the reach")


func test_backhop_moves_away_and_dodges() -> void:
	var fight := _close_fight()
	var dummy := fight.fighters[1]  # faces left, so back is RIGHT
	var x := dummy.pos.x
	fight.tick(Cmd.LIGHT, Cmd.BLOCK | Cmd.RIGHT)
	assert_eq(dummy.state_name(), "backhop")
	_run(fight, Cmd.NONE, Cmd.NONE, 30)
	assert_eq(dummy.health, 100, "swipe missed")
	assert_true(dummy.pos.x > x + 50, "hopped back")
	assert_eq(dummy.state_name(), "idle")


func test_backhop_is_invincible_only_early() -> void:
	var fight := _close_fight()
	var dummy := fight.fighters[1]
	fight.tick(Cmd.NONE, Cmd.BLOCK | Cmd.RIGHT)
	assert_true(dummy.invincible, "tick 0 invincible")
	_run(fight, Cmd.NONE, Cmd.NONE, dummy.stats.backhop_invincible_ticks + 1)
	assert_false(dummy.invincible, "landing is vulnerable")


func test_hold_back_while_blocking_hops() -> void:
	var fight := _close_fight()
	_run(fight, Cmd.NONE, Cmd.BLOCK, 3)
	fight.tick(Cmd.NONE, Cmd.BLOCK | Cmd.RIGHT)
	assert_eq(fight.fighters[1].state_name(), "backhop")


func test_tapped_block_counters() -> void:
	var fight := _close_fight()
	fight.tick(Cmd.LIGHT, Cmd.NONE)
	_run(fight, Cmd.NONE, Cmd.NONE, SWIPE_HIT_TICK - 3)
	_run(fight, Cmd.NONE, Cmd.BLOCK, 3)  # block pressed 2 ticks before the hit
	var me := fight.fighters[0]
	var dummy := fight.fighters[1]
	assert_eq(dummy.state_name(), "counter")
	assert_eq(dummy.health, 100)
	assert_eq(me.health, 100, "a counter does no damage")
	assert_eq(me.state_name(), "hitstun", "attacker staggered")


func test_held_block_is_not_a_counter() -> void:
	var fight := _close_fight()
	_run(fight, Cmd.NONE, Cmd.BLOCK, 10)
	fight.tick(Cmd.LIGHT, Cmd.BLOCK)
	_run(fight, Cmd.NONE, Cmd.BLOCK, SWIPE_HIT_TICK)
	assert_eq(fight.fighters[1].state_name(), "block")
	assert_eq(fight.fighters[0].state_name() != "hitstun", true)


func test_counter_opens_a_punish() -> void:
	var fight := _close_fight()
	fight.tick(Cmd.LIGHT, Cmd.NONE)
	_run(fight, Cmd.NONE, Cmd.NONE, SWIPE_HIT_TICK - 3)
	_run(fight, Cmd.NONE, Cmd.BLOCK, 3)
	# Wait out hitstop and the counter animation, then swipe back.
	_run(fight, Cmd.NONE, Cmd.NONE, 5 + CounterState.DURATION)
	fight.tick(Cmd.NONE, Cmd.LIGHT)  # buffered if the counter pose is still finishing
	_run(fight, Cmd.NONE, Cmd.NONE, SWIPE_HIT_TICK + 3)
	assert_true(fight.fighters[0].health < 100, "punished while staggered")
