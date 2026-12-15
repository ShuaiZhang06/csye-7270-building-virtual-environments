Run 5 is finished and the run was clean. Every game test exited 0 with Run 4's counts, and no current log has a forbidden line. Nothing is committed, and `HANDOFF.md` has all the detail. The evidence supports **source-ready, not export-ready**: there are no templates, so there is no `index.html` and nothing ran in a browser.

**What changed:**
- `game/export_presets.cfg`, new;
- `.gitignore`, which gains `build/`;
- `HANDOFF.md`, rewritten;
- outside the repository, the probe in `../scratch-home/run5/`.

No game file or test changed.

**Thread support is settled.** On 4.7.2 the option `variant/thread_support` exists and is off by default. P-B tried three release attempts in the probe:

| `thread_support` | Templates the export asks for |
|---|---|
| `false` | `web_nothreads_debug.zip` and `web_nothreads_release.zip` |
| `true` | `web_debug.zip` and `web_release.zip` |
| key left out | the `nothreads` pair |

The real preset sets it to `false`. `CLAUDE.md`'s "Unconfirmed" item about it can now be updated; I left that to you.

**P-A could not show the defaults.** The command-line export never writes the preset back, so the real file is the plan's proposal as written. Only the three filter keys, `export_path`, `name`, `platform` and `thread_support` are proven. Every other key, including `script_export_mode=2`, is marked unconfirmed in HANDOFF.md. Godot accepted them all without complaint.

**The exports.** Both ran in the plain form, inside the real-folder bracket:
- **Pack:** exit 0, with no `ERROR:` line. The zip holds 173 files: 9,349,707 bytes unpacked, 9,141,466 bytes on disk, SHA-256 `ac5c7928…b9f5`.
- **Release:** non-zero exit. Its only error is the missing `4.7.2.stable/web_nothreads_debug.zip` and `web_nothreads_release.zip`. There was no texture-compression error or other configuration error. `build/web/` is empty. The exact status number wasn't captured, because `$?` was refused.
- **Side effects:** neither export rewrote `export_presets.cfg` (same SHA-256 after each) or wrote anything else in `game/`.
- **Your save:** RF3 shows your save folder unchanged, `99dac845…`.

**F9 passes:**
- The main scene, Level 1 and the dunes ship. The dunes ship because of `export_filter="all_resources"`.
- All 22 scripts ship as `.gdc` files, with the 36 textures, the music and the six sound effects.
- Nothing from `tests/` or `previews/` is in the pack.
- The three `.json` files ship although the game doesn't use them; they total 14,740 bytes and hold nothing sensitive.
- The two `ATTRIBUTION.md` files are not shipped, by your decision.

**Both P4 predictions held.**

**The run from the pack** exited 0, with no forbidden line. Its log has only the usual exit-time leak warning and "resources still in use" line. It doesn't show that the main scene loaded, so HANDOFF.md claims only that the engine started from the pack with no load error.

**Final rerun.** Every test in the plan was rerun, and nothing was skipped:
- every game test passed with Run 4's counts and frame counts;
- the audit's digest is unchanged;
- the scorpion cost is 0.0041 ms per scorpion against a 0.05 ms budget;
- the solution passes 3/3 on each exercise, and the starter fails 2, 1 and 2 on assertions, as designed.

Besides the usual exit-time lines, the logs have only lines the save tests cause on purpose: WR6's `level_9`, the save module's warnings, and `Exponent too high` from RD2.16's `1e999` fixture. All of them have appeared since Run 2a.