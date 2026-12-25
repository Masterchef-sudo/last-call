import json,gzip,sys,urllib.request,os
P=json.load(gzip.open('/home/claude/art/slot/paths.json.gz')); DB=json.load(open('db.json'))
for a in sys.argv[1:]:
    l,n,name=a.split(':'); i=json.load(open(l+'.json'))[int(n)]; f=f'glb/{name}.glb'
    if not os.path.exists(f): urllib.request.urlretrieve('https://huggingface.co/datasets/allenai/objaverse/resolve/main/'+P[i],f)
    print(name,DB[i][0],'|',DB[i][1],'|',DB[i][2],'|',DB[i][6],os.path.getsize(f)//1024,'KB')
