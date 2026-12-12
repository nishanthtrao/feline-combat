class_name FightClock
extends RefCounted
## Turns variable frame time into a fixed number of 60 Hz combat ticks.
##
## Phones render at 30, 60, 90 or 120 fps, and frame times jitter. If combat
## moved by `delta` directly, a move would last a different number of frames on
## every phone. Instead we bank real time in an accumulator and run whole ticks.
## Every move is then defined in ticks ("frames"), exactly like fighting-game
## frame data, and the same inputs always give the same fight.
##
## Python analogy: think of `advance()` as a generator that tells the caller how
## many times to call `tick()` this frame.

const TICKS_PER_SECOND := 60
const TICK_SECONDS := 1.0 / TICKS_PER_SECOND
## If the phone stalls (a notification, a GC pause) we refuse to run more than
## this many ticks in one frame, so the game slows down instead of "spiralling".
const MAX_TICKS_PER_FRAME := 5

var paused := false
## Total ticks run since the fight started. Useful for replays and debugging.
var tick_count := 0
## While above zero, ticks still run but fighters should freeze (hit impact).
var hitstop_ticks := 0

var _accumulator := 0.0


## Bank `delta` seconds and return how many fixed ticks to run now.
func advance(delta: float) -> int:
	if paused:
		return 0
	_accumulator += maxf(delta, 0.0)
	var ticks := 0
	while _accumulator >= TICK_SECONDS and ticks < MAX_TICKS_PER_FRAME:
		_accumulator -= TICK_SECONDS
		ticks += 1
	if ticks == MAX_TICKS_PER_FRAME:
		# Drop the backlog rather than trying to catch up forever.
		_accumulator = minf(_accumulator, TICK_SECONDS)
	return ticks


## Call once per tick that actually runs. Returns true if fighters may act,
## false while hitstop is freezing them.
func step() -> bool:
	tick_count += 1
	if hitstop_ticks > 0:
		hitstop_ticks -= 1
		return false
	return true


## Freeze fighters for `ticks` ticks. Overlapping hits keep the longer freeze.
func add_hitstop(ticks: int) -> void:
	hitstop_ticks = maxi(hitstop_ticks, ticks)


## Fraction (0..1) of the way to the next tick. Visuals can use it to
## interpolate between the previous and current positions for smooth motion.
func interpolation() -> float:
	return _accumulator / TICK_SECONDS
