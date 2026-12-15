Run 6a is finished: I added `tools/make_placeholders.py` as R5.2 says and rewrote `HANDOFF.md`. Nothing is committed, and 6b is not started.

**The self-test.** It passed both times: 25 PASS lines and `self-test: PASS` each run. The full output of the first run is pasted in `HANDOFF.md`, and the second is in `logs/run6a_selftest_2.txt`.
- **Same bytes:** both runs printed the same SHA-256 for all six sample files. Inside each run, two renders in memory, a second run and a second folder also matched.
- **Damaged input and output:**
  - all 10 damaged manifests were rejected at the right row, with nothing written;
  - all 6 damaged outputs were caught.
- **Real images:**
  - a stand-in real image was reported `replaced`, and a rerun of the generator left it unchanged;
  - two of the six damages (one pixel changed, an added `tEXt` chunk) still make a valid real image, so `--check` reports them as `replaced`, on purpose. The check that runs after writing catches them.
- **`game/` unchanged:** 467 files before and after, `.godot/` included, by SHA-256.
- **`--check` on the sample manifest:** exit 0, all six `placeholder`.

**One fix during the run.** I looked at the sample images. On the 1920-wide backdrop, the last label ran past the right edge, so I now keep every label inside the canvas. The SHA-256s above are from after that fix.

**One rule R5.2 doesn't spell out.** A tile's texture width must be a multiple of 32 px, the stripe period, so the stripes repeat without a seam. Level 1's 440 px ground tile would be refused; a level session uses 448 px instead. This is in the handoff's level-session steps.

**Import and `git status`.** The import exited 0 with no `ERROR:` line. `git status --short` shows only `tools/` as new, besides `logs/`, `../scratch-home/` and your `sessions/approval-run6a.txt`. I couldn't rerun `git status` after the final tests because that command needed an approval, so the listing in `HANDOFF.md` is the one from right after the import.

**Final rerun.** Every test exited 0 with Run 5's counts and frame counts, in the same bracket and forms. Your `progress.json` is unchanged by RF1–RF4 (`168 99dac845…389402`). No log has a forbidden line.
- The audit digest is unchanged, `3793a39b…`, and the scorpions cost 0.0043 ms per frame each.
- The solution passes 3/3 on each exercise, and the starter fails 2, 1 and 2, on assertions.
- The only `ERROR:` lines are the usual ones: "N resources still in use at exit", and WR6's deliberate `level_9` line.

**The level sessions' steps.** `HANDOFF.md` now has the section "How a level session uses the contract":
1. add the list entry;
2. write the manifest, starting sizes from Level 1's table;
3. run the script;
4. import;
5. set mipmaps on in every `.import` except backdrops, and import again;
6. commit the manifest, PNGs and `.import` files;
7. run `--check` after your real image arrives.

**Still unverified:**
- whether another machine with different Pillow, FreeType or zlib versions gives the same bytes;
- whether a real image keeps its `.import` file and uid;
- how the placeholders read behind Rudy in the game at game scale.