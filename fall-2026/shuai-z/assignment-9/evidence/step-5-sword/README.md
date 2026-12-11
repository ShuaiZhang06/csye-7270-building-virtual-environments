# step-5-sword — Rudy's sword cuts a scorpion

Step 5 lets the live sword defeat a chasing scorpion (R4, the GDD's "sword 1"), and adds the two checks that a cut does nothing outside CHASING: R8.4 while it burrows, R9.3 once it is defeated. This folder holds the first failing run, which found a geometry problem, and four mutations that show each cut assertion fails for the right reason.

**How it was made:** Claude Code (Claude Opus 5.5) wrote the change, the tests and the mutations and ran them on 2026-12-11, in our conversation, at `265438bb` plus the uncommitted step-5 work. Godot 4.7.2, macOS, Apple M3.

## The change

- `game/content/rudy/rudy.gd`, `_swing()`: one `elif` beside the goblin's line, so the swing calls `defeat(&"slash")` on a `Scorpion` as it does on a `Goblin`, plus the doc line above it. This is the one edit to Rudy the brief allows (section 4.3; `CLAUDE.md`, "Out of scope").
- `game/content/scorpion/scorpion.tscn`: a second shape, `CutShape`, 72 x 66 at (0, -33), on the scorpion's `Area2D`, and a doc paragraph in `scorpion.gd` saying what it is for.

The scorpion's own rule did not change: `defeat(&"slash")` sets `_cut`, and `_decide()` acts on it only in CHASING (`scorpion.gd`, since 4a).

## What the first run found (`logs/first_r04_elif_only_60fps.log`)

With only the `elif`, the new R4.7 failed:

```
FAIL  R4.7 one swing of the sword at a chasing B, 99 px away, defeats it: no stomp, no hit, the sword kept  (B CHASING still not after 30 ticks after the press, slash +1, stomp +0, hurt +1, hearts 3 -> 3, gear NONE)
```

The swing played (slash +1), but B was not cut; it reached Rudy and took his sword. The numbers in the scenes say why:

| Shape | Size | Centre (from the feet) | Spans y above the feet |
|---|---|---|---|
| Rudy's `SwordHitbox/Shape` (`rudy.tscn:78-90`) | 56 x 70 | (50 x facing, -76) | 41 to 111 |
| The scorpion's body, `Shape` | 72 x 36 | (0, -18) | 0 to 36 |

On the same ground the sword box starts 5 px above the scorpion's body, so a standing swing passes over it. The goblin's box is 40 x 118 (`goblin.tscn:8`), so this never showed with goblins. The drawn scorpion is taller than its body box: its greybox tail rises to y -66.

**The fix.** Changing Rudy's hitbox would change his sword for the goblins too, and the brief keeps Rudy's collision unchanged. Making the body 66 px tall would change what touches Rudy and the height a stomp is judged from, which R4.4, R4.6 and R8.2 measure. So the body stays 36 px, and a separate `CutShape`, as tall as the drawing, is what the sword finds. The touch and stomp query reads the body shape alone (`_feel_for_rudy()`), and the only query in the game that masks the enemy layer is Rudy's slash (`rudy.gd:104`), so nothing else sees the new shape. With it, R4.7 passes: "B DEFEATED 3 ticks after the press".

## Mutations (`diffs/`, `logs/`, `summary.txt`)

Each mutation is a change of two to four lines, written into a scratch copy of `game/` (imported once) and checked with `diff` against the game's file; the copy's tests are the game's own.

```bash
godot --headless --fixed-fps 60 --path <scratch>/game res://tests/<test>.tscn > evidence/step-5-sword/logs/<mutation>_<test>_60fps.log 2>&1
```

| Mutation | What it breaks | R4 | R8 | R9 |
|---|---|---|---|---|
| `m21_no_slash_elif` | `rudy.gd` without the `elif`: the sword ignores scorpions | **R4.7 FAIL** (B not cut, takes the sword) | PASS | **setup FAIL**: the first swing did not defeat B, so R9.3 cannot run |
| `m22_no_cut_shape` | no `CutShape`: the sword passes over the 36 px body (the first run's state) | **R4.7 FAIL**, same line | PASS | **setup FAIL**, same |
| `m23_cut_in_any_state` | `_decide()` acts on a cut in every state but DEFEATED | PASS | **R8.4 FAIL**: "BURROWING on 4 ticks, then DEFEATED, squash shown true" | PASS |
| `m24_defeated_recut` | DEFEATED enters DEFEATED again on a cut, restarting its squash | PASS | PASS | **R9.3 FAIL**: "squashed on 40 ticks, not hidden within 40 ticks" |

Every run exits 1 where a line is bold and 0 elsewhere, and no log has a `SCRIPT ERROR` line (`summary.txt`).

**What the table shows.**
- Each cut rule has one test that guards it: R4.7 the cut itself, R8.4 no cut while burrowing, R9.3 no second cut.
- R8.4 passes on m21 and m22. It asserts that a swing changes nothing, and a sword that never lands changes nothing too. It cannot tell "the cut is ignored while burrowing" from "the cut never lands"; R4.7 is the test that tells those apart.
- On m21 and m22, R9.3 stops at its setup line, not at its own assertion: it needs one cut to land before it can swing over a defeated B.

**One change after the mutation run.** m24's first R9.3 line said "hidden from tick -1" for a scorpion that never hid. Claude changed the message to "not hidden within 40 ticks" (only the text; the assertion is the same), and R9.3 was rerun on the game (PASS) and on m24 (FAIL); the log here is that rerun.
