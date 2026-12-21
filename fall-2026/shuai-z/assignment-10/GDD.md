# Walker Rudy: The Long Way Home — Game Design Document

## 0. Metadata

| | |
|---|---|
| Version | **v3**, 2026-12-20; I read the draft and accepted it as written ("接受并提交", "accept and commit"). Corrected the same day, after Film 2's fact-check, in five places: PX-07, S-04, F-11 (now tested), the scope warning and the frame-budget row |
| Author | Shuai Zhang |
| Based on | v2, my Assignment 8 GDD (`../assignment-8/pitch/GDD.md`, tag `a8`), which was based on v1, my Assignment 4 GDD (Canvas only) |
| Describes | the game source at commit `293869eb` on branch `shuai-z/assignment-10` |
| Used for | the Assignment 10 final project and its `godot-gdd` film |
| Section order | Zelda's eighteen sections, as in v2 (walker `prompts/zelda-gdd.md`, at walker commit `a596b23`) |

*Drafted by Claude Code (Claude Opus 5.5) on 2026-12-20, at my request, from v2, from `CHANGE-BRIEF.md` (Revisions 1–22), from `CLAUDE.md` and `HANDOFF.md` at `293869eb`, and from the tests named below. The design decisions are mine; the brief records each one with its date. Claude wrote the status labels, and I reviewed and accepted them. None of Zelda's four human gates (vision, systems, world, scope) is signed in this document: signing them is mine. "Changes from v2", at the end, lists what changed and who decided it.*

**Status labels.** Every feature carries one of four labels, as Assignment 10 asks.

| Label | Means |
|---|---|
| **tested** | It is in the game at `293869eb`, and a headless check pins its rule. The check is named. A pass shows only that the rule holds in the cases tested; it does not show the feature is fun or fair |
| **implemented** | It is in the game, but no headless check pins this rule. It was seen in play, or only a scripted route crosses it |
| **proposed** | It exists only in this document. Per my choice of 2026-12-20, every proposed feature is in section 13, not in sections 4, 5 and 12 |
| **human decision pending** | No check can settle it: a feel, fairness or readability call, a licence or scope question, or an open question. It is mine to decide |

Where a cell holds two labels, the first is the rule and the second is what is still mine to judge.

