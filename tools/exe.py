"""QuickBASIC 3.0 (BRUN) EXE layout parser."""
import struct,re
class Mod: pass
def load(path):
    d=open(path,'rb').read()
    h=struct.unpack('<14H',d[2:30])
    # last,pages,nrel,hdrpar,min,max,ss,sp,csum,ip,cs,relo,ovl
    hp=h[3]*16; img=d[hp:]
    nrel=h[2]; ro=h[11]
    rel=[struct.unpack_from('<HH',d,ro+4*i) for i in range(nrel)]
    return d,h,img,rel
def modules(img):
    # main at 0; rest: 'bm' + 8-char space padded name, paragraph aligned
    r=[]
    for p in range(0,len(img),16):
        if img[p:p+2]==b'bm' and re.match(rb'[A-Z0-9\-_$ ]{8}',img[p+2:p+11]):
            r.append(p)
    return r
if __name__=='__main__':
    import sys
    for f in sys.argv[1:]:
        d,h,img,rel=load(f)
        print(f,len(d),'hdr',[hex(x) for x in h],'image',hex(len(img)))
        for m in modules(img):
            w=struct.unpack_from('<19H',img,m+10)
            print('  ',hex(m),img[m+2:m+10],' '.join('%04x'%x for x in w))
