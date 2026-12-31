import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import qbc,shutil
from exe import *;from qdis import dis
src=sys.stdin.read() ; opts=sys.argv[1] if len(sys.argv)>1 else ''
try: e,o=qbc.snippet(src,opts)
except qbc.QBError as x: print(x); sys.exit(1)
d,h,img,rel=load(e);w=struct.unpack_from('<19H',img,10)
print('hdr',' '.join('%04x'%x for x in w))
T={}
if w[0]:
    p=w[0];i=0
    while p+4<=w[13]*16+16:
        a,b=struct.unpack_from('<HH',img,p)
        if a<0x3a: break
        T.setdefault(a,[]).append('%d:L%d'%(i,b));i+=1;p+=4
for p,n,t,o in dis(img,0x3a,len(img),bool(w[18]&0x4000)):
    print('%04x %-16s %-22s %s'%(p,img[p:p+n].hex(),t+(' <'+o.hex()+'>' if o else ''),' '.join(T.get(p,[]))))
    if t=='e.02': break
shutil.rmtree(os.path.dirname(e))
