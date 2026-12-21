"""Keep the capture copy's save, as the two launches left it, for the film's still S02.

Copies <capture HOME>/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json (the window takes' own
HOME in the scratchpad, never the player's) to capture/progress-after-takes.json, and writes
capture/progress-after-takes.facts.json: its SHA-256, size and modification time, and the times launch 1 and launch 2
began, read from the take logs' "== <take> window HH:MM:SS" lines. Asserts that the file was last written after launch 1
began and before launch 2 began (launch 2's 19.48 s is no new best, so S7 writes nothing), and that it parses as the save
format (version 1, six levels).

    python3 capture/save_facts.py <capture HOME> <launch-1 take log> <launch-2 take log>

Written by Claude Code (Claude Opus 5.5), 2026-12-20.
"""
import datetime, hashlib, json, re, shutil, sys
from pathlib import Path

here = Path(__file__).resolve().parent
home, log1, log2 = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
src = home / "Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json"
real = Path.home() / "Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json"
assert src.resolve() != real.resolve() and "scratchpad" in str(src), src


def start(log, take):
    m = [re.match(rf"^== {take} window (\d\d:\d\d:\d\d)$", l) for l in log.read_text().splitlines()]
    m = [x.group(1) for x in m if x]
    assert len(m) >= 1, (log, take)
    return m[-1]                                  # the last attempt is the take kept


raw = src.read_bytes()
doc = json.loads(raw)
assert doc["version"] == 1 and doc["format"] == "walker-rudy.progress" and len(doc["levels"]) == 6, doc.keys()
mtime = datetime.datetime.fromtimestamp(src.stat().st_mtime)
day = mtime.date().isoformat()
s1, s2 = start(log1, "launch-1"), start(log2, "launch-2")
assert f"{day} {s1}" < mtime.strftime("%Y-%m-%d %H:%M:%S") < f"{day} {s2}", (s1, mtime, s2)
dst = here / "progress-after-takes.json"
shutil.copyfile(src, dst)
facts = {"source": "the window takes' own HOME (scratchpad)/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json",
         "sha256": hashlib.sha256(raw).hexdigest(), "size": len(raw), "mtime": mtime.strftime("%Y-%m-%d %H:%M:%S"),
         "launch_1_start": f"{day} {s1}", "launch_2_start": f"{day} {s2}"}
(here / "progress-after-takes.facts.json").write_text(json.dumps(facts, indent=1) + "\n")
print(json.dumps(facts, indent=1))
