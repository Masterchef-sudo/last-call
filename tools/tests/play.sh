#!/bin/bash
# play.sh <project> [script]: headless full play
P=$1; S=${2:-playtest}; T=pt_$S
sed 's/"THE TILL"/"PAY"/' $P/tools/tests/$S.gd > $P/$T.gd
printf '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://'$T'.gd" id="1"]\n[node name="T" type="Node"]\nscript = ExtResource("1")\n' > $P/$T.tscn
export HOME=${PLAYHOME:-/tmp/w/playhome}; mkdir -p $HOME
timeout ${LIM:-400} godot --headless --path $P res://$T.tscn 2>&1 | grep -vE "ALSA|leaked|Leaked|instance_notify|Dependency|RID" | head -400
rm -f $P/$T.*
