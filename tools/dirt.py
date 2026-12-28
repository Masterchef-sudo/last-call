"Makes the stain pictures in assets/dirt and the wall and metal textures from CC0 originals (ambientCG, Poly Haven). dirt.py <folder with the originals>"
import sys
import numpy as np
from PIL import Image
S=sys.argv[1]+'/'; O='assets/dirt/'
def L(n,size=None):
    im=Image.open(S+n)
    im=im.convert('L')
    return np.asarray(im.resize(size,Image.LANCZOS) if size else im,float)/255
def edge(h,w,a=.16,seed=3):
    "soft uneven border, so a stain never ends in a straight line"
    y,x=np.mgrid[0:h,0:w]; d=np.minimum(np.minimum(x/w,1-x/w),np.minimum(y/h,1-y/h))
    r=np.random.default_rng(seed); n=np.asarray(Image.fromarray((r.random((9,9))*255).astype('uint8')).resize((w,h),Image.BICUBIC),float)/255
    t=np.clip((d-n*.14)/a,0,1); return t*t*(3-2*t)
def save(n,col,a):
    h,w=a.shape; c=np.zeros((h,w,4),'uint8'); c[...,:3]=np.clip(np.asarray(col,float),0,255); c[...,3]=(np.clip(a,0,1)*255).astype('uint8')
    Image.fromarray(c).save(O+n+'.png'); print(n,(w,h),'mean alpha %.2f'%a.mean())
def rough(n,a,r,metal=0):
    "occlusion, roughness, metal for the same stain"
    h,w=a.shape; c=np.zeros((h,w,3),'uint8'); c[...,0]=255; c[...,1]=np.clip(np.asarray(r)*255,0,255); c[...,2]=int(metal*255); Image.fromarray(c).save(O+n+'_orm.png')
# glass rings: two halves of the same photo, so not every table has the same six
r=np.clip(L('SurfaceImperfections004/SurfaceImperfections004_1K-JPG_Opacity.jpg')*2.2,0,1)
A=r[290:600,180:460]; B=r[720:1000,180:470]; C=r[330:620,560:840]; D=r[720:1000,560:850]
for i,t in enumerate([(A,D),(C,B)]):
    c=np.zeros((512,512))
    for k,(q,x,y) in enumerate(zip(t,(30,215),(40,195))):
        h,w=q.shape; yy=slice(y,min(512,y+h)); xx=slice(x,min(512,x+w)); c[yy,xx]=np.maximum(c[yy,xx],q[:yy.stop-y,:xx.stop-x])
    save('rings%d'%i,(34,20,10),c*.85); rough('rings%d'%i,c,np.full(c.shape,.62))
# drips from the ceiling
for i,n in enumerate(['Leaking001','Leaking003']):
    a=np.clip(L(f'{n}/{n}_1K-PNG_Opacity.png')*1.25,0,1); h,w=a.shape; x=np.arange(w)/w; a=a*np.clip(np.minimum(x,1-x)/.14,0,1)[None]
    save('leak%d'%i,(22,17,11),a*.9)
# old smoke and hands: long soft smears
a=np.clip((L('SurfaceImperfections003/SurfaceImperfections003_1K-JPG_Opacity.jpg')-.10)*3.2,0,1); save('soot',(20,13,8),a*edge(1024,1024,.22)*.8)
# trodden dirt
a=np.clip((L('SurfaceImperfections017/SurfaceImperfections017_1K-JPG_Opacity.jpg')-.16)*2.0,0,1); save('grime',(24,16,10),a*edge(1024,1024,.30,5)*.95); rough('grime',a,np.full(a.shape,.86))
# splashes, dried
a=np.clip((L('SurfaceImperfections013/SurfaceImperfections013_1K-JPG_Opacity.jpg')-.10)*1.8,0,1); save('spill',(30,17,9),a*edge(1024,1024,.25,8)); rough('spill',a,np.full(a.shape,.24))
# finger marks on metal: only the shine changes
a=np.clip((L('Fingerprints008/Fingerprints008_1K-JPG_Opacity.jpg')-.08)*1.7,0,1); save('hands',(60,44,30),a*edge(1024,1024,.25,2)*.55); rough('hands',a,np.full(a.shape,.55),.6)
# walls and metal
T='assets/tex/'
Image.open(S+'painted_concrete_Diffuse.jpg').save(T+'painted_wall_Diffuse.jpg',quality=90)
for n in ('nor_gl','Rough'): Image.open(S+f'painted_concrete_{n}.jpg').convert('RGB' if n!='Rough' else 'L').resize((1024,1024),Image.LANCZOS).save(T+f'painted_wall_{n}.jpg',quality=92)
rg=L('Metal056A/Metal056A_1K-JPG_Roughness.jpg'); f=L('Fingerprints008/Fingerprints008_1K-JPG_Opacity.jpg')
Image.fromarray((np.clip(.40+rg*.42+f*.22,0,1)*255).astype('uint8')).save(T+'old_metal_Rough.jpg',quality=92)
c=np.clip(1-rg*.30-np.clip(f-.12,0,1)*.35,.5,1); Image.fromarray((np.stack([c,c**1.08,c**1.2],-1)*255).astype('uint8')).save(T+'old_metal_Diffuse.jpg',quality=92)
Image.open(S+'Metal056A/Metal056A_1K-JPG_NormalGL.jpg').save(T+'old_metal_nor_gl.jpg',quality=94)
