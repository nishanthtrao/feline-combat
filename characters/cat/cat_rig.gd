class_name CatRig
extends Node2D
## A basic four-legged cat, drawn and animated entirely in code.
##
## No image files: every part (body, head, ears, legs, tail) is a simple shape
## drawn in _draw(). Each frame we read the Fighter's state and ease a handful
## of "pose" numbers toward targets (how low the body is, how far the paw is
## raised, how flat the ears are...). Legs use two-bone IK: we choose where each
## paw should be and the knee works itself out.
##
## This is placeholder art that already moves like a cat. Later it can be
## swapped for drawn sprites on a Skeleton2D without touching combat code,
## because combat only knows about Fighter, never about CatRig.
##
## Local space: origin at the feet, cat facing right (+x), up is -y.
## The whole node is mirrored with scale.x = -1 when the fighter faces left.

@export var fur := Color(0.95, 0.6, 0.2)
@export var outline := Color(0.12, 0.08, 0.06)

var fighter: Fighter

# Leg bone lengths and body proportions (pixels).
const UPPER := 22.0
const LOWER := 21.0
const BODY_HALF_LEN := 40.0
const BODY_HALF_H := 17.0
const STAND_BODY_Y := -46.0
const HEAD_R := 15.0

# Pose values, eased toward their targets every frame.
var lower := 0.0        # body pushed down (+) or up (-)
var stretch := 1.0      # body length multiplier
var tilt := 0.0         # body rotation, radians (+ = nose down)
var puff := 1.0         # fur puffed up (block, startle)
var arch := 0.0         # back arched (block)
var ear_flat := 0.0     # 0 = ears up, 1 = flat back
var paw_raise := 0.0    # near front paw lifted / swiping
var paw_reach := 0.0    # near front paw pushed forward
var tuck := 0.0         # legs pulled under the body (jumping)
var spread := 0.0       # front paws forward, back paws back (pounce, KO)
var tail_angle := -2.2  # tail base direction, radians
var tail_curl := 0.25   # extra bend per tail segment
var eyes_shut := 0.0
var wiggle := 0.0       # rear-end wiggle before a pounce

var _walk_phase := 0.0
var _time := 0.0


func _process(delta: float) -> void:
	if fighter == null:
		return
	_time += delta
	position = fighter.pos
	scale.x = float(fighter.facing)
	_walk_phase += absf(fighter.vel.x) * delta * 3.2
	var t := _targets()
	var k := 1.0 - exp(-delta * 18.0)  # smooth, frame-rate independent easing
	for key in t:
		set(key, lerpf(get(key), t[key], k))
	queue_redraw()


## Pose targets for the fighter's current state.
func _targets() -> Dictionary:
	var t := {
		"lower": sin(_time * 3.0) * 1.2, "stretch": 1.0, "tilt": 0.0, "puff": 1.0,
		"arch": 0.0, "ear_flat": 0.0, "paw_raise": 0.0, "paw_reach": 0.0, "tuck": 0.0,
		"spread": 0.0, "tail_angle": -2.2 + sin(_time * 1.7) * 0.15, "tail_curl": 0.25,
		"eyes_shut": 0.0, "wiggle": 0.0,
	}
	match fighter.state_name():
		"hunker":
			t.lower = 15.0
			t.ear_flat = 1.0
			t.tail_angle = -2.9
			t.tail_curl = 0.05
			t.wiggle = fighter.charge
		"jump":
			if fighter.on_floor:
				t.lower = 10.0  # wind-up before leaving the ground
			else:
				t.tuck = 1.0
				t.stretch = 1.1
				t.tail_angle = -2.6
		"attack":
			_attack_targets(t)
		"block":
			t.puff = 1.15
			t.arch = 1.0
			t.ear_flat = 0.6
			t.lower = -3.0
			t.tail_angle = -1.75
			t.tail_curl = 0.0
		"hitstun":
			t.tilt = -0.18
			t.ear_flat = 1.0
			t.eyes_shut = 1.0
			t.lower = 4.0
			t.tail_angle = -2.8
		"backhop":
			var s := fighter.stats
			var p := clampf(float(fighter.machine.ticks_in_state) / s.backhop_air_ticks, 0.0, 1.0)
			t.lower = -26.0 * sin(p * PI)
			t.arch = 0.8
			t.puff = 1.2
			t.tuck = 0.7
			t.ear_flat = 0.8
			t.tail_angle = -1.7
			t.tail_curl = 0.0
		"counter":
			t.paw_raise = 1.0
			t.paw_reach = 0.6
			t.puff = 1.1
			t.ear_flat = 0.7
		"ko":
			t.lower = 24.0
			t.spread = 1.0
			t.eyes_shut = 1.0
			t.ear_flat = 1.0
			t.tail_angle = -3.1
			t.tail_curl = 0.0
	return t


