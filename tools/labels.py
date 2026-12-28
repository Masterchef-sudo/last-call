"Own labels instead of real brands on the vodka, the jukebox and the cigar. Writes the picture and the copy inside the .glb. labels.py <folder with Limelight.ttf and Rye.ttf>"
import sys,json,struct,io
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageOps,ImageFilter
F=sys.argv[1]+'/'; A='assets/models/'; U='assets/fonts/Ultra.ttf'; O='assets/fonts/OldStandard-Bold.ttf'
def fit(d,t,font,box,col,track=0):
    "one line, as big as the box allows, in the middle of it"
    x0,y0,x1,y1=box; s=200
    while s>4:
        f=ImageFont.truetype(font,s); b=d.textbbox((0,0),t,font=f)
        if b[2]-b[0]<=x1-x0 and b[3]-b[1]<=y1-y0: break
        s-=1
    d.text(((x0+x1-b[2]-b[0])/2,(y0+y1-b[3]-b[1])/2),t,font=f,fill=col)
def put(name,img):
    p=A+name; ext=name.rsplit('.',1)[1]; buf=io.BytesIO()
    img.save(buf,'PNG') if ext=='png' else img.convert('RGB').save(buf,'JPEG',quality=95)
    data=buf.getvalue(); open(p,'wb').write(data)
    g,i=name.rsplit('.',1)[0].split('_',1); q=A+g+'.glb'; b=open(q,'rb').read(); l=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+l]); raw=b[28+l:]
    im=[x for x in j['images'] if x['name']==i][0]; out=b''
    for k,v in enumerate(j['bufferViews']):
        o=v.get('byteOffset',0); c=data if k==im['bufferView'] else raw[o:o+v['byteLength']]
        out+=b'\0'*(-len(out)%4); v['byteOffset']=len(out); v['byteLength']=len(c); out+=c
    out+=b'\0'*(-len(out)%4); j['buffers'][0]['byteLength']=len(out); t=json.dumps(j,separators=(',',':')).encode(); t+=b' '*(-len(t)%4)
    open(q,'wb').write(b'glTF'+struct.pack('<II',2,28+len(t)+len(out))+struct.pack('<I',len(t))+b'JSON'+t+struct.pack('<I',len(out))+b'BIN\0'+out); print(name,len(data))
# vodka: a plain printed label, dark red and black on old paper, like the handbills in the game
K=4; w,h=(318-98)*K,(772-496)*K
paper=Image.open('assets/tex/plastered_wall_03_Diffuse.jpg').convert('L').resize((w,h)); n=np.asarray(paper,float); n=(n-n.mean())*.35
lab=Image.fromarray(np.clip(np.array([226,212,180])[None,None]+n[...,None],0,255).astype('uint8')); d=ImageDraw.Draw(lab); R=(132,26,20); B=(34,26,20)
d.rectangle((18,18,w-19,h-19),outline=R,width=10); d.rectangle((36,36,w-37,h-37),outline=B,width=3)
fit(d,"VINCE'S",F+'Rye.ttf',(90,70,w-90,220),B)
d.rectangle((36,270,w-37,560),fill=R); fit(d,"CELLAR",U,(75,310,w-75,520),(236,222,190))
fit(d,"VODKA",U,(150,610,w-150,745),B); d.line((120,790,w-120,790),fill=B,width=4)
fit(d,"MADE AT NIGHT, SOLD AT NIGHT",O,(80,815,w-80,870),B); fit(d,"40 %",F+'Rye.ttf',(300,910,w-300,1030),R)
lab=ImageOps.mirror(lab.filter(ImageFilter.GaussianBlur(.8)).resize((w//K,h//K),Image.LANCZOS))
im=Image.open(A+'vodka_Image_0.png').convert('RGBA'); print('alpha on the label',im.getpixel((200,640)),'on the glass',im.getpixel((60,700)))
im.paste(Image.merge('RGBA',(*lab.split(),Image.new('L',lab.size,255))),(98,496)); put('vodka_Image_0.png',im)
# jukebox: the word on the glass
im=Image.open(A+'jukebox_Image_0.png').convert('RGBA'); a=np.asarray(im).copy(); y0,y1,x0,x1=274,326,278,462
a[y0:y1,x0:x1]=a[y0-20,x0-30]; im=Image.fromarray(a); t=Image.new('L',((x1-x0)*4,(y1-y0)*4)); fit(ImageDraw.Draw(t),'LAST CALL',F+'Limelight.ttf',(20,30,t.width-20,t.height-30),255); t=ImageOps.flip(t).resize((x1-x0,y1-y0),Image.LANCZOS)
im.paste(Image.new('RGBA',t.size,(206,160,82,255)),(x0,y0),t); put('jukebox_Image_0.png',im)
# jukebox: the first line of the little plate
im=Image.open(A+'jukebox_Image_6.jpg').convert('RGB'); a=np.asarray(im).copy(); x0,x1,y0,y1=342,451,770,779
a[y0:y1,x0:x1]=a[779:781,x0:x1].mean((0,1)); im=Image.fromarray(a); t=Image.new('L',((x1-x0)*6,(y1-y0)*6)); fit(ImageDraw.Draw(t),'NICKELS ONLY - NO MONEY BACK',O,(4,8,t.width-4,t.height-10),255); t=ImageOps.flip(t).resize((x1-x0,y1-y0),Image.LANCZOS)
im.paste((222,212,196),(x0,y0),t); put('jukebox_Image_6.jpg',im)
# cigar: two gold lines instead of the coat of arms
im=Image.open(A+'cigar_Image_3.png').convert('RGB'); a=np.asarray(im).copy(); r=a[4:116,770:905].astype(int); red=a[60,775]; m=(abs(r-red).sum(2)>40); a[4:116,770:905][m]=red; im=Image.fromarray(a); d=ImageDraw.Draw(im); G=(214,172,74)
for y in (14,20,96,102): d.line((742,y,935,y),fill=G,width=2)
fit(d,'VINCE',F+'Rye.ttf',(785,34,895,82),G); put('cigar_Image_3.png',im)
