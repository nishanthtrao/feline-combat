class_name FighterStats
extends Resource
## Numbers that define how a cat moves. Units: pixels and ticks (1/60 s).
## Later, the cat creator's build sliders (weight, legs...) produce these.

@export var walk_speed := 5.0
@export var back_walk_factor := 0.8
@export var jump_velocity := -17.0
@export var jump_forward_speed := 5.5
@export var gravity := 0.9
@export var max_fall_speed := 20.0
@export var body_size := Vector2(110, 70)     # standing box, width x height
@export var crouch_height := 45.0
@export var max_health := 100
