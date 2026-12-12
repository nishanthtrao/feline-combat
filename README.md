# Feline Combat (working title)

An original 2D fighting game for phones, where customisable cats fight with cat moves:
swipes, pounces, tail whips and hisses. Built with **Godot 4.7** and **GDScript**.

## Run it

1. Install [Godot 4.7](https://godotengine.org/download) (standard build, not .NET).
2. In Godot: **Import** → pick this folder's `project.godot` → **Run** (F5).
3. Controls in M0: `A`/`D` or arrows to move, `W`/up to jump, `J` to "attack" (the box flashes and freezes for 4 ticks).
   On a phone: touch the left quarter to go left, the second quarter to go right, the right half to jump.

## Run the tests

```sh
godot --headless -s tests/run_tests.gd
```

Tests also run automatically on every push and pull request (`.github/workflows/tests.yml`).

## How the code is organised

| Folder | What lives there |
| --- | --- |
| `core/` | Fight logic with no graphics: the 60 Hz clock, input buffer, fighter state machine, hit detection |
| `data/` | Numbers, not code: cat stats and move frame data (`.tres` resources) |
| `input/` | Turns touch, keyboard or gamepad into `Cmd` flags |
| `characters/` | Cat rigs (Skeleton2D) and their animations |
| `customize/` | The cat creator and `CatLook` build data |
| `stages/`, `ui/` | Arenas, HUD and menus |
| `ai/` | Opponent AI; it presses the same `Cmd` flags as a player |
| `story/`, `save/`, `services/` | Text story chapters, save files, later ads/analytics |
| `tests/` | Unit tests, run headless |
| `tools/` | Debug helpers such as a hitbox viewer |

**The one rule:** nothing in `core/` knows about graphics. Visuals read the fight state and draw it.

## Key ideas, for a Python developer new to games

- **Fixed tick.** Phones draw at different frame rates, so the fight advances in exact 1/60 s ticks
  (`core/fight_clock.gd`). Moves are measured in ticks ("frames"), like fighting-game frame data.
- **Commands, not buttons.** `core/commands.gd` defines bit flags (LEFT, LIGHT, …). Every input source
  produces them, so the AI and a replay system use the same path as a player.
- **Input buffer.** `core/input_buffer.gd` remembers the last few ticks so a slightly early tap still works.
- **GDScript vs Python.** Indentation blocks, `func` instead of `def`, `var x := 1` declares a typed
  variable, `class_name Foo` makes a script usable everywhere as `Foo`, `##` comments are docs.

## Milestones

M0 setup → M1 movement sandbox → M2 combat core → M3 first cat, cat creator and AI → M4 playable prototype (target: March 31, 2027).
