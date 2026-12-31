"""Linear disassembler for QB3 generated code with inline runtime-call operands."""
import sys,os,struct
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','work','pylib'))
import iced_x86 as I
fmt=I.Formatter(I.FormatterSyntax.NASM); fmt.hex_prefix='';fmt.hex_suffix='h';fmt.uppercase_hex=False;fmt.leading_zeros=False;fmt.branch_leading_zeros=False
ONE={'f.b5','f.ab','f.ac','f.ad','f.ae','f.43','f.44','f.45','f.46','f.4f','f.50','f.51','f.52'}
TEMP={'f.%02x'%x for x in (0x71,0x72,0x85,0x86,0x8d,0x8e,0x95,0x96,0x9d,0x9e,0xa5,0xa6,0x29,0x2a)}
def dis(code,start,end,q=False,temp=None):
    """yield (pos,len,text,operands-bytes)"""
    p=start;out=[]
    while p<end:
        if code[p]==0xcd and code[p+1] in (0x3d,0x3e,0x3f):
            n='%s.%02x'%('def'[code[p+1]-0x3d],code[p+2]);l=3
            if q and code[p+3:p+5]==b'\x90\x90': l+=2
            o=b''
            if n in ONE or n in TEMP or (n in (temp or ())): o=code[p+l:p+l+1]
            elif n=='f.b7': o=code[p+l:p+l+1+code[p+l]]
            elif n=='f.58': o=code[p+l:p+l+2]
            elif n in('f.5d','f.5e'): o=code[p+l:p+l+1+2*code[p+l]]
            l+=len(o)
            out.append((p,l,n,o));p+=l;continue
        i=I.Decoder(16,code[p:min(end+8,p+16)],ip=p).decode()
        out.append((p,i.len or 1,fmt.format(i).replace('word ','').replace('short ','').replace('near ',''),None));p+=i.len or 1
    return out
