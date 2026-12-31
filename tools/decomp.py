"""QuickBASIC 3.0 native-code -> BASIC source decompiler (statement level symbolic execution + structuring)."""
import sys,os,struct,re
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from exe import load,modules
from qdis import dis
REG='ax bx cx dx si di'.split()
SZ={'S':4,'D':8,'I':2,'$':4}
SUF={'S':'','D':'#','I':'%','$':'$'}
TY={1:'I',2:'S',3:'D',4:'$'}
def mbf(b):
    n=len(b); e=b[-1]
    if e==0: return 0.0
    m=int.from_bytes(b[:-1],'little'); bits=8*(n-1)
    s=-1 if m>>(bits-1) else 1
    m=(m|(1<<(bits-1)))
    from fractions import Fraction
    return s*Fraction(m)*Fraction(2)**(e-128-bits)
def tombf(fr,n):
    from fractions import Fraction
    if fr==0: return bytes(n)
    s=fr<0; fr=abs(fr); bits=8*(n-1); e=0
    x=fr
    import math
    e=x.numerator.bit_length()-x.denominator.bit_length()
    if Fraction(2)**e>x: e-=1
    e+=1 # x in [2^(e-1),2^e)
    m=x*Fraction(2)**(bits-e)
    mi=int(m+Fraction(1,2))
    if mi>>bits: mi>>=1; e+=1
    mi&=~(1<<(bits-1))
    if s: mi|=1<<(bits-1)
    return mi.to_bytes(n-1,'little')+bytes([e+128])
def fnum(b):
    from fractions import Fraction
    v=mbf(b)
    if v==0: return '0'
    n=len(b)
    if v.denominator==1 and abs(v)<10**(7 if n==4 else 15):
        return str(v.numerator)
    for d in range(1,18):
        s='%.*e'%(d-1,float(v)) if d<17 else repr(float(v))
        if tombf(Fraction(s),n)==b:
            m,e=s.split('e'); e=int(e)
            digs=m.replace('.','').replace('-','')
            digs=digs.rstrip('0') or '0'
            sg='-' if v<0 else ''
            if -7<=e<0: r='.'+'0'*(-e-1)+digs
            elif 0<=e<16:
                if len(digs)<=e+1: r=digs+'0'*(e+1-len(digs))
                else: r=digs[:e+1]+'.'+digs[e+1:]
            else: r=(digs[0]+('.'+digs[1:] if len(digs)>1 else ''))+('D' if n==8 else 'E')+'%+03d'%e
            if n==8 and 'D' not in r and (len(digs)>7 or b[:4]!=bytes(4) and '.' in r): r+='#'
            return sg+r
    return repr(float(v))
# ---- AST -----  tuples: ('num',text,T) ('str',text) ('var',name,T) ('arr',name,T,[idx]) ('bin',op,l,r,T) ('un',op,x,T) ('fn',name,args,T) ('cvt',T,x) ('imm',n)
def ty(e):
    k=e[0]
    if k in('num','var','arr'): return e[2]
    if k=='str': return '$'
    if k=='bin': return e[4]
    if k in('un','fn'): return e[3]
    if k=='cvt': return e[1]
    if k=='imm': return 'I'
    if k=='raw': return e[2]
    raise Exception('ty '+repr(e))
PREC={'^':10,'neg':9,'*':8,'/':8,'\\':7,'MOD':6,'+':5,'-':5,'=':4,'<':4,'>':4,'<=':4,'>=':4,'<>':4,'NOT':3,'AND':2,'OR':1,'XOR':0,'EQV':-1,'IMP':-2}
RANK={'I':0,'S':1,'D':2}
def strip(e,T=None):
    while e[0]=='cvt': e=e[2]
    return e
def q(s):
    parts=[];cur=''
    for ch in s:
        o=ord(ch)
        if ch=='"' or o<32:
            if cur: parts.append('"'+cur+'"');cur=''
            parts.append('CHR$(%d)'%o)
        else: cur+=ch
    if cur or not parts: parts.append('"'+cur+'"')
    return '+'.join(parts)
class Dec: pass
def fmt(e,p=-9):
    k=e[0]
    if k=='imm':
        n=e[1]
        n=n-65536 if n>32767 else n
        return str(n)
    if k=='num': return e[1]
    if k=='str': return q(e[1])
    if k=='raw': return e[1]
    if k=='nt': return 'NT '+fmt(e[1])
    if k=='var': return e[1]
    if k=='arr': return e[1]+'('+','.join(fmt(strip(x)) for x in e[3])+')'
    if k=='fn':
        return e[1]+('('+','.join(fmt(strip(x)) for x in e[2])+')' if e[2] else '')
    if k=='cvt':
        return {'I':'CINT','S':'CSNG','D':'CDBL'}[e[1]]+'('+fmt(e[2])+')'
    if k=='un':
        pr=PREC['neg' if e[1]=='-' else 'NOT']
        x=strip(e[2]) if e[1]=='NOT' else e[2]
        s=('-' if e[1]=='-' else 'NOT ')+fmt(x,pr)
        return '('+s+')' if pr<p else s
    if k=='bin':
        op=e[1];pr=PREC[op];l,r=e[2],e[3]
        if op in('AND','OR','XOR','EQV','IMP','MOD','\\'): l,r=strip(l),strip(r)
        else:
            a,b=strip(l),strip(r)
            rel=op in('=','<','>','<=','>=','<>')
            ta,tb=ty(a),ty(b)
            if ta!='$':
                T=e[5] if rel and len(e)>5 else (ty(l) if rel else e[4])
                def lit(x): return x[0] in('num','imm')
                m=max(ta,tb,key=lambda t:RANK[t])
                if op in('/','^') and m=='I': m='S'
                if T=='D' and e[4]=='D' and op in('*','+','-','/') and l[0]=='cvt' and ty(a)=='S' and b[0]=='num' and b[2]=='D' and '.' not in b[1]:
                    l,r=a,('num',b[1].rstrip('#')+'#','D')
                elif m==T or lit(a) and lit(b): l,r=a,b
                elif RANK[m]<RANK[T]:
                    # need promotion: keep explicit conversion on one side unless literal
                    if lit(b) and b[0]=='num': l,r=a,b
                    elif lit(a) and a[0]=='num': l,r=a,b
                    elif l[0]=='cvt': r=b
                    else: l=a
                else: pass
        sp=' ' if op.isalpha() else ''
        if op=='+' and r[0]=='num' and r[1][0]=='-': op='-';r=('num',r[1][1:],r[2])
        noassoc=op in('-','/','\\','MOD','^') or (op in('+','*') and ty(e)!='$')
        s=fmt(l,pr)+sp+op+sp+fmt(r,pr+(1 if noassoc or pr==4 else 1 if ty(e)=='$' else 0))
        return '('+s+')' if pr<p else s
    raise Exception('fmt '+repr(e))
