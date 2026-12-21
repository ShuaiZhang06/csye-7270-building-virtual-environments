# FRICTIONAL — Assignment 10, walker-rudy, the final project

What I tried, what I expected, what happened, how I checked it, what I did about it, and what I learned, with my work and Claude's kept apart.

**How this file is written.** Claude Code (Claude Opus 5.5) drafted every entry on 2026-12-20 from our Claude Code conversation, the level sub-sessions' records as the brief's revisions quote them, the commit messages and the files they cite. I check it against what I actually did before it is committed. Where I recorded no expectation or lesson, the entry says so instead of inventing one. My own words are quoted in Chinese as I wrote them, each followed by Claude's English translation. Every entry is retrospective: written on 2026-12-20, after the event.

**Tools.** Claude Opus 5.5 (`claude-opus-5-5`) in Claude Code (desktop app), its level sub-sessions, and the scoped `claude -p` runs it prepared; Godot 4.7.2, GL Compatibility; macOS 15.1 on an Apple M3.

---

## 2026-12-14 — Six decisions, then the brief

*Commits `4a3029c8` (the copy and the baseline) and `799317c2` (the brief, before the first run).*

- **Attempt (me):** I pasted the assignment and my Assignment 4 GDD: "以下是final project的作业要求，需要我一步步做什么" (Claude's translation: "here are the final project's requirements; what do I have to do, step by step?").
- **What Claude did:** listed the steps and put five questions to me first.
- **My decisions:** no export templates and a source-ready claim; each level's completion and best time saved; a title menu and a pause menu, with Enter on an end card going on; the README explains Assignment 3's absent props; a new branch and `assignment-10/` folder. Then I asked for every unbuilt level to be built in a sub-session of its own, each in its own worktree. When Claude's D6 said "all required work, then the levels", I corrected it: "但我想的是每个关卡都放到子对话里面" (Claude's translation: "but what I meant is that every level goes into a sub-session"). I also chose "先做 2、3 关" ("Levels 2 and 3 first").
- **Claude's part:** the brief around those decisions: the test contract, save rules S1–S10, the export section, the pitch ledger's predictions (2 delivered, 5 changed, 5 dropped), predictions P1–P4, failure cases F1–F10, the runs and the level contract.
- **Expected:** the ledger's predictions; that a level beyond 3 was unlikely.
- **Checked:** the baseline on the copy matched Assignment 9's counts.
- **Human / AI:** I made D1–D6 and accepted the brief ("接受并提交", "accept and commit"). Claude drafted it.

## 2026-12-14 — Run 1: the audit of what a scorpion's hit does next

*Commit `19eab4c1`.*

