"""Compile/link BASIC with the genuine QB 3.0 toolchain under emu2."""
import os,subprocess,shutil,tempfile
H=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TC=os.path.join(H,'toolchain','qb30')
EMU=os.environ.get('EMU2',os.path.abspath(os.path.join(H,'../../../tools/emu2/emu2')))
class QBError(Exception): pass
def run(cwd,args,timeout=300):
    env=dict(os.environ); env['EMU2_DRIVE_C']=cwd
    r=subprocess.run([EMU]+args,cwd=cwd,stdin=subprocess.DEVNULL,capture_output=True,timeout=timeout,env=env)
    return (r.stdout+r.stderr).decode('cp437','replace')
def put(cwd,name):
    shutil.copy(os.path.join(TC,name),os.path.join(cwd,name))
def compile(cwd,mod,opts=''):
    put(cwd,'QB.EXE'); put(cwd,'BRUN30.LIB')
    for n in (mod.lower()+'.obj',mod.upper()+'.OBJ'):
        if os.path.exists(os.path.join(cwd,n)): os.unlink(os.path.join(cwd,n))
    out=run(cwd,['QB.EXE',mod+'.BAS'+opts+';'])
    if '0 Severe' not in out: raise QBError(out)
    return os.path.join(cwd,mod.lower()+'.obj'),out
def link(cwd,mods,exe,lopts=''):
    put(cwd,'LINK.EXE'); put(cwd,'BRUN30.LIB')
    return run(cwd,['LINK.EXE','+'.join(m+'.OBJ' for m in mods)+','+exe+'.EXE,'+exe+'.MAP'+lopts+';'])
def snippet(src,opts='',keep=None):
    """compile a snippet, return linked exe image path in a temp dir"""
    d=keep or tempfile.mkdtemp(prefix='qb',dir=os.environ.get('QBTMP'))
    open(os.path.join(d,'T.BAS'),'wb').write(src.replace('\r\n','\n').replace('\n','\r\n').encode('cp437'))
    compile(d,'T',opts); o=link(d,['T'],'T')
    return os.path.join(d,'t.exe'),o
