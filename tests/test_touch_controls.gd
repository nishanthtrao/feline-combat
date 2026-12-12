extends TestCase
## Touch tests call the press/drag/release handlers directly, as a finger would.


func _controls() -> TouchControls:
	var c := TouchControls.new()
	c.size = Vector2(1280, 720)
	c._stick_center = c._default_stick_center()
	return c


func test_nothing_held_at_rest() -> void:
	var c := _controls()
	assert_eq(c.held(), Cmd.NONE)
	c.free()


func test_stick_right_and_dead_zone() -> void:
	var c := _controls()
	var centre := c._stick_center
	c._on_press(0, centre + Vector2(10, 0))
	assert_eq(c.held(), Cmd.NONE, "inside dead zone")
	c._on_drag(0, centre + Vector2(90, 0))
	assert_eq(c.held(), Cmd.RIGHT)
	c._on_drag(0, centre + Vector2(70, -70))
	assert_eq(c.held(), Cmd.RIGHT | Cmd.UP, "diagonal up-right")
	c._on_release(0)
	assert_eq(c.held(), Cmd.NONE)
	c.free()


func test_two_fingers_stick_and_button() -> void:
	var c := _controls()
	c._on_press(0, c._stick_center + Vector2(-100, 0))
	c._on_press(1, c._button_center(0))  # Swipe
	assert_eq(c.held(), Cmd.LEFT | Cmd.LIGHT)
	c._on_release(1)
	assert_eq(c.held(), Cmd.LEFT)
	c.free()


func test_slide_between_buttons() -> void:
	var c := _controls()
	c._on_press(3, c._button_center(0))
	c._on_drag(3, c._button_center(1))
	assert_eq(c.held(), Cmd.HEAVY, "slid from Swipe onto Pounce")
	c.free()


func test_floating_stick_centres_on_thumb() -> void:
	var c := _controls()
	c.floating_stick = true
	c._on_press(0, Vector2(400, 300))
	assert_eq(c.held(), Cmd.NONE, "thumb lands = centre")
	c._on_drag(0, Vector2(400, 420))
	assert_eq(c.held(), Cmd.DOWN)
	c.free()
