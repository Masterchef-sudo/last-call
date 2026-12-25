import cv2,numpy as np,math
from PIL import Image,ImageDraw,ImageFont
W,H=620,512; rng=np.random.default_rng(2); D='/home/claude/art/sym3/'
def paper(c):
    yy,xx=np.mgrid[0:H,0:W]; v=1-.16*(((xx/W-.5)*2)**2+((yy/H-.5)*2)**2)/2; n=cv2.GaussianBlur(rng.normal(0,1,(H,W)),(0,0),1.2); return np.array(c,float)[None,None]*v[...,None]+n[...,None]*2
def rays(a,b,n=14,cy=.5,edge=None):
    yy,xx=np.mgrid[0:H*2,0:W*2]; t=np.arctan2(yy-H*2*cy,xx-W); m=(np.sin(t*n)>0).astype(np.float32); m=cv2.resize(m,(W,H),interpolation=cv2.INTER_AREA)[...,None]; o=np.array(a,float)*(1-m)+np.array(b,float)*m
    y,x=np.mgrid[0:H,0:W]; r=np.hypot((x-W/2)/(W/2),(y-H/2)/(H/2)); o*=(1.10-.42*np.clip(r,0,1.3))[...,None]; return o
def frame(a,col,t=11,m=10):
    im=Image.fromarray(np.clip(a,0,255).astype('uint8')); d=ImageDraw.Draw(im); d.rounded_rectangle((m,m,W-m,H-m),26,outline=(24,14,10),width=t+8); d.rounded_rectangle((m+4,m+4,W-m-4,H-m-4),23,outline=col,width=t); return np.array(im).astype(float)
def put(bg,n,h=.86,w=.90,dx=0,dy=0,rot=0,line=11,white=0,sat=1.12,gain=1.0,shadow=.5):
    im=Image.open(D+n+'.png').convert('RGBA'); a=np.array(im); ys,xs=np.where(a[...,3]>20); im=im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
    if rot: im=im.rotate(rot,expand=True,resample=Image.BICUBIC); a=np.array(im); ys,xs=np.where(a[...,3]>20); im=im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
    k=min(H*h/im.height,W*w/im.width); im=im.resize((int(im.width*k),int(im.height*k)),Image.LANCZOS); L=Image.new('RGBA',(W,H)); L.paste(im,((W-im.width)//2+int(dx*W),(H-im.height)//2+int(dy*H))); a=np.array(L).astype(np.float32); al=a[...,3]/255; rgb=a[...,:3]
    rgb=cv2.bilateralFilter(rgb,5,18,3)
    g=rgb.mean(2,keepdims=True); rgb=np.clip((g+(rgb-g)*sat)*gain,0,255)
    el=lambda s:cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(s*2+1,s*2+1)); o=bg
    if shadow:
        sh=cv2.GaussianBlur(cv2.warpAffine(al,np.float32([[1,0,12],[0,1,16]]),(W,H)),(0,0),13); o=o*(1-shadow*sh[...,None])
    if white: m=cv2.GaussianBlur(cv2.dilate(al,el(line+white)),(0,0),1)[...,None]; o=o*(1-m)+np.array([255,246,220.])*m
    m=cv2.GaussianBlur(cv2.dilate(al,el(line)),(0,0),1)[...,None]; o=o*(1-m)+np.array([26,14,12.])*m
    return o*(1-al[...,None])+rgb*al[...,None]
def word(a,t,y,size,col,st=9):
    im=Image.fromarray(np.clip(a,0,255).astype('uint8')); d=ImageDraw.Draw(im); f=ImageFont.truetype('/home/claude/art/f/Ultra.ttf',size); d.text((W/2,H*y),t,font=f,fill=col,anchor='mm',stroke_width=st,stroke_fill=(26,12,10)); return np.array(im).astype(float)
C=(243,232,206); G=(250,190,52)
S=[put(paper(C),'lemon',.84,.86,rot=0),
   put(paper(C),'cherry',.92,.86),
   put(paper(C),'bell',.90,.86,rot=0),
   put(paper(C),'bar',.80,.90,line=8),
   put(frame(rays((255,196,44),(255,226,120)),(150,20,14)),'seven',.86,.80,line=10,white=9,sat=1.2,gain=1.12),
   put(frame(rays((196,18,14),(232,44,28)),G),'rat',.92,.84,dy=.02,line=9,white=9,gain=1.35),
   word(put(frame(rays((22,58,120),(34,84,160)),G),'sun',.74,.70,dy=-.085,line=9,white=0,gain=1.05),'WILD',.845,92,(255,226,130)),
   put(frame(paper((92,176,186)),(240,232,205)),'duck',.78,.74,line=10,gain=1.05),
   put(frame(paper((60,112,74)),(240,232,205)),'watch',.86,.70,line=9,gain=1.25),
   put(frame(rays((88,26,120),(120,44,156)),G),'crown',.72,.78,line=9,white=8,gain=1.15)]
O=Image.new('RGB',(5120,512))
for i,s in enumerate(S): O.paste(Image.fromarray(np.clip(s,0,255).astype('uint8')).resize((512,512),Image.LANCZOS),(i*512,0))
O.save('/home/claude/game/assets/tex/symbols.png')
V=Image.new('RGB',(5*314,2*262),(30,20,15))
for i,s in enumerate(S): V.paste(Image.fromarray(np.clip(s,0,255).astype('uint8')).resize((310,256),Image.LANCZOS),(i%5*314,i//5*262))
V.save('/tmp/s/sy.jpg',quality=92)
