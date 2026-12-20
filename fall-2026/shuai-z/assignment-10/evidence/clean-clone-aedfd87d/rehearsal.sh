#!/usr/bin/env bash
# Clean-clone rehearsal of the final game source: a fresh clone of shuai-z/assignment-10, every documented check, the exports, the costs.
# the real HOME, all bracketed by the real-folder pair and a shell snapshot.
set -u
git clone -q --sparse --branch shuai-z/assignment-10 /Users/eric/csye7270/course-fork /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/clone || exit 8
(cd /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/clone && git sparse-checkout set fall-2026/shuai-z/assignment-10) || exit 8
cd /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/clone/fall-2026/shuai-z/assignment-10 || exit 9
S=/private/tmp/claude-501/s/888745002329/scratchpad
OUT=$S/rehearsal/summary.txt; : > "$OUT"
SH=/private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/clone/fall-2026/shuai-z/scratch-home
REAL="$HOME/Library/Application Support/Godot/app_userdata/Walker Rudy"
mkdir -p /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs
echo "clone HEAD $(git rev-parse HEAD)" >> "$OUT"
echo "godot --version: $(godot --version)" >> "$OUT"
echo "files tracked in assignment-10: $(git ls-files . | wc -l | tr -d ' '); .godot tracked: $(git ls-files . | grep -c '/\.godot/'); export_credentials tracked: $(git ls-files . | grep -c export_credentials); largest: $(git ls-files -z . | xargs -0 ls -l | sort -k5 -n | tail -1 | awk '{print $5, $9}')" >> "$OUT"
echo "git status before import:" >> "$OUT"; git status --short >> "$OUT"
for P in game teach/solution teach/starter; do godot --headless --path $P --import > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/import_$(basename $P).log 2>&1; echo "import $P exit $?  ERROR-lines $(grep -c 'ERROR' /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/import_$(basename $P).log)" >> "$OUT"; done
echo "git status after import:" >> "$OUT"; git status --short >> "$OUT"
mkdir -p "$SH"
snap() { (cd "$REAL" && find . -type f ! -path './logs/*' ! -path './shader_cache/*' -exec shasum -a 256 {} + | sort) ; }
snap > $S/rehearsal/real_before.txt
run() { # form project test mode [timeout]
  local form=$1 proj=$2 t=$3 m=$4 to=${5:-}
  if [ "$form" = scratch ]; then HOME=$SH GODOT_PROJECT=$proj scripts/run-test.sh "$t" "$m" $to > /dev/null 2>&1
  else GODOT_PROJECT=$proj scripts/run-test.sh "$t" "$m" $to > /dev/null 2>&1; fi
  local rc=$? base=${t%.*}
  local log="logs/$(basename "$proj")_${base}_${m}$( [ "$m" = realtime ] || echo fps ).log"
  cp "$log" "/private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/$(basename "$log" .log)_$form.log"
  printf '%-8s %-14s %-38s %-8s exit %s  PASS-lines %s  FAIL-lines %s  ERROR:-lines %s  %s\n' "$form" "$proj" "$t" "$m" "$rc" \
    "$(grep -c PASS "$log")" "$(grep -c FAIL "$log")" "$(grep -c 'ERROR:' "$log")" "$(grep -h '^RESULT\|all checks passed\|AUDIT DIGEST\|PASS  budget' "$log" | head -1 | cut -c1-70)" >> "$OUT"
}
run real game test_real_folder_before.tscn 60
run real game test_user_dir_probe.gd 60
run scratch game test_user_dir_probe.gd 60
# F1: every earlier suite under the scratch HOME
for spec in "test_rudy_clips.tscn 60" "test_rudy_states.tscn 60" "test_rudy_edges.tscn 60" "test_rudy_edges.tscn 30" "test_rudy_pin.tscn 60" \
  "checks.tscn 60 300" "invulnerable_tint_checks.tscn 30" "invulnerable_tint_checks.tscn 60" "invulnerable_tint_checks.tscn 144" \
  "test_slash_sparks_config.gd 60" "test_slash_sparks_state.tscn 60" "test_run_dust_config.gd 60" "test_run_dust_config.gd realtime" \
  "test_run_dust_state.tscn 60" "test_input_map_pin.gd 60" "test_level_flow_pin.tscn 60" \
  "test_scorpion_r01_buried.tscn 60" "test_scorpion_r02_wake.tscn 60" "test_scorpion_r03_emerge.tscn 60" "test_scorpion_r04_chase.tscn 60" \
  "test_scorpion_r05_ledge.tscn 60" "test_scorpion_r06_hysteresis.tscn 60" "test_scorpion_r07_give_up.tscn 60" "test_scorpion_r08_burrow.tscn 60" \
  "test_scorpion_r09_defeated.tscn 60" "test_scorpion_r10_reset.tscn 60" "test_scorpion_r11_pause.tscn 60" "test_scorpion_r12_debug.tscn 60" \
  "test_scorpion_r13_go_on.tscn 60" "test_scorpion_r14_flow.tscn 60" "test_scorpion_r15_territory.tscn 60" \
  "audit_scorpion_after_hit.tscn 60 300" "cost_effects.gd 60 300" "cost_scorpions.gd 60 300"; do
  set -- $spec; run scratch game "$@"