NEG={'=':'<>','<>':'=','<':'>=','>=':'<','>':'<=','<=':'>'}
SWP={'=':'=','<>':'<>','<':'>','>':'<','<=':'>=','>=':'<='}
JC={'je':'=','jne':'<>','jb':'<','jae':'>=','ja':'>','jbe':'<=','jl':'<','jge':'>=','jg':'>','jle':'<='}
FN1={ # d.xx unary functions by bx arg
 0x01:('FIX','S','S'),0x02:('FIX','D','D'),0x03:('INT','S','S'),0x04:('INT','D','D'),0x05:('CHR$','I','$'),
 0x0d:('SPACE$','I','$'),0x10:('STR$','I','$'),0x11:('STR$','S','$'),0x12:('STR$','D','$'),0x13:('VAL','$','D'),0x15:('HEX$','S','$'),0x17:('OCT$','S','$'),
 0x18:('CVI','$','I'),0x19:('CVS','$','S'),0x1a:('CVD','$','D'),0x1b:('MKI$','I','$'),0x1c:('MKS$','S','$'),0x1d:('MKD$','D','$'),0x20:('LPOS','I','I'),0x21:('POS','I','I'),
 0x2f:('EOF','I','I'),0x30:('LOC','I','D'),0x31:('LOF','I','D'),0x33:('RND','S','S'),0x35:('ATN','S','S'),0x36:('COS','S','S'),0x37:('EXP','S','S'),0x38:('LOG','S','S'),
 0x39:('SIN','S','S'),0x3a:('SQR','S','S'),0x3b:('TAN','S','S'),0x46:('ENVIRON$','$','$'),0x62:('PEEK','S','I'),0x63:('FRE','$','S'),0x64:('FRE','I','S'),0x3c:('ATN','D','D'),0x3d:('COS','D','D'),0x3e:('EXP','D','D'),0x3f:('LOG','D','D'),0x40:('SIN','D','D'),0x41:('SQR','D','D'),0x42:('TAN','D','D')}
