"""Compile SRC module(s), link, compare with reference exe. usage: cmpx.py REF.EXE OPTS NAME=src.bas ..."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import qbc,shutil,difflib,tempfile
from exe import *;from qdis import dis
def build(opts,mods,exe,objs=()):
    objs=list(objs)+[n for n,s in mods if s is None]; mods=[m for m in mods if m[1]]
    d=tempfile.mkdtemp(prefix='bld',dir=os.environ.get('QBTMP'))
    for n,src in mods:
        t=open(src,encoding='utf-8').read().replace('\r\n','\n').replace('\n','\r\n').encode('cp437')
        open(os.path.join(d,n+'.BAS'),'wb').write(t)
        o,out=qbc.compile(d,n,opts)
        w=[l for l in out.split('\n') if 'WARNING' in l.upper()]
        if w: print(w)
        for l in w: pass
    for x in objs: qbc.put(d,x+'.OBJ')
    o=qbc.link(d,[n for n,_ in mods]+objs,exe)
    if not os.path.exists(os.path.join(d,exe.lower()+'.exe')): raise qbc.QBError(o)
    return os.path.join(d,exe.lower()+'.exe'),o
def seqs(path,k):
    im=load(path)[2];ms=modules(im);x=ms[k];w=struct.unpack_from('<19H',im,x+10)
    r=[]
    for p,l,t,o in dis(im,x+0x3a,min(len(im),x+(w[0] or w[13]*16+16)),bool(w[18]&0x4000)):
        n=t if t[1]=='.' else re.sub(r'\b[0-9a-f]{4,5}h','@',t if not re.match(r'(j\w+|call) [0-9a-f]+h$',t) else t.split()[0])
        if t[1]=='.' and o and n not in('f.58','f.5d','f.5e','f.5f'): n+=o.hex()
        r.append((n,p-x))
        if t=='e.02': break
    return r
def score(sa,sb):
    na=[x[0] for x in sa];nb=[x[0] for x in sb]
    ops=[o for o in difflib.SequenceMatcher(None,na,nb,autojunk=False).get_opcodes() if o[0]!='equal']
    eq=len(na)-sum(o[2]-o[1] for o in ops)
    return -sum(max(o[2]-o[1],o[4]-o[3]) for o in ops),[ (sa[min(o[1],len(sa)-1)][1],o,na[o[1]:o[2]],nb[o[3]:o[4]]) for o in ops]
if __name__=='__main__':
    ref,opts=sys.argv[1:3];mods=[a.split('=') if '=' in a else (a,None) for a in sys.argv[3:]]
    try: e,o=build(opts if opts!='-' else '',mods,'OUT')
    except qbc.QBError as x: print(str(x)[-3000:]);sys.exit(1)
    A=open(ref,'rb').read();B=open(e,'rb').read()
    shutil.copy(e,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','work','last.exe'))
    print('ref',len(A),'new',len(B),'IDENTICAL' if A==B else 'DIFF')
    if A==B: sys.exit(0)
    ia=load(ref)[2];ib=load(e)[2]
    ma,mb=modules(ia),modules(ib)
    for k,(x,y) in enumerate(zip(ma,mb)):
        wa=struct.unpack_from('<19H',ia,x+10);wb=struct.unpack_from('<19H',ib,y+10)
        if wa!=wb: print('hdr ref',' '.join('%04x'%v for v in wa));print('hdr new',' '.join('%04x'%v for v in wb))
        def seq(img,b,w):
            r=[]
            for p,l,t,o in dis(img,b+0x3a,min(len(img),b+(w[0] or w[13]*16+16)),bool(w[18]&0x4000)):
                r.append((p-b,l,t if t[1]=='.' or not re.match(r'(j\w+|call) [0-9a-f]+h$',t) else t.split()[0],o,img[p:p+l]))
                if t=='e.02' and p-b>0x3a: break
            return r
        sa,sb=seq(ia,x,wa),seq(ib,y,wb)
        f=next((i for i,(u,v) in enumerate(zip(sa,sb)) if u[4]!=v[4]),None)
        if f is None: print('module',k,'code identical up to',min(len(sa),len(sb)),len(sa),len(sb));continue
        print('module',k,'first diff insn',f,'of',len(sa),'ip ref %04x new %04x'%(sa[f][0],sb[f][0]))
        for i in range(max(0,f-6),min(f+14,len(sa),len(sb))):
            print('  %04x %-26s | %04x %-26s %s'%(sa[i][0],sa[i][2],sb[i][0],sb[i][2],'' if sa[i][4]==sb[i][4] else '<<'))
        norm=lambda r:[re.sub(r'\b[0-9a-f]{4,5}h','@',q[2]) if q[2][1]!='.' else q[2] for q in r]
        na,nb=norm(sa),norm(sb)
        sm=difflib.SequenceMatcher(None,na,nb,autojunk=False) if len(na)<30000 else None
        ops=[o for o in sm.get_opcodes() if o[0]!='equal']
        print('normalized: equal insns',sum(b.size for b in sm.get_matching_blocks()),'of',len(na),'hunks',len(ops))
        for tag,i1,i2,j1,j2 in ops[:int(os.environ.get('HUNKS','12'))]:
            print('--',tag,'ref %04x'%sa[min(i1,len(sa)-1)][0],na[i1:i2][:10],'new %04x'%sb[min(j1,len(sb)-1)][0],nb[j1:j2][:10])
    if [m[1] for m in enumerate(ma)]==[m[1] for m in enumerate(mb)]:
        f=[i for i in range(min(len(A),len(B))) if A[i]!=B[i]]
        print('byte diffs',len(f),[hex(v) for v in f[:40]])
