#!/bin/bash
# q.sh <body.gd>: the same body without pictures, fast
P=/home/claude/last-call; T=$P/qtest
sed 's/get_viewport().get_texture().get_image().save_png.*/print("shot ", n); i += 1/' $P/tools/tests/shots_base.gd > $T.gd; cat $1 >> $T.gd; printf '\n\tprint("END")\n\tget_tree().quit()\n' >> $T.gd
printf '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://qtest.gd" id="1"]\n[node name="T" type="Node"]\nscript = ExtResource("1")\n' > $T.tscn
HOME=/tmp/qh timeout ${LIM:-120} godot --headless --path $P res://qtest.tscn 2>&1 | grep -vE "UID|uid|^$|Godot Engine|OpenGL" | head -${N:-60}
rm -f $T.*
