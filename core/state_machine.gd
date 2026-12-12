class_name StateMachine
extends RefCounted
## Runs exactly one FighterState at a time and switches between them.
##
## Python analogy: a dict of name -> state object, plus a `current` key.
## Each tick the current state's tick() returns the name of the next state,
## or "" to stay. Keeping the switching here means states never call each
## other directly, which keeps every state small and testable on its own.

var states := {}          # String -> FighterState
var current: FighterState
var current_name := ""
var ticks_in_state := 0   # how long we've been in the current state


func add(state_name: String, state: FighterState) -> void:
	states[state_name] = state


func start(state_name: String, fighter) -> void:
	current_name = state_name
	current = states[state_name]
	ticks_in_state = 0
	current.enter(fighter)


func tick(fighter, buffer: InputBuffer) -> void:
	var next := current.tick(fighter, buffer, ticks_in_state)
	ticks_in_state += 1
	if next != "" and next != current_name:
		change(next, fighter)


func change(state_name: String, fighter) -> void:
	assert(states.has(state_name), "Unknown state: " + state_name)
	current.exit(fighter)
	start(state_name, fighter)