| | |
|---|---|
| Genre | 2D side-scrolling action platformer with a story |
| Player | one player, keyboard only |
| Platform | Web (HTML5 on WebGL 2) as the export target, **source-ready, not export-ready**: no export templates are installed (brief D2). macOS is where the game runs and is tested |
| Engine | Godot 4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`), GDScript, the GL Compatibility renderer |
| Length | six levels. A scripted route crosses them in 12.2, 15.5, 22.2, 20.1, 20.2 and 58.5 s (the walk test's `COUNTED:` ticks ÷ 60). My own first full run took longer: Level 6 alone took 184.03 s (2026-12-20) |
| Audience | players aged about 10 and up who like short, readable platformers with a story |
| Tone | warm, with weight: separation, loss and growing up, ending in hope |
| Built | all six levels, the title and pause menus, saving, the sand scorpion's state machine in Level 3, the shield block, and the Web preset |

## Vision: the game in brief

**What is the game?** *Walker Rudy: The Long Way Home.* The player runs, jumps and stomps through six side-scrolling levels as Rudy, a ten-year-old mage, and fights with a sword and shield up close. (v2 also gave him a magic staff from range; it is not built, section 13.)

**What is the goal?** Each level is won by reaching the teleport circle at its end; the game is won by defeating the archmage Aldric Voss at the end of Level 6. Nothing ends the game: losing the last heart starts the level over from its opening. (v2's side goal, the four lost villagers and their golden hearts, is not built, section 13.)

**In the tool's own sentence.** This game is a short story platformer for players of about 10 and up who like readable challenges, that delivers a journey home where a mistake stings but never ends the game, through running, jumping and stomping, with a sword and shield that a hit knocks away first.

![Level 1 in play: the title, the teleport circle, the end card, the sword and a goblin, a stomp, a hit, and the lit waystone](figures/level-1.jpg)

*Figure 1. Level 1. In-game screenshots from the Assignment 2 slice, carried over from v2; the art in them is generated (section 10). Level 1's art has not changed since; its title and pause screen have (figures 11 and 12, section 10).*

**The story in two sentences.** Rudy Hollin, from the farming village of Ambervale, is thrown across the world when the court archmage's ritual goes wrong, and must cross ash wastes, a giant forest, a desert, the sea and a mountain border to get home. He runs, jumps and stomps; with a sword and shield he can also cut and block, until a hit knocks the gear away.

## 1. Design pillars

| Pillar | The promise to the player | How the game keeps it | Status |
|---|---|---|---|
| **P1 — Your gear is your plan** | Having the sword or not changes how you deal with what is ahead | v2 kept this with a choice between the sword and the staff. The staff is not built, so in the game the plan is whether to keep the sword: it cuts, blocks shots from the front, and takes a hit in place of a heart. Sword stands sit where the gear matters most (Levels 3–6) | implemented; **human decision pending:** whether one kind of gear still carries this pillar |
| **P2 — Read every threat** | It is always obvious when an enemy is attacking, and from where | Every attack has a tell: the mushroom swells, the sand ripples over a scorpion, the archer draws, the guard turns slowly, the ground glows before Voss's shards land | tested for the tells' timings (MU2, MU9, AR2, AR9, SH2, SH8, VS3, VS9, VS10); **human decision pending:** whether they read in play, with the sound off |
| **P3 — It stings, then you try again** | A mistake costs something, but never makes you want to quit | Gear is lost before hearts; every level starts with full hearts; there are no lives and no game over | tested (`checks.tscn`; section 4, M-09 to M-11); **human decision pending:** whether a retry feels quick |
| **P4 — A journey into another world** | The world feels bigger than the path you are on | Six regions, each with its own light and palette (section 10, figures 2–8) | implemented, with stand-in art for Levels 2–6; **human decision pending** |

## 2. Core gameplay loop

| Scale | What the player does | What they decide | Status |
|---|---|---|---|
| **Moment to moment** (seconds) | Cross a short stretch of cliffs, hazards and monsters to the next safe ground | Jump past an enemy, stomp it, or, with the sword, cut it down. Block a shot from the front, or step out of its path | tested (sections 4 and 5) |
| **One sitting** (a level, 12–60 s on a scripted route) | Play from the level's opening, with full hearts, past its waystone to the teleport circle; the end card shows the time and the best | At each sword stand, whether to go back for the sword; at each detour, whether a health pack is worth the risk | tested (the walk test, LW0–LW5, on all six levels) |
| **What brings them back** | The next level; Continue picks up at the first level with no best time; a better time | Whether to restart a level from the pause menu for a better time, or go on | tested (TM6, TM7, the save tests); **human decision pending:** whether a best time is reason enough to replay |

**The risk in every scale.** Any hit knocks the gear away first and costs one of Rudy's hearts after that. A fall costs a heart and sends him back to the waystone, once it is lit. When his last heart goes, the level starts over. (tested: `checks.tscn`, M-09 to M-11.)

## 3. Player experience goals

Feelings cannot be checked by a headless test. Every goal is **human decision pending**: my playtest, with the sound on and with it off, decides it. What I have recorded so far is in the last column; none of it is a verdict on the goal.

| ID | The player should feel… | when… | Pillar | Status, and what is recorded |
|---|---|---|---|---|
| PX-01 | quick and in control | running and jumping at full speed | the core loop | human decision pending. The run and jump numbers are tested (M-01, M-02). I have played every level; I recorded no problem, and no verdict on this goal |
| PX-02 | warned in time | an attack is coming: its tell came first | P2 | human decision pending. The tells' timings are tested. No muted playtest is recorded |
| PX-03 | stung, but ready to try again | a hit takes the gear, or the last heart sends them back | P3 | human decision pending |
| PX-04 | that the choice mattered | they pick the sword or the staff | P1 | **moved to section 13** with the staff. What is left of it, going back for the sword, is part of PX-03 and PX-06 |
| PX-05 | that the world is big and worth crossing | a new region opens | P4 | human decision pending. Levels 2–6 have stand-in art drawn in code (section 10) |
| PX-06 | rewarded for a risk | a detour pays off with a health pack | P1, P3 | human decision pending. The packs are on detours in Levels 2, 3, 5 and 6; no test walks to Level 3's or Level 5's by input |
| PX-07 | that they learned the fight | they beat Voss after reading his phases | P2 | human decision pending. I beat him in both of my full runs on 2026-12-20 (Level 6 in 184.03 s, then 69.75 s); how was not recorded |

## 4. Core mechanics

**Controls.** The pause screen names every key (Revision 21; figure 12).

| Action | Keys | Status |
|---|---|---|
| Move | A / D, ← / → | tested (`checks.tscn`, `test_rudy_edges`) |
| Jump | Space, W, ↑ | tested (`checks.tscn`, `test_rudy_edges`) |
| Slash with the sword | J, X | tested (`checks.tscn`; 108 edge checks at 60 fps) |
| Block with the shield | hold K or C | tested (BL1–BL12) |
| Pause | Esc | tested (`checks.tscn`, `test_menu_pause`) |
| Mute the music / the sound effects | M / N | tested (`checks.tscn`) |
| Choose in a menu | ↑ / ↓, then Enter or Space | tested (`probe_menu_input`, `test_menu_title`, `test_menu_pause`) |
| Go on from an end card | Enter; also D or → on Level 1's card | tested (EC1, EC5, LW5, R13) |
| The debug line; the scorpion's debug view; vsync on/off | F1; F3; F9 | F1 implemented (`checks.tscn` checks only that it starts hidden); F3 tested (R12); F9 implemented (Assignment 6's tool; PC4 checks only that the pause screen names it). For development |

**The mechanics.** Built edges come from `game/content/rudy/rudy.gd` and the Assignment 7 edge test; its numbers did not change in this assignment except where a row says so. M-06 (the staff bolt) and M-07 (climbing) are in section 13.

| ID | Mechanic | Rule | At the edges | Status |
|---|---|---|---|---|
| M-01 | **Run** | 560 px/s, reached or stopped in 0.1 s | On the ground, a tap of the other direction turns Rudy on the spot; he moves that way only if the key is held for 0.12 s. In the air he faces the new way at once | tested (`checks.tscn`, `test_rudy_edges`) |
| M-02 | **Jump** | 1500 px/s upward, gravity 4000 px/s² rising and 6400 px/s² falling: the top is 294 px up | Only a fresh press with ground underfoot jumps; no double jump; no grace time after leaving a ledge | tested (`checks.tscn`, `test_rudy_edges`) |
| M-03 | **Stomp** | Landing on a stompable enemy from above defeats it, and Rudy bounces up | The goblins, archers and mushrooms can be stomped (`checks.tscn`, AR7, MU7). The beetle cannot: landing on it hurts (BT1). A scorpion only once it is out of the sand (R9). A shield guard only on the helmet (SH7). Voss never (VS7) | tested |
| M-04 | **Slash** | A 0.3 s swing whose hitbox, 50 px in front, is live from 0.03 to 0.18 s. One cut defeats a goblin, beetle, mushroom, archer or scorpion | Only with the sword, on a fresh press; no new swing during one; a hit ends it. A shield guard refuses a cut from its front (SH3). Voss takes 2 per swing, only while he kneels (VS6). Spores and arrows cannot be cut (MU6, AR6) | tested |
| M-05 | **Block** (Revision 15) | Hold K or C, with the sword, on the ground, to raise the shield toward the way he faces. It stops spores, arrows, amber bolts and Voss's beam | He walks at 280 px/s, half speed, and cannot start a swing while it is up (BL4, BL6). A jump lowers it, and it is never up in the air (BL9, BL10: v2's Q-07, now answered). A shot from behind is not blocked (AR15). A touch is never blocked (BL11). Shards and spikes are never blocked (VS9, VS10). **Changed from v2:** no staff barrier; blocking the beam does not push him back (Revision 19, Y4) | tested (BL1–BL12, AR14, AR15, VS5, VS13) |
| M-08 | **Gear pickup** | Rudy carries the sword and shield or nothing. Touching a pickup or a stand gives him the sword | He starts every level, and gets back up after every respawn, without gear. A stand he empties is back after his next respawn; Level 6's arena stand is back 180 ticks after it is taken (AS1). **Changed from v2:** no staff, so no swap | tested (`checks.tscn`, SW1, SW2, DS3, AS1) |
| M-09 | **Taking a hit** | Rudy is knocked back at (350, 400) px/s, loses control for 0.35 s, and is invulnerable for 1.2 s, flashing. With gear, the gear flies off and no heart is lost; without, one heart is lost | Only his body's capsule counts. Hits during the 1.2 s are ignored | tested (`checks.tscn`, `invulnerable_tint_checks`) |
| M-10 | **Falling** | A fall out of the level costs one heart; Rudy gets back up at the last lit waystone, or the level's start | Every enemy and pickup is back where it started. Sinking all the way into quicksand (QS3) and being caught by the snow wall (AV4) count as falls. In Voss's arena the fight carries on after a fall (VS15) | tested |
| M-11 | **Losing and restarting** | When the last heart goes, the level starts over from its opening, with full hearts | The waystone is dark again and every enemy and pickup is back (`checks.tscn`; VS16 for Voss). No game over, no lives | tested |
| M-12 | **Pause** | Esc pauses, dims the screen, drops the music 12 dB, and shows Resume, Restart level, Title and Quit, with Resume focused, and a line naming every key | Esc again, or Resume, resumes. Title loses the progress in the current level. Quit was checked by hand only (no test activates it) | tested (`test_menu_pause`, PC1–PC5, `checks.tscn`); Quit implemented, checked by me |
| M-13 | **Camera** | Follows Rudy sideways only; shakes for 0.2 s (8 px) on a hit. In Level 6 it holds the one-screen arena once Rudy is in it (Revision 19, X28) | **Changed from v2:** no vertical follow and no screen that scrolls on its own. Levels 4 and 5 keep every walk line on screen instead (Revision 11, H3), and Level 5's chase is a snow wall inside the level (Revision 16) | tested (`checks.tscn`, CM1, CM2); **human decision pending:** how the arena hold looks (CM1 passes by 0.1 px of its tolerance) |

## 5. Systems

| ID | System | Why it exists | Its main variables | Status |
|---|---|---|---|---|
| S-01 | **Gear and damage** | P1 and P3: gear is both the plan and the buffer before hearts | gear (none, sword); invulnerability 1.2 s | tested (`checks.tscn`) |
| S-02 | **Hearts and healing** | P3 | 3 hearts at every level's start. A health pack restores one; at full hearts it is not taken, shakes, and says "Hearts full" (Revision 8), and plays SFX-HEAL when it heals (Revision 22) | tested (HP1–HP6, GP1, FP1, LP1); **changed from v2:** no golden hearts, so never more than 3 |
| S-03 | **Checkpoints and respawn** | P3 | one waystone per level; respawn takes 0.7 s | tested (`checks.tscn`, QS3, SW2, AV7). **Changed from v2:** one waystone in every level, not two in Levels 2–5: Main takes one (`main.gd`), and adding a second was not worth the change |
| S-04 | **Enemies** | P2 | the table below | tested (per enemy, below) |
| S-05 | **The boss** | P2 | Voss's health 24; thresholds 16 and 8 | tested (VS1–VS16, BB1); **human decision pending:** whether the fight is fair and readable |
| S-06 | **Level flow** | six levels played in order | the title; Main's states TITLE → PLAYING ⇄ DYING → COMPLETE; the level list (`game/app/levels.gd`) | tested (LW0–LW5, LV1–LV5, `test_menu_end_card`). **Changed from v2:** no credits; Enter on Level 6's card returns to the title |
| S-07 | **Saving** | Continue picks up where the player stopped; a best time to beat | for each level, whether it was completed and its best time, in `user://progress.json`, version 1 | tested (the save tests below); **changed from v2:** no villagers, maximum hearts or mute settings saved |
| S-08 | **Sound feedback** | every event the player must notice is heard, and also seen | `Sfx.play(id)`, seven sounds; the music's dips | tested (`checks.tscn`; section 11) |
| S-09 | **The sand scorpion's state machine** (new in v3: Assignment 9's technique, finished) | P2: an enemy that hides, shows a tell, chases and gives up | five states, BURIED, EMERGING, CHASING, BURROWING, DEFEATED; it wakes within 250 px and loses Rudy beyond 450 px; a 300 px territory; `state` read-only | tested (R1–R15, 57 assertions, each run three times in Run 1); audited (below); my play against it recorded (below), and the audit's knock into the gap judged fair (Q-10) |

