import sys,os,difflib
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from decomp import Module
import ytp,struct_
REF='reference/YT.EXE'
def tabs(ix,p='work/lastyt.exe'):
    c=struct_.getcfg(REF,ix)
    return Module(REF,ix,c).tab,Module(p,ix,c).tab
def diff(ix,p='work/lastyt.exe'):
    a,b=tabs(ix,p);r=[]
    for t,i1,i2,j1,j2 in difflib.SequenceMatcher(None,a,b,False).get_opcodes():
        if t!='equal': r.append((t,i1,i2,j1,j2,a[i1:i2],b[j1:j2],a[i1-1] if i1 else None))
    return len(a),len(b),r
if __name__=='__main__':
    n=int(sys.argv[2]) if sys.argv[2:] else 40
    for ix in map(int,sys.argv[1]):
        la,lb,r=diff(ix);print('module',ix,la,lb,'diffs',len(r))
        for x in r[:n]: print(' ',x[0],x[1],'REF',['%x:%d'%q for q in x[5]][:8],'MINE',['%x:%d'%q for q in x[6]][:8],'after %x:%d'%(x[7] or (0,0)))
