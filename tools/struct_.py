"""Turn decompiler items into structured BASIC text."""
import sys,os,re
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from decomp import *
class Out:
    def __init__(s,M):
        s.M=M;s.items=[x for x in M.items];s.lines=[];s.used=set()
        s.byip={}
        for i,x in enumerate(s.items): s.byip.setdefault(x['ip'],i)
        s.ips=[x['ip'] for x in s.items]
        s.lab={};s.nolab=set();s.exitto=[];s.cc={x[0] for x in M.L if x[2]=='int3'} if M.ev and M.tab else set();s.vstep=set();s.gotos=set(M.cfg.get('gotos',()))
    def idx(s,ip):
        """item index starting at ip (skipping nop/int3)"""
        if ip in s.byip: return s.byip[ip]
        for q in range(ip,ip+3):
            if q in s.byip and all(c in(0x90,0xcc) for c in s.M.code[ip:q]): return s.byip[q]
        return None
    def L(s,ip):
        if s.cc:
            if ip in s.cc: s.used.add(ip);return '@%04x'%ip
            s.nolab.add(ip)
        i=s.idx(ip)
        k=s.items[i]['ip'] if i is not None else ip
        s.used.add(k); return '@%04x'%k
    def put(s,ip,text,ind): s.lines.append([ip,text,ind])
    def put(s,ip,text,ind):
        while ip is not None and s.dims and s.dims[0][0]<=ip and ind==0:
            s.lines.append([None,s.dims.pop(0)[1],ind])
        s.lines.append([ip,text,ind])
    def text(s,x): return re.sub(r'@([0-9a-f]{4})',lambda m:s.L(int(m.group(1),16)),x['text'])
    def block(s,lo,hi,ind):
        I=s.items;i=lo
        while i<hi:
            x=I[i];k=x['kind']
            if i not in s.dodone:
                c=[j for j in range(i,hi) if I[j]['kind'] in('jif',) and s.idx(I[j]['target'])==i and j not in s.forj]
                if c and s.isloop(x['ip']):
                    s.dodone.add(i);j=c[-1]
                    s.put(None,'DO',ind); s.block(i,j,ind+1)
                    cc=I[j]['cond']
                    s.put(I[j]['ip'],'LOOP '+('UNTIL '+fmt(strip(cc[1])) if cc[0]=='nt' else 'WHILE '+fmt(strip(cc))),ind)
                    i=j+1;continue
            if k=='goto':
                f=s.tryfor(i,hi,ind)
                if f: i=f;continue
                if i+1<hi and I[i+1]['kind']=='sub':
                    e=s.idx(x['target'])
                    s.sub(i+1,e,ind); i=e;continue
                if s.exitto and hasattr(s.M,'num') and s.idx(x['target'])==s.exitto[-1] and (x['target'] not in s.cc or x['ip'] in s.M.cfg.get('exitfor',())):
                    s.put(x['ip'],'EXIT FOR',ind);i+=1;continue
                if hasattr(s.M,'num') and s.idx(x['target']) is not None and I[s.idx(x['target'])]['kind']=='endsub' and x['target'] not in s.M.num:
                    s.put(x['ip'],'EXIT SUB',ind);i+=1;continue
                s.put(x['ip'],'GOTO '+s.L(x['target']),ind);i+=1;continue
            if k=='if':
                t=s.idx(x['target'])
                if x['ip'] in s.gotos and s.idx(x['target']) is not None:
                    s.put(x['ip'],'IF '+fmt(strip(neg(x['cond'])))+' THEN '+s.L(x['target']),ind);i+=1;continue
                if x['cond'][0]=='nt':
                    s.put(x['ip'],'IF '+fmt(strip(x['cond'][1]))+' THEN '+s.L(x['target']),ind);i+=1;continue
                c=fmt(strip(x['cond']))
                if t is not None and i<t<=hi:
                    # WHILE?
                    if x['ip'] not in s.M.cfg.get('nowhile',()) and x['ip'] not in getattr(s.M,'num',{}) and t-1>i and I[t-1]['kind']=='goto' and s.idx(I[t-1]['target'])==i and I[t-1]['ip']>x['ip'] or t-1==i:
                        if t-1>i:
                            s.put(x['ip'],'WHILE '+c,ind);s.block(i+1,t-1,ind+1);s.put(I[t-1]['ip'],'WEND',ind);i=t;continue
                    z=I[t-1];el=None
                    if t-1>i and z['kind']=='goto' and not s.isforgoto(t-1):
                        y=s.idx(z['target'])
                        if y is not None and t<y<=hi and not s.noelse(z) and (s.items[y]['ip'] not in getattr(s.M,'num',{}) or z['ip'] in s.M.cfg.get('else',())) and not (hasattr(s.M,'num') and any(I[j]['kind'] in('if','jif') and s.idx(I[j]['target'])==t for j in range(i+1,t-1))): el=y
                    s.put(x['ip'],'IF '+c+' THEN',ind)
                    fe=s.M.cfg.get('felse',{}).get(x['ip'])
                    if fe:
                        el=s.idx(fe);s.block(i+1,t,ind+1);s.put(None,'ELSE',ind);s.block(t,el,ind+1);s.put(None,'END IF',ind);i=el;continue
                    if el and hasattr(s.M,'num') and I[t-2]['kind']=='goto' and t-2>i and not (s.exitto and s.idx(I[t-2]['target'])==s.exitto[-1]):
                        # THEN part ends in GOTO yet the ELSE jump was emitted: single-line IF..THEN..ELSE
                        sv=s.lines;s.lines=[];s.block(i+1,t-1,0);A=s.lines;s.lines=[];s.block(t,el,0);B=s.lines;s.lines=sv
                        if all(not re.match(r'(IF|FOR|WHILE|DO|SUB|ELSE)\b',q[1]) or q is A[-1] and 0 for q in A+B):
                            
                            R=set(a for a,b in s.M.tab);nn=lambda L:':'.join(q[1] if q[0] in R or len(L)>1 else re.sub(r'^GOTO (?=@)','',q[1]) for q in L)
                            s.lines[-1][1]+=' '+nn(A)+' ELSE '+nn(B)
                            i=el;continue
                    if el:
                        s.block(i+1,t-1,ind+1);s.put(z['ip'],'ELSE',ind);s.block(t,el,ind+1);s.put(None,'END IF',ind);i=el
                    else:
                        s.block(i+1,t,ind+1);s.put(None,'END IF',ind);i=t
                    continue
                s.put(x['ip'],'IF '+fmt(strip(neg(x['cond'])))+' THEN '+s.L(x['target']),ind);i+=1;continue
            if k=='jif':
                c=x['cond']; c=('bin','=',c[1],('imm',0),'I') if c[0]=='nt' and 0 else c
                s.put(x['ip'],'IF '+fmt(strip(c))+' THEN '+s.L(x['target']),ind);i+=1;continue
            if k=='sub':
                e=next(j for j in range(i,len(I)) if I[j]['kind']=='endsub')+1
                s.sub(i,e,ind);i=e;continue
            if k=='endsub': s.put(x['ip'],'END SUB',ind-1);i+=1;continue
            if k=='call': s.put(x['ip'],s.call(x),ind);i+=1;continue
            if k=='eof': i+=1;continue
            s.put(x['ip'],s.text(x),ind);i+=1
    def isloop(s,ip): return ip%2==0 and ip not in s.M.cfg.get('noloop',())
    def noelse(s,z): return z['ip'] in s.M.cfg.get('noelse',())
    def isforgoto(s,i): return s.forinfo(i) is not None
    def forinfo(s,i):
        I=s.items;x=I[i];T=x['target']
        if s.idx(T) is not None and T in s.byip: return None
        for k in range(i+1,len(I)):
            if I[k]['ip']<T<=I[k]['end']: break
            if I[k]['ip']>T: return None
        else: return None
        if k+4<len(I) and I[k+1]['kind']=='if' and I[k+2]['kind'] in('jif','if') and s.idx(I[k+2]['target'])==i+1 and I[k+3]['kind']=='goto' and I[k+4]['kind'] in('jif','if') and s.idx(I[k+4]['target'])==i+1:
            s.vstep.add(k); return k
        if k+1<len(I) and I[k+1]['kind'] in('jif','if') and s.idx(I[k+1]['target'])==i+1: return k
        return None
    def tryfor(s,i,hi,ind):
        k=s.forinfo(i)
        if k is None: return None
        I=s.items;inc=I[k]['text'];c=fmt(strip(I[k+1]['cond']))
        m=re.fullmatch(r'([^=]+)=(.*)',inc);v=m.group(1);e=m.group(2)
        assert e.startswith(v),inc
        st=e[len(v):]; 
        st=st.lstrip('+') or '0'
        vs=k in s.vstep
        cc=I[k+(4 if vs else 1)]['cond']; a,b=fmt(strip(cc[2])),fmt(strip(cc[3])); lim=b if a==v else a
        fip=I[i]['ip'];q0=len(s.lines);L0=s.lines[-2:]
        init=fmt(strip(I[i]['init_i'] if v.endswith('%') else I[i]['init_f']))
        if vs and s.lines:
            mm=re.fullmatch(re.escape(st)+r'=(.*)',s.lines[-1][1])
            if mm: st=mm.group(1);s.M.fortmp.add(mm.group(0).split('=')[0]);s.lines.pop()
        # limit temporary
        if s.lines:
            mm=re.fullmatch(re.escape(lim)+r'=(.*)',s.lines[-1][1])
            if mm: lim=mm.group(1);s.lines[-1][1]=None;s.M.fortmp.add(mm.group(0).split('=')[0]);s.lines.pop()
        if len(s.lines)<q0 and hasattr(s.M,'num'): fip=L0[len(s.lines)-q0][0] or fip
        s.put(fip,'FOR %s=%s TO %s'%(v,init,lim)+('' if st=='1' else ' STEP '+st),ind)
        s.exitto.append(k+(5 if vs else 2));s.block(i+1,k,ind+1);s.exitto.pop(); s.put(I[k]['ip'],'NEXT '+v,ind)
        return k+(5 if vs else 2)
    def sname(s,seg,off): return s.M.cfg.get('subs',{}).get((seg,off)) or 'S%X%04X'%(seg,off)
    def call(s,x):
        nm=s.sname(x['seg'],x['off']); v=x['args'][::-1]; a=[];k=0; M=s.M
        off=6; PT=s.ptypes(x['seg'],x['off'])
        while k<len(v):
            def im(j): return v[j][1] if j<len(v) and v[j][0]=='imm' else None
            if im(k+1) and 0x180<im(k+1)<0x400 and im(k+1)&0x80 and im(k+3)==0:
                a.append(M.arrays[v[k][1]][0]+'()'); n=4+(im(k+1)>>8); k+=n;off+=2*n;continue
            T=PT.get(off)
            if v[k][0]=='imm':
                A=v[k][1]
                if T is None or T.endswith('()'): T=sorted(M.types.get(A,{'S'}))[0]
                elif hasattr(M,'num') and len(M.types.get(A,()))==1 and T not in M.types[A]: T=min(M.types[A]);print('argtype %x %s'%(A,T))
                a.append(fmt(M.lv(v[k],T)))
            elif v[k][0]=='param':
                a.append(M.pname_(x['proc'],v[k][1],0)+SUF[M.params.get(x['proc'],{}).get(v[k][1],T or 'S')])
            else:
                e=M.lv(v[k],T or 'S');f=fmt(e)
                if e[0]=='num' and e[2]=='S' and re.fullmatch(r'-?\d+',f) and hasattr(M,'num'): f+='!'
                a.append(f)
            k+=1;off+=2
        return 'CALL '+nm+('('+','.join(a[::-1])+')' if a else '')
    def tabrules(s,out):
        """choose the statement layout from the /E line table: THEN n / THEN GOTO n, labels on their own line"""
        from collections import Counter
        R=Counter(a for a,b in s.M.tab);r=[];j=0;ips=out.ips;own=s.M.cfg.get('own',());blk=s.M.cfg.get('blk',());s.coll=[];s.numl=[]
        def nxt(k):
            while k<len(out) and ips[k] is None: k+=1
            if k==len(out): return None
            e=ips[k]
            while e-1 in s.cc: e-=1
            return e
        one=s.M.cfg.get('one',());s.ifs=[]
        # lines -> tree: ['L',ip,text] or ['I',ip,text,then,else ip,else,end ip]
        def num(ln): return ln[:5].strip()!='' or (ln and ln[0]!=' ')
        def parse(j,stop):
            L=[]
            while j<len(out):
                t=out[j].strip()
                if not num(out[j]) and stop and t in stop: return L,j
                w=re.sub(r'^\d+ +','',t) if num(out[j]) else t
                if re.match(r'IF\b',w) and t.endswith(' THEN'):
                    A,k=parse(j+1,('ELSE','END IF'));B=None;ei=None
                    if out[k].strip()=='ELSE': ei=ips[k];B,k=parse(k+1,('END IF',))
                    L.append(['I',ips[j],out[j],A,ei,B,nxt(k+1)]);j=k+1
                else:
                    if re.match('REDIM ',t) and L and L[-1][0]=='L' and L[-1][2].strip().startswith('REDIM ') and not R[ips[j]]: L[-1][2]+=','+t[6:]
                    elif re.match('CLOSE #',t) and L and L[-1][0]=='L' and L[-1][2].strip().startswith('CLOSE #') and not R[ips[j]]: L[-1][2]+=','+t[6:]
                    else: L.append(['L',ips[j],out[j]])
                    j+=1
            return L,j
        T,_=parse(0,None)
        def st(x):
            t=x[2].strip();m=re.fullmatch(r'GOTO (\d+)',t)
            return t,(m and not R[x[1]] and m.group(1))
        def single(L,outerelse):
            """text of a statement list on one line, or None"""
            r=[]
            for q,x in enumerate(L):
                if num(x[2]) : return None
                if x[0]=='I':
                    if q<len(L)-1: return None
                    y=join(x)
                    if y is None or (outerelse and x[5] is None): return None
                    r.append(y.strip());continue
                t,n=st(x)
                if re.match(r'(FOR|WHILE|NEXT|WEND|SUB|END SUB|DATA|SHARED)\b',t): return None
                r.append(n if n and len(L)==1 else t)
            return ':'.join(r) if r else None
        def join(x):
            a=single(x[3],x[5] is not None)
            if a is None: return None
            if x[5] is None: return x[2]+' '+a
            b=single(x[5],False)
            return None if b is None else x[2]+' '+a+' ELSE '+b
        def simple(x): return x[5] is None and len(x[3])==1 and x[3][0][0]=='L'
        elif_=s.M.cfg.get('elif',())
        def emit(L,ei=None):
            for x in L:
                if x[0]=='I':
                    j=join(x);on=x[1] in one or simple(x) and x[1] not in blk
                    s.ifs.append((x[1],x[6],j is not None,on,x[4],not x[3],x[5][0][1] if x[5] and len(x[5])==1 and x[5][0][0]=='I' and not num(x[5][0][2]) else None))
                    if j is not None and on: line(x[1],j);continue
                    line(x[1],x[2]);emit(x[3])
                    ind=' '*(len(x[2])-len(x[2].lstrip())) if not num(x[2]) else re.match(r'\S+( *)',x[2]).group(0)
                    ind=' '*len(ind)
                    while x[5] and len(x[5])==1 and x[5][0][0]=='I' and x[5][0][1] in elif_:
                        y=x[5][0];r.append((x[4],None,ind+'ELSE'+y[2].strip()));s.ifs.append((y[1],None,False,False,y[4],not y[3],None))
                        if y[5] and len(y[5])==1 and y[5][0][0]=='I': s.ifs[-1]=s.ifs[-1][:6]+(y[5][0][1],)
                        emit(y[3]);x=y[:6]+[x[6]]
                    if x[5] is not None: r.append((x[4],None,ind+'ELSE'));emit(x[5])
                    r.append((None,x[6],ind+'END IF'))
                else: line(x[1],x[2])
        def line(ip,ln):
            if ip in s.M.cfg.get('sublab',{}) and ln.strip().startswith('SUB '): r.append((ip,None,'%-6d'%s.M.cfg['sublab'][ip]+ln.strip()));return
            m=re.match(r'(\d+) +(\S.*)',ln)
            if m:
                q=ip
                while q in s.cc: q+=1
                s.numl.append(ip)
                if s.cc and R[q] or ip in own: r.append((None,None,m.group(1)));ln='     '+ln[5:] if len(m.group(1))<5 else '     '+m.group(2)
            r.append((ip,None,ln))
        emit(T)
        s.lst=[x if isinstance(x,tuple) else (None,None,x) for x in r]
        return [x[2] for x in s.lst]
    def ptypes(s,seg,off):
        X=s.M.cfg.get('ext',{}).get((seg,off))
        if X is not None: return X
        for p in s.M.procs:
            if p==off: return s.M.params.get(p,{})
        return {}
    def sub(s,i,e,ind):
        I=s.items;M=s.M;p=I[i]['ip'];P=M.procs[p];pt=M.params.get(p,{})
        seg=s.M.cfg.get('segs',[0])[M.ix]
        o=6;pl=[]
        while o<6+P['n']:
            if o in P['arr']:
                nd=P['arr'][o]; T=pt.get(o,'S()')[0]
                pl.append(M.pname_(p,o,1)+SUF[T]+'(%d)'%nd);o+=8+2*nd
            else: pl.append(M.pname_(p,o,0)+SUF[pt.get(o,'S')]);o+=2
        s.put(p,'SUB '+s.sname(seg,p)+('('+','.join(pl[::-1])+')' if pl else '')+' STATIC',ind)
        sh=[n for n,u in M.uses.items() if p in u and len(u)>1 and not s.common(n)]
        for k in range(0,len(sh),8): s.put(None,'SHARED '+','.join(sh[k:k+8]),ind+1)
        s.block(i+1,e,ind+1)
    def common(s,n):
        M=s.M
        if n.endswith('()'):
            return n[:-2] in [x[0] for x in M.arrays.values()]  # DIM SHARED
        a=M.addr.get(n)
        return a and a[0]<0x1850+M.w[8]
    def render(s,num=None):
        s.M.fortmp=set();s.dodone=set();s.dims=sorted([x for x in decls(s.M,s) if x[0] is not None],key=lambda x:x[0]);s.forj=set();s.M.pn={}
        for i,x in enumerate(s.items):
            if x['kind']=='goto':
                k=s.forinfo(i)
                if k is not None: s.forj|={k+1,k+4} if k in s.vstep else {k+1}
        s.block(0,len(s.items),0)
        # one-line IFs
        L=[x for x in s.lines]
        labs=sorted(s.used)
        num=num or s.M.cfg.get('num',{})
        lab={ip:str(num.get(ip) or (100+10*k)) for k,ip in enumerate(labs)}
        if hasattr(s.M,'num'):
            for ip in labs:
                lab[ip]=str(num[ip]) if ip in num else 'L%04X'%ip
        out=OutL()
        done=set();al=s.M.cfg.get('alab',());xl=set(s.M.cfg.get('xlab',()))
        for ip in al: lab[ip]='L%04X'%ip
        fl=s.M.cfg.get('labels',())
        for ip,_,_ in L:
            if ip in fl and ip not in lab and not s.cc: lab[ip]=str(num.get(ip) or 20000+ip)
        for n,(ip,t,ind) in enumerate(L):
            pre=''
            if s.cc and ip is not None and ip not in done:
                q=ip;c=[]
                while q-1 in s.cc: q-=1;c.insert(0,q)
                if ip in s.cc: # item starts on the int3 itself
                    q=ip
                    while q in s.cc: c.append(q);q+=1
                if c:
                    done.add(ip)
                    for q in c:
                        out.ip=q;done.add(q);lab[q]=lab.get(q) or (str(num[q]) if q in num else 'L%04X'%q)
                        if lab[q][0]=='L': out.append(lab[q]+':')
                        elif q!=c[-1]: out.append(lab[q])
                        else: pre=lab[q]
            if ip in s.M.cfg.get('dimat',{}):
                b=[x for x in s.M.arrays if x>=0x1850+s.M.w[8]];out.ip=None
                if ip not in done or ip in lab: out.append('     '+'  '*ind+'DIM '+','.join('%s(%s)'%(s.M.arrays[x][0],','.join(str(d-1) for d in s.M.arrays[x][2])) for x in sorted(b)))
            if ip in xl: xl.discard(ip);out.append('L%04X:'%ip)
            if ip in lab and ip not in done and not s.cc: 
                done.add(ip)
                if lab[ip][0]=='L': out.append(lab[ip]+':')
                else: pre=lab[ip]+(':' if ip in al else '')
            t=re.sub(r'@([0-9a-f]{4})',lambda m:lab[int(m.group(1),16)],t)
            out.ip=ip;out.append((pre+' '*max(1,5-len(pre)) if pre else '     ')+'  '*ind+t)
        s.missing=[hex(a) for a in labs if a not in done]+['nolab %x'%a for a in sorted(s.nolab)]
        # collapse simple IF blocks
        if hasattr(s.M,'num'): return s.tabrules(out)
        r=[];j=0
        while j<len(out):
            if out[j].endswith(' THEN') and j+2<len(out) and out[j+2].strip()=='END IF' and out[j+1][:5].strip()=='' and out[j+2][:5].strip()=='' and not re.match(r'(IF|FOR|WHILE|NEXT|WEND|SUB)\b',out[j+1].strip()):
                r.append(out[j]+' '+out[j+1].strip());j+=3
            else: r.append(out[j]);j+=1
        return r
