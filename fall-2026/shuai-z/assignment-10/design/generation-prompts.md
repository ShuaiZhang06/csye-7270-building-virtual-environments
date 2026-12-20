# Generation prompts — Assignment 10

Claude Code (Claude Opus 5.5) drafted this file on 2026-12-20 at my request, from Assignment 2's sound prompts and their generation logs (`../assignment-2/design/generation-prompts.md`, "Sound effects"; `../assignment-2/generated/logs/2026-10-03-elevenlabs-SFX-HURT-PORTAL-SLASH-PICKUP.md`) and from the health pack as Revisions 6–8 built it. I generate the sound myself.

## Sound effects

**One new sound only** (my decision, 2026-12-20): `SFX-HEAL`, played when Rudy drinks a health pack. Every other sound planned for Levels 2–6 (the beetle, the crumbling ledges, spores, quicksand, arrows, the block, the avalanche, the shield clank and Voss's four) is not made. The six sounds from Assignment 2 stay as they are.

Today the health pack plays `SFX-PICKUP`, the sound of picking up the sword (`game/content/level_2/health_pack.gd:71`). `SFX-HEAL` replaces it for the health pack only; the sword keeps `SFX-PICKUP`. Wiring it in needs a dated revision of the brief first, because `test_level_2` and `test_giant_wood` count the pickup sound at the pack.

### How to use it

1. **The tool:** ElevenLabs' sound effects on my free plan, as for SFX-STOMP to SFX-PICKUP in Assignment 2. Paste the shared block, then the line for the sound, in one prompt. Set the duration to **1.0 s** and keep the prompt influence high. One prompt gives four takes.
2. **Save every take** as `SFX-HEAL-01.wav` to `SFX-HEAL-04.wav`, in the order the tool lists them, in `generated/raw/` in this folder.
3. **Record, for the log:** the date, the model name if the page shows one, the duration and any other setting, the seed if shown, the exact prompt, which take I choose, and one sentence in my own words on why.
4. **Choosing a take:**
   - no voice, no person swallowing or sighing;
   - no metal: it must not sound like picking up the sword;
   - it says "a heart came back": warm and rising, not a fanfare;
   - the sound starts at once or after a short silence (the silence is cut later), and is clearly over by about 0.9 s.

   It plays once for each health pack, a few times a level at most, so it may be a little richer than the jump or the slash.
5. **Do not trim or convert it by hand.** The run after the revision makes the game file from the chosen take, as Assignment 2's `design/tools/prepare_sfx.py` did: the silence at the start cut, so it plays on the frame Rudy drinks; the tail faded; mono; the peak at −1 dBFS; 16-bit WAV at 48 kHz, like the other six. The cut points are written down.
6. Never add the name of a game, a franchise, a studio or a composer to the prompt.

### Shared block (unchanged from Assignment 2)

```text
A single short sound effect for a cozy 2D fantasy platformer. Soft, warm and rounded rather than harsh or loud. Clean and close, dry with almost no reverb, no music, no voice, no background noise, no other sounds.
```

### The prompt

| ID | Target length | Prompt (after the shared block) |
|---|---|---|
| SFX-HEAL | 0.6–0.9 s | `Drinking a small healing potion from a corked glass flask: a soft cork pop, a short bubbling glug of liquid inside the bottle, then a warm, gently rising three-note chime of soft bells that glows and fades away. Comforting and restoring. No voice, no metal.` |

**If the takes do not work:**
- If a take keeps adding a voice or a person gulping, drop the glug: `A small healing potion: a soft cork pop, then a warm, gently rising three-note chime of soft bells with a faint sparkle, glowing and fading away. Comforting and restoring. No voice, no metal.`
- If a take keeps adding music, add `Only the sound effect.` at the end of the prompt.
