"Keep the exe small: normal and roughness maps of props at 512 px, colour stays sharp. Run from the project root, then import."
import json,struct,glob,re,os
KEEP={'me','pub','vince','slot5','roulette','pool'}
SMALL={'arcade1','arcade3','cityhouse','factory','brickhouse','midwest','streetprops','gramophone','poker','car','houses'}
n=0
def setk(t,k,v): return re.sub(r'(?m)^'+re.escape(k)+'=.*$',k+'='+v,t)
for g in glob.glob('assets/models/*.glb'):
    name=os.path.basename(g)[:-4]
    if name in KEEP: continue
    b=open(g,'rb').read(); l=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+l])
    colour=set(); im=j.get('images',[]); tx=j.get('textures',[])
    for m in j.get('materials',[]):
        p=m.get('pbrMetallicRoughness',{}); s=m.get('extensions',{}).get('KHR_materials_pbrSpecularGlossiness',{})
        for q in (p.get('baseColorTexture'),m.get('emissiveTexture'),s.get('diffuseTexture')):
            if q: 
                t=tx[q['index']]; i=t.get('source'); colour.add(im[i].get('name','')if i is not None else '')
    for f in glob.glob(f'assets/models/{name}_*.import'):
        stem=os.path.basename(f)[len(name)+1:-7].rsplit('.',1)[0]
        if len([1 for o in glob.glob('assets/models/*.glb') if os.path.basename(f).startswith(os.path.basename(o)[:-4]+'_') and len(os.path.basename(o)[:-4])>len(name)]): continue
        is_col=any(stem==c or stem.startswith(c+'_') and stem[len(c)+1:].isdigit() for c in colour if c)
        t=o=open(f).read()
        t=setk(t,'compress/mode','2'); t=setk(t,'mipmaps/generate','true')
        if not is_col or name in SMALL: 
            if re.search(r'size_limit=(0|1024|2048)$',t,re.M): t=setk(t,'process/size_limit','512')
        if t!=o: open(f,'w').write(t); n+=1
for f in glob.glob('assets/tex/*_nor_gl.jpg.import')+glob.glob('assets/tex/*_Rough.jpg.import')+glob.glob('assets/tex/*_Diffuse.jpg.import'):
    o=open(f).read(); t=setk(setk(o,'compress/mode','2'),'mipmaps/generate','true')
    if t!=o: open(f,'w').write(t); n+=1
print(n,'changed')
