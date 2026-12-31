import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from exe import *;from qdis import dis
d,h,img,rel=load(sys.argv[1])
base=int(sys.argv[4],16) if len(sys.argv)>4 else 0
w=struct.unpack_from('<19H',img,base+10)
cn=w[11];cnf=w[4]*16+base;ds=cnf-cn
def s(a):
    if cn<=a and ds+a+4<=len(img):
        l,p=struct.unpack_from('<HH',img,ds+a)
        if p==a+4 and l<300: return repr(img[ds+p:ds+p+l].decode('cp437'))
        return 'flt '+img[ds+a:ds+a+8].hex()
a=int(sys.argv[2],16);b=int(sys.argv[3],16)
import re
for p,n,t,o in dis(img,base+a,base+b,bool(w[18]&0x4000)):
    m=re.findall(r'\b([0-9a-f]{4,5})h',t);x=''
    for q in m:
        v=int(q,16)
        if w[2]<=v<w[1]: x=s(v) or ''
    print('%04x %-18s %s  %s'%(p-base,img[p:p+n].hex(),t,(o.hex() if o else '')+('; '+x if x else '')))
