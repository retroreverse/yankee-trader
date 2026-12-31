"""Fast UNSAT-pad estimate: 3 builds instead of one per identifier.  fast.evaluate(exe,opts,srctext,objs,ix)"""
import sys,os,re
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import names,pads,shutil,tempfile
def occ(src):
    r=[]
    for ln in src.split('\n'):
        if re.match(r'\d*\s*(DATA|REM)\b',ln): continue
        for m in re.finditer(r'"[^"]*"|[A-Z][A-Z0-9.]*',ln):
            t=m.group(0)
            if t[0]=='"': r.append(('s',t[1:-1]))
            elif names.TOK.fullmatch(t): r.append(('v',t))
    return r
def solver(exe,opts,src,objs,mod=None):
    d=tempfile.mkdtemp(prefix='fs',dir=os.environ['QBTMP']);p=os.path.join(d,'x.BAS');open(p,'w',encoding='utf-8').write(src)
    return names.Solver(opts,'reference/%s.EXE'%exe,[(exe,p)],objs,os.path.join(d,'x.json')),d
def evaluate(exe,opts,src,objs=(),ix=0,P=None,detail=False):
    P=P or pads.pads('reference/%s.EXE'%exe,ix)
    s,d=solver(exe,opts,src,list(objs))
    try:
        O=occ(src);nf=[b for b in s.bases if not b.startswith('FN')]
        Q=s.pads(ix)
        if [x[:2] for x in P]!=[x[:2] for x in Q]: return None
        Q1=s.pads(ix,{nf[0]:1}); QL=s.pads(ix,{},{b:'Q' for b in nf})
    finally: shutil.rmtree(d,ignore_errors=True)
    bad=[];off=0;pos=0;seen=set();free=[];cur=0
    room_lo=room_hi=0
    for i,(x,y,z,l) in enumerate(zip(P,Q,Q1,QL)):
        # advance through occurrences to this string
        k=pos
        while k<len(O) and O[k]!=('s',x[1]): k+=1
        if k<len(O):
            for q in O[pos:k]:
                if q[0]=='v' and q[1] not in seen:
                    seen.add(q[1])
                    if not q[1].startswith('FN'): room_lo-=5;room_hi+=32
            pos=k+1
        if l[2]!=y[2] and z[2]==y[2]:
            if not(x[2]>=0x80 and re.match('[A-Z0-9.]',chr(x[2]&127))): bad.append((i,'type %02x'%x[2]))
        elif z[2]!=y[2]:
            dd=(x[2]-y[2]-cur)%256
            c=[v for v in (dd,dd-256) if room_lo<=v<=room_hi]
            if c: cur+=min(c,key=abs)
            else: bad.append((i,(dd+128)%256-128));cur+=dd
            room_lo=room_hi=0
        elif x[2]!=y[2]: bad.append((i,'const %02x!=%02x'%(x[2],y[2])))
    return bad
if __name__=='__main__':
    exe,opts,src=sys.argv[1:4];print(evaluate(exe,'' if opts=='-' else opts,open(src).read(),sys.argv[4:]))
