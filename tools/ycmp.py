"""build YT.EXE (3 modules) from work/YT.n.BAS and compare code/line tables with the reference"""
import sys,os,shutil
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import cmpx,qbc
from decomp import Module
REF='reference/YT.EXE'
OPT={'YT':'/C:8192/E/X/W','YT-SUB':'/C:8192/E/X','YT-SUB2':'/C:8192/E/X'}
def build(srcs,extra=(),lopts='',exe='YT'):
    import tempfile
    d=tempfile.mkdtemp(prefix='yt',dir=os.environ.get('QBTMP'))
    for n,p in zip(OPT,srcs):
        t=open(p,encoding='utf-8').read().replace('\r\n','\n').replace('\n','\r\n').encode('cp437')
        open(os.path.join(d,n+'.BAS'),'wb').write(t)
        try: qbc.compile(d,n,OPT[n])
        except qbc.QBError as x: raise qbc.QBError(n+': '+str(x))
    for x in extra: qbc.put(d,x+'.OBJ')
    o=qbc.link(d,list(OPT)+list(extra),exe,lopts)
    e=os.path.join(d,exe.lower()+'.exe')
    if not os.path.exists(e): raise qbc.QBError(o)
    return e,o
if __name__=='__main__':
    n=int(sys.argv[1]) if sys.argv[1:] else 12
    try: e,o=build(['work/YT.%d.BAS'%i for i in range(3)])
    except qbc.QBError as x: print(str(x)[-1500:]);sys.exit()
    shutil.copy(e,'work/lastyt.exe');print(o[-600:]);print(os.path.getsize(e),os.path.getsize(REF))
    for ix in range(3):
        a,b=cmpx.seqs(REF,ix),cmpx.seqs(e,ix);s,h=cmpx.score(a,b);print('module',ix,'score',s,'hunks',len(h),'len',len(a),len(b))
        for x in h[:n]: print('  %04x'%x[0],x[1],x[2][:8],x[3][:8])
