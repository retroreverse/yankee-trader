#!/usr/bin/env python3
"""Clean rebuild of the Yankee Trader v3.6 DOS executables from QuickBASIC 3.0 source.

  python3 build.py          clean, extract references, compile, link, verify
  python3 build.py clean    only delete generated files

Every EXE is the untouched output of LINK 3.06 on objects produced by QB.EXE 3.00;
nothing is patched after linking.  Source text is never echoed.
"""
import hashlib,os,shutil,subprocess,sys,zipfile
H=os.path.dirname(os.path.abspath(__file__))
ROOT=os.path.abspath(os.path.join(H,'..','..','..'))
ZIP=os.path.join(ROOT,'research','door-trials','classic-doors','yankee-trader','YT36.ZIP')
ZIP_SHA='8c3414059c790f941a5581d45b3d8a977a4a0b1abd074bb8f69da9d843f9379a'
EMU=os.environ.get('EMU2',os.path.join(ROOT,'tools','emu2','emu2'))
SRC,TC,REF,OUT=(os.path.join(H,*p) for p in (('src',),('toolchain','qb30'),('reference',),('build',)))
# EXE: ([(source module, compiler switches)], extra objects shipped with QuickBASIC)
TARGETS={
 'YT.EXE':([('YT','/C:8192/E/X/W'),('YT-SUB','/C:8192/E/X'),('YT-SUB2','/C:8192/E/X')],[]),
 'YTMAINT.EXE':([('YTMAINT','/Q')],['SMALLERR']),
 'YT-INIT.EXE':([('YT-INIT','/Q')],[]),
 'RMT-INIT.EXE':([('RMT-INIT','/Q')],[]),
 'YTCONFIG.EXE':([('YTCONFIG','')],[]),
 'PORTNAME.EXE':([('PORTNAME','/Q')],[]),
 'LOCAL.EXE':([('LOCAL','')],[]),
}
def sha(p):
    with open(p,'rb') as f: return hashlib.sha256(f.read()).hexdigest()
def clean():
    for d in (OUT,REF): shutil.rmtree(d,ignore_errors=True)
def extract():
    os.makedirs(REF)
    with zipfile.ZipFile(ZIP) as z:                      # opened read-only
        names={n.upper():n for n in z.namelist()}
        for t in TARGETS:
            with open(os.path.join(REF,t),'wb') as f: f.write(z.read(names[t]))
def dos(cwd,*args):
    env=dict(os.environ,EMU2_DRIVE_C=cwd)
    r=subprocess.run([EMU,*args],cwd=cwd,env=env,stdin=subprocess.DEVNULL,capture_output=True,timeout=600)
    return (r.stdout+r.stderr).decode('cp437','replace')
def find(d,name):
    for n in os.listdir(d):
        if n.upper()==name: return os.path.join(d,n)
def build(exe,mods,objs):
    d=os.path.join(OUT,exe[:-4]); os.makedirs(d)
    for f in ('QB.EXE','LINK.EXE','BRUN30.LIB',*[o+'.OBJ' for o in objs]): shutil.copy(os.path.join(TC,f),d)
    for m,sw in mods:
        shutil.copy(os.path.join(SRC,m+'.BAS'),d)
        o=dos(d,'QB.EXE',m+'.BAS'+sw+';')
        if '0 Severe' not in o or not find(d,m+'.OBJ'): sys.exit('%s: compilation of %s.BAS failed'%(exe,m))
    o=dos(d,'LINK.EXE','+'.join([m+'.OBJ' for m,_ in mods]+[x+'.OBJ' for x in objs])+','+exe+','+exe[:-4]+'.MAP;')
    p=find(d,exe)
    if not p: sys.exit('%s: link failed\n%s'%(exe,o[-800:]))
    shutil.copy(p,os.path.join(OUT,exe)); return os.path.join(OUT,exe)
def main():
    clean()
    if sys.argv[1:]==['clean']: return 0
    if sha(ZIP)!=ZIP_SHA: sys.exit('unexpected YT36.ZIP')
    extract(); bad=0
    print('%-13s %7s  %-64s  %s'%('EXE','bytes','SHA-256 of rebuilt file','cmp -s'))
    for exe,(mods,objs) in TARGETS.items():
        new=build(exe,mods,objs);ref=os.path.join(REF,exe)
        rc=subprocess.run(['cmp','-s',new,ref]).returncode;h=sha(new);ok=rc==0 and h==sha(ref);bad+=not ok
        print('%-13s %7d  %s  %d %s'%(exe,os.path.getsize(new),h,rc,'IDENTICAL' if ok else 'DIFFERS (reference '+sha(ref)+')'))
    if sha(ZIP)!=ZIP_SHA: sys.exit('YT36.ZIP changed')
    print('%d of %d byte-identical; YT36.ZIP unchanged'%(len(TARGETS)-bad,len(TARGETS)))
    return bad!=0
if __name__=='__main__': sys.exit(main())
