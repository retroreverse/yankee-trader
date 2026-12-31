"""compare /E line-number tables of two YT builds: python3 tools/tabcmp.py ix [n]"""
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import struct,difflib
def words(d,ix):
    import cmpx
    h=struct.unpack('<H',d[8:10])[0]*16;b=h
    for _ in range(ix):
        w=struct.unpack('<24H',d[b+0xa:b+0x3a]); b=h+w[13]*16
    return b,struct.unpack('<24H',d[b+0xa:b+0x3a])
def table(p,ix):
    d=open(p,'rb').read();b,w=words(d,ix);o=b+w[0];T=[]
    while o<b+w[2] + 0x100000:
        a,n=struct.unpack_from('<HH',d,o)
        if a==0xffff and 0: break
        T.append((a,n));o+=4
        if len(T)>1 and a<T[-2][0] and False: break
        if o>=len(d) or len(T)>=5000: break
    return b,w,T
if __name__=='__main__':
    ix=int(sys.argv[1])
    for p in('reference/YT.EXE','work/lastyt.exe'):
        b,w,T=table(p,ix);print(hex(b),[hex(x) for x in w]);print(T[:6]);
        for i in range(1,len(T)):
            if T[i][0]<T[i-1][0]-0x9000 : print(i,T[i-3:i+3]);break
