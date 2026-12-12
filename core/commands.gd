class_name Cmd
## Abstract fighter commands.
##
## Touch buttons, a keyboard, a gamepad and the AI all turn their input into
## these bit flags. Combat code only ever sees commands, never raw input, so
## every input source behaves the same way.

const NONE := 0
const LEFT := 1 << 0
const RIGHT := 1 << 1
const UP := 1 << 2
const DOWN := 1 << 3
const LIGHT := 1 << 4    # Swipe
const HEAVY := 1 << 5    # Pounce
const SPECIAL := 1 << 6
const BLOCK := 1 << 7

## Human-readable names, used by debug overlays and test messages.
static func describe(mask: int) -> String:
	var names: PackedStringArray = []
	if mask & LEFT: names.append("left")
	if mask & RIGHT: names.append("right")
	if mask & UP: names.append("up")
	if mask & DOWN: names.append("down")
	if mask & LIGHT: names.append("light")
	if mask & HEAVY: names.append("heavy")
	if mask & SPECIAL: names.append("special")
	if mask & BLOCK: names.append("block")
	return "none" if names.is_empty() else "+".join(names)