**S-04, the enemies.** After any death, every enemy is back where it started, the defeated ones too (`checks.tscn`, MU10, AR10, SH9, DS2, VS16). Most have a read-only `state` that tests read instead of their internals; Level 1's goblin, the grey and pirate goblins and the beetle have only `dead`, which tests read the same way.

| Enemy | Level | Behaviour | Its tell | Stomp | Sword | Block its attack? | Status |
|---|---|---|---|---|---|---|---|
| Goblin | 1, 5 | patrols back and forth | — | yes | 1 | — (it hurts by touch) | tested (`checks.tscn`) |
| Grey goblin; pirate goblin | 2; 4 | the goblin, with its own frames | — | yes | 1 | — | tested (GG1–GG4, PG1) |
| Thorn-back ash beetle | 2 | crawls at 60 px/s inside its span | the thorns on its back | **no**: it hurts | 1 | — | tested (BT1–BT3) |
| Mushroom | 3 | rooted; a spore every 2.5 s while Rudy is within 900 px | its cap swells for 0.5 s | yes | 1 | yes, from the front; spores cannot be cut | tested (MU1–MU12) |
| Sand scorpion | 3 | buried; bursts out when Rudy is within 250 px, chases, gives up beyond 450 px or outside its territory | a ripple in the sand | yes, once it is out | 1 | — | tested (R1–R15) |
| Goblin archer | 4 | stands on roofs, yards and cargo; an arrow every 2 s, aimed once at release, only from 15° above level to 75° below | draws for 0.6 s | yes | 1 | yes, from the front | tested (AR1–AR16) |
| Shield guard | 5, 6 | marches at 80 px/s; turns to face Rudy 0.8 s after he passes it | its shield faces front | on the helmet | from behind only | — | tested (SH1–SH9) |
| Aldric Voss | 6 | the boss (S-05) | glows before every attack | no | 2 damage, only while he kneels | bolts and beam yes; shards and spikes no | tested (VS1–VS16) |

**S-05, the boss** (Revision 19). The arena is one screen wide, with a crater in the middle, two one-way platforms, and a crystal gate that shuts behind Rudy when Voss wakes. A cut does 2 damage, so 12 cuts win. His states are HOVER, TELEGRAPH, VOLLEY, SHARDS, SPIKES, BEAM, LAND, HURT and DEFEATED.

| Phase | Health | What he does | How Rudy hurts him | Status |
|---|---|---|---|---|
| **1 · Amber volleys** | 24 to 17 | hovers to the side farther from Rudy, glows for 0.6 s, fires a fan of three bolts; after three volleys he kneels for 2 s | block or dodge the bolts; cut him while he kneels | tested (VS3–VS7) |
| **2 · Shards and spikes** | 16 to 9 | shards fall on three spots that glow 0.8 s first; spikes rise in the crater after it glows; he kneels for 1.5 s after four attacks | shards and spikes cannot be blocked; read the glow and move | tested (VS8–VS11) |
| **3 · The beam** | 8 to 0 | the outer floors crumble; a beam sweeps at Rudy's head height; he kneels for 1.5 s | jump it or block it | tested (VS12–VS14) |

