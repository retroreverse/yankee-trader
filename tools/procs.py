import sys,os,re,collections;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from exe import *;from qdis import dis
M=__import__('decomp').Module
if __name__=='__main__':
    m=M(sys.argv[1],int(sys.argv[2]));cur=None;c={}
    print('end L %04x'%m.L[-1][0], [hex(x) for x in struct.unpack_from('<19H',m.img,m.base+10)])
    calls=collections.Counter()
    for k,(p,l,t,o) in enumerate(m.L):
        if t=='f.53': cur=p;c=collections.Counter()
        if cur:
            for q in re.findall(r'(\w+ )?(\w+,)?(\[bp\+\w+\])',t): c[(q[0].strip(),q[2])]+=1
        if t.startswith('retf'):
            print('%04x-%04x %s'%(cur or 0,p,t),dict(('%s%s'%a,b) for a,b in sorted(c.items(),key=lambda x:int(x[0][1][4:].rstrip('h]'),16))));cur=None
        if t.startswith('call') and ':' in t: calls[(t,m.L[k-1][2].startswith('e.83'))]+=1
    print(calls)
