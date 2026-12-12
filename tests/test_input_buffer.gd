extends TestCase


func _buffer_with(frames: Array) -> InputBuffer:
	var buf := InputBuffer.new()
	for f in frames:
		buf.push(f)
	return buf


func test_detects_fresh_press() -> void:
	var buf := _buffer_with([Cmd.NONE, Cmd.LIGHT])
	assert_true(buf.was_pressed(Cmd.LIGHT))


func test_holding_is_not_a_new_press() -> void:
	var buf := _buffer_with([Cmd.LIGHT, Cmd.LIGHT, Cmd.LIGHT])
	# The only press is the very first tick, when nothing came before.
	assert_true(buf.consume(Cmd.LIGHT), "first press")
	assert_false(buf.was_pressed(Cmd.LIGHT), "still held, no new press")


func test_press_remembered_within_window() -> void:
	var frames := [Cmd.NONE, Cmd.HEAVY]
	for i in 10:
		frames.append(Cmd.NONE)
	var buf := _buffer_with(frames)
	assert_true(buf.was_pressed(Cmd.HEAVY, 12), "11 ticks ago, inside 12")
	assert_false(buf.was_pressed(Cmd.HEAVY, 5), "outside 5")


func test_consumed_press_does_not_fire_twice() -> void:
	var buf := _buffer_with([Cmd.NONE, Cmd.LIGHT, Cmd.NONE])
	assert_true(buf.consume(Cmd.LIGHT))
	assert_false(buf.consume(Cmd.LIGHT))


func test_combined_commands() -> void:
	var buf := _buffer_with([Cmd.NONE, Cmd.RIGHT, Cmd.RIGHT | Cmd.SPECIAL])
	assert_true(buf.is_held(Cmd.RIGHT))
	assert_true(buf.was_pressed(Cmd.SPECIAL, 1), "special pressed while holding right")
	assert_false(buf.was_pressed(Cmd.RIGHT, 1), "right was already held last tick")


func test_ring_wraps_without_losing_recent_input() -> void:
	var buf := InputBuffer.new(4)
	for i in 10:
		buf.push(Cmd.NONE)
	buf.push(Cmd.BLOCK)
	assert_true(buf.was_pressed(Cmd.BLOCK))


func test_describe() -> void:
	assert_eq(Cmd.describe(Cmd.RIGHT | Cmd.LIGHT), "right+light")
	assert_eq(Cmd.describe(Cmd.NONE), "none")