**S-07, saving** (brief section 3, S1–S10, written before any code). Version is read before any other field, and a newer file is never overwritten; the whole file is validated before live state changes; any failure warns and the game stays playable; a write goes to a temporary file, then a rename. A test-mode run saves nothing unless a test sets a path.

| Rule | Status |
|---|---|
| round trip across two processes | tested (`test_save_round_trip_write`, `_read`) |
| missing, corrupt, newer-version and unwritable files | tested (`test_save_read` 20, `test_save_newer` 3, `test_save_write` 6, `test_save_unwritable` 3, `test_save_game_unwritable` 2) |
| the real save folder untouched by tests, on macOS | tested (RF1–RF4, GD1–GD4, NP1–NP2, `test_user_dir_probe`) |
| quit, relaunch, confirm | implemented; checked by me after Run 3b (`evidence/human-checks/run3b/`) |

**S-09, the audit.** `game/tests/audit_scorpion_after_hit.tscn` (Run 1, `19eab4c1`) measured what Assignment 9's rules never specified: what happens after a scorpion's hit. On the dunes' stage, a Rudy who does not move is hit every 72 ticks until he is down. From starts 10–50 px from the gap, scorpion D's first hit knocks him into it, and from 60–110 px its second: a hit and a fall. From 120–240 px back, the starts it tried, he never fell. It asserts nothing. **I judged it fair, and it does not change** (Q-10, 2026-12-20: "我觉得公平，就不用改了", "I think it is fair, so it does not need changing").

**S-09, my play against it** (2026-12-20, on the final game source, `../play-home-final`). I ran in and out of the 250 px and 450 px circles with F3's view on. In my words: "超出蓝圈，它就过了一段时间，这个蝎子就缩回地下了。在黄圈外蓝圈里的话，这个蝎子就不会缩到地下去的，判定是合理的" ("past the blue circle, after a while it went back under the ground; outside the yellow circle but inside the blue one, it did not; the rule is reasonable"). Stepping across the 250 px edge: "它是在我跨过黄圈的时候会醒过来，然后上面的波纹，我觉得算是一个看得懂的预警" ("it wakes as I cross the yellow circle, and the ripple is a warning I can read"). Coming back while it burrows: "它钻的时候，我跑回来的话，它就又不钻了" ("when it was burrowing and I ran back, it stopped"). By the rules, burrowing itself lasts a fixed 0.4 s, so what I saw is either the give-up time reset by my return (R7) or the scorpion waking again once buried (R2); which was not recorded. Since Revision 14 the same four scorpions also play in Level 3's desert half, 7660 px to the right (DS1).

## 6. Progression

| # | Level | New idea | Gear | Hearts on entry | Scripted route | Status |
|---|---|---|---|---|---|---|
| 1 | Harvest Fields | run, jump, stomp, spikes, cliffs | the sword | 3 | 12.2 s | tested |
| 2 | The Ashen Reach | an enemy that cannot be stomped; ledges that fall; the first health pack | one sword pickup | 3 | 15.5 s | tested |
| 3 | Giant Wood to the dunes | shots; swinging and sinking ground; enemies that hide | two swords | 3 | 22.2 s | tested |
| 4 | The port and the crossing | enemies that shoot from above; a circle that waits for its guards | two swords | 3 | 20.1 s | tested |
| 5 | The border mountains | a chase that will not wait; enemies with a front | two swords | 3 | 20.2 s | tested |
| 6 | Ambervale, after | a boss in three phases | two swords: one at the start, and the arena stand | 3 | 58.5 s | tested |

- **Skill.** Each level brings in one or two new ideas, first in a safe place, then combined with earlier ones. *human decision pending:* whether the order teaches.
- **Resources.** Three hearts in every level; gear is never kept between levels. **Changed from v2:** hearts no longer rise to 7.
- **The block** came in with Revision 15, after Level 4 was built, so it is first useful in Level 3's forest, as v2 planned.
- **Target lengths.** v2's 2–4 minutes per level were for finished levels; the scripted routes take 12–59 s. *human decision pending:* whether that is too short.

## 7. World and environment

**The world** is as v2 has it: the Kingdom of Aldmere and Highcrest Castle; Ambervale and the Amber Heart under its fields; the Ashen Reach across the sea; the Scattering. The teleport circle at the end of every level is the "level complete" marker.

