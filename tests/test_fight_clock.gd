extends TestCase


func test_runs_one_tick_per_sixtieth_of_a_second() -> void:
	var clock := FightClock.new()
	assert_eq(clock.advance(1.0 / 60.0 + 0.0001), 1)


func test_banks_partial_frames() -> void:
	var clock := FightClock.new()
	# A 120 fps phone: two half-ticks make one tick.
	assert_eq(clock.advance(1.0 / 120.0), 0, "first half")
	assert_eq(clock.advance(1.0 / 120.0 + 0.0001), 1, "second half")


func test_slow_phone_runs_two_ticks_per_frame() -> void:
	var clock := FightClock.new()
	assert_eq(clock.advance(1.0 / 30.0 + 0.0001), 2)


func test_one_second_is_sixty_ticks_at_any_frame_rate() -> void:
	for fps in [30, 60, 90, 120]:
		var clock := FightClock.new()
		var ticks := 0
		for i in fps:
			ticks += clock.advance(1.0 / fps)
		# Float rounding may leave the last tick banked for the next frame.
		assert_true(ticks >= 59 and ticks <= 60, "fps %d gave %d ticks" % [fps, ticks])


func test_long_stall_is_capped() -> void:
	var clock := FightClock.new()
	assert_eq(clock.advance(2.0), FightClock.MAX_TICKS_PER_FRAME)
	assert_true(clock.advance(0.0) <= 1, "backlog dropped")


func test_pause_runs_nothing() -> void:
	var clock := FightClock.new()
	clock.paused = true
	assert_eq(clock.advance(1.0), 0)


func test_hitstop_freezes_fighters_for_n_ticks() -> void:
	var clock := FightClock.new()
	clock.add_hitstop(3)
	assert_false(clock.step(), "tick 1")
	assert_false(clock.step(), "tick 2")
	assert_false(clock.step(), "tick 3")
	assert_true(clock.step(), "tick 4")
	assert_eq(clock.tick_count, 4)


func test_overlapping_hitstop_keeps_longer() -> void:
	var clock := FightClock.new()
	clock.add_hitstop(6)
	clock.add_hitstop(2)
	assert_eq(clock.hitstop_ticks, 6)
