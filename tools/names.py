"""Solve string-pad bytes by choosing identifier lengths / last characters.
names.py OPTS OUTJSON REF.EXE IDX NAME=work/x.bas[...] [OBJ..]"""
import sys,os,re,json,shutil,itertools
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import cmpx,pads
TOK=re.compile(r'"[^"]*"|\b(?:V[0-9A-F]{4}|A[0-9A-F]{4}|Y[0-9A-F]{4}|Z[0-9A-F]{4}|[PQ][0-9A-F]{6}|L[0-9A-F]{4}|S[0-9A-F]{5,6}|FN[A-Z])\b')
KW={'IF','TO','ON','OR','AS','FN','GO','DO','AND','NOT','MOD','XOR','EQV','IMP','ABS','ASC','ATN','CDBL','CHR','CINT','COS','CSNG','CVD','CVI','CVS','DEF','DIM','END','EOF','ERL','ERR','EXP','FIX','FOR','FRE','GET','HEX','INP','INT','KEY','LEN','LET','LOC','LOF','LOG','MID','NEW','OCT','OFF','OUT','PEN','POS','PUT','REM','RND','RUN','SGN','SIN','SPC','SQR','STR','SUB','TAB','TAN','USR','VAL','CALL','CLS','ELSE','NEXT','STEP','THEN','WEND','LOOP','LINE','OPEN','READ','DATA','LSET','RSET','SWAP','TIME','DATE','NAME','KILL','LIST','POKE','PEEK','BEEP','STOP','WAIT','WIDTH','WHILE','UNTIL','WRITE','PRINT','INPUT','GOSUB','GOTO','ERASE','ERROR','CLOSE','CLEAR','CHAIN','COLOR','FIELD','FILES','LEFT','RIGHT','SPACE','SOUND','SHELL','TIMER','USING','STATIC','SHARED','STRING','COMMON','RESUME','RETURN','RESTORE','SCREEN','LOCATE','RANDOMIZE','INSTR','INKEY','OPTION','BASE','DRAW','PLAY','PSET','PMAP','VIEW','WINDOW','PALETTE','CIRCLE','PAINT','PRESET','REDIM','UCASE','LCASE','COM','SEG','LEN','RESET','CSRLIN','ENVIRON','COMMAND','APPEND','OUTPUT','RANDOM','LPRINT','MKDIR','CHDIR','RMDIR','LPOS','MOTOR','STICK','STRIG','VARPTR','VARSEG','SADD','ERDEV','IOCTL','EXIT','CASE','SELECT','TRON','TROFF','EXTERNAL','INTERNAL','SYSTEM','DEFINT','DEFSNG','DEFDBL','DEFSTR','MKI','MKS','MKD','LOCK','LINES','NOT','BLOAD','BSAVE','ABSOLUTE'}
def toks(src):
    """ordered list of ('s',text)/( 'v',name) first occurrences with position"""
    r=[];seen=set()
    for ln in src.split('\n'):
        if re.match(r'\d*\s*(DATA|REM)\b',ln): continue
        for m in re.finditer(r'"[^"]*"|[A-Z][A-Z0-9.]*',ln):
            t=m.group(0);k=('s',t[1:-1]) if t[0]=='"' else ('v',t)
            if k in seen: continue
            seen.add(k);r.append(k)
    return r
def apply(src,ren):
    out=[]
    for ln in src.split('\n'):
        if re.match(r'\d*\s*(DATA|REM)\b',ln): out.append(ln);continue
        out.append(TOK.sub(lambda m: m.group(0) if m.group(0)[0]=='"' else ren.get(m.group(0),m.group(0)),ln))
    r=[]
    for l in '\n'.join(out).replace(' _\n       ','').split('\n'):
        while len(l)>235:
            k=l.rfind(',',0,200)+1
            if k<20:
                k=200
                while l[k]!=' ' or l[:k].count('"')%2: k-=1
            r.append(l[:k]+' _'); l='       '+l[k:]
        r.append(l)
    return '\n'.join(r)
AL='ABCDEFGHIJKLMNOPQRSTUVWXYZ'
def mk(base,L,last,used):
    core=base if not base.startswith('FN') else base
    if base.startswith('FN'): return base
    if L>=len(core)+1:
        n=core+'X'*(L-len(core)-1)+(last or 'X')
        if n not in used: return n
    pool=[AL+''.join(map(str,range(10)))]
    for tup in itertools.product(AL,*[pool[0]]*max(0,min(L,4)-1)):
        n=''.join(tup); n=n+'X'*(L-len(n))
        if last: n=n[:-1]+last
        if n in used or n in KW or n.startswith('FN') or not n[0].isalpha(): continue
        return n
    raise Exception('no name %d %s'%(L,last))
