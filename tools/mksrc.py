"""write src/*.BAS (CP437, CRLF) from the solved work files and identifier maps"""
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import names
from ynames import YS,text,MN
def out(n,src):
    os.makedirs('src',exist_ok=True)
    open('src/%s.BAS'%n,'wb').write(src.replace('\r\n','\n').rstrip('\n').replace('\n','\r\n').encode('cp437')+b'\r\n')
for n in ('LOCAL','PORTNAME','YT-INIT','RMT-INIT','YTCONFIG','YTMAINT'):
    S=names.Solver('','reference/%s.EXE'%n,[(n,'work/%s.good.BAS'%n)],[],'work/names/%s.json'%n); out(n,names.apply(S.src[n],S.ren()))
for i,n in enumerate(MN):
    j='work/names/YT.%d.json'%i
    if os.path.exists(j): S=YS(i,'work/YT.%d.BAS'%i,j); out(n,names.apply(S.src[n],S.ren()))
