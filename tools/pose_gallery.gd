extends Node2D
## Debug scene: shows the cat in every pose side by side.
## Run it: open tools/pose_gallery.tscn and press F6 (run current scene).
## Pass `--shot <file.png>` after `--` to save a screenshot and quit.

const POSES := ["idle", "walk", "hunker", "jump", "swipe", "pounce", "block", "hitstun", "backhop", "counter", "ko"]
var _cells := []


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.16, 0.17, 0.2))
	for i in POSES.size():
		var col := i % 4
		var row := i / 4
		var f := Fighter.new(FighterStats.new(), Vector2(160 + col * 320, 190 + row * 200))
		_set_pose(f, POSES[i])
		var rig := CatRig.new()
		rig.fighter = f
		add_child(rig)
		var label := Label.new()
		label.text = POSES[i]
		label.position = f.pos + Vector2(-30, 12)
		add_child(label)
		_cells.append(f)
	var args := OS.get_cmdline_user_args()
	var idx := args.find("--shot")
	if idx >= 0:
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(args[idx + 1])
		get_tree().quit()


func _set_pose(f: Fighter, pose: String) -> void:
	match pose:
		"walk":
			f.machine.change("walk", f)
			f.vel.x = f.stats.walk_speed
		"hunker":
			f.machine.change("hunker", f)
			f.charge = 1.0
		"jump":
			f.machine.change("jump", f)
			f.on_floor = false
		"swipe", "pounce":
			f.current_move = f.moves[pose]
			f.machine.change("attack", f)
			f.attack_tick = f.current_move.startup + 1
		"backhop":
			f.machine.change("backhop", f)
			f.machine.ticks_in_state = 5
		"idle":
			pass
		_:
			f.machine.change(pose, f)
