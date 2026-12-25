import cv2,numpy as np
rng=np.random.default_rng(3); S=2048
def fur(seed):
    r=np.random.default_rng(seed); out=np.zeros((S,S),np.float32)
    for k,(l,a,w) in enumerate(((13,80,.6),(9,95,.4),(21,88,.5))):
        n=r.normal(0,1,(S,S)).astype(np.float32); K=np.zeros((l*2+1,l*2+1),np.float32); d=np.deg2rad(a); cv2.line(K,(int(l-l*np.cos(d)),int(l-l*np.sin(d))),(int(l+l*np.cos(d)),int(l+l*np.sin(d))),1,1); K/=np.sqrt(K.sum()); out+=cv2.filter2D(n,-1,K)*w
    big=cv2.GaussianBlur(r.normal(0,1,(S//16,S//16)).astype(np.float32),(0,0),4); big=cv2.resize(big/big.std(),(S,S)); return out/out.std(),big
def load(n): return cv2.resize(cv2.imread(f'r/av_Image_{n}.png'),(S,S),interpolation=cv2.INTER_CUBIC).astype(np.float32)/255
for n in(0,3):
    a=load(n); hi=a.max(2); lo=a.min(2); sat=(hi-lo)/(hi+1e-4); f,b=fur(n)
    pink=np.clip((sat-.045)/.07,0,1)[...,None]
    if n==3: # goggles / gold parts stay
        gold=np.clip((sat-.45)/.1,0,1)[...,None]
    v=(hi/.77)[...,None]
    base=np.array([.20,.215,.235],np.float32)*(1+.26*f+.25*b)[...,None]*v**2.2
    skin=a*np.array([.50,.47,.62],np.float32)*(1+.05*f+.08*b)[...,None]
    o=base*(1-pink)+skin*pink
    if n==3: o=o*(1-gold)+a*.55*gold
    cv2.imwrite(f'r/avn_{n}.jpg',np.clip(o*255,0,255).astype('uint8'),[1,92])
a=load(6); h=cv2.cvtColor((np.clip(a,0,1)*255).astype('uint8'),cv2.COLOR_BGR2HSV).astype(np.float32); H,Sa,V=h[...,0]*2,h[...,1]/255,h[...,2]/255
f,b=fur(9); f2=cv2.GaussianBlur(rng.normal(0,1,(S,S)).astype(np.float32),(0,0),2); f2/=f2.std()
red=((H<20)|(H>340))&(Sa>.35); coat=(H>40)&(H<140)&(Sa<.45); tan=(H>=20)&(H<=48)&(Sa>.35)
def m(x): return cv2.GaussianBlur(x.astype(np.float32),(0,0),2)[...,None]
L=V[...,None]/.6
o=a*.55
yy,xx=np.mgrid[0:S,0:S]; hb=(((xx+np.abs((yy%28)-14)*1.0)%8)<4).astype(np.float32); hb=cv2.GaussianBlur(hb,(0,0),.8)
o=o*(1-m(coat))+np.array([.078,.066,.060],np.float32)*(L**1.1)*(.78+.44*hb+.10*f2+.12*b)[...,None]*m(coat)
o=o*(1-m(red))+np.array([.045,.04,.22],np.float32)*(L**1.4)*(1+.10*f2+.12*b)[...,None]*m(red)
o=o*(1-m(tan))+np.array([.10,.13,.17],np.float32)*(L**1.3)*(1+.3*f+.2*b)[...,None]*m(tan)
cv2.imwrite('r/avn_6.jpg',np.clip(o*255,0,255).astype('uint8'),[1,92])
