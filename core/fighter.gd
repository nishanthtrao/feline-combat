class_name Fighter
extends RefCounted
## One cat in the fight: position, health, moves and its state machine.
## Pure logic, no drawing. Visuals read these fields each frame.

const SWIPE := preload("res://data/moves/swipe.tres")
const POUNCE := preload("res://data/moves/pounce.tres")

var stats: FighterStats
var pos := Vector2.ZERO      # feet position (bottom centre)
var vel := Vector2.ZERO      # movement the current state wants
var push_vel := 0.0          # sliding from being hit; decays every tick
var facing := 1              # 1 = facing right, -1 = facing left
var on_floor := true
var hunkering := false
var invincible := false      # true during the back-hop's dodge ticks
var charge := 0.0            # 0..1, built up by hunkering, spent by the next Pounce
var floor_y := 0.0
var stage_left := 0.0
var stage_right := 1280.0

var health := 100
var stun_ticks := 0          # hitstun or blockstun remaining
## The other fighter. Stored as a weak reference: two fighters pointing at
## each other with normal references would never be freed (a reference cycle).
var opponent: Fighter:
	get:
		return _opponent_ref.get_ref() if _opponent_ref else null
	set(value):
		_opponent_ref = weakref(value) if value else null
var _opponent_ref: WeakRef

## Move name -> MoveData, and move name -> the button that starts it.
var moves := {"swipe": SWIPE, "pounce": POUNCE}
var buttons := {"swipe": Cmd.LIGHT, "pounce": Cmd.HEAVY}
var current_move: MoveData
var attack_tick := -1        # tick within current_move, -1 when not attacking
var move_has_hit := false    # each move hits at most once

var machine := StateMachine.new()


func _init(fighter_stats: FighterStats = null, start_pos := Vector2.ZERO) -> void:
	stats = fighter_stats if fighter_stats else FighterStats.new()
	pos = start_pos
	floor_y = start_pos.y
	health = stats.max_health
	machine.add("idle", IdleState.new())
	machine.add("walk", WalkState.new())
	machine.add("hunker", HunkerState.new())
	machine.add("backhop", BackhopState.new())
	machine.add("counter", CounterState.new())
	machine.add("jump", JumpState.new())
	machine.add("attack", AttackState.new())
	machine.add("block", BlockState.new())
	machine.add("hitstun", HitstunState.new())
	machine.add("ko", KoState.new())
	machine.start("idle", self)


## Run one fixed tick: face the opponent, decide (state machine), then move.
func tick(buffer: InputBuffer) -> void:
	if opponent and on_floor and state_name() in ["idle", "walk", "hunker", "block"]:
		facing = 1 if opponent.pos.x >= pos.x else -1
	machine.tick(self, buffer)
	_apply_physics()


func state_name() -> String:
	return machine.current_name


## What a fighter with free control does this tick. Order is priority:
## back-hop beats block beats attack beats jump beats hunker beats walk.
func neutral_choice(buffer: InputBuffer) -> String:
	if buffer.is_held(Cmd.BLOCK) and walk_direction(buffer) == -facing and (
			buffer.consume(Cmd.BLOCK, 4) or buffer.consume(Cmd.LEFT if facing > 0 else Cmd.RIGHT, 4)):
		return "backhop"
	if buffer.is_held(Cmd.BLOCK):
		return "block"
	if start_attack_if_pressed(buffer):
		return "attack"
	if buffer.consume(Cmd.UP, 4):
		return "jump"
	if buffer.is_held(Cmd.DOWN):
		return "hunker"
	if walk_direction(buffer) != 0:
		return "walk"
	return "idle"


## If an attack button was pressed recently, pick that move. Heavy wins ties.
func start_attack_if_pressed(buffer: InputBuffer) -> bool:
	for move_name in ["pounce", "swipe"]:
		if buffer.consume(buttons[move_name], 6):
			current_move = moves[move_name]
			return true
	return false


func button_for(move_name: String) -> int:
	return buttons[move_name]


## -1 for left, 1 for right, 0 for neither or both.
func walk_direction(buffer: InputBuffer) -> int:
	var d := 0
	if buffer.is_held(Cmd.LEFT):
		d -= 1
	if buffer.is_held(Cmd.RIGHT):
		d += 1
	return d


## Body box in world space. This is also the hurtbox: where you can be hit.
func body_rect() -> Rect2:
	var h := stats.hunker_height if hunkering else stats.body_size.y
	var w := stats.body_size.x
	return Rect2(pos.x - w / 2.0, pos.y - h, w, h)


## The attack's hitbox in world space, or an empty Rect2 when none is out.
func hitbox_rect() -> Rect2:
	if state_name() != "attack" or move_has_hit or not current_move.is_active(attack_tick):
		return Rect2()
	var r := current_move.hitbox
	var x := pos.x + r.position.x if facing > 0 else pos.x - r.position.x - r.size.x
	return Rect2(x, pos.y + r.position.y, r.size.x, r.size.y)


## Called by HitResolver when an attack connects. `from_dir` is the direction
## the attacker faces, which is also the way this fighter gets pushed.
## Returns "block", "hit" or "ko".
func receive(move: MoveData, from_dir: int, bonus_damage := 0) -> String:
	# A Block pressed just before the hit (not held from earlier) is a counter.
	if state_name() == "block" and stun_ticks == 0 and machine.ticks_in_state < stats.counter_window:
		machine.change("counter", self)
		return "counter"
	push_vel = from_dir * move.pushback * 0.2  # decays to `pushback` px in total
	if state_name() == "block":
		health = maxi(health - move.chip_damage, 0)
		stun_ticks = move.blockstun
		return "block"
	health = maxi(health - move.damage - bonus_damage, 0)
	stun_ticks = move.hitstun
	if health == 0:
		machine.change("ko", self)
		return "ko"
	machine.change("hitstun", self)  # also restarts hitstun during a combo
	return "hit"


## Called when this fighter's attack was countered: no damage, but stuck.
func get_countered() -> void:
	stun_ticks = stats.counter_stagger
	push_vel = -facing * 3.0
	machine.change("hitstun", self)


## Extra Pounce damage from a hunker charge. Swipes don't use charge.
func charge_bonus_damage() -> int:
	if current_move == null or current_move.move_name != "pounce":
		return 0
	return roundi(stats.charge_damage_bonus * charge)


func clamp_to_stage() -> void:
	var half := stats.body_size.x / 2.0
	pos.x = clampf(pos.x, stage_left + half, stage_right - half)


func _apply_physics() -> void:
	if not on_floor:
		vel.y = minf(vel.y + stats.gravity, stats.max_fall_speed)
	pos += vel
	pos.x += push_vel
	push_vel *= 0.8
	if absf(push_vel) < 0.05:
		push_vel = 0.0
	if pos.y >= floor_y:
		pos.y = floor_y
		if not on_floor:
			vel.y = 0.0
			on_floor = true
	clamp_to_stage()
