cd /home/claude/game; rm -f /tmp/s/*; G=/home/claude/dl/engine/x/Godot_v4.5.1-stable_linux.x86_64
timeout 1500 xvfb-run -a -s "-screen 0 1280x720x24" $G --path . --resolution 960x540 res://test.tscn > /tmp/sh.log 2>&1; grep -E 'SCRIPT|res://' /tmp/sh.log | head -20
python3 - <<'P'
from PIL import Image
import glob
f=sorted(glob.glob('/tmp/s/*.png'))
for k in range(0,len(f),6):
    g=f[k:k+6]; o=Image.new('RGB',(1605,455*(-(-len(g)//2))))
    for i,n in enumerate(g): o.paste(Image.open(n).convert('RGB').resize((800,450),Image.LANCZOS),(i%2*805,i//2*455))
    o.save(f'/tmp/s/sheet{k//6}.jpg',quality=88)
P