func _attack_targets(t: Dictionary) -> void:
	var move := fighter.current_move
	var at := maxi(fighter.attack_tick, 0)
	var winding := at < move.startup
	var striking := move.is_active(at)
	if move.move_name == "pounce":
		if winding:
			t.lower = 12.0
			t.ear_flat = 1.0
			t.wiggle = 1.0
			t.tail_angle = -2.9
		elif striking:
			t.lower = -8.0
			t.stretch = 1.3
			t.spread = 1.0
			t.tilt = 0.08
			t.tail_angle = -2.9
			t.tail_curl = 0.0
		else:
			t.lower = 6.0
	else:  # swipe
		if winding:
			t.paw_raise = 1.0
			t.paw_reach = -0.3
			t.ear_flat = 0.5
		elif striking:
			t.paw_raise = 0.5
			t.paw_reach = 1.0
			t.tilt = 0.06
		else:
			t.paw_raise = 0.2
			t.paw_reach = 0.3


func _draw() -> void:
	if fighter == null:
		return
	var body_y := STAND_BODY_Y + lower
	var half_len := BODY_HALF_LEN * stretch
	var far_fur := fur.darkened(0.3)
	var wig := sin(_time * 38.0) * 2.5 * wiggle

	# Where legs attach (front = shoulder, back = hip), rotated with the body.
	var shoulder := _body_point(Vector2(half_len * 0.62, 8), body_y)
	var hip := _body_point(Vector2(-half_len * 0.62 + wig, 8), body_y)

	# Far side legs first (behind the body), slightly offset and darker.
	_leg(hip + Vector2(6, -2), _paw_target(hip, false, PI), -1.0, far_fur)
	_leg(shoulder + Vector2(6, -2), _paw_target(shoulder, true, PI), 1.0, far_fur)
	_tail(Vector2(-half_len + 4 + wig, body_y - 6))
	_body(body_y, half_len)
	_leg(hip, _paw_target(hip, false, 0.0), -1.0, fur)
	_head(_body_point(Vector2(half_len + 4, -14), body_y))
	_leg(shoulder, _near_front_paw(shoulder), 1.0, fur)  # after the head, so a raised paw shows


## A point on the body, rotated by tilt around the body centre.
func _body_point(local: Vector2, body_y: float) -> Vector2:
	return Vector2(0, body_y) + local.rotated(tilt)


## Where a paw should be. Walking swings it; tuck lifts it; spread stretches it.
func _paw_target(joint: Vector2, front: bool, phase_offset: float) -> Vector2:
	var offset := 0.0 if front else PI * 0.5
	var p := _walk_phase + phase_offset + offset
	var walking := fighter.state_name() == "walk"
	var x := joint.x + (sin(p) * 13.0 if walking else 0.0)
	var lift := maxf(0.0, cos(p)) * 8.0 if walking else 0.0
	var y := -lift
	x += (26.0 if front else -26.0) * spread
	y = lerpf(y, joint.y + 18.0, tuck)          # tucked paws sit under the body
	if spread > 0.5 and fighter.state_name() == "ko":
		y = -6.0                                 # lying on its side, legs out
	return Vector2(x, y)


func _near_front_paw(shoulder: Vector2) -> Vector2:
	var base := _paw_target(shoulder, true, 0.0)
	var raised := shoulder + Vector2(24.0 + 30.0 * paw_reach, -6.0 - 26.0 * paw_raise)
	return base.lerp(raised, clampf(maxf(paw_raise, absf(paw_reach)), 0.0, 1.0))