| # | Level | Region | As built | Waystones | Status |
|---|---|---|---|---|---|
| 1 | **Harvest Fields** | Ambervale, an autumn afternoon | three goblins, two sets of spikes, two cliffs, the sword, the circle | 1 | tested (`checks.tscn`) |
| 2 | **The Ashen Reach** | ash wastes and a canyon | grey goblins, the beetle, crumbling ledges over a pit, beetles on narrow ledges, the health pack on a crumbling detour (Revisions 6–8) | 1 | tested (`test_level_2`) |
| 3 | **Giant Wood to the dunes** | forest, then desert, to an oasis | mushrooms behind a log and in the open, vine planks over a chasm, the canopy branch with a health pack, quicksand, then the four sand scorpions and the oasis (Revisions 9 and 14) | 1 | tested (`test_giant_wood`, R1–R15 on the dunes' stage, DS1–DS3) |
| 4 | **The port and the crossing** | the docks, then two ships at dusk | pirate goblins, five archers on a roof, yards and cargo, two rope swings across open water, a goal line, and a circle that lights when the pirates' three archers fall (Revisions 11–13, 17, 18) | 1 | tested (`test_level_4`) |
| 5 | **The border mountains** | the pass, then the border fortress | a snow wall chasing Rudy down the pass at 480 px/s, then the fortress, with five shield guards on the way and a health pack on a tower (Revisions 16, 17) | 1 | tested (`test_level_5`) |
| 6 | **Ambervale, after** | the empty fields and the crater | a short approach (three shield guards, crumbling dig ledges, a health pack on a mound), then the arena and Voss (Revisions 19, 20) | 1 | tested (`test_level_6`) |

Every level is also walked from its opening to its circle by the walk test, with no death (LW2), and its time saved and shown on the card (LW3, LW4).

![Level 2, The Ashen Reach: a waystone, a beetle, Rudy, and the health pack on a crumbling ledge](figures/level-2.jpg)

*Figure 2. Level 2. In-engine capture at `293869eb`; Rudy placed by a capture script, not a playtest. Art: stand-ins drawn by Claude's code (section 10).*

![Level 3, Giant Wood: a mushroom puffing a spore at Rudy, and the vine planks over the chasm](figures/level-3-forest.jpg)

*Figure 3. Level 3, the forest. In-engine capture, scripted placement; stand-in art.*

![Level 3, the desert half: a sand scorpion out of the sand, chasing Rudy](figures/level-3-desert.jpg)

*Figure 4. Level 3, the desert half, with a sand scorpion out and chasing: the Assignment 9 technique in the finished game. In-engine capture, scripted placement. The scorpion's frames are Assignment 9's; the desert's sky is a stand-in.*

![Level 4: the goal line reading 3 archers left on this ship, archers on the cargo and the yards, and arrows in the air](figures/level-4.jpg)

*Figure 5. Level 4, boarding the pirates' ship. In-engine capture, scripted placement; stand-in art.*

![Level 5: the snow wall at the left edge, chasing Rudy down the pass](figures/level-5-chase.jpg)

*Figure 6. Level 5, the chase. In-engine capture, scripted placement; stand-in art.*

![Level 5: the fortress, with two shield guards](figures/level-5-fortress.jpg)

*Figure 7. Level 5, the fortress. In-engine capture, scripted placement; stand-in art.*

![Level 6: Aldric Voss awake over the crater, his health bar at the top, amber bolts in the air](figures/level-6.jpg)

*Figure 8. Level 6, the arena. In-engine capture, scripted placement; stand-in art.*

## 8. Narrative

**Structure.** Linear, with no branches. v2's 14 story cards, the ending picture and the world map stay out of the game (section 13), so the story shows only in play: Level 1's castle on the horizon, the Ashen Reach, the sea crossing, Voss's banners on the fortress, and the diggers and Voss at the crater. The table of what happens after each level is v2's, unchanged, and it is **proposed**: nothing of it beyond the levels is in the game. A player of the game meets no Garran, Maren, or Rudy's parents. The horned figure on Level 2's ridge is not drawn. **Human decision pending:** whether the story reads at all without the cards; v2 named the cards as the first thing to add back.

**Themes**, as v2: home is people as much as a place; fear of strangers, answered by kindness; taking versus tending.

## 9. Characters

![Rudy's reference and his 16 game frames, default and sword form](figures/rudy.jpg)

*Figure 9. Rudy: his reference and his game frames. Generated images (Gemini app, Assignment 2), carried over from v2. The block frame, which v2 noted no play showed, is now his `block` clip (Revision 15).*

- **Rudy Hollin, the player character.** As v2: ten years old, from Ambervale; a chibi boy with light-brown hair, green eyes and a slate-grey robe; 160 px tall in play. Run, jump, stomp, the sword and shield, the slash and the block are built and tested. The staff and climbing are not (section 13).
- **Aldric Voss, the boss.** Built (S-05), with a stand-in drawn in code.
- **The enemies** are in S-04.
- **The four lost villagers, Garran, Maren, and Hal and Elin Hollin** are not in the game (section 13). Their descriptions stay in v2.

## 10. Art direction

![The Level 1 cast at one scale: Rudy, the goblin, the spikes, the sword-and-shield pickup, the waystone, the teleport circle and the hearts](figures/cast.jpg)

*Figure 10. The Level 1 cast at one scale, as cut out for the slice. Generated images from Assignment 2, carried over from v2.*

**Style**, as v2: chibi characters in clean cel shading with a 4 px dark-brown outline added by a shader (`systems/art/outline.gdshader`, tested: `checks.tscn`); painterly backgrounds; Rudy 160 px tall in a 1920×1080 view.

**What is real art and what is a stand-in.**

| Art | What it is | Status |
|---|---|---|
| Level 1, Rudy, the goblin, the hearts, the end card, the sword, the waystone, the circle, the spikes | generated, Assignment 2 (Gemini app) | implemented; layout tested (`checks.tscn`) |
| The sand scorpion's frames | Assignment 9 | implemented |
| Levels 2–6: 81 images (Level 2's 11, Level 3's 15, Level 4's 20, Level 5's 16, Level 6's 19) | **stand-ins drawn by Claude's code** (`tools/draw_stand_ins.py` and `tools/stand_ins/<level>.py`, Revision 7) over grey placeholders, each with the name, size and origin the real image will have. The grey goblins, the pirate goblins and the archers are Level 1's goblin frames, recoloured. None is generative-model output | implemented (`draw_stand_ins.py --check` reports each as `stand-in`); **human decision pending:** whether they ship as they are, and whether they pass the contrast check (below) |

**Each level's look**, as planned in v2 and as the stand-ins try to show it: the table below is v2's, with what the stand-ins draw.

| Level | Light | As drawn |
|---|---|---|
| 1 Harvest Fields | clear autumn afternoon | generated art (figure 1) |
| 2 The Ashen Reach | overcast, a pale sun through ash haze | a pale haze, mesas, dead trees, ash and grey rock (figure 2) |
| 3 Giant Wood to the dunes | green shade, then a hard desert noon | giant trunks and mist, then pale sand under a bright sky (figures 3, 4) |
| 4 The port and the crossing | dusk at sea | a purple and orange dusk, timber decks, dark water (figure 5) |
| 5 The border mountains | a cold morning, then stone | snow and blue shadow, then grey walls with amber banners (figures 6, 7) |
| 6 Ambervale, after | overcast, lit from below by amber | grey sky, dark earth with amber cracks, the crystal in the crater (figure 8) |

**Readability.** v2 measured the WCAG contrast of Rudy's outline against each level's *planned* colours and promised to repeat it on each generated layer. No generated layer exists for Levels 2–6, and the check has **not** been run on the stand-ins. **Human decision pending:** run it on the stand-ins, or judge them by eye. No warning relies on hue alone: the tells are shapes and motions.

**References.** None named (v2's Q-08 stands).

**The title and the pause screen.**

![The title: Walker Rudy, Level 1 Harvest Fields, the controls line, and the buttons New journey and Quit](figures/title.jpg)

*Figure 11. The title over Level 1's opening, on a capture run, which loads no saved progress (S9), so Continue is hidden. In-engine capture at `293869eb`.*

![The pause screen: Paused, Resume, Restart level, Title, Quit, and two lines naming every key](figures/pause.jpg)

*Figure 12. The pause screen, with Resume focused and the controls line at the bottom (Revision 21). In-engine capture.*

**Sources and licences.**

| Asset | Source | Tool or model | Licence or terms | Status |
|---|---|---|---|---|
| Rudy's frames, Level 1's art, the goblin, end card and hearts | generated, Assignment 2 | Gemini app | Google Terms of Service and Generative AI Additional Terms | implemented |
| Rudy's run sheet and slash rig | made by code from those frames, Assignment 7 | Python | mine; the frames under Google's terms | implemented |
| Levels 2–6's stand-ins | drawn by code, this assignment | Python with Pillow 10.4.0, written by Claude Code | mine | implemented |
| The hearts' tint shader | mine, Assignment 5 | — | mine | implemented |
| Slash sparks and dust trail | mine, Assignment 6 | — | mine | implemented |
| Font | Open Sans SemiBold, Godot's built-in default | — | SIL Open Font License 1.1 | implemented |

Every generated image is labelled as generated here and in `SOURCES.md`.

## 11. Sound and music

**Direction**, as v2: a light country adventure for a small folk ensemble; soft, warm sound effects.

**Music.** MUS-LOOP, from Assignment 2 (Suno), plays in every level, with v2's dips: under the title, on loop in play at −6 dB, 12 dB down while paused, 6 dB under a hit, 9 dB through a fall, faded out on the circle. Tested (`checks.tscn`). One track for all six levels, as v2 planned for the final.

**Sound effects.** Every sound has a visual twin, so the game reads with the sound off.

| ID | Event | Its visual twin | Status |
|---|---|---|---|
| SFX-JUMP | a jump | the rising pose | tested (`checks.tscn`) |
| SFX-STOMP | a stomp | the squashed frame | tested |
| SFX-HURT | a hit, or a fall | the hurt pose, the flash, the gear flying off | tested |
| SFX-PICKUP | gear taken | the sword form | tested |
| SFX-SLASH | a slash | the swing | tested |
| SFX-PORTAL | the circle reached | the rising light | tested |
| **SFX-HEAL** (new in v3) | a health pack heals | the pack is taken, a heart comes back | tested (HP2, HP1, HP4, `checks.tscn` seven sounds, `prepare_sfx.py --check`); heard right in my full session (2026-12-20) |

Every other sound in v2's table (the checkpoint, block, bolt, spore, arrow, beetle, crumble, sand, rope, avalanche, clank, villager and golden heart, Voss's four, and the menu) is **not made**: on 2026-12-20 I decided only SFX-HEAL is made. They are in section 13. Each keeps its visual twin, which is built.

**Rules**, as v2: one entry point, `Sfx.play(id)`, after the state change; sound never decides game state. Tested (`checks.tscn`: the same route, muted, runs tick for tick the same).

**Mix.** Two buses, Music and SFX, muted by M and N. Tested.

**Sources and licences.**

| Asset | Source | Tool or model | Licence or terms |
|---|---|---|---|
| MUS-LOOP | generated, Assignment 2 | Suno, v6 mini, free plan | personal, non-commercial use; Suno keeps the rights |
| SFX-JUMP | generated, Assignment 2 | Adobe Firefly | Adobe General Terms and Generative AI User Guidelines |
| SFX-STOMP, -HURT, -PORTAL, -SLASH, -PICKUP | generated, Assignment 2 | ElevenLabs sound effects, free plan | non-commercial use; anything published with them must have "elevenlabs.io" or "11.ai" in its title |
| SFX-HEAL | generated by me on 2026-12-20, four takes; take 3 chosen; trimmed by `tools/prepare_sfx.py` (`generated/logs/2026-12-20-elevenlabs-SFX-HEAL.md`) | ElevenLabs sound effects, model V3, free plan (my answer, 2026-12-20) | as the other ElevenLabs sounds: non-commercial use; anything published with it must have "elevenlabs.io" or "11.ai" in its title. The terms are as recorded in Assignment 2, not checked again |

## 12. Feature list

v2 tagged each feature must, should or could for the final project. Features that were not built moved to section 13 (F-12, F-13, F-18, F-19, and the parts of F-10 and F-17 that were not built). Four features were added during the build (F-20 to F-23).

| ID | Feature | Tag (v2) | Serves | Status | Evidence |
|---|---|---|---|---|---|
| F-01 | Level 1 | must | PX-01 | tested | `checks.tscn` (141), LW `level_1` |
| F-02 | Level 2: grey goblins, the beetle, crumbling ledges, the first health pack | must | PX-02, PX-03 | tested | `test_level_2` (17), LW `level_2`; `87f8af90`. **Changed:** one sword pickup, one waystone, no miller |
| F-03 | Level 3: mushrooms and spores, swaying vines, quicksand, scorpions, a health pack | must | PX-02, PX-05 | tested | `test_giant_wood` (22), R1–R15, LW `giant_wood`; `17319a64`, `c9dee6b3`. **Changed:** a full jump in quicksand (G2); no shepherd girl |
| F-04 | The shield block, with its state and edge tests | must | PX-02 | tested | BL1–BL12; `a7994213`. **Changed:** ground only, no push-back from the beam |
| F-05 | The levels in order, the card showing the time | must | PX-05 | tested | LW0–LW5, `test_menu_end_card`. **Changed:** the card shows the time and best, no villager; no credits |
| F-06 | A title menu: New journey, Continue, a controls line, and Quit | must | PX-01 | tested; Quit implemented | `test_menu_title` (9), `probe_menu_input` (8); Quit checked by me |
| F-07 | A pause menu: Resume, Restart level, Title, Quit, and a line naming every key | must | PX-03 | tested | `test_menu_pause` (7), PC1–PC5 |
| F-08 | Saving, under rules written before the code, tested to survive a restart | must | PX-03 | tested | S-07 above; `d8074a21`, `24a210e6` |
| F-09 | One enemy driven by my Assignment 9 technique, with its tests | must | PX-02 | tested; checked in my play | R1–R15 three times each, the audit; my play against it (S-09, 2026-12-20): the wake, the chase and the give-up judged reasonable, the ripple readable, and the knock into the gap fair (Q-10) |
| F-10 | The Web export | must | — | implemented, as source-ready | `game/export_presets.cfg` (Web, tests and previews excluded, threads off); the `--export-pack` listing and the release attempt's missing-template error (Run 5, `15a6d3b8`). The browser build is in section 13 |
| F-11 | A test report a stranger can rerun from a clean clone of the final tag | must | — | tested | `TEST-REPORT.md` (`ef6fbf88`); its clean-clone rehearsal at `aedfd87d` reran every documented check and passed after one fix (`evidence/clean-clone-aedfd87d/`). The clean clone of `a10` itself runs after the tag |
| F-14 | Level 4: archers, the docks, two ships | should | — | tested | `test_level_4` (25), LW `level_4`; `c90413de`. **Changed:** footholds, not climbing; rope swings, not a plank |
| F-15 | Level 5: the chase and the fortress's shield guards | should | PX-02, PX-05 | tested | `test_level_5` (18), LW `level_5`; `ec81f74f`. **Changed:** a snow wall in the level, not a scrolling screen |
| F-16 | Level 6: the approach and Voss in three phases | should | PX-07 | tested | `test_level_6` (22), LW `level_6`; `3b95fb82` |
| F-17 | New sound effects | should | PX-02 | tested, for SFX-HEAL only | `5da58145`. The rest are in section 13 |
| F-20 | The health pack's "Hearts full" hint (Revision 8, after my play of Level 2) | — | PX-03 | tested | HP4–HP6 |
| F-21 | Level 4's goal line (Revision 17, after my play of Level 5) | — | P2 | tested | OB1–OB3 |
| F-22 | Level 4's circle that waits for its archers | — | — | tested | GC1–GC3 |
| F-23 | The pause screen's controls line (Revision 21, my request) | — | PX-01 | tested; human decision pending | PC1–PC5; I looked at it in play and found no problem; readability at 1280×720 is mine to judge |

**Zelda's scope warning.** v2 had 11 musts of 19 features (58%), over the tool's 40% line, and left the choice to the reviewer. All 11 are delivered: ten in the game, and F-11 as `TEST-REPORT.md` and its rehearsal.

## 13. Out of scope

Everything below is **proposed**: designed in v1 or v2, not in the game at `293869eb`. My choice of 2026-12-20 put it all here.

| ID | Feature | Why it is out | Reopen if |
|---|---|---|---|
| M-06, F-12 | The magic staff, its bolt and its barrier, and the staff stands | Revision 10, L2: no new moves for Rudy beyond what a level needs; the block came later by Revision 15, the staff did not | a later version adds a second kind of gear; P1 depends on it |
| M-07, F-13 | Climbing ropes | Revision 10, L2; Level 4 uses footholds and swings instead (H2, H5) | as above |
| PX-04 | The feeling that the gear choice mattered | needs the staff | the staff comes back |
| F-18 | The four lost villagers, their golden hearts, and hearts above 3 | the pitch's cut order; dropped before Level 2 (brief section 5) | the levels have their art |
| F-19 | Generated art for Levels 2–6 | the stand-ins drawn in code stand in (Revision 7). Level 2's image prompts exist on an unmerged branch | I generate the images; the drivers keep my images (`replaced, kept`) |
| part of F-17 | Every sound but SFX-HEAL (section 11) | my decision, 2026-12-20 | there is time |
| part of F-10 | A Web build played in a browser, its frame time measured, its package's SHA-256; a macOS build | no export templates (brief D2) | I install the 4.7.2 templates |
| part of F-05 | Credits after Level 6 | Revision 19, Y6: the card returns to the title | — |
| part of S-03 | A second waystone in Levels 2–5, and second sword stands where v2 had them | Main takes one waystone; adding swords came level by level instead | — |
| part of M-13 | A vertical camera follow, and a screen that scrolls on its own | Revisions 11 (H3) and 16 | — |
| part of M-05 | The beam's 200 px push-back when blocked | Revision 19, Y4 | — |
| part of Level 3 | Quicksand halving Rudy's jump | Revision 9, G2: it would change how Rudy jumps | — |
| part of Level 2 and 4 | The horned figure on Level 2's ridge; the crow's nest | not built with the levels | — |
| part of S-07 | Saving maximum hearts and the mute settings | no golden hearts; brief D3 | — |
| | The 14 story cards, the ending picture, and the portraits | as v2 | the reviewer judges the scope too small; then the first thing added back |
| | The 3D world map, and Assignment 3's props | as v2; brief D5 | the story cards come back |
| | A music arrangement per region | as v2 | — |
| | A Windows build; a second player, gamepad or touch | as v2 | — |

## 14. Technical requirements

| | | Status |
|---|---|---|
| Engine | Godot 4.7.2 stable, GDScript | implemented |
| Renderer | GL Compatibility on desktop and mobile; the Web target needs it, so it did not change | implemented; every earlier suite still passes on it |
| Export | one preset, `Web`, in `game/export_presets.cfg`: tests and development previews excluded; thread support off; no credentials. Source-ready | implemented (Run 5, `15a6d3b8`) |
| Display | a 1920×1080 viewport stretched to the window; the window opens at 1280×720 | implemented |
| Input | keyboard only; twelve actions in the input map, plus F9 in code; the menus use Godot's `ui_*` actions | tested (P1–P4, PC4) |
| Frame budget | measured headless only: the scorpion costs about 0.0044 ms a frame against a 0.05 ms budget; Assignment 6's effects about +0.005 ms (A) and +0.0015 ms (B), which the last runs could not tell apart from no effect. No browser frame time | tested (`cost_scorpions.gd`, `cost_effects.gd`); `PERFORMANCE.md` compares them with `a6` and `a9` |

**Structure** (`game/`, at `293869eb`), organised by feature:

| Folder | Holds |
|---|---|
| `app/` | Main, the level list `levels.gd`, the system keys and the vsync tool |
| `content/` | `rudy`, `goblin`, `sword_pickup`, `scorpion`, the dunes' stage, and one folder per level: `level_1`, `level_2`, `giant_wood`, `level_4`, `level_5`, `level_6`, each with its own scenes, scripts and art |
| `animations/` | Rudy's AnimationPlayer library, 14 clips |
| `shaders/`, `effects/` | the hearts' tint and particle shaders (mine); slash sparks and dust trail |
| `systems/` | `art` (the outline), `audio` (`Sfx`, `Music`), `save` (`Progress`) |
| `ui/` | the HUD, the hearts, the title and pause menus |
| `tests/` | every headless check; excluded from the export |

`tools/` (the placeholder, stand-in, heal-sound and capture tools) and `teach/` (Assignment 9's teaching projects) sit beside `game/`, outside the export.

| Kind | As built |
|---|---|
| Physics layers | World, Player, Enemy, Hazard, Trigger. Shots (spores, arrows, Voss's bolts, shards and beam) are not `Goblin`s, so a swing never cuts them; spores and arrows find what they hit with a shape query |
| Input actions | `move_left`, `move_right`, `jump`, `slash`, `block`, `pause`, `restart`, `go_on`, `mute_music`, `mute_sfx`, `toggle_debug`, `toggle_ai_debug` |
| Signals | Rudy: `hit`, `defeated`, `hearts_changed`, `respawned`; Waystone: `activated`; Portal: `reached`; the HUD's six menu signals |
| State machines | the level: TITLE → PLAYING ⇄ DYING → COMPLETE. Rudy: WAITING, PLAY, HURT, DEFEATED, FALLEN, RESPAWNING, CELEBRATING, with the block a state inside PLAY. The scorpion, the mushroom, the archer, the crumbling ledges, the quicksand, the snow wall, the shield guard and Voss each have their own, with a read-only `state` |

**Testing.** Every check runs headless at a fixed 60 ticks a second through `scripts/run-test.sh`, which fails on any script, shader or resource-load error. Tests drive Rudy only with key events, print every placement as a `FIXTURE:`, and take expected values from the brief, not from the code. Each test's mutations, which must make it fail, are recorded in the handoffs. The full list and its counts are in `CLAUDE.md` and `HANDOFF.md`.

## 15. Risks

| ID | Risk | What happened | Status |
|---|---|---|---|
| R-01 | The art for five new levels | Every level was built first with stand-ins drawn in code, so play never waited for art. No generated art for Levels 2–6 exists | human decision pending: ship the stand-ins, or replace them |
| R-02 | Scope for one person | All six levels were built, one session each, in order, with the cut order never used. The villagers, the staff and climbing were cut | resolved for the levels; human decision pending on the scope as a whole |
| R-03 | The Web export | The renderer needed no change. No templates were downloaded, so nothing has run in a browser; WebGL 2 particles, audio before a key press, and the F-keys in a browser are unverified | open; the state claimed is source-ready |

## 16. Open questions

| ID | Question | Status |
|---|---|---|
| Q-01 | Do seven hearts make the boss too easy? | closed: hearts never pass 3 |
| Q-02 | How should the staff's barrier differ from the shield? | moved to section 13 with the staff |
| Q-03 | The villagers', the port's and the mountains' names | open; the villagers are in section 13 |
| Q-04 | Where will the Web build be hosted? | closed for this project: no build (D2) |
| Q-05 | Which game-AI technique? | **answered:** the scorpion's state machine (Assignment 9, S-09) |
| Q-06 | The default font's licence | **answered 2026-11-24:** SIL OFL 1.1 |
| Q-07 | Can Rudy block in the air, or while climbing? | **answered by Revision 15:** ground only (BL9, BL10); there is no climbing |
| Q-08 | Which art references to name? | open; none named |
| Q-09 | Where does Continue start? | **answered by the brief, M3:** the first level with no best time, or the last level when every level has one (TM6, TM7) |
| Q-10 | Is the scorpion's knock into the gap fair (S-09, the audit)? | **answered 2026-12-20:** fair, no change (my play) |
| Q-11 | Under which ElevenLabs plan was SFX-HEAL made, and what do its terms allow? | **answered 2026-12-20:** the free plan, with the other ElevenLabs sounds' terms (section 11) |

## Changes from v2

| v2 (Assignment 8, 2026-11-23) | v3 (this version) | Why | Decided by |
|---|---|---|---|
| Labels Built and Designed | tested, implemented, proposed and human decision pending | Assignment 10 asks for them | the assignment; labels applied by Claude, reviewed and accepted by me |
| Levels 2–6 designed | All six built, each in its own session and worktree, with its own dated revision | brief D6, Revisions 6–20 | me; each revision drafted by Claude and accepted by me |
| The staff, climbing and the villagers in the final | Out (section 13) | Revision 10, L2; the pitch's cut order | me, 2026-12-18 |
| The block in the final | Built, ground only, no beam push-back | Revision 15, Revision 19 | me, 2026-12-19 |
| Unbuilt features beside built ones in sections 4, 5 and 12 | All moved to section 13 | so the built game reads apart from the design | me, 2026-12-20 |
| `user://save.json` with villagers, hearts and mute settings | `user://progress.json`, version 1, completion and best time per level, under rules S1–S10 | brief D3 and section 3 | me, 2026-12-14 |
| A pause menu of Resume, Restart level, Title | Plus Quit, on the title and the pause menu, and a line naming every key | brief M1, M4; Revision 21 | me, 2026-12-14 and 2026-12-20 |
| The end card leads to the next level, with credits after the last | Enter goes on; the last card returns to the title; no credits | brief D4; Revision 19, Y6 | me |
| A vertical camera and an auto-scrolling chase | A fixed-height camera; a snow wall inside Level 5; an arena hold in Level 6 | Revisions 11, 16, 19 | me |
| Two waystones in Levels 2–5 | One in every level | Main takes one | Revision 6 onward, accepted by me |
| New sounds for every new thing | Only SFX-HEAL | my decision of 2026-12-20; Revision 22 | me |
| Generated art for Levels 2–6 | Stand-ins drawn in code | Revision 7, after my play of Level 2 with grey placeholders | me, 2026-12-16 |
| Figure 5: code-drawn blockouts of Levels 2–6; figures 2, 3, 4: boss, flow and map diagrams | In-engine captures of Levels 2–6 and of the two menus (figures 2–8, 11 and 12); the diagrams are left out, since the game now shows what they planned | Zelda: art direction shows the real art, labelled | me, 2026-12-20 ("新截游戏内画面") |
| Q-05, Q-07, Q-09 open | Answered | the build | as each row says |

## Sources and who did what

- **Earlier work this builds on:** v2 and v1; Assignments 2, 3, 5, 6, 7, 8 and 9 at their tags.
- **Figures.** Figures 1, 9 and 10 are copied unchanged from v2 (Assignment 2 images). Figures 2–8, 11 and 12 are in-engine captures of the game at `293869eb`, taken on 2026-12-20 by `tools/capture/capture_gdd.sh`, which exports the commit into a copy outside the repository, places Rudy with printed fixtures, and saves one frame each at 1920×1080 (scaled to 1280×720 here). Rudy's positions are scripted; they are not a playtest. Script by Claude Code.
- **Status evidence.** Every check named here is in `game/tests/`, and its latest real result is in `HANDOFF.md` and the commit that brought it in. A check's name is evidence for its rule only.
- **Who did what.** v3: Claude Code drafted it from v2, the brief's revisions and the code at `293869eb`, checked each "tested" label against the check it cites, and captured figures 2–8, 11 and 12. Every design decision named here is mine, with the date the brief records. Whether the game is fun, fair and readable, and every row marked human decision pending, are mine to decide; nothing in this document decides them.
