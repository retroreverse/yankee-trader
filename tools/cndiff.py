"""diff constant pools / module data of two multi-module builds"""
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from tabcmp import words
import struct,difflib
def pool(p,ix,nm=3):
    d=open(p,'rb').read();h=struct.unpack('<H',d[8:10])[0]*16
    W=[words(d,i)[1] for i in range(nm)];w=W[ix]
    cn0=min(x[11] for x in W);ends=sorted([x[11] for x in W]+[W[0][1]-2])
    a=w[11];e=min(x for x in ends if x>a);c=h+w[4]*16+a-cn0;R=[];q=c;end=c+e-a
    while q<end:
        n,o=struct.unpack_from('<HH',d,q)
        if o==a+(q-c)+4 and n<256 and q+4+n<=end+1:
            R.append(('$',d[q+4:q+4+n].decode('cp437'),d[q+4+n] if n&1 else None));q+=4+n+(n&1)
        else: R.append(('w',d[q:q+2].hex(),None));q+=2
    return R
def pdata(p,ix,nm=3):
    d=open(p,'rb').read();h=struct.unpack('<H',d[8:10])[0]*16
    W=[words(d,i)[1] for i in range(nm)];cn0=min(x[11] for x in W);w=W[ix]
    return d[h+w[4]*16+w[1]-2-cn0:h+w[5]*16],W
if __name__=='__main__':
    P='reference/YT.EXE','work/lastyt.exe'
    for ix in range(3):
        a,b=[pool(p,ix) for p in P];A=[x[:2] for x in a];B=[x[:2] for x in b]
        print(ix,len(a),len(b))
        for t,i1,i2,j1,j2 in difflib.SequenceMatcher(None,A,B,False).get_opcodes():
            if t!='equal': print(t,i1,i2,j1,j2,'REF',A[i1:i2][:12],'MINE',B[j1:j2][:12],'prev',A[max(0,i1-2):i1])
    for p in P:
        x,W=pdata(p,0);print(len(x),x[:200].hex())
