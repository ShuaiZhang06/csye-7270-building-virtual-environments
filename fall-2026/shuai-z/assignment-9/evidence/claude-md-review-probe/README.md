# claude-md-review-probe — the CLAUDE.md review's checks

The Step 1 session's draft of `CLAUDE.md` (`3768f252`) listed two questions under "Unconfirmed" because it did not run Godot. This folder holds the probe that settled them for the review.

**How it was made:** Claude Code (Claude Opus 5.5) wrote the probe and ran it on 2026-12-10, in our conversation, during the review I asked for. Godot 4.7.2 (`v4.7.2.stable.official.ed1daf0bf`), macOS, Apple M3.

## Command, from `assignment-9/`

```bash
godot --headless --path game --script "$PWD/evidence/claude-md-review-probe/probe_claude_md_review.gd" > logs/probe_claude_md_review.log 2>&1
```

`--path game` loads the game's `project.godot`, so the probe reads the real input map. It changes no file in `game/`. Exit 0.

## What it showed (`logs/probe_claude_md_review.log`)

| Question | Result | Log line |
|---|---|---|
| Is `toggle_debug`'s keycode `4194332` F1? | Yes: `toggle_debug` is bound only to F1 | 7, 13-14 |
| Is F3 free for `toggle_ai_debug`? | Yes: `KEY_F3` is `4194334`, and no input action uses it | 15-16 |
| Do `PhysicsRayQueryParameters2D` and `intersect_ray()` exist on 4.7.2? | Yes: the class, its `create()` and `PhysicsDirectSpaceState2D.intersect_ray()` exist, and `create(from, to)` sets both ends | 17-20 |
| Does a seeded `RandomNumberGenerator` repeat? | Yes, for seed 7 (brief, section 9, answer 3) | 21 |

The probe reads only the input map. Keys read directly in code were searched instead: the only one in `game/` is F9, in `game/app/vsync_debug.gd:15`.

The probe checks that these exist; it does not show that a ray finds ground. The scorpion's rule test R5 and exercise E3's check do that once they exist.
