"""climb.py EXE OPTS SRC OBJ|- [lo hi]: try inserting an unreferenced alpha label before each line"""
import sys,os,re
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import fast,pads,cmpx,names
from concurrent.futures import ProcessPoolExecutor
exe,opts,src,obj=sys.argv[1:5];opts='' if opts=='-' else opts;objs=[] if obj=='-' else [obj]
L=open(src).read().split('\n');lo,hi=(int(x) for x in (sys.argv[5:7] or (1,len(L))))
P=pads.pads('reference/%s.EXE'%exe);SR=cmpx.seqs('reference/%s.EXE'%exe,0)
def key(b):
    b=[x for x in b if isinstance(x[1],str) or abs(x[1])>12]
    return b
def go(i):
    if i is None: t=L
    else: t=L[:i-1]+['L%04X:'%(0xE000+i)]+L[i-1:]
    if i is not None and (L[i-2].rstrip().endswith('_') or not L[i-1].strip()): return i,None
    try: b=fast.evaluate(exe,opts,'\n'.join(t),objs,0,P)
    except Exception as x: return i,None
    return i,b
def codeok(i):
    t='\n'.join(L if i is None else L[:i-1]+['L%04X:'%(0xE000+i)]+L[i-1:])
    p=os.path.join(os.environ['QBTMP'],'cl%d.BAS'%(i or 0));open(p,'w').write(t)
    e,_=cmpx.build(opts,[(exe,p)],'OUT',objs);return cmpx.score(SR,cmpx.seqs(e,0))[0]==0
if __name__=='__main__':
    b0=go(None)[1];print('base',b0,flush=True)
    R=[]
    with ProcessPoolExecutor(15) as ex:
        for i,b in ex.map(go,range(lo,hi+1)):
            if b is not None and b!=b0: R.append((len(key(b)),i,b))
    R.sort(key=lambda x:(x[0],x[1]))
    for n,i,b in R[:25]: print(n,i,codeok(i),L[i-1].strip()[:50],b)
