extends Node2D
## Sandbox: your cat against a sparring dummy, with health bars and KOs.
##
## Loop, every rendered frame:
##   1. FightClock turns frame time into whole 60 Hz ticks.
##   2. Each tick: read controls and the dummy -> Fight.tick().
##   3. Draw. Drawing never changes game state.
## Red boxes are active hitboxes, thin white boxes are hurtboxes
## (debug view, SHOW_HITBOXES).

const FLOOR_Y := 520.0
const SHOW_HITBOXES := true
const P1_COLOR := Color(0.95, 0.6, 0.2)
const P2_COLOR := Color(0.55, 0.6, 0.7)

var fight: Fight
var dummy := SparringDummy.new()
var controls := TouchControls.new()
var _ko_timer := 0.0
var _rigs: Array[CatRig] = []

@onready var _label := Label.new()


func _ready() -> void:
	fight = Fight.new(FLOOR_Y, get_viewport_rect().size.x)
	_label.position = Vector2(16, 48)
	add_child(_label)
	_rigs = [_make_rig(P1_COLOR), _make_rig(P2_COLOR)]
	_bind_rigs()
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(controls)


func _process(delta: float) -> void:
	for i in fight.clock.advance(delta):
		var p1 := controls.held() | KeyboardInput.sample()
		var p2 := dummy.decide(fight.fighters[1]) if fight.winner() == -1 else Cmd.NONE
		fight.tick(p1, p2)
	if fight.winner() != -1:
		_ko_timer += delta
		# After a short pause, any button starts a new round.
		if _ko_timer > 1.5 and (controls.held() | KeyboardInput.sample()) & (Cmd.LIGHT | Cmd.HEAVY | Cmd.SPECIAL | Cmd.BLOCK):
			fight.reset()
			_bind_rigs()
			_ko_timer = 0.0
	var f1 := fight.fighters[0]
	_label.text = "FPS %d   you: %s   dummy: %s   input %s" % [
		Engine.get_frames_per_second(), f1.state_name(), fight.fighters[1].state_name(),
		Cmd.describe(fight.buffers[0].held())]
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(0, FLOOR_Y, size.x, size.y - FLOOR_Y), Color(0.18, 0.18, 0.22))
	_draw_fighter(fight.fighters[0], P1_COLOR)
	_draw_fighter(fight.fighters[1], P2_COLOR)
	_draw_health(fight.fighters[0], Rect2(16, 16, size.x * 0.4, 20), false)
	_draw_health(fight.fighters[1], Rect2(size.x * 0.6 - 16, 16, size.x * 0.4, 20), true)
	var winner := fight.winner()
	if winner != -1:
		var font := ThemeDB.fallback_font
		var text := "K.O.  %s wins - press any button" % ("You" if winner == 0 else "Dummy")
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		draw_string(font, Vector2((size.x - w) / 2.0, 220), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color.WHITE)


func _make_rig(color: Color) -> CatRig:
	var rig := CatRig.new()
	rig.fur = color
	add_child(rig)
	return rig


## Point each cat drawing at its fighter (again after a reset makes new ones).
func _bind_rigs() -> void:
	for i in 2:
		_rigs[i].fighter = fight.fighters[i]


## The cats draw themselves (CatRig); here we only add the debug boxes.
func _draw_fighter(f: Fighter, _color: Color) -> void:
	if SHOW_HITBOXES:
		draw_rect(f.body_rect(), Color(1, 1, 1, 0.25), false, 1.0)
		var hb := f.hitbox_rect()
		if hb.has_area():
			draw_rect(hb, Color(1, 0.1, 0.1, 0.5))


func _draw_health(f: Fighter, area: Rect2, right_to_left: bool) -> void:
	draw_rect(area, Color(0.1, 0.1, 0.1))
	var frac := float(f.health) / f.stats.max_health
	var w := area.size.x * frac
	var x := area.end.x - w if right_to_left else area.position.x
	draw_rect(Rect2(x, area.position.y, w, area.size.y), Color(0.95, 0.8, 0.2))