- **Attempt (me):** approved the plan with one change about importing ("批准并按一处改", "approve with the one change").
- **Expected (brief P1, Claude's prediction, accepted by me):** a still Rudy is hit again as his invulnerability ends, until he is down; a start within about 100 px of the gap's edge sends him into it.
- **What happened:** (a) a still Rudy is hit every 72 ticks, 3 hits with no gear, 4 with the sword; (b) from scorpion D's side, starts 3860–3980 never fall, 3990–4040 fall on the second hit, 4050–4090 on the first. Both predictions held; the reach was 110 px, not "about 100".
- **Checked:** the audit twice, the same SHA-1 (`3793a39b…`); R1–R15 three times each, 57 PASS every round.
- **What I did about it:** nothing yet. Whether it was unfair was left to my play (entry of 2026-12-20, below).
- **Human / AI:** a scoped `claude -p` run wrote the audit; Claude prepared the run and gated it; I approved and committed.

## 2026-12-14 — Runs 2a and 2b: saving, under rules written first

*Commits `d8074a21` (the save module and its tests) and `24a210e6` (wired into the game).*

- **Attempt (me):** approved Run 2a's plan "按三处改" ("with the three changes"), then Run 2b.
- **What Claude did:** the save module to S1–S10, the save tests (round trip, missing, corrupt, newer, unwritable), the real-folder pair, and a probe that `HOME` moves `user://` on this Mac.
- **Checked:** at each gate Claude listed my real save folder before and after, and every suite also ran under `../scratch-home`; nothing appeared in the real folder.
- **Expected / learned:** none recorded beyond the brief's F1–F3.
- **Human / AI:** I approved both plans and commits; Claude and the runs did the rest.

## 2026-12-14 — Run 3a stopped at its own probe

*Commits `92c603d7` (brief Revision 3) and `a42c423b` (the menus).*

- **What happened:** Revision 2 had said, from Claude's own check outside the repository, that Enter and Space sent as key events activate a focused Button. Run 3a's first step, a probe, found it true only when the event carries `keycode`; five old test helpers sent `physical_keycode` only. The run stopped before touching Main, as its approval said.
- **Why Claude's check missed it:** its events carried both codes, so it could not see the difference.
- **My choice:** of three ways, "先改按键辅助函数" ("change the key helpers first"). Revision 3 records it.
- **Checked:** after the helper change, every suite gave exactly Run 2b's counts, then the menus went in.
- **Learned:** a fact checked outside the game can still be wrong inside it; the probe step earned its place.
- **Human / AI:** I chose the fix; Claude drafted Revision 3; the run probed and built.

## 2026-12-14 and 15 — Run 3b, my first play, and my own save in the real folder

*Commits `26c79593` (the end-card chain), `65b55219` (Revision 4), `67a5aad3` (Run 4, the re-pin).*

- **Attempt (me):** I played after Run 3b, quit and launched again: "我试玩过了，也检查了一下，没有发现什么问题，可以继续" (Claude's translation: "I played it and checked; I found no problem; go on"). Later: "我试玩的时候用键盘按了退出，游戏关掉了" ("while playing I pressed Quit with the keyboard, and the game closed").
- **What happened next:** Run 4's plan session stopped at its first test: RF1 found `progress.json` in the real folder. It was my save from that play, not a test's.
- **What I did:** "起草修订 4" ("draft Revision 4"): RF1 and RF4 no longer require an empty folder; my save is listed by size and SHA-256, never read, and must be unchanged (RF3).
- **Then Run 4:** the re-pins Revisions 2 and 4 list. At the gate a mutation (Enter replaying Level 1) was caught in R13 only by a SCRIPT ERROR; I said "先修 R13.4" ("fix R13.4 first"), and it now fails on its assertion.
- **Learned:** a check of the machine's state is not a check of the game. The real guarantee is that the folder does not change.
- **Human / AI:** I played and chose the re-pin; Claude drafted the revision and gated the run.

## 2026-12-15 — Run 5: the export, and source-ready

*Commit `15a6d3b8`.*

- **Expected (brief P4):** the pack exits 0 with no templates; the release export fails, naming the missing template.
- **What happened:** both, as predicted. The probe also showed `thread_support` exists on 4.7.2 and defaults to off, so the release asks for `web_nothreads_*`. `build/` was not in `.gitignore`, though the brief said it was; the run added it.
- **Checked:** Claude read the pack listing: no `tests/`, no `previews/`, no credentials; all six sound files present (the seventh, SFX-HEAL, came later; the rehearsal's pack has seven).
- **Human / AI:** I chose not to download templates (D2). The run built the preset; Claude gated it.

## 2026-12-15 — Run 6: the level contract

*Commits `7fa887d4` (Revision 5), `a38c3847` (placeholders), `8298cb14` (the walk test).*

- **What happened:** the placeholder tool's stripes need a tile width that is a multiple of 32, so a ground tile is 448 px, not Level 1's 440. At 6b's gate a good level after a failed one counted one tick short; I said "先修计数" ("fix the count first"), and the walk test now counts every Main under the root.
- **Checked:** five mutations of the walk test, each failing its check.
- **Human / AI:** I approved both parts and the fix; the runs wrote the tools; Claude gated them.

## 2026-12-15 to 17 — Level 2: grey boxes gave no feel of play, and a pack that seemed broken

*Commits `87f8af90` (Level 2 with Revisions 6–8). Sub-session in its own worktree.*

- **Attempt (me):** I played Level 2 with the grey labelled placeholders. They gave me no feel of play: what I had meant by "art made by code" was images that look like the GDD. Claude had narrowed it to grey boxes, and I had accepted that. Revision 7 changed it for every level: stand-ins drawn in code.
- **Then I played again** and reported: "我喝不了，没有办法交互" (Claude's translation: "I can't drink it; there is no way to interact"). The session reproduced it: at 2 hearts the pack healed; at 3 hearts nothing happened, as the GDD says. Every test passed. What was missing was any sign of why. I chose "满血时给提示" ("show a hint at full hearts"): Revision 8, a shake and "Hearts full".
- **Learned:** a rule can be right and still read as a bug.
- **Human / AI:** I played, found both, and chose; the sub-session drafted the revisions, built and tested; the main session checked the commit on a clean copy and merged on my word ("合并"). I did not merge the image-prompt branch ("提示词那个分支不用合并了").

## 2026-12-17 to 19 — Level 3, Level 4 and the shield

*Commits `17319a64` (Giant Wood), `c90413de` (Level 4, Revisions 11–13), `c9dee6b3` (Level 3 as one level, Revision 14), `a7994213` (the shield block, Revision 15).*

- **Level 4 in play (me):** the sword should be at the very start ("最开头就是主角刚出生就能够获得武器，然后打哥布林", "from the very start the hero should get a weapon and fight the goblins"); some deaths put me at the start, which I took for a bug; the dunes alone felt odd. Also: "现在的话都能往天上射，而且这个箭不会掉下来" ("now they can shoot into the sky, and the arrow never comes down").
- **What the session found:** the respawn was the GDD's rule M-11 (the last heart starts the level over); not a bug, and kept (Revision 12, K3). The sword moved to x 500 with a second stand. Archers got an aim range (Revision 13). The dunes became Level 3's desert half (Revision 14).
- **The shield:** I asked for it on 2026-12-18 ("给 Rudy 加一个盾牌格挡远程攻击，从第三关开始", "give Rudy a shield that blocks ranged attacks, from Level 3"), although Revision 10 had ruled out new moves. Revision 15 added the block, and only it.
- **Human / AI:** I played, reported and chose; the sub-sessions drafted, built and tested; I accepted each revision before it ran, and every merge was on my word.

## 2026-12-19 — Level 5, and Level 4's last two archers

*Commit `ec81f74f` (Level 5, Revisions 16–18).*

- **Attempt (me):** I played Levels 1–5. For Level 4: "开头还要加一些提示不然玩家要一直走到最后才知道" ("there should be a hint at the start; otherwise a player learns it only at the end"). For Level 5's snow wall: "原地抖2下，然后就没了" ("shake twice where it is, then be gone"), leaving the look to Claude. Revision 17.
- **Then:** "其中有一个哥布林的位置是只能用剑来杀的，就不能踩死，因为上面那个哥布林它踩的那个木板挡住了" ("one of them can only be killed with the sword, never stomped: the plank the goblin above stands on is in the way"). Archer D broke H1's rule that every archer can be stomped. Revision 18 moved it, with a test that a run from ratline B stomps it.
- **Learned:** a rule in the brief is only as good as the layout that has to honour it; no test had placed Rudy where a player would jump from.
- **Human / AI:** I played and found both; the sub-session built and tested.

## 2026-12-19 and 20 — Level 6, the camera's tolerance

*Commit `3b95fb82` (Level 6, Revisions 19 and 20).*

- **What happened:** CM1 asked the arena camera to settle within ± 0.5 px in 60 ticks; it needs 73. Claude gave three ways; I chose "60 帧内，放宽到 ±2 px" ("within 60 ticks, widened to ± 2 px"), before CM1 was first committed.
- **Checked:** CM1 passes with 1.9 px. HANDOFF records that a small change to Rudy's walk or the smoothing could fail it while the camera still works.
- **Human / AI:** I chose the tolerance and played the level; the sub-session built it.

## 2026-12-20 — The controls line, one sound, and the worktrees

*Commits `21b293db` and `149ebc55` (Revision 21, Run 7); `a2faec7b` and `5da58145` (Revision 22, Run 8).*

- **The controls line (me):** I had asked for a controls guide; I narrowed it: "暂停的时候，那个操作说明也就是一排说明文字就行了" ("on pause, the controls are just one line of text"). Claude measured that one row is 2,201 px wide at 28 px, wider than the screen, so it is two rows. I accepted that and looked at it paused: "看过了，没问题" ("looked; no problem").
- **The sound (me):** "能不能只简化为就是只做一个喝血瓶时的音效，其他都不做了" ("can it be just one sound, drinking the health pack, and none of the others"). Claude wrote the prompt; I generated four takes in ElevenLabs and chose take 3 ("最清脆，最有辨识度", "the crispest, most recognisable"); I used the main prompt line ("我用的是主提示词"). I listened in play: "声音没有问题" ("the sound has no problem").
- **The worktrees:** I asked for the old worktrees to be deleted, and whether their logs had to be kept: "作业要求里面有说要存吗？如果没有说的话，就不存吧" ("does the assignment say to keep them? If not, don't"). It does not, so 8 worktrees (about 5 GB) went, their branches kept. Several committed handoffs now cite logs that no longer exist; TEST-REPORT says so.
- **Human / AI:** decisions, takes, the choice and the looks are mine; the revisions, runs, tools and gates are Claude's.

## 2026-12-20 — My full playtest and the scorpion

*Commit `aedfd87d` (GDD v3 after the playtest).*

- **Attempt (me):** launch to the end of Level 6 on the final build. In my words: every level had no obvious bug; I saw the art in every level, the sound and music, the outline and the hurt flash, the particles, and "动画是流畅的" ("the animation is smooth"); the heal sound was right; I tried a lost heart and a whole-level restart, Restart level and Title; the best times showed correctly.
- **Against the scorpion:** "站在黄圈外，再一步踏进去。它是在我跨过黄圈的时候会醒过来，然后上面的波纹，我觉得算是一个看得懂的预警" ("I stood outside the yellow circle and stepped in; it woke as I crossed, and the ripple above is a warning I can read"); between the circles it kept chasing, outside the blue one it gave up and burrowed; on being knocked into the gap: "我觉得公平，就不用改了" ("I think it's fair; no change needed").
- **What I did:** no revision. The audit's finding stays as it is, by my judgement.
- **Claude's note:** when I said it "stopped burrowing" as I came back, the code says burrowing cannot be stopped; what I saw was either the give-up timer reset before it began, or a buried scorpion waking again. Which, was not recorded.
- **Not done:** the optional muted pass (checklist section C).

## 2026-12-20 — The clean-clone rehearsal, and a lock file in my save folder

*Evidence: `evidence/clean-clone-aedfd87d/`.*

- **What Claude did:** cloned `aedfd87d`, imported, and ran every documented check in order.
- **What happened:** everything passed but RF3: the real save folder had gained an empty `.recovery_mode_lock`. Claude found the cause under a throwaway `HOME`: a failed `--export-release` leaves it in the user folder of the `HOME` it ran under. My save itself was unchanged.
- **What was done:** Claude removed only that empty file, which its own run had made; reran both exports under the scratch `HOME` inside a fresh bracket (RF passed); and changed the README's export commands to set `HOME`.
- **Also:** one of four scorpion-cost runs had a 76.8 ms stall in its control and printed a negative cost and still "PASS". It is reported as not valid in PERFORMANCE.md, not dropped.
- **Learned:** the bracket caught a write no one predicted, from a command no test runs.
- **Human / AI:** all Claude's, at my request ("开始写文档"). I accepted it with the other documents ("接受并提交", `ef6fbf88`).

---

## 2026-12-20 — The two films, in two sub-sessions at once

*Evidence: `youtube/claude-liam-walker-rudy-walkthrough/` (its records committed in `6b34d5f6`) and `youtube/claude-liam-walker-rudy-gdd/`, each with its `README.md`, `FACTCHECK.md` and `_qc/FILM-REVIEW.md`.*

- **What I asked:** the game muted in both films ("影片静音"), and both made at once, each in a sub-session of its own ("能的话就同时开2个子对话，做2个影片", "if you can, open two sub-sessions at once and make the two films").
- **What Claude did:** in each session, a plan I approved there; scripted Movie Maker takes of the real game on an isolated copy with its own `HOME`, with my save's SHA-256 checked before and after; the beat sheet, the narration, the render, the toolkit's checks, and a fact-check of every claim against the repository.
- **What happened:**
  - Film 1 rendered with only a version warning: Remotion 4.0.535 installed, 4.0.550 the latest. The toolkit was not upgraded, so `brutalist.art` stays as the course gave it.
  - Film 2 grew from the 25 beats of its plan to 28, with a third take (`gdd-03`) for the scorpion's knock into the gap. Its fact-check led to 33 changes in the film before the final render.
  - Film 2's final build stopped at Gate T, the type check: it read game art inside the GDD's figures as text. Two beats became cards. For the figure grid, its session offered an exemption in the toolkit or dropping figure 5 (Level 4); I chose the exemption, in that session. The line is only in my local `brutalist.art`; the patch is in the film's folder.
  - Film 2's fact-check also found seven errors in documents already committed, which no test reads: F-11 and the frame-budget row in the GDD still called `TEST-REPORT.md` and `PERFORMANCE.md` future work; the GDD said every enemy has a read-only state, while the goblins and the beetle have only `dead`; it said I beat Voss once, while I beat him in both of my full runs; the TO line above ran Runs 7 and 8 before the level sessions; two files said I had judged the stand-ins good enough to ship, which the GDD keeps pending (R-01); and README's ledger item 12 claimed the clean clone of `a10`, which only the tag allows. The main session corrected them after the films, in the commit that adds this entry.
- **Checked:** I watched both final exports to the end: "看完了，没问题" ("watched it, no problem"), in each film's session. I uploaded both to Google Drive.
- **What it shows (Claude's note, not recorded from me):** a film's fact-check reads the documents as a stranger would, and it caught overclaims that had passed my review of them.
- **Human / AI:** the films, their records and the corrections are Claude's; the muting, running them at once, the toolkit exemption, the approvals, the watching and the upload are mine.

---

## The pitch ledger: what changed, and why

The README's table gives each item's evidence. Each "changed" item, and the one "dropped":

| # | Outcome | What changed, and the entry |
|---|---|---|
| 1 Level 2 | changed | built, with stand-in art; no miller; one waystone and one sword stand (Level 2 entry) |
| 2 Level 3 | changed | built as one level, Giant Wood into the dunes; quicksand does not halve the jump (Revision 9, G2: no change to Rudy); no shepherd girl (Level 3 entry) |
| 3 Level 4 | changed | built; no staff and no climbing, footholds and rope swings instead; no baker's boy (Level 4 entry) |
| 4 Level 5 | changed | built; the avalanche is a snow wall inside the level, because Main's camera does not scroll on its own; no blacksmith (Level 5 entry) |
| 6 Rudy's new moves | changed | the block only, asked by me after Revision 10 had dropped all three; staff and climbing dropped |
| 7 Villagers and golden hearts | **dropped** | the first thing my pitch's cut order removes; the time went to Levels 4–6 instead |
| 8 Levels in order, menus, the card | changed | as promised plus Quit and the pause line; the card shows time and best, not a villager |
| 9 Saving | changed | completion and best time per level; no villagers |
| 11 A Web build | changed | preset, pack and a release attempt; I chose not to download the templates (D2), so no build and no macOS build |

The brief predicted 2 delivered, 5 changed, 5 dropped; it ended 3, 8, 1. Levels 4, 5 and 6, predicted dropped, were built, and Level 6 counts as delivered.

---

## The five Supervisory Capacities

- **PA, Plausibility Auditing.** Level 2's health pack (`87f8af90`, Revision 8). Its tests all passed and its rule matched the GDD: heal below 3 hearts, nothing at 3. In play at full hearts I touched it, nothing happened, and I reported a bug: "我喝不了，没有办法交互". The session's reproduction showed the rule was right and the experience wrong: a player cannot tell "not now" from "broken". The fix, a shake and "Hearts full", changes no rule. A second case: Archer D (Revision 18) passed every test, and only my play showed that its rule, "stomp or cut", could not be met where it stood.
- **PF, Problem Formulation.** The save rules S1–S10 were committed in the brief (`799317c2`) before the first agent run, and the save module came after (`d8074a21`). They fix the path, the format and version field, the order of reading (version first), validation before any change, warn-and-play, and write-then-rename, and they say that a test never touches my real save, in code, in tests and by `HOME`. When my own play put a save in the real folder (Revision 4), the rule was restated, not dropped: the folder must not change.
- **TO, Tool Orchestration.** Eight scoped `claude -p` runs. Runs 1–6 came first, in an order set before the first (brief section 9): the audit, saving in two parts, the menus in two parts, the re-pin, the export, the level contract in two parts. Each began from the last `HANDOFF.md` and its tests, proposed a plan I approved, and passed my gate (result event, diff, import, every test, read in full) before the next. Then one sub-session per level, one at a time (Revision 10, L1), each from the last merge, each probing first and writing its own revision; the main session checked each commit on a clean copy and merged on my word. After Level 6, Runs 7 and 8, the pause line and the sound (Revisions 21 and 22), went through the same gate. Last, the two films, each in a sub-session of its own, at the same time.
- **IJ, Interpretive Judgment.** The audit measured that a scorpion knocks a Rudy standing near the gap into it (`19eab4c1`: starts 3990–4090). No check can say whether that is fair. On 2026-12-20, after playing against it, I judged it fair: "我觉得公平，就不用改了" (`aedfd87d`, GDD S-09). Also mine: that take 3 sounds most like drinking.
- **EI, Executive Integration.** Holding the semester's layers toward one game while scope moved: Levels 2 and 3 first, then 4–6 one at a time; the dunes folded into Level 3 to match the GDD (Revision 14); the shield brought back for ranged enemies (Revision 15); one sound and one pause line instead of a guide; every earlier layer kept and rerun at every gate. The ledger went from a predicted 2/5/5 to 3/8/1.

---

## Open questions and what is not done

- Film 2 rebuilds only with its toolkit patch (`youtube/claude-liam-walker-rudy-gdd/tools/`); the course's toolkit does not carry it.
- Tag `a10`, the clean clone of the tag itself, `SUBMISSION.md` and the ZIP.
- No one but me has played the final build.
- No Web build; Web-only behaviour is unverified.
- The muted pass of my checklist was not done.