FN0={0x06:('INKEY$','$'),0x1e:('ERL','S'),0x1f:('ERR','I'),0x23:('DATE$','$'),0x24:('TIME$','$'),0x25:('CSRLIN','I'),0x34:('RND','S'),0x43:('TIMER','S'),0x4a:('COMMAND$','$')}
STOPS=None
class Module:
    def __init__(s,path,idx=0,cfg=None):
        s.cfg=cfg or {};s.path=path;s.ix=idx
        s.d,s.h,s.img,_=load(path); s.ms=modules(s.img); s.base=s.ms[idx]
        w=s.w=struct.unpack_from('<19H',s.img,s.base+10)
        s.code=s.img[s.base:s.base+0x10000]
        w0=struct.unpack_from('<19H',s.img,s.ms[0]+10)
        s.flags=w[18]; s.q=bool(w[18]&0x4000); s.ex=bool(w[18]&0x60); s.ev=bool(w[18]&0x800)
        # string/const image: BC_CN of last-linked layout. dgroup low part compacted at image para w[4]
        s.dseg=w0; s.cn=w[11]
        s.cn0=min(struct.unpack_from('<19H',s.img,m+10)[11] for m in s.ms)
        s.dimg=w[4]*16
        s.tab=[]
        if w[0]:
            p=w[0];prev=-1
            lim=(s.ms[idx+1]-s.base) if idx+1<len(s.ms) else 0x10000
            while p+4<=lim:
                a,b=struct.unpack_from('<HH',s.code,p)
                if a<0x3a or a>=w[0]: break
                s.tab.append((a,b));p+=4
            s.tabend=p
        s.names=dict(s.cfg.get('names',{})); s.arrays=dict(s.cfg.get('arrays',{})); s.dyn=dict(s.cfg.get('dyn',{}))
        s.types={}
        s.warn=[];s.erased={}
        s.scandecl()
    def const(s,a,n):
        o=s.dimg+a-s.cn0
        return s.img[o:o+n]
    def isconst(s,a): return a>=s.cn and s.cn<=a<s.w[1]
    def scandecl(s):
        end=s.w[0] if s.w[0] else s.w[13]*16+16
        L=dis(s.code,0x3a,end,s.q)
        # trim at final e.02
        for i,x in enumerate(L):
            if x[2]=='e.02': L=L[:i+1];break
        s.L=L
        s.targets=set();s.procs={};cur=None;s.fns={}
        ix={x[0]:i for i,x in enumerate(L)}
        for i,x in enumerate(L):
            m=re.match(r'jmp ([0-9a-f]+)h',x[2])
            if m and int(m.group(1),16) in ix and x[0]+x[1] in ix:
                j=ix[int(m.group(1),16)]
                if i+1<j<i+60 and L[j-1][2]=='ret':
                    c=[k for k,y in enumerate(L) if y[2]=='call %xh'%L[i+1][0]]
                    if c and all(re.match(r'f\.(7[b-e]|61)|mov \[[0-9a-f]+h\]',L[k-1][2]) for k in c) and not any(re.match(r'f\.(7[b-e]|61)|mov \[|e\.',L[k][2]) and L[k][2]!='mov [' for k in range(i+1,j-1)):
                        k=c[0];cand=[]
                        while 1:
                            y=L[k-1][2];z=[L[k-2][2],L[k-3][2]]
                            if y[:2]=='f.':
                                T={'f.7b':'S','f.7d':'S','f.7c':'D','f.7e':'D','f.61':'$'}.get(y)
                                a=[re.match(r'mov (?:di|dx),([0-9a-f]+)h',q) for q in z];a=[q for q in a if q]
                                if not T or not a: break
                                cand.insert(0,(int(a[0].group(1),16),T));break
                            else: cand.insert(0,(int(re.search(r'\[([0-9a-f]+)h',y).group(1),16),'I'));break
                        body=[y[2] for y in L[i+1:j]];rest=[y[2] for y in L[:i]+L[j:]]
                        cand=[a for a in cand if sum('%xh'%a[0] in y for y in rest)<=len(c)]
                        s.fns[L[i+1][0]]={'name':'FN%c'%(65+len(s.fns)),'cand':cand}
        for i,x in enumerate(L):
            if re.match(r'call [0-9a-f]+h?:',x[2]):
                j=i-1;v=[]
                while j>0 and (L[j][2].startswith(('push','mov ax,','xor ax,ax')) or L[j][2]=='e.83') :
                    m=re.match(r'mov ax,([0-9a-f]+)h?$',L[j][2])
                    if m and L[j+1][2]=='push ax': v.append(int(m.group(1),16))
                    elif L[j][2]=='xor ax,ax': v.append(0)
                    elif L[j][2].startswith('mov ax'): v.append(None)
                    j-=1
                # v is last-pushed first
                for k in range(len(v)-3):
                    if v[k+1] and 0x180<v[k+1]<0x400 and (v[k+1]&0xff) in(0x82,0x84,0x83,0x81,0x85,0x86,0x88) and v[k+3]==0:
                        nd=v[k+1]>>8; T={0x82:'S'}.get(v[k+1]&0xff,'?%x'%v[k+1])
                        dims=v[k+4:k+4+nd][::-1]
                        if T in SZ and v[k] not in s.arrays: s.arrays[v[k]]=('A%04X'%v[k]+SUF[T],T,dims)
        for p,l,t,o in L:
            if t=='f.53': cur=p;s.procs[p]={'arr':{},'n':None,'str':set()}
            elif cur is not None:
                P=s.procs[cur]
                m=re.match(r'lea \w+,\[bp\+([0-9a-f]+)h?\]',t)
                if m: P['arr'].setdefault(int(m.group(1),16),1)
                m=re.match(r'(add|imul) (?:\w+,)?\[bp\+([0-9a-f]+)h?\]',t)
                if m: P['str'].add(int(m.group(2),16))
                if t.startswith('retf'):
                    P['n']=int(t.split()[1].rstrip('h'),16);P['end']=p
                    for X in P['arr']:
                        if X+0xa in P['str']: P['arr'][X]=2
                    cur=None
        for p,l,t,o in L:
            m=re.match(r'(j\w+|call) ([0-9a-f]+)h$',t)
            if m: s.targets.add(int(m.group(2),16))
    # ---- lvalues
    def use(s,nm,off=None):
        s.uses.setdefault(nm,set()).add(s.curproc)
    def name(s,a,T):
        nm=s.name_(a,T); s.use(nm); s.first.setdefault(a,s.start or 0); s.addr[nm]=(a,T); return nm
    def name_(s,a,T):
        k=(a,T)
        if k in s.names: return s.names[k]
        if a in s.names and not isinstance(s.names[a],tuple): return s.names[a]+SUF[T]
        s.types.setdefault(a,set()).add(T)
        return 'V%04X'%a+SUF[T]
    def static(s,a,T):
        for b,(nm,t,dims) in s.arrays.items():
            n=1
            for x in dims:n*=x
            if b<=a<b+n*SZ[t] and t==T and (a-b)%SZ[t]==0:
                k=(a-b)//SZ[t];ix=[]
                for x in dims[:-1]: ix.append(('imm',k%x));k//=x
                ix.append(('imm',k))
                s.use(nm+'()');return ('arr',nm,T,ix)
        return ('var',s.name(a,T),T)
    def lv(s,v,T):
        """value v is an address -> lvalue/rvalue AST of type T"""
        if v is None: raise Exception('unknown reg')
        if v[0]=='imm':
            a=v[1]
            if a==0x1a or a==0x16 and T=='D': return s.facval()
            if s.w[3]<=a<s.cn and (a-s.w[3])//8-128 in s.tmp: return s.tmp[(a-s.w[3])//8-128]
            if s.isconst(a):
                if T=='$':
                    n,p=struct.unpack('<HH',s.const(a,4))
                    if p!=a+4 : raise Exception('bad str %x'%a)
                    return ('str',s.const(p,n).decode('cp437'))
                if s.const(a,4)[3]==0 and s.const(a,4)!=bytes(4) and SZ[T]==4: return ('num','0',T)
                return ('num',fnum(s.const(a,SZ[T])),T)
            return s.static(a,T)
        if v[0]=='ref':
            return v[1]
        if v[0]=='param': return ('var',s.pname(v[1],T),T)
        if v[0]=='sexpr': return v[1]
        return s.elem(v,T)
    def dimpos(s,b):
        c=0x1850+s.w[8]
        if b<c: return None
        r=[ip for a,ip in s.first.items() if b<a<s.w[3]]
        if not any(c<=a<b and ip<min(r or [0]) for a,ip in s.first.items()): return None
        return min(r) if r else None
    def pname_(s,p,off,arr):
        return s.names.get('%04x.%d'%(p,off)) or ('Q%04X%02X' if arr else 'P%04X%02X')%(p,off)
    def pname(s,off,T):
        k='%04x.%d'%(s.curproc or 0,off)
        nm=s.names.get(k)
        s.params.setdefault(s.curproc,{})[off]=T
        return (nm or 'P%04X%02X'%(s.curproc or 0,off))+SUF[T]
    def lin(s,v):
        """linear terms: returns (const, [(mult tuple, node)])"""
        k=v[0]
        if k=='imm':
            n=v[1]; return n,[]
        if k=='ishl':
            c,t=s.lin(v[1]);m=1<<v[2]
            return c*m,[((a[0]*m,)+a[1:],n) for a,n in t]
        if k=='bin' and v[1]=='+' :
            c1,t1=s.lin(v[2]);c2,t2=s.lin(v[3]); return c1+c2,t1+t2
        if k=='bin' and v[1]=='-' and v[3][0]=='imm':
            c1,t1=s.lin(v[2]);return c1-v[3][1],t1
        if k=='bin' and v[1]=='*':
            for a,b in((v[2],v[3]),(v[3],v[2])):
                if a[0]=='imm':
                    c,t=s.lin(b);return c*a[1],[((x[0]*a[1],)+x[1:],n) for x,n in t]
                if a[0]=='mem':
                    c,t=s.lin(b)
                    r=[((x[0],)+x[1:]+(a[1],),n) for x,n in t]
                    if c: r.append(((c,a[1]),('imm',1)))
                    return 0,r
        if k=='mem': return 0,[((1,v[1]),('imm',1))]
        return 0,[((1,),v)]
    def elem(s,v,T):
        c,t=s.lin(v)
        # string dynamic arrays: term mem[desc]
        for i,(m,n) in enumerate(t):
            if n==('imm',1) and len(m)==2 and m[0]==1 and s.isdesc(m[1]):
                return s.dynelem(m[1],c,t[:i]+t[i+1:],T)
        best=None
        for b,(nm,tt,dims) in s.arrays.items():
            n=1
            for x in dims:n*=x
            if tt==T and b-SZ[T]*8<=c<b+n*SZ[T] and (best is None or b<=c): best=(b,nm,dims)
        if not best:
            s.warn.append('array base %x type %s terms %r'%(c,T,t)); s.abase.setdefault(c,[]).append((T,[m[0] for m,_ in t]))
            return ('arr','A%04X'%c+SUF[T],T,[('raw',repr(t),'I')])
        b,nm,dims=best
        k=(c-b)//SZ[T]
        ix=s.split(t,SZ[T],dims,k);s.use(nm+'()')
        return ('arr',nm,T,ix)
    def split(s,t,sz,dims,k):
        strides=[sz]
        for x in dims[:-1]: strides.append(strides[-1]*x)
        parts=[[] for _ in dims]
        for m,n in t:
            assert len(m)==1,(m,n)
            for j in range(len(dims)-1,-1,-1):
                if m[0]%strides[j]==0:
                    parts[j].append((m[0]//strides[j],n));break
        return s.mk(parts,k,[x//sz for x in strides],dims)
    def mk(s,parts,k,str_,dims):
        ks=[0]*len(parts)
        if k<0: ks[0]=k
        else:
            for j in range(len(parts)-1,-1,-1):
                ks[j]=k//str_[j];k%=str_[j]
        out=[]
        for p,kk in zip(parts,ks):
            e=None
            for m,n in p:
                x=n if m==1 else ('bin','*',n,('imm',m),'I')
                e=x if e is None else ('bin','+',e,x,'I')
            if e is None: e=('imm',kk&0xffff)
            elif kk: e=('bin','+' if kk>0 else '-',e,('imm',abs(kk)),'I')
            out.append(e)
        return out
    def isdesc(s,a):
        if isinstance(a,tuple) or a in s.dyn: return True
        return a in s.dyn
    def dynelem(s,desc,c,t,T):
        """dynamic array element. desc = address or ('bp',off)"""
        if isinstance(desc,tuple):
            k='%04x.%d'%(s.curproc,desc[1])
            info=s.cfg.get('parr',{}).get(k); nm=s.names.get(k) or 'Q%04X%02X'%(s.curproc,desc[1])
            s.params.setdefault(s.curproc,{})[desc[1]]=T+'()'
            nm=nm+SUF[T]
        else:
            nm,tt,nd=s.dyn.get(desc,('Y%04X'%desc,T,1)); T=tt or T
            if desc in s.dyn: nm=nm+SUF[T] if not nm.endswith(SUF[T]) or SUF[T]=='' else nm
            s.use(nm+'()')
        sz=SZ[T]
        def off(m): 
            return (m[1]-desc[1]) if isinstance(desc,tuple) else m-desc
        dimsn=1
        idx={}
        const={}
        for m,n in t:
            lvl=len(m)-1
            idx.setdefault(lvl,[]).append((m[0]//sz,n)); dimsn=max(dimsn,lvl+1)
        if not isinstance(desc,tuple) and desc in s.dyn: dimsn=max(dimsn,s.dyn[desc][2])
        if isinstance(desc,tuple): dimsn=max(dimsn,s.procs[s.curproc]['arr'].get(desc[1],1))
        if c%sz: s.warn.append('odd dyn const')
        out=[]
        for j in range(dimsn):
            e=None;kk=c//sz if j==0 else 0
            for m,n in idx.get(j,[]):
                if n==('imm',1): kk+=m;continue
                x=n if m==1 else ('bin','*',n,('imm',m),'I')
                e=x if e is None else ('bin','+',e,x,'I')
            if e is None: e=('imm',kk)
            elif kk: e=('bin','+' if kk>0 else '-',e,('imm',abs(kk)),'I')
            out.append(e)
        return ('arr',nm,T,out)
    def facval(s):
        if s.fac is None: raise Exception('FAC empty')
        return s.fac
    def cvt(s,T,e):
        if ty(e)==T: return e
        return ('cvt',T,e)
    # --- execution
    def run(s):
        s.items=[];s.uses={};s.first={};s.argtmp={};s.lix={x[0]:i for i,x in enumerate(s.L)};s.occ={}
        for x in s.L:
            for h in re.findall(r'\b([0-9a-f]+)h\b',x[2]): s.occ[int(h,16)]=s.occ.get(int(h,16),0)+1
        s.addr={};s.params={};s.abase=getattr(s,'abase',{});s.curproc=None
        s.infn=None;s.r={k:None for k in REG}; s.fac=None; s.tmp={}; s.flags_=None; s.pend=None; s.stk=[]; s.lval=None
        s.sts={}
        s.start=None
        i=0;L=s.L;s.err=0
        starts=set(a for a,_ in s.tab)
        while i<len(L):
            p,l,t,o=L[i]
            if p in s.targets and i:
                prev=L[i-1][2]
                if prev.startswith('jmp') or prev in('ret','f.60') or prev.startswith('retf'):
                    if p in s.sts: s.r,s.fac,s.tmp=dict(s.sts[p][0]),s.sts[p][1],dict(s.sts[p][2])
                if s.start is None or all(c in(0x90,0xcc) for c in s.code[s.start:p]): s.stmt_begin(p)
            if s.start is None and t not in('nop','int3'): s.start=p
            try:
                n=s.step(i,p,l,t,o)
            except Exception as x:
                s.err+=1
                s.emit(p,"'??? %04x %s : %s"%(p,t,x)); n=1
                if '--trace' in sys.argv: import traceback;traceback.print_exc()
            i+=n or 1
        return s.items
    def autorun(s):
        import io
        s.run()
        for c,l in s.abase.items(): print('ARR %04x'%c,l[0][0],sorted(set(tuple(x[1]) for x in l)))
        known=sorted(set(s.types)|set(s.abase)|set(s.dyn)|{s.w[2],s.w[3]}|set(s.arrays))
        for c,l in s.abase.items():
            nx=min([a for a in known if a>c and a not in s.types or a>c and a in s.types and all(a!=c+k for k in range(0,0))] or [c+4])
            T=l[0][0]
            s.arrays[c]=('A%04X'%c+SUF[T],T,[(nx-c)//SZ[T]])
        if s.abase: s.warn=[];s.abase={};s.types={};s.run()
        import data
        for a,t in data.data(s.path,s.ix)[0]:
            if a!=65535: s.items.append(dict(ip=a,end=a,kind='s',text='DATA'+t))
        s.items.sort(key=lambda x:x['ip'])
        return s.items
    def stmt_begin(s,p): s.start=p
    def emit(s,p,text,kind='s',**k):
        k.update(ip=s.start if s.start is not None else p,end=p,kind=kind,text=text,proc=s.curproc)
        s.items.append(k); s.start=None
    def R(s,r): 
        v=s.r[r]
        if v is None: raise Exception('reg %s unknown'%r)
        return v
    def ival(s,r):
        """int value held in reg"""
        v=s.R(r)
        if v[0]=='ref': raise Exception('ref as int')
        return s.norm(v)
    def norm(s,v):
        if v[0]=='ishl': return ('bin','*',s.norm(v[1]),('imm',1<<v[2]),'I')
        if v[0]=='mem': raise Exception('mem as int')
        if v[0]=='bin': return ('bin',v[1],s.norm(v[2]),s.norm(v[3]),v[4])+v[5:]
        return v
    def isarg(s,p,a):
        """assignment at p to address a is an expression-argument temporary"""
        i=s.lix[p]; j=i+1
        n1=s.L[j][2] if j<len(s.L) else ''; n2=s.L[j+1][2] if j+1<len(s.L) else ''
        if not (re.match(r'mov ax,(di|dx|%xh)$'%a,n1) and n2=='push ax'): return False
        if s.stk: return True
        if s.tab: return s.start is not None and not any(p<x<=s.L[j][0] for x,_ in s.tab)
        return s.occ.get(a,0)<=2
    def assign(s,p,l,r):
        if l[0]=='var' and l[1] in s.addr and s.isarg(p,s.addr[l[1]][0]):
            s.argtmp[s.addr[l[1]][0]]=(ty(l),r);s.types.pop(s.addr[l[1]][0],None);s.start0=s.start;return
        s.emit(p,fmt(l)+'='+fmt(strip(r)),lhs=l,rhs=r)
    def memop(s,t):
        """parse memory operand text -> int lvalue AST or None"""
        m=re.search(r'\[([^\]]+)\]',t)
        x=m.group(1)
        if re.fullmatch(r'[0-9a-f]+h?',x):
            a=int(x.rstrip('h'),16)
            for d,(nm,T,nd) in s.dyn.items():
                if d+(8 if nd==1 else 8)<=a<=d+6+2*nd and nd>=1: return ('mem',a)
            return s.static(a,'I')
        m=re.fullmatch(r'(si|di|bx)(?:([+-])([0-9a-f]+)h?)?',x)
        if m:
            v=s.R(m.group(1));k=int(m.group(3),16) if m.group(3) else 0
            if m.group(2)=='-':k=-k
            if k: v=('bin','+',v,('imm',k),'I')
            elif v[0] in('ref','param'): return s.lv(v,'I')
            return s.lv(v,'I')
        m=re.fullmatch(r'bp([+-])([0-9a-f]+)h?',x)
        if m:
            k=int(m.group(2),16)
            return ('bp',k if m.group(1)=='+' else -k)
        raise Exception('mem '+t)
    def setbp(s,k,v): s.tmp[k]=v
    def getbp(s,k):
        if k<0:
            return s.tmp[k]
        # stride of array param? : any param array desc known with k in range
        for b,nd in s.procs[s.curproc]['arr'].items():
            if b+8<=k<b+8+2*nd or k==b: return ('mem',('bp',k))
        return ('param',k)
    def step(s,i,p,l,t,o):
        L=s.L;code=s.code
        if t=='nop': return
        if t=='int3':
            return
        if t[1]=='.': return s.rt(i,p,t,o)
        op,_,a=t.partition(' ')
        a=a.split(',') if a else []
        def num(x): return int(x.rstrip('h'),16)
        isn=lambda x: re.fullmatch(r'[0-9a-f]+h?',x) and x not in REG
        if op=='mov':
            d,v=a
            if '[' in v:
                m=s.memop(v)
                if m[0]=='bp': m=s.getbp(m[1])
                s.r[d]=m;return
            if '[' in d:
                m=s.memop(d)
                x=('imm',num(v)) if isn(v) else None
                if m[0]=='bp': s.setbp(m[1],s.R(v) if x is None else x);return
                val=x or s.ival(v)
                s.assign(p,m,val)
                if x is None and (m[0]=='var')!=((s.start or p) in s.cfg.get('keep',())): s.r[v]=m
                return
            if isn(v):
                n=num(v)
                # boolean materialisation: mov r,0 ; jcc +1 ; dec r
                if n==0 and l==3 and s.flags_ and i+2<len(L) and L[i+1][2].split()[0] in JC and L[i+2][2]=='dec '+d and code[p+4]==1:
                    s.r[d]=s.rel(NEG[JC[L[i+1][2].split()[0]]]); return 3
                s.r[d]=('imm',n);return
            s.r[d]=s.R(v);return
        if op=='xchg':
            x,y=a; s.r[x],s.r[y]=s.r[y],s.r[x];return
        if op=='xor' and a[0]==a[1]: s.r[a[0]]=('imm',0);return
        if op=='xor' and a==['ah','ah']:return
        if op=='shl':
            v=s.R(a[0]); s.r[a[0]]=('ishl',v[1],v[2]+1) if v[0]=='ishl' else ('ishl',v,1);return
        if op in('add','sub','and','or','xor'):
            d,v=a
            if '[' in d:
                m=s.memop(d)
                x=('imm',num(v)) if isn(v) else s.ival(v)
                s.assign(p,m,('bin',{'add':'+','sub':'-','and':'AND','or':'OR','xor':'XOR'}[op],m,x,'I'));return
            spill=False
            if '[' in v:
                x=s.memop(v)
                if x[0]=='bp': spill=x[1]<0; x=s.getbp(x[1])
                if x[0]=='var' and op=='add' and False: pass
                m=re.search(r'\[([0-9a-f]+)h\]',v)
                if m and int(m.group(1),16) in s.dyn: x=('mem',int(m.group(1),16))
            elif isn(v): x=('imm',num(v))
            else: x=s.R(v)
            if op in('and','or') and d==v:
                s.flags_=('i',s.ival(d),('imm',0),'I','t' if op=='and' else 'c');return
            o2={'add':'+','sub':'-','and':'AND','or':'OR','xor':'XOR'}[op]
            cur=s.R(d)
            if op in('and','or','xor'): cur=s.norm(cur)
            if op=='xor' and x==('imm',0xffff): s.r[d]=('un','NOT',cur,'I');return
            # commutative ops: compiler evaluates right operand last into dest
            if op in('and','or','xor') and (v in REG or spill): s.r[d]=('bin',o2,s.norm(x),cur,'I')
            else: s.r[d]=('bin',o2,cur,x,'I')
            return
        if op in('inc','dec'):
            if '[' in a[0]:
                m=s.memop(a[0]); s.assign(p,m,('bin','+' if op=='inc' else '-',m,('imm',1),'I'));return
            s.r[a[0]]=('bin','+' if op=='inc' else '-',s.R(a[0]),('imm',1),'I');return
        if op=='neg' and s.ival(a[0])[0]=='bin' and s.ival(a[0])[1]=='-' and s.ival(a[0])[3][0]=='imm':
            v=s.ival(a[0]);s.r[a[0]]=('bin','-',v[3],v[2],'I');return
        if op=='neg': s.r[a[0]]=('un','-',s.ival(a[0]),'I');return
        if op=='not': s.r[a[0]]=('un','NOT',s.ival(a[0]),'I');return
        if op=='imul':
            x=s.memop(a[0]) if '[' in a[0] else s.R(a[0])
            if x[0]=='bp': x=s.getbp(x[1])
            c=s.R('ax')
            s.r['ax']=('bin','*',x,c,'I') if c[0]=='imm' else ('bin','*',c,x,'I');return
        if op=='cwd': s.r['dx']=None;return
        if op=='idiv':
            x=s.memop(a[0]) if '[' in a[0] else s.ival(a[0])
            c=s.ival('ax'); s.r['ax']=('bin','\\',c,x,'I'); s.r['dx']=('bin','MOD',c,x,'I');return
        if op=='cmp':
            d,v=a
            x=s.memop(d) if '[' in d else s.ival(d)
            y=('imm',num(v)) if isn(v) else s.memop(v) if '[' in v else s.ival(v)
            s.flags_=('i',x,y,'I','r' if '[' in v else 'c');return
        if op=='in': s.r['ax']=('fn','INP',[s.R('dx')],'I');return
        if op=='out': s.emit(p,'OUT '+fmt(strip(s.ival('dx')))+','+fmt(strip(s.ival('ax'))));return
        if op=='push':
            v=s.R(a[0])
            if v[0]=='imm' and v[1] in s.argtmp:
                T,r=s.argtmp[v[1]]; v=('ref',r)
            s.stk.append(v);return
        if op=='pop' and a==['ax'] : 
            s.emit(p,'POPAX','popax');return
        if op=='lea':
            m=re.match(r'\[bp\+([0-9a-f]+)h?\]',a[1]); s.r[a[0]]=('bpaddr',int(m.group(1),16));return
        if op=='retf': s.curproc=None;s.start=None;return
        if op=='ret' and s.infn:
            fs=s.infn;s.infn=None
            nm=s.fns[fs]; e=s.fac if s.fac is not None else s.r['bx']
            body=fmt(strip(e))
            nm['params']=[a for a in nm['cand'] if re.search(r'\b'+re.escape(s.name(*a))+r'(?![0-9A-Z#%$])',body)] or nm['cand'][-1:]
            nm['T']=ty(e)
            s.emit(p,'DEF '+nm['name']+SUF[nm['T']]+('('+','.join(s.name(*a) for a in nm['params'])+')' if nm['params'] else '')+'='+body,'s')
            s.r,s.fac,s.tmp=nm['save'];return
        if op=='ret': s.emit(p,'RETURN');return
        if op=='call' and ':' in a[0]:
            m=re.match(r'([0-9a-f]+)h?:([0-9a-f]+)h?',a[0])
            args=s.stk;s.stk=[]
            s.emit(p,'','call',seg=int(m.group(1),16),off=int(m.group(2),16),args=args,pre=[]);return
        if op=='call':
            tg=int(a[0].rstrip('h'),16)
            if tg in s.fns:
                F=s.fns[tg];n=len(F['params']);A=s.items[len(s.items)-n:];s.items=s.items[:len(s.items)-n]
                if A: s.start=A[0]['ip']
                for x,pa in zip(A,F['params']): assert x['lhs'][1]==s.name(*pa),x
                e=('fn',F['name']+SUF[F['T']],[x['rhs'] for x in A],F['T'])
                s.r={k:None for k in REG};s.r['di']=None
                if F['T']=='I': s.r['bx']=e
                elif F['T']=='$': s.r['bx']=('sexpr',e)
                else: s.fac=e
                return
            s.emit(p,'GOSUB @%04x'%tg,'gosub',target=tg);return
        if op=='jmp':
            tg=int(a[0].rstrip('h'),16)
            if p+l in s.fns: s.infn=p+l;s.fns[p+l]['save']=(dict(s.r),s.fac,dict(s.tmp));s.fac=None;return
            if getattr(s,'retl',0): s.retl=0; return s.emit(p,'RETURN @%04x'%tg,'ref',target=tg)
            s.sts.setdefault(tg,(dict(s.r),s.fac,dict(s.tmp)))
            s.emit(p,'GOTO @%04x'%tg,'goto',target=tg,init_f=s.fac,init_i=s.r['ax']);return
        if op in JC:
            tg=int(a[0].rstrip('h'),16)
            # ABS on ints
            nx=L[i+1]
            if op=='jge' and nx[2].startswith('neg ') and tg==nx[0]+nx[1]:
                g=nx[2].split()[1]; s.r[g]=('fn','ABS',[s.ival(g)],'I');return 2
            c=s.rel(JC[op])
            if nx[2].startswith('jmp') and tg==nx[0]+nx[1] :
                t2=int(nx[2].split()[1].rstrip('h'),16)
                s.sts.setdefault(t2,(dict(s.r),s.fac,dict(s.tmp)))
                s.emit(nx[0],'IF '+fmt(strip(c))+' THEN @%04x'%t2,'if',cond=c,target=t2,body=tg);return 2
            s.sts.setdefault(tg,(dict(s.r),s.fac,dict(s.tmp)))
            s.emit(p,'JIF '+fmt(strip(c))+' @%04x'%tg,'jif',cond=c,target=tg);return
        raise Exception('op '+t)
    def rel(s,op):
        k,x,y,T,m=s.flags_
        if k=='i':
            if m=='t':
                if op=='<>': return x
                return ('nt',x)
            if m=='r': return ('bin',SWP[op],y,x,'I')
            return ('bin',op,x,y,'I')
        return ('bin',op,x,y,'I',T)
    def pr(s,e,sep):
        if s.pend is None: raise Exception('print w/o start')
        s.pend['items'].append((fmt(strip(e)),sep))
    def rt(s,i,p,t,o):
        r=s.r;n=int(t[2:],16);g=t[0]
        def I(x): return strip(s.ival(x))
        if g=='d':
            if n in FN0:
                nm,T=FN0[n]; e=('fn',nm,[],T); 
            elif n in FN1:
                nm,A,T=FN1[n]
                e=('fn',nm,[s.ival('bx') if A=='I' else s.lv(s.R('bx'),A)],T)
                if nm=='FRE' and A=='$': pass
            elif n==0x07:
                f=s.ival('dx'); e=('fn','INPUT$',[s.ival('bx')]+([] if f==('imm',0x7fff) else [('raw','#'+fmt(f),'I')]),'$');T='$'
            elif n==0x08: e=('fn','INSTR',[s.ival('bx'),s.lv(s.R('dx'),'$'),s.lv(s.R('cx'),'$')],'I');T='I'
            elif n==0x09: e=('fn','INSTR',[s.lv(s.R('bx'),'$'),s.lv(s.R('dx'),'$')],'I');T='I'
            elif n==0x0a:
                c=s.ival('cx'); e=('fn','MID$',[s.lv(s.R('bx'),'$'),s.ival('dx')]+([] if c==('imm',0x7fff) else [c]),'$');T='$'
            elif n in(0x0b,0x0c): e=('fn','LEFT$' if n==0xb else 'RIGHT$',[s.lv(s.R('bx'),'$'),s.ival('dx')],'$');T='$'
            elif n==0x0e: e=('fn','STRING$',[s.ival('bx'),s.ival('dx')],'$');T='$'
            elif n==0x0f: e=('fn','STRING$',[s.ival('bx'),s.lv(s.R('dx'),'$')],'$');T='$'
            elif n==0x2c:
                c=s.ival('cx'); e=('fn','SCREEN',[s.ival('bx'),s.ival('dx')]+([] if c==('imm',0) else [c]),'I');T='I'
            else: raise Exception('d?')
            if T=='$': r['bx']=('sexpr',e)
            elif T=='I': r['bx']=e
            else: s.fac=e
            return
        if g=='f': return s.rtf(i,p,n,o,I)
        # e statements
        b=lambda: fmt(I('bx'))
        S=lambda x: fmt(s.lv(s.R(x),'$'))
        def E(x): s.emit(p,x)
        if n==0x01: 
            E('END');return
        if n==0x02: s.emit(p,'','eof');return
        if n==0x03: return E('STOP')
        if n==0x06: s.pend={'h':'WRITE ','items':[],'w':1};return
        if n==0x07: s.pend={'h':'WRITE #'+b()+',','items':[],'w':1};return
        if n==0x04: return E('WIDTH '+b())
        if n==0x05: return E('WIDTH LPRINT '+b())
        if n==0x08: return E('RANDOMIZE')
        if n==0x09: return E('RANDOMIZE '+fmt(s.lv(s.R('bx'),'S')))
        if n==0x0c: return E('CLEAR')
        if n==0x0d: return E('RUN '+S('bx'))
        if n==0x0e: return E('CHAIN '+S('bx'))
        if n==0x11: return E('ERROR '+b())
        if n==0x12: return E('RESUME NEXT')
        if n==0x13: return E('RESUME')
        if n==0x14: return E('DEF SEG')
        if n==0x15: return E('DEF SEG='+b())
        if n==0x16: return E('RESET')
        if n==0x17: return E('DATE$='+S('bx'))
        if n==0x18: return E('TIME$='+S('bx'))
        if n==0x1c: return E('FILES '+S('bx'))
        if n==0x1d: return E('FILES')
        if n==0x20: s.mode=fmt(I('bx'));return
        if n==0x1f: s.mode=S('bx');return
        if n==0x1e:
            c=I('cx');le='' if c==('imm',0) else fmt(c)
            f=b();nm=S('dx');m=s.mode;s.mode=None
            if m in('0','1','2','3'):
                md={'0':' FOR INPUT','1':' FOR OUTPUT','2':' FOR RANDOM' ,'3':' FOR APPEND'}[m]
                if m=='2' : md=''
                return E('OPEN '+nm+md+' AS #'+f+(' LEN='+le if le else ''))
            return E('OPEN '+m+',#'+f+','+nm+(','+le if le else ''))
        if n==0x21: return E('CLOSE #'+b())
        if n==0x22: return E('CLOSE')
        if n==0x23: return E('NAME '+S('bx')+' AS '+S('dx'))
        if n==0x24: return E('KILL '+S('bx'))
        if n==0x25: return E('GET #'+b())
        if n==0x27: return E('PUT #'+b())
        if n==0x7b: s.rec=fmt(strip(s.lv(s.R('bx'),'S')));return
        if n in(0x26,0x28):
            d=I('dx')
            rc=getattr(s,'rec',None) or fmt(d); s.rec=None
            return E(('GET #' if n==0x26 else 'PUT #')+b()+','+rc)
        if n==0x2b: return E('BEEP')
        if n==0x2a: return E('WIDTH '+S('bx')+','+fmt(I('dx')))
        if n==0x29: return E('WIDTH #'+b()+','+fmt(I('dx')))
        if n==0x32: return E('CLS' if s.R('bx')==('imm',0xffff) else 'CLS '+b())
        if n in(0x33,0x34,0x35,0x42,0x43,0x44,0x59,0x5a,0x5b):
            k={3:'COLOR ',4:'LOCATE ',5:'SCREEN '}[n>>4]
            if s.lval is None: s.lval=[]
            s.lval.append('' if n in(0x34,0x43,0x5a) else b())
            if n in(0x35,0x44,0x5b):
                x=s.lval;s.lval=None;return E(k+','.join(x))
            return
        if n==0x3c: return E('KEY '+('OFF' if s.R('bx')==('imm',0) else 'ON'))
        if n==0x3d: return E('KEY '+b()+','+S('dx'))
        if n==0x51: return E('PLAY '+S('bx'))
        if n==0x5e: s.snd='SOUND '+b()+','+fmt(strip(s.lv(s.R('dx'),'S')));return
        if n==0x5f: return E(s.snd)
        if n in(0x64,0x65,0x66): return E('COM(%s) %s'%(b(),{0x64:'ON',0x65:'OFF',0x66:'STOP'}[n]))
        if n in(0x67,0x68,0x69): return E('KEY(%s) %s'%(b(),{0x67:'ON',0x68:'OFF',0x69:'STOP'}[n]))
        if n in(0x76,0x77,0x78): return E('TIMER '+{0x76:'ON',0x77:'OFF',0x78:'STOP'}[n])
        if n==0x79: return s.endprint(p)
        if n==0x7c:
            x=S('bx'); return E('SHELL'+(' '+x if x!='""' else ''))
        if n==0x7e: return E('ENVIRON '+S('bx'))
        if n==0x7f: return E('CHDIR '+S('bx'))
        if n==0x80: return E('MKDIR '+S('bx'))
        if n==0x81: return E('RMDIR '+S('bx'))
        if n==0xa1: return E('VIEW PRINT'+('' if s.R('bx')==('imm',0xffff) else ' '+b()+' TO '+fmt(I('dx'))))
        if n==0xa5: return E('POKE '+fmt(strip(s.lv(s.R('bx'),'S')))+','+fmt(I('dx')))
        if n==0x83:
            # call far follows
            nx=s.L[i+1]; m=re.match(r'call ([0-9a-f]+)h?:([0-9a-f]+)h?',nx[2])
            if not m: raise Exception('call? '+nx[2])
            sg=int(m.group(1),16);of=int(m.group(2),16)
            args=s.stk;s.stk=[]
            s.emit(p,'','call',seg=sg,off=of,args=args,pre=[])
            return 5 
        raise Exception('e?')
    def endprint(s,p):
        P=s.pend;s.pend=None
        if P is None: raise Exception('endprint')
        out=P['h'];it=P['items']
        if P.get('w'): return s.emit(p,out+','.join(x for x,_ in it))
        if len(it)==1 and it[0]==('""','\n'): return s.emit(p,out.rstrip() if not out.rstrip().endswith(',') else out.rstrip())
        for k,(x,sep) in enumerate(it):
            if k and x=='""' and sep=='\n' and len(it)>1 and False: pass
            out+=x+{'\n':'',';':';',',':','}[sep]
        s.emit(p,out)
    def rtf(s,i,p,n,o,I):
        r=s.r;E=lambda x: s.emit(p,x)
        ad=lambda x,T: s.lv(s.R(x),T)
        SD=lambda base: 'S' if (n-base)%2==0 else 'D'
        if n==0x7b or n==0x7c:
            T='S' if n==0x7b else 'D'; return s.assign(p,ad('di',T),ad('si',T))
        if n in(0x7d,0x7e):
            T='S' if n==0x7d else 'D'; return s.assign(p,ad('di',T),s.facval())
        if n in(0x6f,0x70): s.fac=ad('si','S' if n==0x6f else 'D');return
        if n in(0x71,0x72): s.tmp[o[0]-256]=s.fac;return
        # binary families
        for base,op in((0x7f,'+'),(0x87,'/'),(0x8f,'*'),(0x97,'-'),(0x9f,'cmp'),(0x23,'^')):
            if base<=n<base+8:
                k=n-base;T='S' if k%2==0 else 'D';k//=2
                F=s.fac
                if k==0: x,y=ad('si',T),ad('di',T)
                elif k==1: x,y=F,ad('di',T)
                elif k==2: x,y=ad('si',T),F
                else: x,y=s.tmp[o[0]-256],F
                if op=='cmp': s.flags_=('f',x,y,T,'')
                else: s.fac=('bin',op,x,y,T)
                return
        if n in(0xa7,0xa8): T=SD(0xa7); s.flags_=('f',ad('si',T),('num','0',T),T,'');return
        if n in(0xa9,0xaa): T=SD(0xa9); s.flags_=('f',s.fac,('num','0',T),T,'');return
        if n in(0xab,0xac): T=SD(0xab); s.fac=('bin','*',ad('si',T),('num',str(1<<o[0]),T),T);return
        if n in(0xad,0xae): T=SD(0xad); s.fac=('bin','*',s.fac,('num',str(1<<o[0]),T),T);return
        if n in(0xaf,0xb0): T=SD(0xaf); s.fac=('un','-',ad('si',T),T);return
        if n in(0xb1,0xb2): T=SD(0xb1); s.fac=('un','-',s.fac,T);return
        if n in(0x2b,0x2c): T=SD(0x2b); s.fac=('fn','ABS',[ad('si',T)],T);return
        if n in(0x2d,0x2e): T=SD(0x2d); s.fac=('fn','ABS',[s.fac],T);return
        if n in(0x2f,0x30): T=SD(0x2f); s.fac=('fn','SGN',[ad('si',T)],T);return
        if n in(0x31,0x32): T=SD(0x31); s.fac=('fn','SGN',[s.fac],T);return
        if n in(0x1d,0x1e): r['bx']=ad('si',SD(0x1d));return
        if n in(0x1f,0x20): r['bx']=s.fac;return
        if n in(0x19,0x21): r['bx']=('cvt','I',ad('si','S'));return
        if n in(0x1a,0x22): r['bx']=('cvt','I',s.fac);return
        if n==0x73: s.fac=('cvt','D',ad('si','S'));return
        if n==0x74: s.fac=('cvt','D',s.fac);return
        if n==0x75: r['bx']=('cvt','I',ad('si','S'));return
        if n==0x76: r['bx']=('cvt','I',ad('si','D'));return
        if n in(0x77,0x78): r['bx']=('cvt','I',s.fac);return
        if n==0x79: s.fac=('cvt','S',ad('si','D'));return
        if n==0x7a: s.fac=('cvt','S',s.fac);return
        if n==0x56: s.fac=('cvt','D',s.ival('bx'));return
        if n==0x57: s.fac=('cvt','S',s.ival('bx'));return
        if n==0x55:
            r['bx']=('sexpr',('bin','+',ad('ax','$'),ad('bx','$'),'$'));return
        if n==0x62: s.flags_=('f',ad('ax','$'),ad('bx','$'),'$','');return
        if n==0x61: return s.assign(p,ad('dx','$'),ad('bx','$'))
        if n==0xba: r['bx']=('fn','LEN',[ad('bx','$')],'I');return
        if n==0xbb: r['bx']=('fn','ASC',[ad('bx','$')],'I');return
        if n==0x15: r['bx']=('sexpr',('fn','VARPTR$',[('raw','V%x'%s.R('bx')[1],'S')],'$'));return
        if n==0x5b: return E('LSET '+fmt(ad('dx','$'))+'='+fmt(ad('bx','$')))
        if n==0x0a: return E('RSET '+fmt(ad('dx','$'))+'='+fmt(ad('bx','$')))
        if n==0x5c:
            c=I('ax'); return E('MID$('+fmt(ad('dx','$'))+','+fmt(I('cx'))+('' if c==('imm',0x7fff) else ','+fmt(c))+')='+fmt(ad('bx','$')))
        if n==0xbc: s.pend={'h':'PRINT ','items':[]};return
        if n==0xc0: s.pend={'h':'LPRINT ','items':[]};return
        if n==0xbd: s.pend={'h':'PRINT USING '+fmt(ad('bx','$'))+';','items':[]};return
        if n==0xbe: s.pend={'h':'PRINT #'+fmt(I('bx'))+',','items':[]};return
        if n==0xbf: s.pend={'h':'PRINT #'+fmt(I('dx'))+',USING '+fmt(ad('bx','$'))+';','items':[]};return
        if 0x63<=n<=0x6e:
            k=n-0x63;T='SDI$'[k%4];sep=',;\n'[k//4]
            e=s.ival('bx') if T=='I' else ad('bx',T)
            if s.pend and s.pend.get('tab'):
                x=s.pend.pop('tab')
                if e==('str',''): s.pend['items'].append((x,sep));return
                s.pend['items'].append((x,';'))
            s.pr(e,sep);return
        if n==0x37: s.pend['tab']='TAB('+fmt(I('bx'))+')';return
        if n==0x35: s.pend['tab']='SPC('+fmt(I('bx'))+')';return
        if n==0xb3: s.fld=['FIELD #'+fmt(I('bx')),None];s.fieldacc=[];return
        if n==0xb4:
            s.fieldacc.append(fmt(I('dx'))+' AS '+fmt(ad('bx','$')))
            if i+1<len(s.L):
                j=i+1
                while s.L[j][2].startswith(('mov ','xchg ','xor ','nop')) and s.L[j][0] not in s.targets and '[' not in s.L[j][2]: j+=1
                if s.L[j][2]=='f.b4' : return
            return E(s.fld[0]+','+','.join(s.fieldacc))
        if n==0xb5:
            s.inp=[fmt(ad('bx','$')),o[0]];s.infile=None;s.ivars=[];return
        if n==0xb6: s.infile=fmt(I('bx'));s.inp=None;s.ivars=[];return
        if n==0xb7: s.itypes=[TY[x] for x in o[1:]];return
        def ihead(li):
            if s.infile is not None: return ('LINE ' if li else '')+'INPUT #'+s.infile+','
            pr,fl=s.inp
            h=('LINE ' if li else '')+'INPUT '+('; ' if fl&1 else '')
            if li: return h+(pr+';' if pr!='""' else '')
            if pr=='""' and not fl&2: return h
            return h+pr+(',' if fl&2 else ';')
        if n==0x5a: return E(ihead(1)+fmt(ad('bx','$')))
        if n in(0xb8,0xb9):
            T=s.itypes[len(s.ivars)]
            if n==0xb9: s.ivars.append(s.far)
            else: s.ivars.append(fmt(ad('bx',T)))
            if len(s.ivars)==len(s.itypes): return E(ihead(0)+','.join(s.ivars))
            return
        if n in(0x0d,0x0e,0x0f,0x10):
            T={0xd:'S',0xe:'D',0xf:'I',0x10:'$'}[n]
            return E('READ '+(s.far if s.R('bx')==('imm',0xffff) else fmt(ad('bx',T))))
        if n==0x33: return E('RESTORE')
        if n==0x11: return E('SWAP '+fmt(ad('di','S'))+','+fmt(ad('si','S')))
        if n==0x12: return E('SWAP '+fmt(ad('di','D'))+','+fmt(ad('si','D')))
        if n==0x13: return E('SWAP '+fmt(ad('di','I'))+','+fmt(ad('si','I')))
        if n==0x14: return E('SWAP '+fmt(ad('di','$'))+','+fmt(ad('si','$')))
        if n==0x02:
            d=s.R('dx')
            if d==('imm',0): return E('ON ERROR GOTO 0')
            return s.emit(p,'ON ERROR GOTO @%04x'%d[1],'ref',target=d[1])
        if n==0x09: d=s.R('bx'); return s.emit(p,'RESUME @%04x'%d[1],'ref',target=d[1])
        if n==0x04: d=s.R('dx'); return s.emit(p,'ON KEY(%s) GOSUB @%04x'%(fmt(I('bx')),d[1]),'ref',target=d[1])
        if n==0x03: d=s.R('dx'); return s.emit(p,'ON COM(%s) GOSUB @%04x'%(fmt(I('bx')),d[1]),'ref',target=d[1])
        if n==0x07: d=s.R('dx'); return s.emit(p,'ON TIMER(%s) GOSUB @%04x'%(fmt(ad('bx','S')),d[1]),'ref',target=d[1])
        if n==0x58: tg=struct.unpack('<H',o)[0]; return s.emit(p,'GOSUB @%04x'%tg,'gosub',target=tg)
        if n==0x60: return E('RETURN')
        if n==0x5f: s.retl=1;return
        if n in(0x5d,0x5e):
            tg=[x[0] for x in struct.iter_unpack('<H',o[1:])]
            return s.emit(p,'ON '+fmt(I('bx'))+(' GOTO ' if n==0x5e else ' GOSUB ')+','.join('@%04x'%x for x in tg),'ref',targets=tg)
        # arrays
        if n in(0x43,0x44,0x45,0x46,0x4f,0x50,0x51,0x52):
            T='SDI$'[(n-0x43)%4 if n<0x47 else (n-0x4f)%4]
            nd=o[0]; d=s.R('bx')
            a=s.stk[-nd:]; s.stk=s.stk[:-nd]
            if d[0]=='imm':
                s.dyn.setdefault(d[1],('Y%04X'%d[1],T,nd)); nm=s.dyn[d[1]][0]+SUF[T]
            else:
                nm=s.dynelem(('bp',d[1]),0,[],T)[1]
            ds=[]
            for x in a:
                x=s.norm(x)
                if x[0]=='imm': x=('imm',x[1]-1)
                elif x[0]=='bin' and x[1]=='+' and x[3]==('imm',1): x=x[2]
                elif x[0]=='bin' and x[1]=='+' and x[3][0]=='imm': x=x[:3]+(('imm',x[3][1]-1),)+x[4:]
                else: x=('bin','-',x,('imm',1),'I')
                ds.append(fmt(strip(x)))
            kw='DIM ' if n<0x47 else 'REDIM ' 
            return s.emit(p,kw+nm+'('+','.join(ds)+')',rt=n)
        if 0x4b<=n<=0x4e:
            T='SDI$'[n-0x4b];b=s.R('di')[1];c=s.R('cx')[1]
            s.erased[b]=(T,c//SZ[T])
            nm=s.arrays[b][0] if b in s.arrays else 'A%04X'%b+SUF[T]
            return E('ERASE '+nm)
        if n in(0x47,0x48,0x49,0x4a):
            d=s.R('di'); T='SDI$'[n-0x47]
            nm=(s.dyn.get(d[1],('Y%04X'%d[1],T,1))[0]) if d[0]=='imm' else s.dynelem(('bp',d[1]),0,[],T)[1].rstrip('#%$')
            return E('ERASE '+nm+SUF[T])
        if n in(0xc4,0xc5,0xc6,0xc7):
            d=s.R('bx');desc=d[1] if d[0]=='imm' else ('bp',d[1])
            c,tm=s.lin(s.R('dx'))
            T=None
            if isinstance(desc,tuple): T=s.cfg.get('ptypes',{}).get('%04x.%d'%(s.curproc,desc[1]))
            elif desc in s.dyn: T=s.dyn[desc][1]
            if T is None:
                # from scale
                sc=min([m[0] for m,_ in tm] or [4]); T={2:'I',4:'S',8:'D'}.get(sc&-sc,'S')
            e=s.dynelem(desc,c,tm,T)
            if n==0xc4:
                if T=='I': r['ax']=e
                else: s.fac=e
                return
            if n==0xc5: return s.assign(p,e,s.ival('ax') if T=='I' else s.facval())
            if n==0xc6: s.far=fmt(e);return
            return E('SWAP '+fmt(e)+','+s.far)
        if n==0x53: s.emit(p,'SUB','sub');s.curproc=p;return
        if n==0x54: s.emit(p,'END SUB','endsub');return
        if n==0x39 or n==0x3a: s.emit(p,'DEFFN%02x'%n,'fnx');return
        raise Exception('f?')
if __name__=='__main__':
    f=sys.argv[1];ix=int(sys.argv[2])
    M=Module(f,ix)
    M.autorun()
    for x in M.items: print('%04x'%x['ip'],x['text'] if x['kind']!='call' else 'CALL %x:%x %r'%(x['seg'],x['off'],x['args']))
    print('errors',M.err); print('\n'.join(M.warn[:20]))
