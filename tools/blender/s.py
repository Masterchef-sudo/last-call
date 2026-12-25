import json,gzip,sys,urllib.request,urllib.parse,os,io
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageDraw
P=json.load(gzip.open('/home/claude/art/slot/paths.json.gz')); DB=json.load(open('db.json')) if os.path.exists('db.json') else {}
def get(u):
    return urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'}),timeout=30).read()
def q(t):
    out=[]
    for lic in('by','cc0'):
        u='https://api.sketchfab.com/v3/search?'+urllib.parse.urlencode(dict(type='models',q=t,downloadable='true',license=lic,count=24,sort_by='-likeCount'))
        for pg in range(3 if lic=='by' else 1):
            try: d=json.loads(get(u))
            except Exception as e: print(t,e); break
            for r in d['results']:
                if r['uid'] in P and r['faceCount']<400000:
                    im=sorted(r['thumbnails']['images'],key=lambda i:abs(i['width']-320))[0]['url']
                    out.append(r['uid']); DB[r['uid']]=[r['name'],r['user']['username'],lic,r['faceCount'],r['likeCount'],im,r['viewerUrl']]
            u=d.get('next')
            if not u: break
    return out
name=sys.argv[1]; terms=sys.argv[2:]; ids=[]
for t in terms:
    for i in q(t):
        if i not in ids: ids.append(i)
json.dump(DB,open('db.json','w')); ids=ids[:42]
def th(i):
    f=f'th/{i}.jpg'
    if not os.path.exists(f):
        try: open(f,'wb').write(get(DB[i][5]))
        except Exception as e: return None
    try: return Image.open(f).convert('RGB').resize((256,150))
    except: return None
with ThreadPoolExecutor(8) as ex: T=list(ex.map(th,ids))
W=Image.new('RGB',(7*260,(-(-len(ids)//7))*170),'white'); D=ImageDraw.Draw(W)
for n,(i,t) in enumerate(zip(ids,T)):
    x,y=n%7*260,n//7*170
    if t: W.paste(t,(x,y))
    D.text((x+2,y+152),f"{n} {DB[i][0][:28]} {DB[i][3]} {DB[i][2]}",fill='black')
W.save(f'{name}.jpg',quality=85); json.dump(ids,open(f'{name}.json','w')); print(name,len(ids))
