class_name TestCase
extends RefCounted
## Tiny test base class, so the project needs no test plugin.
## Like Python's unittest: subclass it and write methods named test_*.

var failures: PackedStringArray = []


func assert_eq(actual, expected, msg := "") -> void:
	if actual != expected:
		failures.append("%s expected %s, got %s" % [msg, str(expected), str(actual)])


func assert_true(value: bool, msg := "") -> void:
	if not value:
		failures.append("%s expected true" % msg)


func assert_false(value: bool, msg := "") -> void:
	if value:
		failures.append("%s expected false" % msg)