## Two-bone IK: given hip and paw, find the knee, then draw both bones.
## `bend` picks which way the joint folds (+1 front legs, -1 back legs).
func _leg(top: Vector2, paw: Vector2, bend: float, color: Color) -> void:
	var to_paw := paw - top
	var dist := clampf(to_paw.length(), 4.0, UPPER + LOWER - 0.5)
	var cos_a := (UPPER * UPPER + dist * dist - LOWER * LOWER) / (2.0 * UPPER * dist)
	var a := acos(clampf(cos_a, -1.0, 1.0))
	var knee := top + Vector2.from_angle(to_paw.angle() + bend * a) * UPPER
	var foot := top + to_paw.normalized() * dist
	for pass_i in 2:  # first pass = dark outline, second = fur
		var c := outline if pass_i == 0 else color
		var grow := 3.0 if pass_i == 0 else 0.0
		draw_line(top, knee, c, 10.0 + grow)
		draw_line(knee, foot, c, 8.0 + grow)
		draw_circle(knee, 4.5 + grow / 2.0, c)
		draw_circle(foot, 6.0 + grow / 2.0, c)


func _body(body_y: float, half_len: float) -> void:
	var pts := PackedVector2Array()
	var half_h := BODY_HALF_H * puff
	for i in 28:
		var ang := TAU * i / 28.0
		var p := Vector2(cos(ang) * half_len, sin(ang) * half_h)
		# Arch: lift the middle of the back, like an angry cat.
		if p.y < 0.0:
			p.y -= arch * 12.0 * (1.0 - cos(ang) * cos(ang))
		pts.append(_body_point(p, body_y))
	draw_colored_polygon(_grow(pts, 2.5), outline)
	draw_colored_polygon(pts, fur)
	# Lighter belly.
	var belly := PackedVector2Array()
	for i in 16:
		var ang := PI * i / 15.0
		belly.append(_body_point(Vector2(cos(ang) * half_len * 0.7, half_h * 0.2 + sin(ang) * half_h * 0.7), body_y))
	draw_colored_polygon(belly, fur.lightened(0.35))


func _head(c: Vector2) -> void:
	var r := HEAD_R * puff
	# Ears: triangles that fold back as ear_flat goes to 1.
	for ear in [-1.0, 1.0]:
		var base_x: float = c.x + ear * 6.0 - 2.0
		var tip := Vector2(base_x + 2.0 - ear_flat * 14.0, c.y - r - 12.0 + ear_flat * 12.0)
		var tri := PackedVector2Array([Vector2(base_x - 6, c.y - r * 0.6), tip, Vector2(base_x + 6, c.y - r * 0.6)])
		draw_colored_polygon(_grow(tri, 2.0), outline)
		draw_colored_polygon(tri, fur if ear > 0 else fur.darkened(0.25))
	draw_circle(c, r + 2.5, outline)
	draw_circle(c, r, fur)
	draw_circle(c + Vector2(r * 0.55, r * 0.35), r * 0.45, fur.lightened(0.35))  # muzzle
	draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.95, r * 0.1), c + Vector2(r * 0.75, r * 0.25), c + Vector2(r * 1.02, r * 0.3)]), Color(0.9, 0.45, 0.5))
	var eye := c + Vector2(r * 0.35, -r * 0.2)
	if eyes_shut > 0.5:
		draw_line(eye + Vector2(-3, -3), eye + Vector2(3, 3), outline, 2.0)
		draw_line(eye + Vector2(-3, 3), eye + Vector2(3, -3), outline, 2.0)
	else:
		draw_circle(eye, 3.2, outline)
		draw_circle(eye + Vector2(0.8, -0.8), 1.0, Color.WHITE)


func _tail(base: Vector2) -> void:
	var pts := PackedVector2Array([base])
	var ang := tail_angle
	var p := base
	for i in 7:
		ang += tail_curl + sin(_time * 2.2 + i * 0.7) * 0.08
		p += Vector2.from_angle(ang) * 9.0
		pts.append(p)
	var w := 7.0 * (1.0 + (puff - 1.0) * 4.0)  # bottle-brush tail when puffed
	draw_polyline(pts, outline, w + 3.0)
	draw_polyline(pts, fur, w)
	draw_circle(pts[pts.size() - 1], w * 0.5, fur.darkened(0.15))


## Push every point of a convex-ish shape away from its centre (for outlines).
func _grow(pts: PackedVector2Array, by: float) -> PackedVector2Array:
	var centre := Vector2.ZERO
	for p in pts:
		centre += p
	centre /= pts.size()
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + (p - centre).normalized() * by)
	return out
