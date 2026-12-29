#!/bin/bash
# play.sh <project> [test]: plays a test without a picture. Ends with 1 if the test fails, hangs, has a script error or never comes to its end.
# A line "## play: fps=30 lim=900" in the test: 30 pictures for each second of the game, as fast as the computer can, at most 900 real seconds.
P=$1; S=${2:-playtest}; T=pt_$S; L=$(mktemp); F=$P/tools/tests/$S.gd
FPS=${FPS:-$(sed -n 's/^## play:.*fps=\([0-9]*\).*/\1/p' $F | head -1)}
MAX=$(sed -n 's/^## play:.*lim=\([0-9]*\).*/\1/p' $F | head -1)
# every test prints DONE as its last line
NOISE='ALSA|leaked|Leaked|instance_notify|Dependency|RID|material_get|"material" is null|still in use|cleanup \(|resource.cpp|paged_allocator|Pages in use|^$|Godot Engine'
export HOME=${PLAYHOME:-/tmp/w/playhome}; mkdir -p $HOME
cp $F $P/$T.gd
printf '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://'$T'.gd" id="1"]\n[node name="T" type="Node"]\nscript = ExtResource("1")\n' > $P/$T.tscn
if grep -q "^extends SceneTree" $F; then timeout ${LIM:-${MAX:-400}} godot --headless --path $P -s res://$T.gd > $L 2>&1; C=$?
elif timeout 60 godot --headless --path $P --check-only -s res://$T.gd 2>&1 | grep -A1 "Parse Error" > $L; then C=0 # a test with a mistake in it never starts and never ends
else timeout ${LIM:-${MAX:-400}} godot --headless ${FPS:+--fixed-fps $FPS} --path $P res://$T.tscn > $L 2>&1; C=$?; fi
grep -vE "$NOISE" $L | head -${N:-3000}
rm -f $P/$T.*
E=$(grep -cE "^DONE" $L); B=$(grep -cE "SCRIPT ERROR|^FAIL |STUCK|HANG|Parse Error" $L); G=$(grep -c "^PASS " $L); rm -f $L
if [ $C -eq 124 ]; then echo "RESULT $S: TIMEOUT"; exit 1; fi
if [ $B -gt 0 ]; then echo "RESULT $S: FAILED ($B bad lines, $G passed)"; exit 1; fi
if [ $C -gt 1 ]; then echo "RESULT $S: CRASHED (exit code $C)"; exit 1; fi
if [ $E -eq 0 ]; then echo "RESULT $S: FAILED (it stopped before its end)"; exit 1; fi
if [ $G -eq 0 ]; then echo "RESULT $S: FAILED (it judged nothing)"; exit 1; fi
echo "RESULT $S: ok ($G passed)"
