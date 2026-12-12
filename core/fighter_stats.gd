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
@export var hunker_height := 45.0
@export var hunker_charge_ticks := 30      # hold this long for a full charge
@export var charge_damage_bonus := 4       # extra Pounce damage at full charge
@export var charge_lunge_bonus := 0.5      # extra Pounce lunge speed, as a fraction
@export var backhop_speed := 9.0
@export var backhop_air_ticks := 10
@export var backhop_invincible_ticks := 6
@export var backhop_recovery_ticks := 8
@export var counter_window := 5            # Block pressed within this many ticks of a hit
@export var counter_stagger := 22          # ticks the countered attacker is stuck
@export var max_health := 100
