"""Compile many one-line snippets, separated by lines, print code of each compactly.
Input: each line a snippet ('|' = newline). Shared preamble none."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import qbc,shutil,struct,re
from exe import *;from qdis import dis
from concurrent.futures import ThreadPoolExecutor
opts=sys.argv[1] if len(sys.argv)>1 else ''
def one(l):
    try: e,o=qbc.snippet(l.replace('|','\n')+'\n',opts)
    except qbc.QBError as x:
        t=[q for q in str(x).split('\n') if q.strip()]
        return l+'\n    ERR '+' / '.join(t[:3])
    d,h,img,rel=load(e);w=struct.unpack_from('<19H',img,10)
    n=len(img)
    r=[]
    for p,_,t,o in dis(img,0x3a,min(len(img),w[13]*16+16)):
        if t=='e.02' and p>0x3a: break
        r.append(t+(" <"+o.hex()+">" if o else ""))
    shutil.rmtree(os.path.dirname(e))
    return l+'\n    f=%04x  '%w[18]+' ; '.join(r)
ls=[l for l in sys.stdin.read().split('\n') if l.strip()]
with ThreadPoolExecutor(12) as ex:
    for r in ex.map(one,ls): print(r)
