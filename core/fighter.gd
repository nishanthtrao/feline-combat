class_name Fighter
extends RefCounted
## One cat in the fight: position, velocity and its state machine.
## Pure logic, no drawing. Visuals read these fields each frame.

var stats: FighterStats
var pos := Vector2.ZERO      # feet position (bottom centre)
var vel := Vector2.ZERO
var facing := 1              # 1 = facing right, -1 = facing left
var on_floor := true
var crouching := false
var floor_y := 0.0
var stage_left := 0.0
var stage_right := 1280.0

var machine := StateMachine.new()


func _init(fighter_stats: FighterStats = null, start_pos := Vector2.ZERO) -> void:
	stats = fighter_stats if fighter_stats else FighterStats.new()
	pos = start_pos
	floor_y = start_pos.y
	machine.add("idle", IdleState.new())
	machine.add("walk", WalkState.new())
	machine.add("crouch", CrouchState.new())
	machine.add("jump", JumpState.new())
	machine.start("idle", self)


## Run one fixed tick: decide (state machine), then move (physics).
func tick(buffer: InputBuffer) -> void:
	machine.tick(self, buffer)
	_apply_physics()


func state_name() -> String:
	return machine.current_name


## -1 for left, 1 for right, 0 for neither or both.
func walk_direction(buffer: InputBuffer) -> int:
	var d := 0
	if buffer.is_held(Cmd.LEFT):
		d -= 1
	if buffer.is_held(Cmd.RIGHT):
		d += 1
	return d


## Current body box in world space (later this becomes the hurtbox).
func body_rect() -> Rect2:
	var h := stats.crouch_height if crouching else stats.body_size.y
	var w := stats.body_size.x
	return Rect2(pos.x - w / 2.0, pos.y - h, w, h)


func _apply_physics() -> void:
	if not on_floor:
		vel.y = minf(vel.y + stats.gravity, stats.max_fall_speed)
	pos += vel
	if pos.y >= floor_y:
		pos.y = floor_y
		if not on_floor:
			vel.y = 0.0
			on_floor = true
	var half := stats.body_size.x / 2.0
	pos.x = clampf(pos.x, stage_left + half, stage_right - half)
