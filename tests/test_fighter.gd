extends TestCase
## Movement tests. A helper "plays" a list of inputs, one per tick.

const FLOOR := 500.0


func _fighter() -> Fighter:
	return Fighter.new(FighterStats.new(), Vector2(640, FLOOR))


## Push `cmd` for `ticks` ticks and run the fighter each tick.
func _hold(f: Fighter, buf: InputBuffer, cmd: int, ticks: int) -> void:
	for i in ticks:
		buf.push(cmd)
		f.tick(buf)


func test_starts_idle_on_floor() -> void:
	var f := _fighter()
	assert_eq(f.state_name(), "idle")
	assert_true(f.on_floor)


func test_walks_right_at_walk_speed() -> void:
	var f := _fighter()
	var buf := InputBuffer.new()
	_hold(f, buf, Cmd.RIGHT, 1)  # idle -> walk this tick
	assert_eq(f.state_name(), "walk")
	var x := f.pos.x
	_hold(f, buf, Cmd.RIGHT, 10)
	assert_eq(f.pos.x - x, 10 * f.stats.walk_speed, "10 ticks of forward walk")


func test_walking_back_is_slower() -> void:
	var f := _fighter()
	var buf := InputBuffer.new()
	_hold(f, buf, Cmd.LEFT, 1)
	var x := f.pos.x
	_hold(f, buf, Cmd.LEFT, 10)
	assert_eq(x - f.pos.x, 10 * f.stats.walk_speed * f.stats.back_walk_factor)


func test_release_returns_to_idle_and_stops() -> void:
	var f := _fighter()
	var buf := InputBuffer.new()
	_hold(f, buf, Cmd.RIGHT, 5)
	_hold(f, buf, Cmd.NONE, 1)
	assert_eq(f.state_name(), "idle")
	var x := f.pos.x
	_hold(f, buf, Cmd.NONE, 5)
	assert_eq(f.pos.x, x, "no sliding")


func test_hunker_lowers_body_and_blocks_walking() -> void:
	var f := _fighter()
	var buf := InputBuffer.new()
	_hold(f, buf, Cmd.DOWN, 2)
	assert_eq(f.state_name(), "hunker")
	assert_eq(f.body_rect().size.y, f.stats.hunker_height)
	var x := f.pos.x
	_hold(f, buf, Cmd.DOWN | Cmd.RIGHT, 5)
	assert_eq(f.pos.x, x, "can't walk while hunkered")
	_hold(f, buf, Cmd.NONE, 1)
	assert_eq(f.state_name(), "idle")
	assert_eq(f.body_rect().size.y, f.stats.body_size.y)


func test_jump_leaves_ground_and_lands() -> void:
	var f := _fighter()
	var buf := InputBuffer.new()
	_hold(f, buf, Cmd.UP, 1)
	assert_eq(f.state_name(), "jump")
	_hold(f, buf, Cmd.NONE, JumpState.PRE_JUMP_TICKS + 2)
	assert_false(f.on_floor, "airborne after pre-jump")
	assert_true(f.pos.y < FLOOR)
	var landed := false
	for i in 120:
		_hold(f, buf, Cmd.NONE, 1)
		if f.state_name() == "idle":
			landed = true
			break
	assert_true(landed, "lands within 2 seconds")
	assert_eq(f.pos.y, FLOOR, "back on the floor")


func test_jump_arc_is_committed() -> void:
	var f := _fighter()
	var buf := InputBuffer.new()
	_hold(f, buf, Cmd.UP | Cmd.RIGHT, JumpState.PRE_JUMP_TICKS + 2)
	var speed := f.vel.x
	assert_eq(speed, f.stats.jump_forward_speed, "forward jump")
	_hold(f, buf, Cmd.LEFT, 5)
	assert_eq(f.vel.x, speed, "can't steer mid-air")


func test_jump_press_buffered_just_before_landing() -> void:
	var f := _fighter()
	var buf := InputBuffer.new()
	_hold(f, buf, Cmd.UP, 1)
	_hold(f, buf, Cmd.NONE, 1)
	# Fall until 2 ticks before landing, then tap jump early.
	while true:
		var next_y := f.pos.y + f.vel.y + f.stats.gravity
		if not f.on_floor and next_y + (f.vel.y + 2 * f.stats.gravity) >= FLOOR:
			break
		_hold(f, buf, Cmd.NONE, 1)
	_hold(f, buf, Cmd.UP, 1)
	_hold(f, buf, Cmd.NONE, 4)
	assert_eq(f.state_name(), "jump", "early tap still jumps after landing")


func test_stays_inside_stage() -> void:
	var f := _fighter()
	var buf := InputBuffer.new()
	_hold(f, buf, Cmd.RIGHT, 400)
	assert_eq(f.pos.x, f.stage_right - f.stats.body_size.x / 2.0)
