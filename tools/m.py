import re
class F:
    def __init__(s,p): s.p=p; s.t=open(p).read()
    def r(s,a,b,n=1):
        c=s.t.count(a); assert c==n,(c,a[:90]); s.t=s.t.replace(a,b); return s
    def fn(s,name,new):
        "replace a whole top level function"
        m=re.search(r'(?m)^(static )?func '+name+r'\(.*?(?=^\S|\Z)',s.t,re.S); assert m,name
        s.t=s.t[:m.start()]+new.rstrip('\n')+('\n\n' if new else '')+s.t[m.end():]; return s
    def w(s): open(s.p,'w').write(s.t)
