#!/bin/bash
# shots.sh <project dir> <body.gd> <out dir>  - renders pictures, one render at a time on this box
P=$1; B=$2; O=$3; mkdir -p $O; rm -f $O/*
exec 9>/tmp/render.lock; flock 9
sed "s#/tmp/s/#$O/#" $P/tools/tests/shots_base.gd > $P/test.gd; python3 - $P/test.gd <<'Q'
import sys
p=sys.argv[1]; t=open(p).read()
i=t.index('func shot('); j=t.index('func at(')
o=t[i:j].split('save_png("')[1].split('%02d')[0]
t=t[:i]+'''func shot(n):
	RenderingServer.render_loop_enabled = true
	for k in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("'''+o+'''%02d_%s.png" % [i, n]); i += 1
	RenderingServer.render_loop_enabled = false
'''+t[j:]
t=t.replace('func _ready():\n','func _ready():\n\tRenderingServer.render_loop_enabled = false\n',1)
open(p,'w').write(t)
Q
cat $B >> $P/test.gd; printf '\n\tget_tree().quit()\n' >> $P/test.gd
printf '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://test.gd" id="1"]\n[node name="T" type="Node"]\nscript = ExtResource("1")\n' > $P/test.tscn
export HOME=$O/home; mkdir -p $HOME
timeout 1500 xvfb-run -a -s "-screen 0 1280x720x24" godot --path $P --resolution 960x540 res://test.tscn > $O/log.txt 2>&1 &
W=$!
while kill -0 $W 2>/dev/null; do sleep 3
  if grep -A2 "SCRIPT ERROR" $O/log.txt | grep -q "test.gd"; then sleep 2; pkill -f -- "godot --path $P --resolution"; echo "stopped: script error in your body.gd"; fi
done
grep -E 'SCRIPT|ERROR|res://' $O/log.txt | sort | uniq -c | head -20
rm -f $P/test.gd $P/test.tscn $P/test.gd.uid
python3 - $O <<'P'
from PIL import Image
import glob,sys
o=sys.argv[1]; f=sorted(glob.glob(o+'/*.png'))
for k in range(0,len(f),6):
    g=f[k:k+6]; s=Image.new('RGB',(1605,455*(-(-len(g)//2))))
    for i,n in enumerate(g): s.paste(Image.open(n).convert('RGB').resize((800,450),Image.LANCZOS),(i%2*805,i//2*455))
    s.save(f'{o}/sheet{k//6}.jpg',quality=88)
print(len(f),'pictures')
P
