import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from exe import *
def data(path,idx=0):
    d,h,A,rel=load(path);ms=modules(A);w=struct.unpack_from('<19H',A,ms[idx]+10)
    cn0=min(struct.unpack_from('<19H',A,x+10)[11] for x in ms)
    p=w[4]*16+w[1]-2-cn0;r=[];q=p
    while True:
        n,=struct.unpack_from('<H',A,p)
        if n==0 : break
        e=A.index(b'\0',p+2);r.append((n,A[p+2:e].decode('cp437')));p=e+1
    return r,A[p:p+64]
if __name__=='__main__':
    for f in sys.argv[1:]:
        r,t=data(f);print(f,len(r))
        for x in r: print(x)
        print(t.hex())
