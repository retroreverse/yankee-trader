CFG={
 ('YT-INIT',0):{'arrays':{0x185a:('A185A%','I',[3001,6])}},
 ('YTCONFIG',0):{'num':{0x1df1:65000},'arrays':{0x18e6:('A18E6$','$',[51,4])}},
 ('YTMAINT',0):{'arrays':{0x18f4:('A18F4','S',[101,2]),0x1cfa:('A1CFA','S',[3001,2]),0x1c36:('Z1C36','S',[7])}},
 ('RMT-INIT',0):{'arrays':{0x1856:('A1856','S',[52])}},
 ('LOCAL',0):{'xlab':[0x130]},
}
YTC={0x185c:('A185C','S',[4]),0x1898:('A1898','S',[7]),0x18b8:('A18B8','S',[31]),0x19f0:('A19F0#','D',[10]),0x1a44:('A1A44','S',[10]),
 0x1a70:('A1A70','S',[52,2]),0x1c14:('A1C14','S',[10]),0x1c6c:('A1C6C%','I',[3001,2]),
 0x4b74:('A4B74%','I',[4,2]),0x4b90:('A4B90','S',[5])}
CFG[('YT',0)]={'arrays':{**YTC,0x4c0a:('A4C0A','S',[5]),0x4c1e:('A4C1E$','$',[10]),0x4c46:('A4C46#','D',[8]),0x4c86:('A4C86','S',[5])}}
CFG[('YT',1)]={'arrays':dict(YTC)}
CFG[('YT',2)]={'arrays':dict(YTC)}
CFG[('YT',1)]['subst']=[('V5240<>V1C3C AND P00B208=7 AND (V5212>0 AND NOT V5244 OR V5212=0) AND V5240>0','P00B208=7 AND (V5212>0 AND NOT V5244 OR V5212=0) AND V5240<>V1C3C AND V5240>0')]
CFG[('YT',0)]['dimat']={0x1a0};CFG[('YT',1)]['dimat']={0x43de}
CFG[('YT',0)].update(felse={0x12eb:0x1335,0xafc3:0xb04f},**{'else':{0x2858}})
CFG[('YT',1)].update(xlab=[0x5e2b,0x6038,0x74f6,0xb26e],**{'else':{0x3e21}})
CFG[('YT',2)]['xlab']=[0x1f07]
CFG[('YT',0)]['felse'][0x279e]=0x2858;CFG[('YT',0)]['exitfor']={0x3765}
CFG[('YT',1)]['sublab']={0x2614:6200,0x42ab:64004,0x4bb0:36000}
CFG[('YT',1)]['sublab'][0x52f2]=64006
CFG[('YT',1)]['sublab'][0xbcbf]=33333
CFG[('YT',1)]['arrays'][0x556e]=('A556E','S',[9])
import subnames
for _i in range(3): CFG[('YT',_i)]['subs']=subnames.SUBS
CFG[('YT',0)]['subst']=[('     IF V4F6A#<1 THEN GOTO 32360\n     IF V4F6A#>V4D72# THEN\n','     IF V4F6A#<1 THEN\n       GOTO 32360\n     ELSEIF V4F6A#>V4D72# THEN\n')]
