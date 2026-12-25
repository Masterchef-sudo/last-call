import sys
from PIL import Image,ImageDraw
L=sys.argv[2:]; n=5; W=Image.new('RGB',(n*2*180,(-(-len(L)//n))*200),'white'); d=ImageDraw.Draw(W)
for k,f in enumerate(L):
    for j,a in enumerate('ab'):
        try: i=Image.open(f'r/{f}_{a}.png').convert('RGB').resize((180,180)); W.paste(i,((k%n*2+j)*180,k//n*200))
        except Exception as e: print(f,e)
    d.text((k%n*360+4,k//n*200+182),f,fill='black')
W.save(sys.argv[1])
