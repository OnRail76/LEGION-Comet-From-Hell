#!/usr/bin/env python3
"""Genera text.asm (banco 0): textos de 48 px. Columnas repetidas compartidas."""
import sys
sys.path.insert(0,'tools')
BIG={'L':["##     "]*6+["#######"],'E':["#######","##     ","##     ","#####  ","##     ","##     ","#######"],
'G':[" ##### ","##   ##","##     ","## ####","##   ##","##   ##"," ######"],'I':[" ######","  ##   ","  ##   ","  ##   ","  ##   ","  ##   "," ######"],
'O':[" ##### "]+["##   ##"]*5+[" ##### "],'N':["##   ##","###  ##","#### ##","## ####","##  ###","##   ##","##   ##"]}
SM={'A':"###|# #|###|# #|# #",'B':"## |# #|## |# #|## ",'C':"###|#  |#  |#  |###",'D':"## |# #|# #|# #|## ",'E':"###|#  |## |#  |###",
'F':"###|#  |## |#  |#  ",'G':"###|#  |# #|# #|###",'H':"# #|# #|###|# #|# #",'I':"###| # | # | # |###",'K':"# #|# #|## |# #|# #",
'L':"#  |#  |#  |#  |###",'M':"# #|###|###|# #|# #",'N':"## |# #|# #|# #|# #",'O':"###|# #|# #|# #|###",'P':"###|# #|###|#  |#  ",
'R':"## |# #|## |# #|# #",'S':"###|#  |###|  #|###",'T':"###| # | # | # | # ",'U':"# #|# #|# #|# #|###",'V':"# #|# #|# #|# #| # ",
'W':"# #|# #|###|###|# #",'Y':"# #|# #| # | # | # ",' ':"   |   |   |   |   ",'2':"###|  #|###|#  |###",'0':"###|# #|# #|# #|###",'6':"###|#  |###|# #|###"}
def small(t):
    t=t.center(12)[:12]; rows=[''.join(SM[c].split('|')[r]+' ' for c in t) for r in range(5)]
    return [tuple(int(rows[r][c*8:c*8+8].replace(' ','0').replace('#','1'),2) for r in range(4,-1,-1)) for c in range(6)]
def big(t):
    rows=[''.join(BIG[c][r]+' ' for c in t) for r in range(7)]
    return [tuple(int(rows[r][c*8:c*8+8].replace(' ','0').replace('#','1'),2) for r in range(6,-1,-1)) for c in range(6)]
TX=[('LEGION',big('LEGION'))]+[(n,small(s)) for n,s in [
('S1A','SACRIFICE'),('S1B','IN SATURN'),('S2A','BEYOND ALL'),('S2B','DARKNESS'),('S3A','LOOK AT'),('S3B','THE SKY'),('S4A','GREAT'),('S4B','MONOLITHS'),
('S5A','COMET FROM'),('S5B','HELL'),('A1','ACT I'),('A2','ACT II'),('A3','ACT III'),('A4','ACT IV'),('A5','ACT V'),
('FIRE','PRESS FIRE'),('GO1','GAME OVER'),('GO2','WE ARE MANY'),('WI1','THE VOID'),('WI2','IS SILENT'),('Y26','2026')]]
pages=[];ptr=[]
for n,cols in TX:
    for p in range(9):
        if p==len(pages): pages.append([])
        pg=pages[p]; need=[c for c in dict.fromkeys(cols) if c not in pg]
        if sum(map(len,pg))+sum(map(len,need))<=250: pg+=need; break
    ptr.append((n,p,cols))
o=["; Generado por tools/gen_text.py: no editar a mano"]
off=[]
for i,pg in enumerate(pages):
    o+=["        ALIGN 256",f"TXP{i}"]; m={};a=0
    for c in pg: m[c]=a; a+=len(c); o.append("        .byte "+",".join(f"${v:02X}" for v in c))
    off.append(m)
assert sum(map(len,pages[-1]))<=205
o+=['DIG0    .byte '+open('digits.txt').read()]
o.append("TXTAB")
for i,(n,p,cols) in enumerate(ptr):
    o.append(f"T_{n} = {i}"); o.append(f"        .byte >TXP{p},"+",".join(str(off[p][c]) for c in cols))
open('text.asm','w').write("\n".join(o)+"\n"); print([sum(map(len,p)) for p in pages],len(TX)*7)
