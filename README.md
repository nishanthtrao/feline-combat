# Feline Combat (working title)

An original 2D fighting game for phones, where customisable cats fight with cat moves:
swipes, pounces, tail whips and hisses. Built with **Godot 4.8** and **GDScript**.

## Run it

See `requirements.txt` for the full tool list (there are no Python packages).

1. Install [Godot 4.8](https://godotengine.org/download) (standard build, not .NET).
2. In Godot: **Import** → pick this folder's `project.godot` → **Run** (F5).
3. Controls:
   - **Phone:** stick on the left (up = jump, down = crouch); Swipe, Pounce, Special and Block buttons on the right.
     Several fingers work at once. With the mouse on PC you can click the on-screen controls too.
   - **Keyboard:** `A`/`D` move, `W` jump, `S` hunker, `J` Swipe, `K` Pounce, `L` Special, `I` Block.
   - Swipe is fast and light; Pounce lunges and hits hard. A Swipe that hits can be cancelled into a Pounce for a combo.
   - **Hunker** (stick down / `S`): flatten low. Swipes go over you, and holding it charges your next Pounce (more reach and damage).
   - **Back-hop** (Block + back): a startled leap away. The first 6 ticks can't be hit; the landing can.
   - **Counter** (tap Block just as a hit lands): a paw parry. No damage, and the attacker is left staggered. Holding Block early is a normal guard.
   - You fight a sparring dummy (`ai/sparring_dummy.gd`). After a K.O., press any button to start again.
   - Red boxes show attack hitboxes while they're active (`SHOW_HITBOXES` in `main.gd`).

![Sandbox](docs/img/sandbox.png)

## Run the tests

```sh
godot --headless -s tests/run_tests.gd
```

Tests also run automatically on every push and pull request (`.github/workflows/tests.yml`).

## How the code is organised

| Folder | What lives there |
| --- | --- |
| `core/` | Fight logic with no graphics: the 60 Hz clock, input buffer, `Fighter`, its `StateMachine` and `states/` |
| `data/` | Numbers, not code: cat stats and move frame data (`.tres` resources) |
| `input/` | Turns touch, keyboard or gamepad into `Cmd` flags |
| `characters/` | The cats' look. `cat/cat_rig.gd` draws and animates a four-legged cat in code |
| `customize/` | The cat creator and `CatLook` build data |
| `stages/`, `ui/` | Arenas, HUD and menus |
| `ai/` | Opponents; they press the same `Cmd` flags as a player (M2 has a sparring dummy) |
| `story/`, `save/`, `services/` | Text story chapters, save files, later ads/analytics |
| `tests/` | Unit tests, run headless |
| `tools/` | Debug helpers. `pose_gallery.tscn` shows the cat in every pose (open it, press F6) |

**The one rule:** nothing in `core/` knows about graphics. Visuals read the fight state and draw it.

## Key ideas, for a Python developer new to games

- **Fixed tick.** Phones draw at different frame rates, so the fight advances in exact 1/60 s ticks
  (`core/fight_clock.gd`). Moves are measured in ticks ("frames"), like fighting-game frame data.
- **Commands, not buttons.** `core/commands.gd` defines bit flags (LEFT, LIGHT, …). Every input source
  produces them, so the AI and a replay system use the same path as a player.
- **State machine.** A fighter is always in exactly one state (`idle`, `walk`, `crouch`, `jump`).
  Each state's `tick()` returns the next state's name, so every rule lives in one small file.
- **Frame data.** Each attack is a `MoveData` resource in `data/moves/` with startup, active and recovery
  ticks, damage, hitstun, blockstun and a hitbox. You can tune moves in the Godot inspector without code.
- **Hitstop.** On contact both fighters freeze for a few ticks. It sells impact more than animation does.
- **Input buffer.** `core/input_buffer.gd` remembers the last few ticks so a slightly early tap still works.
- **GDScript vs Python.** Indentation blocks, `func` instead of `def`, `var x := 1` declares a typed
  variable, `class_name Foo` makes a script usable everywhere as `Foo`, `##` comments are docs.

## Milestones

M0 setup → M1 movement sandbox → M2 combat core → M3 first cat, cat creator and AI → M4 playable prototype (target: March 31, 2027).
