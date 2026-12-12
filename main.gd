extends Node2D
## M1 sandbox: one placeholder cat with walk, jump and crouch, driven by the
## on-screen controls (phone) or the keyboard (PC).
##
## Loop, every rendered frame:
##   1. FightClock turns frame time into whole 60 Hz ticks.
##   2. Each tick: read controls -> InputBuffer -> Fighter.tick().
##   3. Draw the fighter where it is now. Drawing never changes game state.

const FLOOR_Y := 520.0

var clock := FightClock.new()
var buffer := InputBuffer.new()
var fighter: Fighter
var controls := TouchControls.new()

@onready var _label := Label.new()


func _ready() -> void:
	fighter = Fighter.new(FighterStats.new(), Vector2(640, FLOOR_Y))
	_label.position = Vector2(16, 12)
	add_child(_label)
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(controls)


func _process(delta: float) -> void:
	fighter.stage_right = get_viewport_rect().size.x
	for i in clock.advance(delta):
		buffer.push(controls.held() | KeyboardInput.sample())
		if clock.step():
			fighter.tick(buffer)
	_label.text = "FPS %d   state %s   input %s" % [
		Engine.get_frames_per_second(), fighter.state_name(), Cmd.describe(buffer.held())]
	controls.queue_redraw()
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(0, FLOOR_Y, size.x, size.y - FLOOR_Y), Color(0.18, 0.18, 0.22))
	var body := fighter.body_rect()
	draw_rect(body, Color(0.95, 0.6, 0.2))
	# A nose marker shows which way the cat faces.
	var nose := Vector2(body.end.x - 8 if fighter.facing > 0 else body.position.x + 8, body.position.y + 16)
	draw_circle(nose, 6, Color(0.2, 0.1, 0.05))
