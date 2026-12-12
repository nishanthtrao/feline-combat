class_name MoveData
extends Resource
## Frame data for one attack. All times are in ticks (1/60 s).
##
## A move has three phases, the core vocabulary of fighting games:
##   startup  - wind-up, no hitbox yet (the opponent can react)
##   active   - the hitbox is out and can hit
##   recovery - follow-through, the attacker is vulnerable
## Total length = startup + active + recovery.

@export var move_name := "move"
@export var startup := 5
@export var active := 3
@export var recovery := 10

@export var damage := 5
@export var hitstun := 14      # ticks the defender can't act after being hit
@export var blockstun := 8     # ticks the defender is stuck blocking
@export var hitstop := 5       # ticks both fighters freeze on contact
@export var pushback := 18.0   # pixels the defender slides back
@export var chip_damage := 0   # damage dealt even through a block

## Hitbox relative to the attacker's feet, drawn as if facing right.
## x = distance in front of the centre, y = up is negative.
@export var hitbox := Rect2(30, -60, 70, 30)
## Forward speed (px/tick) during startup and active frames, for lunges.
@export var lunge_speed := 0.0
## Names of moves this one can cancel into, only after it has hit.
@export var cancels_into: Array[String] = []


func total() -> int:
	return startup + active + recovery


func is_active(t: int) -> bool:
	return t >= startup and t < startup + active
