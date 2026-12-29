#!/bin/bash
# play.sh <project> [script]: headless full play. Ends with 1 if the test fails, hangs, has a script error or never comes to its end.
P=$1; S=${2:-playtest}; T=pt_$S; L=$(mktemp)
cp $P/tools/tests/$S.gd $P/$T.gd
printf '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://'$T'.gd" id="1"]\n[node name="T" type="Node"]\nscript = ExtResource("1")\n' > $P/$T.tscn
export HOME=${PLAYHOME:-/tmp/w/playhome}; mkdir -p $HOME
timeout ${LIM:-400} godot --headless --path $P res://$T.tscn > $L 2>&1; C=$?
grep -vE "ALSA|leaked|Leaked|instance_notify|Dependency|RID|material_get|\"material\" is null|still in use|cleanup \(|resource.cpp|^$|Godot Engine" $L | head -${N:-400}
rm -f $P/$T.*
B=$(grep -cE "SCRIPT ERROR|FAIL|STUCK|HANG|Parse Error" $L); rm -f $L
if [ $C -eq 124 ]; then echo "RESULT $S: TIMEOUT"; exit 1; fi
if [ $B -gt 0 ]; then echo "RESULT $S: FAILED ($B bad lines)"; exit 1; fi
echo "RESULT $S: ok"
