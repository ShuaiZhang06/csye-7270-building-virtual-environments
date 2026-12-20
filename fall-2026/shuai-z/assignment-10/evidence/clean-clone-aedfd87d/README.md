# Clean-clone rehearsal at `aedfd87d`, 2026-12-20

Claude Code (Claude Opus 5.5) ran this at my request, before the documents were written, to rehearse the assignment's step 5 on the game source that the films and the tag will show. `TEST-REPORT.md` and `PERFORMANCE.md` cite these files. The final check, on a clean clone of the tag `a10`, is recorded separately when the tag exists.

**What it was.** `git clone` of this repository's branch `shuai-z/assignment-10` into the session's scratch folder, outside the repository, checked out at `aedfd87d9817a3d3cac9e664ab82b2d7e727a691`. Then, in `fall-2026/shuai-z/assignment-10/` of that clone, `rehearsal.sh` ran, in order:
1. `godot --version`; the tracked files (no `.godot/`, no `export_credentials.cfg`); `git status --short`;
2. the import of `game`, `teach/solution` and `teach/starter`, then `git status --short` again;
3. `test_real_folder_before`, then every suite of `CLAUDE.md`'s test list, plain and under the scratch `HOME`, the walk test three times, the teaching projects, the Python tools' checks, both cost scripts, the main scene with `--quit-after 120`, both exports, and `test_real_folder_after` last;
4. a listing of the real save folder before and after, by SHA-256 (`real_before.txt`, `real_after.txt`).

`summary.txt` is its one-line-per-run summary; `logs/` holds every run's whole log. The cost scripts' extra processes (`*_run2.log` to `_run4.log`) were run afterwards in the same clone.

**What failed, and why.** `test_real_folder_after` failed RF3 (`logs/game_test_real_folder_after_60fps.log`): the real folder had a new, empty `.recovery_mode_lock` (`real_after.txt`). The script ran the two exports with the plain `HOME`, and the failed `--export-release` wrote that file into the `user://` folder of the `HOME` it ran under. Claude confirmed it under a throwaway `HOME`: `--export-pack` (exit 0) left none, `--export-release` (exit 1) left one. My save, `progress.json`, was unchanged (`99dac845…389402` before and after). Claude removed only that empty file, which its own run had created, then reran the exports under the scratch `HOME` inside a fresh bracket: `logs-export-rerun/`, where RF1–RF4 pass both times. The README's export commands now set the scratch `HOME`.

**Not a failure.** `summary.txt` counts 3 "FAIL-lines" for `test_save_unwritable`: its PASS lines contain the word "FAILED" ("record FAILED"); it passes 3 of 3.

The absolute paths in these files are the scratch folder's on this machine.
