# Generation log: SFX-HEAL (ElevenLabs, 2026-12-20)

One prompt in ElevenLabs' sound effects, four takes, for the one new sound of this assignment: Rudy drinking a health pack (`design/generation-prompts.md`, "Sound effects"). I generated it and chose the take; Claude Code (Claude Opus 5.5) copied the files into this folder, measured them and wrote this log at my request.

- **Tool and model:** ElevenLabs' sound effects. In my words: "还是用的 11 Labs，模型现在是 V3 了" ("still ElevenLabs; the model is now V3"). The files carry no model name, only an encoder tag in a `LIST`/`INFO` chunk (`ISFT` Lavf59.27.100), as in Assignment 2
- **Plan:** the free plan. In my words, on 2026-12-20: "11 Labs 我用的是免费的套餐，我没有充钱" ("on ElevenLabs I used the free plan; I paid nothing"). Its terms are as recorded for Assignment 2's ElevenLabs sounds (`../assignment-2/FRICTIONAL.md:747`), not checked again for this take: I keep the rights for non-commercial use only, and anything I publish with the sound must have "elevenlabs.io" or "11.ai" in its title
- **Seed and other settings:** not recorded. All four takes are exactly 1.000 s, which fits the 1.0 s duration setting the prompt file asks for
- **Time:** the downloads' names carry the Unix time 1797745899350 and 1797745899351 ms, 2026-12-20 05:51:39 UTC (00:51 on 2026-12-20 in my time zone); the files were saved at 00:52
- **Output:** WAV, 48 kHz, 16-bit stereo, 192,078 bytes each
- **Prompt:** the shared block and SFX-HEAL's line from `design/generation-prompts.md`. I used the main line, with the cork pop and the glug, not the fallback (my answer on 2026-12-20: "我用的是主提示词", "I used the main prompt"; Revision 22, R22.5)
- **Files:** the downloads `A_single_short_sound_#1-1797745899350.wav` to `#4-1797745899351.wav`, saved in that order as `generated/raw/SFX-HEAL-01.wav` to `-04.wav`. The originals stay in my Downloads folder

## Takes

Measured by Claude: the peak and its time; when the take rises above and falls below 40 dB under its peak; the correlation of the two channels ("Mono": 1 means they are the same); the loudest 100 ms of the mono mix.

| Take | SHA-256 | Peak | Audible | Mono | Loudest 100 ms | Outcome |
|---|---|---|---|---|---|---|
| SFX-HEAL-01 | `0a5e8d87…44db25` | −8.5 dBFS at 157 ms | 57–714 ms | 0.993 | −16.1 dBFS RMS | not chosen |
| SFX-HEAL-02 | `8e51a4da…d759de5` | −5.8 dBFS at 112 ms | 23–623 ms | 0.998 | −13.1 dBFS RMS | not chosen |
| SFX-HEAL-03 | `e56601a7…fe405390` | −7.1 dBFS at 97 ms | 42–599 ms | 0.998 | −20.0 dBFS RMS | **accepted:** "我觉得它的声音就是喝血瓶的声音最清脆，最有辨识度，很明显" [I think its sound is the crispest drinking-a-potion sound, the most recognisable, very clear] |
| SFX-HEAL-04 | `488cb445…b201fdc5` | −10.3 dBFS at 126 ms | 35–793 ms | 0.991 | −17.9 dBFS RMS | not chosen |

No take has a clipped sample.

## Notes on the accepted take

- **SFX-HEAL-03** is almost the same in both channels (0.998), so mixing it to mono loses nothing.
- It starts with 42 ms below −40 dB of its peak, which the game file will cut so that it plays on the frame Rudy drinks.
- After normalizing its peak to −1 dBFS, as the other six were, its loudest 100 ms would be about −13.9 dBFS RMS (+6.1 dB). That is within the range of the six game files from Assignment 2 (−9.7 to −14.0 dBFS RMS), close to the pickup's −12.6.
- The game file is not made yet. Wiring it in needs a dated revision of the brief first: the health pack plays `SFX-PICKUP` today (`game/content/level_2/health_pack.gd:71`), and `test_level_2` counts that sound at the pack (HP1, HP2 and HP4, read again on 2026-12-20; `test_giant_wood`'s GP1 counts no sound).
