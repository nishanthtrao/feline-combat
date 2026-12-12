class_name KeyboardInput
extends RefCounted
## PC controls for testing in the editor. Outputs the same Cmd flags as touch.
##   Move: A/D or arrows   Jump: W/up   Crouch: S/down
##   Swipe: J   Pounce: K   Special: L   Block: I


static func sample() -> int:
	var mask := Cmd.NONE
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		mask |= Cmd.LEFT
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		mask |= Cmd.RIGHT
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		mask |= Cmd.UP
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		mask |= Cmd.DOWN
	if Input.is_physical_key_pressed(KEY_J):
		mask |= Cmd.LIGHT
	if Input.is_physical_key_pressed(KEY_K):
		mask |= Cmd.HEAVY
	if Input.is_physical_key_pressed(KEY_L):
		mask |= Cmd.SPECIAL
	if Input.is_physical_key_pressed(KEY_I):
		mask |= Cmd.BLOCK
	return mask