class Solver:
    def __init__(s,opts,ref,mods,objs,js,ixs=None):
        s.opts,s.ref,s.mods,s.objs,s.js=opts,ref,mods,objs,js
        s.src={n:open(p,encoding='utf-8').read() for n,p in mods}
        s.st=json.load(open(js)) if os.path.exists(js) else {}
        s.st.setdefault('len',{});s.st.setdefault('last',{})
        bases=[]
        for n,_ in mods:
            for k,t in toks(s.src[n]):
                if k=='v' and TOK.fullmatch(t) and t not in bases: bases.append(t)
        s.bases=bases
    def ren(s):
        used=set();r={}
        for b in sorted(s.bases,key=lambda b:s.st['len'].get(b,6)):
            n=mk(b,s.st['len'].get(b,6),s.st['last'].get(b),used);used.add(n);r[b]=n
        return r
    def build(s):
        r=s.ren();d=os.environ['QBTMP'];ms=[]
        for n,_ in s.mods:
            p=os.path.join(d,'ns_%s_%d.BAS'%(n,os.getpid()));open(p,'w',encoding='utf-8').write(apply(s.src[n],r));ms.append((n,p))
        op=s.opts if isinstance(s.opts,dict) else s.opts
        e,o=cmpx.build(op,ms,'OUT',s.objs)
        return e
    def pads(s,ix,dl={},last={}):
        sv=s.st['len'],s.st['last']
        L=dict(sv[0])
        for k,v in dl.items(): L[k]=L.get(k,6)+v
        s.st={'len':L,'last':{**sv[1],**last}}
        try:
            e=s.build(); r=pads.pads(e,ix)
            shutil.rmtree(os.path.dirname(e),ignore_errors=True)
        finally: s.st={'len':sv[0],'last':sv[1]}
        return r
    def solve(s,ix=0):
        from concurrent.futures import ProcessPoolExecutor
        import multiprocessing as mp
        P=pads.pads(s.ref,ix)
        with ProcessPoolExecutor(14,mp_context=mp.get_context('fork')) as ex:
            Q=s.pads(ix)
            if [x[:2] for x in P]!=[x[:2] for x in Q]: print('strings differ');return False
            nf=[b for b in s.bases if not b.startswith('FN')]
            # last characters
            R=list(ex.map(s._l,[(ix,b) for b in nf]))
            for i,(x,y) in enumerate(zip(P,Q)):
                who=[b for b,r in zip(nf,R) if r[i][2]!=y[2]]
                if who:
                    c=chr(x[2]&0x7f)
                    if x[2]>=0x80 and re.match(r'[A-Z0-9.]',c): s.st['last'][who[0]]=c
                    else: print('name type mismatch pad',i,x[1][:30],'ref %02x'%x[2],who)
            Q=s.pads(ix)
            R=list(ex.map(s._w,[(ix,b) for b in nf]))
        W={}
        for i,y in enumerate(Q):
            w={b:(r[i][2]-y[2])%256 for b,r in zip(nf,R) if r[i][2]!=y[2]}
            W[i]=w
        fixed=set();L={b:s.st['len'].get(b,6) for b in nf};L0=dict(L);ok=True
        off=0
        for i in sorted(W,key=lambda i:(sum(W[i].values()),i)):
            w=W[i];x,y=P[i],Q[i]
            cur=(y[2]+(off if w else 0)+sum(w[b]*(L[b]-L0[b]) for b in w))%256
            d=(x[2]-cur)%256
            free=[b for b in w if b not in fixed]
            if d:
                f1=[b for b in free if w[b]==1]
                done=False
                for D in sorted((d,d-256),key=abs):
                    room=sum((38-L[b]) if D>0 else (L[b]-1) for b in f1)
                    if room>=abs(D):
                        while D:
                            for b in f1:
                                if D>0 and L[b]<38: L[b]+=1;D-=1
                                elif D<0 and L[b]>1: L[b]-=1;D+=1
                                if not D: break
                        done=True;break
                if not done:
                    if w: off=(off+d)%256
                    ok=False;print('UNSAT pad',i,repr(x[1][:40]),'ref %02x cur %02x d=%d'%(x[2],cur,(d+128)%256-128),'support',len(w),'free',f1[:6])
            fixed|=set(w)
        s.st['len'].update(L); json.dump(s.st,open(s.js,'w'))
        Q=s.pads(ix)
        bad=[(i,x[1][:20],'%02x %02x'%(x[2],y[2])) for i,(x,y) in enumerate(zip(P,Q)) if x[2]!=y[2]]
        print('pads',len(P),'bad',bad); return not bad
    def _w(s,a): return s.pads(a[0],{a[1]:1})
    def _l(s,a):
        c=s.ren()[a[1]][-1]
        return s.pads(a[0],{},{a[1]:'Q' if c!='Q' else 'W'})
if __name__=='__main__':
    opts,js,ref,ix=sys.argv[1:5];ms=[a.split('=') for a in sys.argv[5:] if '=' in a];ob=[a for a in sys.argv[5:] if '=' not in a]
    S=Solver('' if opts=='-' else opts,ref,ms,ob,js)
    ok=S.solve(int(ix)); e=S.build(); A=open(ref,'rb').read();B=open(e,'rb').read()
    print('IDENTICAL' if A==B else 'diff %d %s'%(sum(a!=b for a,b in zip(A,B)),[hex(i) for i in range(min(len(A),len(B))) if A[i]!=B[i]][:20]))
