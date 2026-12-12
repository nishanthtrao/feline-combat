class_name SparringDummy
extends RefCounted
## A very simple opponent for testing combat, not the real M3 AI.
## It picks an action, holds it for a short while, then picks again.
## Seeded random numbers make a given seed behave the same every run.

enum Mode { STAND, BLOCK, SPAR }

var mode := Mode.SPAR
var rng := RandomNumberGenerator.new()
var _action := Cmd.NONE
var _hold := 0        # ticks left to keep holding _action
var _rest := 0        # ticks of no input after an attack press


func _init(seed_value := 7) -> void:
	rng.seed = seed_value


## Commands to hold this tick for fighter `me`.
func decide(me: Fighter) -> int:
	if mode == Mode.STAND:
		return Cmd.NONE
	if mode == Mode.BLOCK:
		return Cmd.BLOCK
	if _hold > 0:
		_hold -= 1
		return _action
	if _rest > 0:
		_rest -= 1
		return Cmd.NONE
	var toward := Cmd.RIGHT if me.opponent.pos.x > me.pos.x else Cmd.LEFT
	var away := Cmd.LEFT if toward == Cmd.RIGHT else Cmd.RIGHT
	var distance := absf(me.opponent.pos.x - me.pos.x)
	var roll := rng.randf()
	if distance > 220.0:
		_choose(toward if roll < 0.7 else Cmd.NONE, rng.randi_range(10, 25))
	elif roll < 0.35:
		_attack(Cmd.LIGHT)
	elif roll < 0.5:
		_attack(Cmd.HEAVY)
	elif roll < 0.8:
		_choose(Cmd.BLOCK, rng.randi_range(12, 30))
	else:
		_choose(away, rng.randi_range(8, 16))
	return _action


func _choose(action: int, ticks: int) -> void:
	_action = action
	_hold = ticks - 1


## Press for one tick, then let go, so the next press counts as new.
func _attack(button: int) -> void:
	_action = button
	_hold = 0
	_rest = 12
