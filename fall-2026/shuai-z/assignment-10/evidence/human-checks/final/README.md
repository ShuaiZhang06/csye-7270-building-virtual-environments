# Human checks on the final build: my notes

Game source: `game/` as at `293869eb` (unchanged at `4636f9de`; `git diff --stat 293869eb HEAD -- game` is empty).
Godot 4.7.2 stable, GL Compatibility, macOS 15.1, Apple M3. Keyboard only.
Played under a fresh `HOME`, `../play-home-final`, so the session starts as a new player's and my real save is untouched.
Godot's output is appended to `play.log` beside this file.

This file is a checklist Claude Code prepared on 2026-12-20. **Everything under "What I saw" is mine, written by me after playing.** Claude does not fill it in. I may write in Chinese; when a document quotes it, Claude gives my words and labels its translation.

Not committed (`logs/` is untracked). `TEST-REPORT.md` and `FRICTIONAL.md` will quote it.

Start (and relaunch, the same command):

```bash
cd /Users/eric/csye7270/course-fork/fall-2026/shuai-z/assignment-10 && HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/play-home-final godot --path game 2>&1 | tee -a logs/human-check-final/play.log
```

Date and time I started:

---

## A. One full session, launch to end (the assignment's "The whole game", "Menu", "Persistence")

1. **The title.** New journey has focus at once; there is no Continue yet. From here on, no mouse.
   - What I saw:
2. **Levels 1 to 6 in order**, Enter on each end card. For each level: finished? how many deaths? anything that looked or felt wrong?
   - Level 1:
   - Level 2:
   - Level 3 (forest, then the desert with the scorpions):
   - Level 4:
   - Level 5:
   - Level 6 (Voss):
