class_name Fight
extends RefCounted
## One round between two fighters. Owns the clock and both input buffers.
## Each tick, in this exact order:
##   1. record both players' inputs
##   2. if not in hitstop: tick both fighters (decide + move)
##   3. resolve hits, then push overlapping bodies apart

var clock := FightClock.new()
var fighters: Array[Fighter] = []
var buffers: Array[InputBuffer] = [InputBuffer.new(), InputBuffer.new()]
var last_events: Array = []
var floor_y: float
var stage_width: float


func _init(floor_height := 520.0, width := 1280.0) -> void:
	floor_y = floor_height
	stage_width = width
	reset()


func reset() -> void:
	fighters = [
		Fighter.new(FighterStats.new(), Vector2(stage_width * 0.35, floor_y)),
		Fighter.new(FighterStats.new(), Vector2(stage_width * 0.65, floor_y)),
	]
	fighters[0].opponent = fighters[1]
	fighters[1].opponent = fighters[0]
	fighters[1].facing = -1
	for f in fighters:
		f.stage_right = stage_width
	for b in buffers:
		b.clear()
	clock = FightClock.new()


## Run one fixed tick with these held commands for player 1 and player 2.
func tick(p1: int, p2: int) -> void:
	buffers[0].push(p1)
	buffers[1].push(p2)
	last_events = []
	if not clock.step():
		return  # hitstop: everyone frozen
	fighters[0].tick(buffers[0])
	fighters[1].tick(buffers[1])
	last_events = HitResolver.resolve(fighters[0], fighters[1], clock)
	HitResolver.separate(fighters[0], fighters[1])


## 0 or 1 when that player has won, -1 while the round is on.
func winner() -> int:
	if fighters[1].state_name() == "ko":
		return 0
	if fighters[0].state_name() == "ko":
		return 1
	return -1