class OutL(list):
    """list of text lines remembering the code address each line was made from"""
    def __init__(s): list.__init__(s);s.ips=[];s.ip=None
    def append(s,x): list.append(s,x);s.ips.append(s.ip)
def wrap(l):
    r=[]
    while len(l)>240:
        k=l.rfind(',',0,200)+1
        if k<20 or l[:k].count(chr(34))%2:
            k=200
            while l[k]!=' ' or l[:k].count('"')%2: k-=1
        r.append(l[:k]+' _'); l='       '+l[k:]
    return r+[l]
def neg(c):
    c=strip(c)
    if c[0]=='bin' and c[1] in NEG: return (c[0],NEG[c[1]])+c[2:]
    return ('un','NOT',c,'I') if False else ('bin','=',c,('imm',0),'I')
def decls(M,o):
    ce=0x1850+M.w[8];sh=' SHARED' if M.procs else '';L=[]
    for b,(nm,t,d) in sorted(M.arrays.items()): 
        if M.cfg.get('dimat') and b>=ce: continue
        t_='DIM%s %s(%s)'%(sh,nm,','.join(str(x-1) for x in d))
        L.append((None if hasattr(M,'num') else M.dimpos(b),t_))
    if M.w[8]:
        ent={}
        for b,(nm,t,d) in M.arrays.items():
            n=SZ[t]
            for x in d:n*=x
            if b<ce: ent[b]=(nm+'()',n)
        for a,ts in M.types.items():
            if 0x1850<=a<ce:
                for t in sorted(ts): ent[a]=(M.name_(a,t),SZ[t])
                if len(ts)>1: print('type clash %x %s'%(a,ts))
        a=0x1850;c=[]
        for b in sorted(ent)+[ce]:
            if b<a: print('overlap %x'%b)
            while a<b:
                if b-a>=4: c.append('Z%04X'%a);a+=4
                else: c.append('Z%04X%%'%a);a+=2
            if b<ce: c.append(ent[b][0]);a=b+ent[b][1]
        if hasattr(M,'num'):
            L=[(None,L[0][1]+''.join(','+x[1].split(None,2 if sh else 1)[-1] for x in L[1:]))]
            c=[','.join(c)];
        for k in range(0,len(c),12): L.append((None,'COMMON%s '%sh+','.join(c[k:k+12])))
    return L
def getcfg(exe,ix):
    import cfg as C,json
    b=os.path.basename(exe)[:-4]
    c=dict(C.CFG.get((b,ix),{}))
    j=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','work','auto','%s.%d.json'%(b,ix))
    if os.path.exists(j):
        for k,v in json.load(open(j)).items(): c[k]=set(v)
    return c
def main(exe,ix,out,cfg=None):
    if cfg is None: cfg=getcfg(exe,ix)
    M=Module(exe,ix,cfg); M.autorun(); o=Out(M); ls=o.render()
    head=[x for ip,x in decls(M,o) if ip is None]
    ls=['     '+x for x in head]+ls
    ls=[y for x in ls for y in wrap(x)]
    open(out,'w').write('\n'.join(ls)+'\n')
    print('err',M.err,'missing',o.missing,'warn',M.warn[:5]); return M,o
if __name__=='__main__': main(sys.argv[1],int(sys.argv[2]),sys.argv[3])
