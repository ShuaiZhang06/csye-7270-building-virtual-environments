# FRICTIONAL — Assignment 9, walker-rudy

What I tried, what I expected, what happened, how I checked it, what I did about it, and what I learned, with my work and Claude's kept apart.

**How this file is written.** Claude Code drafted every entry on 2026-12-11 from our Claude Code conversation, the commit messages and the files they cite, and I check it against what I actually did. Where I recorded no expectation or lesson, the entry says so instead of inventing one. My own words are quoted in Chinese as I wrote them, each followed by Claude's English translation, marked as Claude's. Times are Eastern, from the conversation and the commits. Every entry is retrospective: written on 2026-12-11, after the event.

**Tools.** Claude Opus 5.5 (`claude-opus-5-5`) in Claude Code 2.1.339 (desktop app), and the two `claude -p` sessions it ran for me; Godot 4.7.2, GL Compatibility; macOS 15.1 on an Apple M3.

---

## 2026-12-07 — Choosing the technique and where it lives

*Retrospective, from the conversation and the commits. Commits `d0b12ee0` (the copy) and `3eaded29` (the wrapper and the baseline).*

- **Attempt (me):** I pasted the assignment from Canvas (about 17:14): "以下是assignment9的作业要求，需要我一步步做什么。" (Claude's translation: "Here are Assignment 9's requirements; what do I have to do, step by step?")
- **What Claude did:** split the assignment into steps, each marked as mine or Claude's, and asked whether the technique should be the sand scorpion's state machine, which my Assignment 8 pitch had named as my first candidate.
- **My choices:**
  - the technique, about 17:35: "用沙蝎状态机" (Claude's translation: "use the sand scorpion state machine");
  - where it lives, about 18:03, after Claude found that the earlier checks walk Rudy over most of Level 1 (`checks.gd:336`) and treat every enemy there as a goblin (`:1567`): "新做沙漠段" (Claude's translation: "make a new desert stretch");
  - the stretch's layout and its entry from Level 1's end card, as Claude proposed them, about 18:46: "可以" ("OK").
- **The setup (Claude):** the branch from tag `a8`; `game/` copied from Assignment 7 with `git archive` (197 files, no difference after an import); the wrapper given the assignment's `GODOT_PROJECT`; the 14 earlier test runs as the baseline.
- **What went wrong:** Claude's first baseline loop ran in zsh, which passed "test 60" as one argument, so all 14 runs exited 2 on the usage line without running a test. The same slip happened in Assignment 7. Rerun under bash: every count equals Assignment 7's.
- **Checked:** the baseline logs (every run exit 0, no error line); `diff -rq` of the copy against its source.
- **Expected / learned:** none recorded.
- **Human / AI:** I chose the technique and the place and approved both commits ("提交"). Claude proposed the options, inspected the game, did the setup and ran the baseline.

## 2026-12-10 — The brief: my sections and Claude's

*Retrospective, from the conversation and the commit. Commit `d18faf00`.*

- **Attempt (me):** at about 17:30 I wrote, in Chinese, the parts the assignment reserves for me: the learner (section 2), the learning objectives O1–O3 (section 3), the exercise plan E1–E3 (section 6), my four predicted learner challenges (section 7) and answer 4 in section 9. At about 17:40 I added what the learner can already do, and two lines for E2: which assertion fails on the untouched starter, and which fails when the timer is not reset.
- **Claude's part:** it translated my sections into English, kept my Chinese beside each as the authority, and drafted the rest: the machine, rules R1–R14, the boundaries, the evidence split, the budget (8 scorpions, 0.05 ms each per frame), failure cases F1–F10 and answers 1–3.
- **Expected:** my predictions are section 7: an off-by-one in the emerge time, using only the 250 px radius, adding up two stretches out of range, and a ground probe placed too far back. They are compared with what happened in [teach/REPORT.md](teach/REPORT.md).
- **Checked:** Claude checked the brief's line references against `game/`. Nothing ran.
- **My decision:** "接受并提交" (about 17:41; Claude's translation: "accept and commit"): I accepted every value Claude marked *proposed*.
- **Human / AI:** I wrote my five parts and accepted the rest. Claude translated, drafted and checked.

## 2026-12-10 — Step 1: `CLAUDE.md` from a `claude -p` session

*Retrospective, from the conversation, the session records and the commits. Commits `3768f252` (the draft, unedited) and `0ba4efb0` (the review).*

- **Attempt (me):** I chose a scoped `claude -p` session, as in Assignment 7: "用 claude -p" ("use claude -p").
- **What happened:**
  - The first run failed at once: `authentication_failed`, 1 turn, USD 0, no file changed. I logged in again myself with `claude auth login` and said "已登录，重跑" (Claude's translation: "logged in; run it again").
  - The rerun: success, 38 turns, 122 s, USD 1.54, one Bash command denied (a compound loop; it read the logs with its file tools instead).
- **Checked (Claude):** the result event, the permission denial, a hash snapshot before and after (only `CLAUDE.md` changed), and `git diff` on the rest.
- **My decision on the draft:** "原样提交草稿" ("commit the draft as it is"), as the assignment asks.
- **The review (Claude, in the conversation):** three corrections. The draft said every baseline log ends with a resources-in-use line; ten of fourteen do. Two open items were settled by a probe (F1 is `toggle_debug`'s key and F3 is free; the ray query and a seeded RNG exist on 4.7.2). The brief cited `main.gd:57-63` for the hard-coded level; the lines are 58–64, so the brief gained Revision 2.
- **My decision on the review:** "按三点改并提交" ("make the three changes and commit").
- **Expected / learned:** none recorded.
- **Human / AI:** I chose the session, logged in, and approved the draft and the three corrections. The session wrote the draft; Claude prepared the prompt, checked the run and made the review.

## 2026-12-10 — The plan, from a read-only `claude -p` session

*Retrospective, from the conversation and `sessions/plan-2-review.md`. Commit `1b5f1faf`.*

- **Attempt (me):** "用 claude -p 跑计划" ("run the plan with claude -p"). The prompt is the assignment's Step 2 prompt, word for word, with labelled additions.
- **What happened:** success, 21 turns, about 420 s, USD 1.92, one compound loop denied.
- **A surprise (Claude found it):** the allowlist named only git for Bash, yet the session ran `ls`, `cat`, `grep` and `sed`. In `dontAsk` mode Claude Code let these read-only commands through. A hash snapshot showed no file outside `sessions/` changed.
- **Checked (Claude):** the plan's claims against the code (the scene order, signals connected in code, the kill line, how the cost script loads scenes); all were right.
- **My decision:** "接受并按两处改" ("accept, and apply the two changes"): step 2 split into 2a (Main's level, the empty stretch) and 2b (`go_on`, the end card, the input map), and step 0's probes kept out of `game/`.
- **Noted, not changed:** part of R1 cannot happen in play, because Rudy wakes a buried scorpion before he can reach it.
- **Expected / learned:** none recorded.
- **Human / AI:** the session proposed the plan; Claude checked it; I accepted it with two corrections.

## 2026-12-10 — Steps 0 to 3: probes, pins, the stretch and `go_on`

*Retrospective, from the conversation, `TEST-REPORT.md` and the commits. Commits `8201ad96`, `032df244`, `e007b36e`, `28495071`, `4a6b0770`.*

- **Attempt:** each step after my word: "提交并做第 1 步", "提交并做 2a", "提交并做 2b", "提交并做第 3 步" (Claude's translation: "commit and do step 1 / 2a / 2b / 3").
- **Step 0 (Claude):** six probes in a scratch copy. Two facts differed from what one might assume: a write to a getter-only property is lost without an error, and `monitorable = false` does not hide an `Area2D` from a shape query ([teach/DEBUGGING.md](teach/DEBUGGING.md), A4 and A7).
- **Step 1 (Claude):** two pins before any change, the input map (P1–P4) and Level 1's end-card flow (L1–L5). On a copy changed the way 2b would change the game, they failed on exactly P2–P4, L1 and L2.
- **Step 2a (Claude):** Main runs the level `level_path` names; the greybox stretch; R14. R14's first version hit a SCRIPT ERROR on the mutation and hung until the timeout; it now stops cleanly (A14).
- **Step 2b (Claude):** `go_on`, the end card's line, two input actions, R13. R13's first run failed R13.6 and R13.8: the test held → for three frames, and Rudy walked two ticks in the new scene (x 306.2, not 300). The game was right; the test's input was not (A3).
- **My playtest of 2b** (about 18:28–18:32, three runs, no console errors): "我试玩过了，你让我看的这几点，我都看了，没有发现问题。只不过有一点，就是正常来说，按 Enter 键应该是进入下一关吧。就我认为，一般游戏按 Enter 都是进入下一关，而不是重新玩当前关卡。当然，这个可以放到 Final Project 里面再改。" (Claude's translation: "I played it, and looked at every point you asked me to; I found no problem. Just one thing: normally, Enter should go on to the next level, right? In my view, in most games Enter goes on to the next level rather than replaying the current one. Of course, that can be changed in the Final Project.")
- **Response:** Enter is unchanged in this assignment: it is pinned by an earlier test and the brief kept it. Left for the final project.
- **Step 3 (Claude):** the re-pin of exactly the five checks 2b made fail, in a commit of its own; on the game before 2b they fail on exactly those five.
- **Expected:** the plan predicted which pins 2b would break, and it broke exactly those.
- **Learned:** none recorded.
- **Human / AI:** Claude wrote and ran everything; I played 2b and approved each commit.

## 2026-12-11 — Step 4a: the state machine, and what I saw in play

*Retrospective, from the conversation, `TEST-REPORT.md` and the commit. Commit `847bf5c8`.*

- **Attempt:** "提交并做 4a" (the evening before; "commit and do 4a").
- **What happened (Claude):** the scorpion senses, decides and acts once per physics tick; A–D in the stretch; seven rule tests pass; nine mutations each fail their test.
- **Two faults found on the way:**
  - **In the game.** R14.6 found that, with the goblin's 14 px stomp margin, the hop of a knockback counted as a stomp on the 36 px scorpion. The margin is 4 px for the scorpion, and R4.6 checks the hop (A6).
  - **In Claude's tests.** The first mutation round showed the tests read their expected values from `scorpion.gd`'s constants, so a 23-tick emerge passed. They now hold the brief's numbers (A10, Claude's mistake).
- **My playtest** (about 15:19; I wrote this at about 15:30):
  > 试玩过了，沙面波纹能让人看出"下面埋着东西"，现身来得及当作预警；
  > 追击公平、能逃掉，但是我认为角色也能用剑攻击沙蝎，而不是只能通过踩来攻击沙蝎，你觉得呢？
  > 沙蝎的确都停在坑边了，但是几只沙蝎都重叠在一起了，之后我再跳回去后，这几只沙蝎就一直重叠在一起行动，我觉得这不合理，我认为需要限制每只沙蝎能行动的范围，就是以他的初始位置为原点，在距离原点一定范围内，那只沙蝎会追着主角，超出范围他就掉头了，你觉得呢？
  > 灰盒图形在沙漠段里看起来还行，能看出是在沙漠，能识别出不同对象。

  *Claude's translation:* "I played it. The ripple in the sand shows that something is buried there, and the emerge comes in time to work as a warning. The chase is fair and I can escape it, but I think Rudy should also be able to attack a scorpion with the sword, not only by stomping on it; what do you think? The scorpions did all stop at the gap's edge, but several of them overlapped, and after I jumped back they kept moving together, overlapped. I don't think that is reasonable. I think each scorpion's range should be limited: with its starting position as the origin, within a certain distance of it the scorpion chases Rudy, and beyond that it turns back. What do you think? The greybox shapes look fine in the desert stretch: you can tell it is a desert and recognise the different objects."
- **Claude's answers:** the sword cut was already planned for step 5. For the stacking, no rule kept scorpions apart: they share a speed, and each stops where its front reaches the edge. It proposed that a scorpion wait at the edge of its territory, as at a ledge, instead of turning back, which would need a sixth state.
- **My decision:** "按你的建议做" (about 15:34; "do it the way you suggest").
- **Expected / learned:** none recorded. *Claude's note:* every rule test passed with the scorpions stacked; only playing it showed the problem.
- **Human / AI:** Claude built the machine, its tests and mutations. I played it, found the stacking, proposed limiting each scorpion's range, and chose Claude's version of it.

## 2026-12-11 — The territory, rule R15

*Retrospective, from the conversation, `TEST-REPORT.md` and the commits. Commits `d1639606` (brief Revision 3) and `8dd6508a` (R15).*

- **Attempt:** brief Revision 3 with R15 (start x ± 300, wait at the edge), then the change and its test. I asked for two commits: "分两次提交" ("commit in two").
- **What happened (Claude):** R15 passes 3 of 3; R4.2 moved to a part of its own, since A no longer follows Rudy past x 1000; no assertion changed.
- **Claude's mistakes, caught before the commit:**
  - It rewrote R14.6 expecting it to break, before running it; the committed version passed, so the rewrite was reverted (A17).
  - Its first rerun of two older mutations used the wrong patch level and ran unmutated copies. Those logs were deleted and the runs redone, checked with `diff` (A16).
- **A prediction that was wrong:** F11 predicted that a territory checked before the step would creep past the edge by a step every tick. The mutation showed one step past the edge, then a stop. The prediction stays as written.
- **My replay** of the 4a case (about 15:47): "玩过了，没问题，开始4b" ("played it, no problem; start 4b").
- **Not solved:** B's and C's territories overlap between 2900 and 3200, where both can still reach Rudy and overlap. A separation rule is not added.
- **Expected / learned:** none recorded.
- **Human / AI:** I decided and played it; Claude drafted the revision, wrote the change, the test and the mutations.

## 2026-12-11 — Step 4b: giving up the chase

*Retrospective, from `TEST-REPORT.md` and the commit. Commit `265438bb`.*

- **What happened (Claude):** the 450 px lose radius and a seeded give-up time, 1.0 s + 0–0.5 s, drawn on each entry to CHASING; R6, R7, R8 and R10 pass; R7 gives identical ticks in three fresh processes; nine mutations fail.
- **Three faults, all in Claude's tests, none in the scorpion:**
  - R7.3 expected C to burrow 70 ticks after Rudy first went beyond 450 px, and it burrowed after 91: a jump had brought him back within 450 px for a moment, and C was right to count again. The test now counts from the last unbroken stretch out (A2). This is the "in a row" of my predicted challenge 3, in Claude's own test.
  - R7.3 passed while Rudy ran into D as it surfaced and was hit. Reading the run, not the PASS, showed it (A11).
  - R8.1 placed Rudy where a scorpion that kept chasing would not have moved either, so the mutation it was meant to catch passed (A12).
- **My playtest** (about 16:02): "试玩过了，你让我看的两点看过了，没问题。" ("I played it and looked at the two points you asked me to; no problem.") The two points were that it burrows in place, with its ripple, and that the give-up time feels fair.
- **Expected / learned:** none recorded.
- **Human / AI:** Claude wrote and checked everything; I played it and approved the commit.

## 2026-12-11 — Step 5: the sword

*Retrospective, from `TEST-REPORT.md` and the commit. Commit `ed00bb74`.*

- **Attempt:** "提交并做第 5 步" ("commit and do step 5"). The plan: one `elif` in Rudy's swing, beside the goblin's line.
- **What happened:** the `elif` alone failed R4.7. The swing played, but B was not cut and took Rudy's sword. Rudy's sword box spans 41 to 111 px above his feet and the scorpion's body only 0 to 36, so on the same ground the swing passes over it. The goblin, 118 px tall, never showed this. Claude added a second shape, `CutShape`, for the sword alone (A5).
- **Checked:** R4.7, R8.4 and R9.3 pass; four mutations fail; every earlier test keeps its count.
- **My playtest** (about 16:17): "试玩过了，提交" ("played it; commit").
- **Expected / learned:** none recorded.
- **Human / AI:** Claude found and fixed the height mismatch; I played it.

## 2026-12-11 — Step 6: the debug view

*Retrospective, from `TEST-REPORT.md` and the commit. Commit `5754d322`.*

- **What happened (Claude):** the F3 view, off at start; R12 shows a 900-tick run is identical with it on and off; five mutations fail.
- **Two faults, fixed before the commit:**
  - The first view counted a timed state from 0, `EMERGING 0/24` to `23/24`: my predicted learner challenge 1, the off-by-one, in the tool meant to help with it (A1).
  - The first R12 aborted the view-on run, so the mutation that resets the give-up count stopped at a setup line instead of failing (A13).
- **My look** in play (window started about 17:45): "看过了，提交" ("looked at it; commit").
- **Expected / learned:** none recorded.
- **Human / AI:** Claude built and tested it; I looked at it in play.

## 2026-12-11 — Step 7: the cost

*Retrospective, from `TEST-REPORT.md` and the commit. Commit `cb462ddb`.*

- **What happened (Claude):** the Assignment 6 cost-script method with 8 scorpions all chasing, in three fresh processes: about 0.0043 ms per scorpion per frame, at most 0.0047, against my brief's 0.05.
- **What went wrong first:** the script stopped on a parse error, because `Array.max()` returns a Variant and `:=` cannot infer it (A8).
- **Can it fail?** Scorpions left buried fail the worst-case check; 5000 extra loop steps fail the budget.
- **Expected:** the brief's budget, at most 0.05 ms per scorpion per frame at 8 scorpions (section 4.5). The cost came in under a tenth of it.
- **My decision:** "提交" ("commit"). No human check: nothing a player sees changed.
- **Learned:** none recorded.
- **Human / AI:** Claude wrote and ran the script; I approved.

## 2026-12-11 — `CLAUDE.md` kept current

*Retrospective. Commits `e620d571`, `67437f8d`, and part of `b58aa390`.*

- **Attempt (me):** "先更新 CLAUDE.md" before the teaching projects, "更新 CLAUDE.md" after them, and "许可证和 CLAUDE.md" after the tryout.
- **Why:** the Step 3 prompt tells the agent to read `CLAUDE.md` first, and it still said the scorpion's tests were not written and `teach/` did not exist.
- **Checked (Claude):** every cited file and line printed and compared. One run of bare line numbers after `scorpion.tscn` actually pointed into `scorpion.gd`, and now says so.
- **Human / AI:** I asked for each refresh and approved it; Claude made and checked it. "Ownership" never changed.

## 2026-12-11 — Assignment Step 3: the starter, the solution and the checks

*Retrospective, from `TEST-REPORT.md`, `evidence/step-3-exercises/` and the commit. Commit `a394b269`.*

- **Attempt:** "开始 Step 3" ("start Step 3"), with my exercise plan (brief section 6) as the contract.
- **What happened (Claude):** two standalone projects that differ only in `scorpion.gd` and the project's name; three checks; every check passes 3 of 3 on the solution and fails on the starter on an assertion, never a script error. E2 on the starter fails exactly as my plan says.
- **What went wrong first:** twelve wrong answers written on purpose (m40–m51) all failed, but four of the check messages misled: a RESULT line printed twice, "inf px", "1 ticks", and an E3.3 hint that blamed the wrong cause. Fixed and rerun (A15).
- **My check** (about 19:11–19:12): I ran both projects in a window, in the E1 scene, then "看过了，提交" ("looked; commit").
- **Expected:** each of my four predicted challenges has a matching wrong answer, and each is caught: m42, m45, m44, m48.
- **Learned:** none recorded.
- **Human / AI:** my exercise plan; Claude's projects, checks and wrong answers.

## 2026-12-11 — The tutorial

*Retrospective, from the conversation and the commit. Commit `17c5b42d`.*

- **Attempt (me):** I asked what the tutorial must contain: "详细的说一下TUTORIAL.md要写哪些内容" (about 19:17; "explain in detail what TUTORIAL.md has to contain"). Then I wrote it, in English, and pasted my draft.
- **Claude's review:** two things to fix and nine suggestions. To fix: the clone command would fail, because the branch was not pushed yet; and on a Mac, F5 does not run the scene (⌘B does), and F3 may open Mission Control. Among the suggestions: E2 and E3 give away the fixes for my challenges 3 and 4; the challenge's numbers depend on the seed; the theory is short.
- **My decisions:**
  - "你补格式后存" (about 19:45; "add the formatting and save it"). Claude added Markdown and chose the five link targets, changing no word: 1552 words, compared word for word.
  - "你来帮我改，但是就是别放到正文里面就行了，你自己可以放到备注或者类似的模块里面。" (about 19:50; Claude's translation: "You make the changes, just don't put them in the main text; you can put them in notes or something similar.") Claude added six labelled notes: macOS only, the Mac shortcuts and F3, the solution, opening the E2 scene, the seed-dependent challenge (checked by running it: with Rudy at x 1420, seeds 150, 200 and 850 burrow at x 964–969, before reaching 1000; at x 1320 all four seeds tried stop at 1000 and 1300), and one way to enable the territory.
- **Not changed:** the giveaways in E2 and E3, the theory's length, and the F5 sentence in my text.
- **Expected / learned:** none recorded.
- **Human / AI:** the prose is mine. Claude reviewed it, formatted it, chose the links and wrote the notes.

## 2026-12-11 — The debugging guide, and the push

*Retrospective. Commit `4411fc90`, pushed over SSH.*

- **Attempt:** "起草 DEBUGGING.md" ("draft DEBUGGING.md"), then "提交" and "推送" ("commit", "push").
- **What happened (Claude):** 17 failures that happened, each with its symptom, the output that showed it and the fix; the checks' output for the wrong answers written on purpose; and one new wrong answer, m52 (writing `state` instead of calling `_enter()`), which fails E1 with a misleading hint while 91 error lines above it name the real cause.
- **Claude's mistake, caught before the commit:** its first draft of A4's fix said `defeat()` refuses outside CHASING; the code shows `defeat()` only records the cut, and only CHASING acts on it.
- **The push:** the branch went to GitHub at `4411fc90`, so the tutorial's clone command could work for my walkthrough.
- **Human / AI:** Claude drafted and checked it; I approved it and the push.

## 2026-12-11 — My fresh-clone walkthrough and the tryout

*Retrospective, from the conversation and `TEST-REPORT.md`. Commits `b224093e` and `b1b18c73`.*

- **Attempt (me):** I followed the tutorial exactly from a fresh clone, and a classmate worked E1 from the starter using the tutorial. What I reported (about 20:57):
  > 从全新 clone 照教程走一遍：
  > TUTORIAL.md第 162 行，我走一遍后发现：重跑会覆盖同名日志，而三份 starter 日志已被 Git 跟踪。想保留修改前的失败证据，需要先复制日志。
  > 第 168–173 行，我走一遍后发现：F3 能看状态、距离和计时，但不显示蝎子的世界坐标。
  >
  > 找别人试做：
  > 日期：2026 年 12 月 11 日
  > 练习：E1 — Wake and emerge
  >
  > 卡住的地方：没卡住，E1 的代码说明足够清楚，我按教程填了TODO。
  >
  > 测试打印了什么：命令打印蝎子在第 96 tick 进入 EMERGING，第 120 tick 进入 CHASING，末行是 RESULT PASS: 3 checks, 0 failed。

  *Claude's translation:* "Following the tutorial from a fresh clone: at line 162 I found that rerunning overwrites the log of the same name, and the three starter logs are tracked by Git; to keep the failure evidence from before an edit you have to copy the log first. At lines 168–173 I found that F3 shows the state, the distance and the timing, but not the scorpion's world position. The tryout: 11 December 2026, E1, Wake and emerge. Where they got stuck: they did not; E1's explanation of the code was clear enough, and the TODO was filled in following the tutorial. What the check printed: EMERGING on tick 96, CHASING on tick 120, and the last line RESULT PASS: 3 checks, 0 failed."
- **Checked (Claude):** both breaks, in its own sparse clone made with the tutorial's commands: the first run recreates the committed starter log byte for byte, and every later run writes over it; the F3 view's text has no x. The tick numbers I reported match the solution's log.
- **Response:** "按你的修法改" ("change it the way you proposed"). A note before E1 to copy the starter's logs first, and the F3 view in both projects now shows `x …, front …` and the ray's x. All six exercise logs came out unchanged.
- **Who, and whose words:** "试做的人是我同学；是我的转述。" ("The person who tried it is my classmate; it is my paraphrase.") Then my classmate's own words, as I relayed them: "同学说的原话就是没发现问题，代码清晰，按教程可以一步步完成。" ("My classmate's actual words were: no problems found; the code is clear; following the tutorial, it can be done step by step.")
- **A question I asked:** "既然试做的同学没有发现什么问题，那么我可不可以不修改教程呢？" ("Since my classmate found no problem, may I leave the tutorial unchanged?") Claude quoted the assignment: "Then change the tutorial in response", and the rubric's "a tutorial change made in response". It said leaving it unchanged would be honest but would likely cost part of those points, and that the tryout did show something: E1 spells out every step, so my predicted challenge 1 had no chance to appear.
- **My decision:** "我加一句预测题" ("I'll add a prediction question"). I wrote it in English, and Claude put it into E1 word for word (`teach/TUTORIAL.md:108`): with `>` instead of `>=`, on which tick does CHASING begin? Its answer is 121, which the same wrong comparison printed when run on purpose (m41). Nobody has answered it yet.
- **Expected:** my four predicted challenges. **What happened:** challenge 1 did not appear in the tryout; 2, 3 and 4 were not tried by anyone. Neither break in my walkthrough was among my predictions: both are about the tools around the exercises.
- **Learned:** none recorded in my own words. *Claude's note:* `TEST-REPORT.md` and the report read the tryout this way: a classmate passed E1 by following its steps, so the PASS did not show whether they understood the tick counting.
- **Human / AI:** I did the walkthrough, ran the tryout, relayed my classmate's words, decided on the change and wrote the question. Claude confirmed the breaks, made the fixes and recorded it.

## 2026-12-11 — The licence and the report

*Retrospective. Commits `b58aa390` and `3bbbe32a`.*

- **Attempt:** "许可证和 CLAUDE.md" ("the licence and CLAUDE.md"), then "起草 REPORT.md" ("draft REPORT.md").
- **What happened (Claude):** the MIT licence for `teach/`; the report in three parts, with E1 observed and E2, E3 and the challenge labelled predicted.
- **Claude's mistakes in the report's first draft, caught before the commit:** the step-3 re-pin covered P2–P4 and L1–L2, not only the input map; the 300 px territory was Claude's proposal, which I accepted, not my choice; the sword cut was already planned, not my request; the cut box reaches above the body rather than covering its height.
- **Human / AI:** Claude drafted and checked; I approved.

## 2026-12-11 — The `claude -p` transcripts, redacted

*Written on 2026-12-11, the same evening.*

- **Attempt (me):** "脱敏并放进仓库" (Claude's translation: "redact them and put them in the repository"). The assignment asks for "any claude -p transcript under about 1 MB".
- **What happened (Claude):** it adapted Assignment 7's `tools/redact_transcripts.py` to this folder: the folder's name is read at run time, and the failed first run of Step 1 is named `S1-auth-failed` instead of having a letter cut off its name. All three streams are under 1 MB (13 KB, 343 KB, 447 KB), so each is copied in full into `sessions/transcripts/`: local paths written as `<home>`, `<repo>` and `assignment-9`, session IDs as `S1`, `S1-auth-failed` and `S2`, the start-up event cut to the model, mode, version and built-in tools, rate-limit events dropped.
- **Checked (Claude):** no home path, temporary path, user name, e-mail address, key or token is left in the copies; the only remaining IDs are per-event `uuid`, `hook_id` and tool-use IDs; the hook events have empty output; every line parses as JSON.
- **Human / AI:** I asked; Claude adapted the script, ran it and checked the copies.

## 2026-12-11 — The in-play check, and the F3 view's position text

*Written on 2026-12-11, the same evening.*

- **Attempt (me):** I ran the game several times in a window. What I wrote: "我人工跑了几遍游戏，玩了一会儿没有发现问题，所以那个人工检查我已经完成了。" (Claude's translation: "I ran the game by hand several times and played for a while without finding a problem, so I have done that human check.")
- **Checked (Claude):** the terminal shows `godot --path game` at about 21:38, after the earlier step checks, with no Godot error; nothing the game runs has changed since step 6 (step 7 only added the cost script and its arena to `game/tests/`). I did not say which scenarios I played, so `TEST-REPORT.md` records the check without claiming each scenario.
- **The F3 view's position text,** added after my walkthrough: "F3 坐标文字。我试完之后看过了，没有问题。" (Claude's translation: "The F3 coordinate text: I looked at it after trying it out; no problem.") The terminal shows I opened the starter's gap scene at about 21:12, after the lines were added.
- **Expected / learned:** none recorded.
- **Human / AI:** I played and looked; Claude recorded it.

## 2026-12-11 and 12 — The film

*Written on 2026-12-12, after I watched the film.*

- **Attempt (me):** I asked for the film to be made in a separate Claude Code session, not in the one that built the game and the teaching: "接下来做影片，但是我要你新开一个对话，不要在这个对话里面做。" (Claude's translation: "Next, the film, but I want you to open a new conversation for it, not do it in this one.") When that session asked whether to record the gameplay on my screen now, I answered "现在开始" ("start now").
- **What happened (Claude, in that session):** it built an Explain → Show → Try film with the Brutalist `godot-waikthrough` skill and its `walker` modifier, from the work committed at `98906be9`. The gameplay is real play of the game and of the starter, driven by scripted key presses and labelled on every frame as not a human playtest. Its defect log, [`_qc/DEFECTS.md`](youtube/claude-liam-walker-rudy-scorpion/_qc/DEFECTS.md), has twelve rows. Among them:
  - an independent fact check by a subagent found 13 places where the narration or a card said more than the record. For example, it said Halo 2's AI was built for scalability, where Isla's talk says only that the structure "hopefully" addresses it; it credited the whole territory rule to me, where the stop at the edge and the 300 px were Claude's proposal; it gave me "the tutorial" without saying that seven notes in it are Claude's. Each was reworded to what the record supports ([`FACTCHECK.md`](youtube/claude-liam-walker-rudy-scorpion/FACTCHECK.md)), voiced and rendered again;
  - the skill's frame check refused the first master because one closing card was too empty. The session filled it with something already in the record, my fresh-clone walkthrough and its two fixes, rather than skipping the check;
  - that check wrote its report over the session's own defect log, which was rebuilt from the session record.
- **Checked (Claude, in this session):** the MP4's SHA-256 is `a88de2a11efd054c06948b518adb9aef13b6302f7f170d033dba733fbef2d298`, as the film's README records; it is 716.3 s, 3840 × 2160, H.264, 30 fps, with an AAC track. `game/`, `teach/` and `scripts/` are unchanged from `98906be9`. The MP4 is kept out of git by the film folder's `.gitignore`; the 52 record files come to 6.9 MB, none over 5 MB and none audio or video. The Google Drive link opens without signing in, and its page carries the film's filename.
- **Checked (me):** I watched it: "看完了，没有问题。" (Claude's translation: "I have watched it; no problem.") I uploaded it to Google Drive myself. I did not say point by point what I checked, so the records say watched and accepted.
- **Expected / learned:** none recorded.
- **Human / AI:** Claude made the film, its script, its narration (a local Kokoro voice), its records and its checks; I asked for the separate session, said when to record, watched the film and uploaded it.

## Open questions and what is not done

- **Which scenarios my in-play runs covered** is not recorded.
- **Nobody has answered E1's prediction question,** so whether it brings out the off-by-one is a prediction.
- **E2 and E3 still give away the fixes** for my challenges 3 and 4. A learner following them will probably pass without meeting either mistake; untested.
