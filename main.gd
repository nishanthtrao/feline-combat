extends Node2D
## M0 sandbox: a placeholder "cat" (a box) driven by the fixed 60 Hz clock.
##
## The pattern here is the one the real fight will use:
##   1. _process gets a variable frame time (delta).
##   2. FightClock turns it into whole 60 Hz ticks.
##   3. Each tick: sample input -> push to InputBuffer -> update the fighter.
##   4. Drawing happens after, and never changes game state.

const WALK_SPEED := 6.0      # pixels per tick
const JUMP_VELOCITY := -16.0  # pixels per tick, negative is up
const GRAVITY := 0.9          # pixels per tick per tick
const FLOOR_Y := 560.0
const BOX := Vector2(80, 60)

var clock := FightClock.new()
var buffer := InputBuffer.new()
var input := M0Input.new()

var pos := Vector2(640, FLOOR_Y)
var vel := Vector2.ZERO
var flash_ticks := 0  # visual feedback when the light attack is pressed

@onready var _label := Label.new()


func _ready() -> void:
	_label.position = Vector2(16, 16)
	add_child(_label)


func _unhandled_input(event: InputEvent) -> void:
	input.handle_event(event)


func _process(delta: float) -> void:
	for i in clock.advance(delta):
		buffer.push(input.sample(get_viewport_rect().size))
		if clock.step():
			_tick()
	_label.text = "FPS %d   tick %d   input %s" % [Engine.get_frames_per_second(), clock.tick_count, Cmd.describe(buffer.held())]
	queue_redraw()


## One fixed step of game logic. Everything is measured in ticks, not seconds.
func _tick() -> void:
	var on_floor := pos.y >= FLOOR_Y
	vel.x = 0.0
	if buffer.is_held(Cmd.LEFT):
		vel.x -= WALK_SPEED
	if buffer.is_held(Cmd.RIGHT):
		vel.x += WALK_SPEED
	if on_floor and buffer.consume(Cmd.UP, 4):
		vel.y = JUMP_VELOCITY
	if buffer.consume(Cmd.LIGHT):
		flash_ticks = 8
		clock.add_hitstop(4)  # try it: the box freezes briefly, like a hit
	vel.y += GRAVITY
	pos += vel
	if pos.y >= FLOOR_Y:
		pos.y = FLOOR_Y
		vel.y = 0.0
	pos.x = clampf(pos.x, BOX.x / 2, get_viewport_rect().size.x - BOX.x / 2)
	flash_ticks = maxi(flash_ticks - 1, 0)


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(0, FLOOR_Y, size.x, size.y - FLOOR_Y), Color(0.2, 0.2, 0.25))
	var color := Color.WHITE if flash_ticks > 0 else Color(0.95, 0.6, 0.2)
	draw_rect(Rect2(pos - Vector2(BOX.x / 2, BOX.y), BOX), color)