done
for e in test_e1_emerge test_e2_give_up test_e3_ledge; do run scratch teach/solution "$e.tscn" 60; run scratch teach/starter "$e.tscn" 60; done
# The save tests: 2a's and 2b's, in both forms
for form in real scratch; do
  for t in test_levels_list test_save_read test_save_newer test_save_write test_save_unwritable test_save_round_trip_write test_save_round_trip_read \
           test_save_game_best test_save_game_pause test_save_game_title test_save_game_unwritable \
           probe_menu_input test_menu_title test_menu_pause test_menu_end_card; do
    run $form game "$t.tscn" 60
  done
done
run scratch game test_level_2.tscn 60
run real game test_level_2.tscn 60
run scratch game test_giant_wood.tscn 60 300
run real game test_giant_wood.tscn 60 300
run scratch game test_level_4.tscn 60 300
run real game test_level_4.tscn 60 300
run scratch game test_level_5.tscn 60 300
run real game test_level_5.tscn 60 300
run scratch game test_level_6.tscn 60 300
run real game test_level_6.tscn 60 300
run scratch game test_pause_controls.tscn 60
run real game test_pause_controls.tscn 60
run scratch game test_rudy_block.tscn 60
run real game test_rudy_block.tscn 60
run scratch game test_level_walk.tscn 60 300
mv /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/game_test_level_walk_60fps_scratch.log /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/game_test_level_walk_60fps_scratch_run1.log
run scratch game test_level_walk.tscn 60 300
run real game test_level_walk.tscn 60 300
python3 -I tools/make_placeholders.py --self-test > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/selftest.txt 2>&1; echo "6a self-test exit $? : $(tail -1 /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/selftest.txt)" >> "$OUT"
python3 -I tools/draw_stand_ins.py --self-test > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_selftest.txt 2>&1; echo "stand-in self-test exit $? : $(tail -1 /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_selftest.txt)" >> "$OUT"
python3 -I tools/draw_stand_ins.py --check level_2 > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check.txt 2>&1; echo "stand-in --check exit $? : $(grep -c " stand-in" /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check.txt) stand-in rows" >> "$OUT"
python3 -I tools/make_placeholders.py --check game/content/level_2/art/placeholders.json > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/placeholder_check.txt 2>&1; echo "placeholder --check exit $?" >> "$OUT"
python3 -I tools/draw_stand_ins.py --check giant_wood > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check_gw.txt 2>&1; echo "stand-in --check giant_wood exit $? : $(grep -c " stand-in" /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check_gw.txt) stand-in rows" >> "$OUT"
python3 -I tools/make_placeholders.py --check game/content/giant_wood/art/placeholders.json > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/placeholder_check_gw.txt 2>&1; echo "placeholder --check giant_wood exit $?" >> "$OUT"
python3 -I tools/draw_stand_ins.py --check level_4 > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check_l4.txt 2>&1; echo "stand-in --check level_4 exit $? : $(grep -c " stand-in" /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check_l4.txt) stand-in rows" >> "$OUT"
python3 -I tools/make_placeholders.py --check game/content/level_4/art/placeholders.json > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/placeholder_check_l4.txt 2>&1; echo "placeholder --check level_4 exit $?" >> "$OUT"
python3 -I tools/draw_stand_ins.py --check level_5 > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check_l5.txt 2>&1; echo "stand-in --check level_5 exit $? : $(grep -c " stand-in" /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check_l5.txt) stand-in rows" >> "$OUT"
python3 -I tools/make_placeholders.py --check game/content/level_5/art/placeholders.json > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/placeholder_check_l5.txt 2>&1; echo "placeholder --check level_5 exit $?" >> "$OUT"
python3 -I tools/draw_stand_ins.py --check level_6 > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check_l6.txt 2>&1; echo "stand-in --check level_6 exit $? : $(grep -c " stand-in" /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/standin_check_l6.txt) stand-in rows" >> "$OUT"
python3 -I tools/make_placeholders.py --check game/content/level_6/art/placeholders.json > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/placeholder_check_l6.txt 2>&1; echo "placeholder --check level_6 exit $?" >> "$OUT"
python3 -I tools/prepare_sfx.py --check > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/prepare_sfx_check.txt 2>&1; echo "prepare_sfx --check exit $? : $(tail -1 /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/prepare_sfx_check.txt)" >> "$OUT"
grep -h "COUNTED" /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/game_test_level_walk_*.log >> "$OUT"
HOME=$SH timeout 120 godot --headless --path game --quit-after 120 > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/quit_after.log 2>&1; echo "main scene --quit-after 120 exit $? ; ERROR lines $(grep -c 'ERROR' /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/quit_after.log); SCRIPT ERROR $(grep -c 'SCRIPT ERROR' /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/quit_after.log)" >> "$OUT"
mkdir -p build/web build/pack
godot --headless --path game --export-pack "Web" ../build/pack/game.zip > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/export_pack.log 2>&1; echo "export-pack exit $? ; zip $(ls -l build/pack/game.zip 2>/dev/null | awk '{print $5}') bytes" >> "$OUT"
unzip -l build/pack/game.zip > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/pack_listing.txt 2>&1; echo "pack entries $(unzip -Z1 build/pack/game.zip | wc -l | tr -d ' '); tests/ $(unzip -Z1 build/pack/game.zip | grep -c '^tests/'); previews/ $(unzip -Z1 build/pack/game.zip | grep -c '^previews/'); .wav-derived sample $(unzip -Z1 build/pack/game.zip | grep -ci 'sfx-.*\.sample'); export_credentials $(unzip -Z1 build/pack/game.zip | grep -c credentials)" >> "$OUT"
godot --headless --path game --export-release "Web" ../build/web/index.html > /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/export_release.log 2>&1; echo "export-release exit $? ; index.html $(ls build/web/index.html 2>/dev/null || echo none); build/web: $(ls build/web | tr '\n' ' ')" >> "$OUT"
for i in 2 3; do HOME=$SH scripts/run-test.sh cost_scorpions.gd 60 300 > /dev/null 2>&1; cp logs/game_cost_scorpions_60fps.log /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/game_cost_scorpions_run$i.log; echo "cost_scorpions run $i: $(grep -h 'PASS  budget\|per scorpion' logs/game_cost_scorpions_60fps.log | head -2 | tr '\n' ' ' | cut -c1-160)" >> "$OUT"; done
for i in 2 3; do HOME=$SH scripts/run-test.sh cost_effects.gd 60 300 > /dev/null 2>&1; cp logs/game_cost_effects_60fps.log /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/game_cost_effects_run$i.log; done
run scratch game test_save_guard.tscn 60
run scratch game test_no_progress_anywhere.tscn 60
run real game test_real_folder_after.tscn 60
snap > $S/rehearsal/real_after.txt
diff -q $S/rehearsal/real_before.txt $S/rehearsal/real_after.txt > /dev/null && echo "real folder (shell): unchanged, $(wc -l < $S/rehearsal/real_after.txt | tr -d ' ') files outside logs/ and shader_cache/" >> "$OUT" || echo "real folder (shell): CHANGED" >> "$OUT"
echo "git status after gate:"  >> "$OUT"; git status --short >> "$OUT"; grep -l "SCRIPT ERROR\|SHADER ERROR\|Failed loading resource\|Parse Error" /private/tmp/claude-501/s/888745002329/scratchpad/rehearsal/logs/*.log >> "$OUT"; echo "forbidden-line files listed above (none if empty)" >> "$OUT"
echo "git status after everything:" >> "$OUT"; git status --short >> "$OUT"
echo DONE >> "$OUT"
