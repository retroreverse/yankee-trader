"""List pad bytes after odd-length string constants."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from exe import *
def pads(path,idx=0):
    d,h,A,rel=load(path);ms=modules(A);m=ms[idx]
    w=struct.unpack_from('<19H',A,m+10)
    cn0=min(struct.unpack_from('<19H',A,x+10)[11] for x in ms)
    o=w[4]*16+w[11]-cn0;end=min([struct.unpack_from('<19H',A,x+10)[11] for x in ms if struct.unpack_from('<19H',A,x+10)[11]>w[11]]+[w[1]-2])+w[4]*16-cn0;p=o;r=[]
    while p+4<=min(end,len(A)):
        n,q=struct.unpack_from('<HH',A,p)
        if q==w[11]+(p-o)+4 and n<256:
            if n&1: r.append((w[11]+p-o,A[p+4:p+4+n].decode('cp437'),A[p+4+n]))
            p+=4+n+(n&1)
        else: p+=4 if A[p:p+4]!=b'' else 1
    return r
if __name__=='__main__':
    a=pads(sys.argv[1],int(sys.argv[3]) if len(sys.argv)>3 else 0);b=pads(sys.argv[2],int(sys.argv[3]) if len(sys.argv)>3 else 0)
    for x,y in zip(a,b): print('%04x %-30r ref %02x new %02x d=%d %s'%(x[0],x[1][:28],x[2],y[2],(x[2]-y[2]+128)%256-128,'' if x[:2]==y[:2] else 'MISALIGN '+repr(y)))
