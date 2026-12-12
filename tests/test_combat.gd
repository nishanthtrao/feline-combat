extends TestCase
## Combat tests. Fighters start 50 px apart so swipes can reach.

## The press tick switches to the attack state; the attack's tick 0 is the
## next tick. So swipe (startup 5) hits 6 ticks after the press tick.
const SWIPE_HIT_TICK := 6


func _close_fight() -> Fight:
	var fight := Fight.new(500.0, 1280.0)
	fight.fighters[0].pos.x = 600
	fight.fighters[1].pos.x = 715  # bodies 110 wide: 5 px gap
	return fight


## Run n ticks with fixed inputs.
func _run(fight: Fight, p1: int, p2: int, n: int) -> void:
	for i in n:
		fight.tick(p1, p2)


func _press(fight: Fight, p1: int, p2 := Cmd.NONE) -> void:
	fight.tick(p1, p2)


func test_swipe_hits_after_startup_and_deals_damage() -> void:
	var fight := _close_fight()
	var dummy := fight.fighters[1]
	_press(fight, Cmd.LIGHT)
	assert_eq(fight.fighters[0].state_name(), "attack")
	_run(fight, Cmd.NONE, Cmd.NONE, SWIPE_HIT_TICK - 1)
	assert_eq(dummy.health, 100, "no damage during startup")
	_run(fight, Cmd.NONE, Cmd.NONE, 1)
	assert_eq(dummy.health, 94, "swipe does 6")
	assert_eq(dummy.state_name(), "hitstun")
	assert_eq(fight.clock.hitstop_ticks, 5, "hitstop started")


func test_move_hits_only_once() -> void:
	var fight := _close_fight()
	_press(fight, Cmd.LIGHT)
	_run(fight, Cmd.NONE, Cmd.NONE, 40)
	assert_eq(fight.fighters[1].health, 94)


func test_whiff_out_of_range() -> void:
	var fight := _close_fight()
	fight.fighters[1].pos.x = 900
	_press(fight, Cmd.LIGHT)
	_run(fight, Cmd.NONE, Cmd.NONE, 30)
	assert_eq(fight.fighters[1].health, 100)
	assert_eq(fight.fighters[0].state_name(), "idle", "recovered")


func test_block_stops_damage_and_causes_blockstun() -> void:
	var fight := _close_fight()
	_press(fight, Cmd.LIGHT, Cmd.BLOCK)
	_run(fight, Cmd.NONE, Cmd.BLOCK, SWIPE_HIT_TICK)
	assert_eq(fight.fighters[1].health, 100, "swipe has no chip")
	assert_eq(fight.fighters[1].state_name(), "block")
	assert_true(fight.fighters[1].stun_ticks > 0, "in blockstun")
	# Letting go during blockstun doesn't drop the guard.
	_run(fight, Cmd.NONE, Cmd.NONE, 3)
	assert_eq(fight.fighters[1].state_name(), "block")


func test_pounce_chips_through_block() -> void:
	var fight := _close_fight()
	_press(fight, Cmd.HEAVY, Cmd.BLOCK)
	_run(fight, Cmd.NONE, Cmd.BLOCK, 30)
	assert_eq(fight.fighters[1].health, 99)


func test_hit_pushes_defender_back() -> void:
	var fight := _close_fight()
	var x := fight.fighters[1].pos.x
	_press(fight, Cmd.LIGHT)
	_run(fight, Cmd.NONE, Cmd.NONE, 40)
	assert_true(fight.fighters[1].pos.x > x + 10, "slid away from the attacker")


func test_swipe_cancels_into_pounce_on_hit() -> void:
	var fight := _close_fight()
	_press(fight, Cmd.LIGHT)
	_run(fight, Cmd.NONE, Cmd.NONE, SWIPE_HIT_TICK)  # swipe lands
	_press(fight, Cmd.HEAVY)
	_run(fight, Cmd.NONE, Cmd.NONE, 40)
	assert_eq(fight.fighters[1].health, 100 - 6 - 14, "swipe + pounce combo")


func test_no_cancel_on_whiff() -> void:
	var fight := _close_fight()
	fight.fighters[1].pos.x = 900
	_press(fight, Cmd.LIGHT)
	_run(fight, Cmd.NONE, Cmd.NONE, SWIPE_HIT_TICK)
	_press(fight, Cmd.HEAVY)
	assert_eq(fight.fighters[0].current_move.move_name, "swipe", "still recovering from swipe")


func test_trade_both_hit() -> void:
	var fight := _close_fight()
	_press(fight, Cmd.LIGHT, Cmd.LIGHT)
	_run(fight, Cmd.NONE, Cmd.NONE, SWIPE_HIT_TICK)
	assert_eq(fight.fighters[0].health, 94)
	assert_eq(fight.fighters[1].health, 94)


func test_ko_ends_round() -> void:
	var fight := _close_fight()
	fight.fighters[1].health = 5
	_press(fight, Cmd.LIGHT)
	_run(fight, Cmd.NONE, Cmd.NONE, SWIPE_HIT_TICK)
	assert_eq(fight.fighters[1].state_name(), "ko")
	assert_eq(fight.winner(), 0)
	fight.reset()
	assert_eq(fight.winner(), -1, "reset starts a new round")
	assert_eq(fight.fighters[1].health, 100)


func test_bodies_cannot_overlap() -> void:
	var fight := _close_fight()
	_run(fight, Cmd.RIGHT, Cmd.LEFT, 30)
	var gap := fight.fighters[1].pos.x - fight.fighters[0].pos.x
	assert_true(gap >= 110.0 - 0.01, "gap %f" % gap)


func test_fighters_face_each_other() -> void:
	var fight := _close_fight()
	_run(fight, Cmd.NONE, Cmd.NONE, 1)
	assert_eq(fight.fighters[0].facing, 1)
	assert_eq(fight.fighters[1].facing, -1)


func test_dummy_is_deterministic() -> void:
	var a := Fight.new(500.0, 1280.0)
	var b := Fight.new(500.0, 1280.0)
	var da := SparringDummy.new(3)
	var db := SparringDummy.new(3)
	for i in 600:
		a.tick(Cmd.NONE, da.decide(a.fighters[1]))
		b.tick(Cmd.NONE, db.decide(b.fighters[1]))
	assert_eq(a.fighters[1].pos, b.fighters[1].pos, "same seed, same fight")
	assert_eq(a.fighters[0].health, b.fighters[0].health)