3. **The earlier layers, each seen working** (tick what I saw; write what I did not):
   - [ ] generated art and sound (Level 1's art, Rudy, the music, the six Assignment 2 sounds)
   - [ ] the shader and material (the outline; the hearts' tint and Rudy's flash on a hit)
   - [ ] particle effects (slash sparks; run dust)
   - [ ] animation wired to actions (run, jump, slash, block, hurt clips)
   - [ ] the game-AI technique (the scorpions, section B)
   - [ ] the heal sound at a health pack, below 3 hearts
   - Assignment 3's 3D props are absent by design (brief D5); nothing to see.
   - What I saw:
4. **A failure and a recovery**: a hit that knocks the sword away; a fall; and once, the last heart lost, so the level starts over.
   - What I saw:
5. **The pause menu by keyboard**: Esc; the controls line; ↑/↓ and Enter; Resume once, Restart level once, Title once (then Continue from the title).
   - What I saw:
6. **Persistence: quit, relaunch, confirm.** After finishing at least one level: Esc → Quit, by keyboard. Run the same command again. The title should show Continue, and Continue should start the first level with no best time. A later end card should show the saved best.
   - What I saw:
7. A screen reader: optional, not tried unless I write otherwise here.

## B. Play against the scorpion (the assignment's "HUMAN CHECK: play against it")

In Level 3's desert half, past the waystone. **F3** shows each scorpion's yellow 250 px wake circle, blue 450 px lose circle, its pink territory (start x ± 300), its state and Rudy's distance. A fall or a death puts Rudy back at the waystone, so each try can be repeated.

The assignment's list for a character is "stand at the edge of its sight, hide behind cover, reappear while it searches." The scorpion senses distance, not sight, and the desert has no cover, so brief section 1 maps it to items 1–3.

1. **The edge of its reach.** Stand just outside the yellow circle, then step in. Does it wake when I cross it, and is the ripple a readable warning?
   - What I saw:
2. **Between 250 and 450 px while it chases.** Does it keep chasing without flickering between states?
   - What I saw:
3. **Leave, then come back while it burrows** (beyond the blue circle, or out of its territory). What does it do when I come back?
   - What I saw:
4. **The audit's question, Q-10.** By scorpion D, the last before the gap, stand still close to the gap and let it hit me. The audit found its hit can knock me into the gap: a hit and a fall. Fair or unfair? Would I change it?
   - My verdict:
5. **Overall:** is it fun, fair and readable to play against?
   - My verdict:

## C. Optional: one level with the sound off

N mutes the sound effects, M the music. Can I still read every attack before it lands (PX-02)?
- What I saw:

## D. Anything else I noticed

Anything wrong, odd or worth changing. An observation here may lead to a dated revision of the brief (an observation-driven revision).
-

Date and time I finished:

---

## What I reported, 2026-12-20 (my words in chat, pasted here by Claude)

I played and wrote nothing in the sections above; I told Claude Code in chat instead. Claude pasted my words unchanged, then translated them. Two words came out wrong in my speech-to-text: 贺小平 is 喝血瓶 (drinking the health pack), and 调光芯 is 掉光心 (losing every heart); the translation says which it reads.

> 11 Labs 我用的是免费的套餐，我没有充钱。然后我把整个游戏从启动到通关完整的玩了一遍。每一关都没有什么明显的 bug。每一层、每一关都看到了美术效果，然后音效包括背景音乐都是正常的，描边、受激闪烁都是有的，粒子效果也是有的，动画是流畅的。蝎子后面再跟你讲，贺小平的声音也是对的。然后失败后恢复，包括调光芯和整关重来，我也都试过了，都是没问题的。然后重启，然后重开本关，回到 title 也都用过了，没有问题。然后最佳时间显示也都是正常的。然后和蝎子打的时候，我已经在黄圈和蓝圈里面跑来跑去，超出蓝圈，它就过了一段时间，这个蝎子就缩回地下了。在黄圈外蓝圈里的话，这个蝎子就不会缩到地下去的，判定是合理的，然后整个过程也没有什么 bug。

**Translation (Claude's):** "On ElevenLabs I used the free plan; I paid nothing. I played the whole game once, from launch to the end. No level had an obvious bug. In every layer and every level I saw the art; the sound effects, the background music included, were normal; the outline and the hit flash were there; the particle effects were there; the animation was smooth. I'll tell you about the scorpion later. The sound of drinking the health pack was right too. Failure and recovery, including losing every heart and the whole level starting over, I tried too, with no problem. Relaunching [重启], Restart level and going back to the title I also used, with no problem. The best times showed correctly throughout. Against the scorpion, I ran around inside the yellow and blue circles. Past the blue circle, after a while the scorpion went back under the ground. Outside the yellow circle but inside the blue one, it did not go back under. The rule is reasonable, and nothing went wrong the whole time."

**What the files show** (Claude's reading, not my words):
- `play.log` and the terminal: two launches under `../play-home-final`, at 01:53:13 and 01:54:45 on 2026-12-20, both Godot 4.7.2, Compatibility, Apple M3. `F9: vsync off` and `F9: vsync on` once in each. No warning or error line.
- The play save, `../play-home-final/…/Walker Rudy/progress.json` (378 bytes, last written 02:01): version 1, all six levels completed, best times 37.37 s (Level 1), 55.00 s (Level 2), 122.27 s (Level 3), 33.48 s (Level 4), 26.55 s (Level 5), 69.75 s (Level 6). The first launch lasted about 90 s. The files do not show which levels were finished in which launch.

**Section B's three open items, my words in chat later on 2026-12-20:**

> 站在黄圈外，再一步踏进去。它是在我跨过黄圈的时候会醒过来，然后上面的波纹，我觉得算是一个看得懂的预警。然后第二点的话，它钻的时候，我跑回来的话，它就又不钻了。然后第三点，我觉得公平，就不用改了，没问题。

**Translation (Claude's):** "Standing outside the yellow circle, then one step in: it wakes as I cross the yellow circle, and I think the ripple above it counts as a warning I can read. For the second point: when it was burrowing and I ran back, it stopped burrowing. For the third point, I think it is fair, so it does not need changing; no problem."

**Claude's note on item 2**, from the rules, not from my play: BURROWING lasts a fixed 0.4 s and nothing cuts it short (Assignment 9's R8, `scorpion.gd`'s `_decide()`). So what I saw is one of two rules: coming back within 450 px before its give-up time ran out reset that time, so it never began to burrow (R7); or it finished burrowing, was BURIED, and woke again as I came within 250 px (R8, then R2). Which one was not recorded. Either is the rule working.

Section C (sound off) was not reported.
