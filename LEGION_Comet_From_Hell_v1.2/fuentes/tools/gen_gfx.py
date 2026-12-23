#!/usr/bin/env python3
"""Genera gfx.asm (banco 1): sprites, colores por fila, escenarios y digitos.
Los sprites se dibujan de arriba abajo y se guardan de abajo arriba.
Cada fila = 2 lineas de pantalla y UN color (regla del TIA)."""
W,CY,CB,SI,DK=0x0E,0x9C,0x96,0x08,0x04
R,DR,OR,YE,GO=0x46,0x42,0x28,0x1E,0x1A
PU,PD=0x66,0x62
def S(txt):
    out=[]
    for l in txt.strip('\n').split('\n'):
        a,c=l.rsplit(None,1); a=a.strip()
        assert len(a)==8,(l,a); out.append((int(''.join('0' if x=='.' else '1' for x in a),2),eval(c)))
    return out
SHIP_A="""
##...... R
###..... SI
.####... CY
.######. CY
######## W
.#####.. SI
###..... R
##...... OR"""
SHIP_B="""
##...... R
.##..... SI
.####... CY
#.#####. CY
######## W
#.####.. SI
.##..... R
##...... YE"""
COM_A="""
#.#..... DR
.#.###.. R
#.#####. OR
.####### YE
######## W
.####### YE
#.####.. OR
.#.#.... R"""
COM_B="""
.#.#.... R
#.###... OR
.#.####. YE
#.###### W
.####### YE
#.###### OR
.#.###.. R
#.#..... DR"""
SBOOM="""
#..#..#. R
.#.##.#. OR
..####.. YE
###..### W
.##..##. W
..####.. YE
.#.##.#. OR
#..#..#. R"""
# --- enemigos (12 filas) ---
DEM_A="""
.#....#. R
##....## R
######## PU
.######. PU
.#.##.#. YE
.######. PU
######## R
#.####.# R
..####.. PU
.##..##. PU
##....## R
#......# R"""
DEM_B="""
#......# R
##....## R
.######. PU
######## PU
##.##.## YE
.######. PU
.######. R
########  R
#.####.# PU
..#..#.. PU
.##..##. R
..#..#.. R"""
SCR_A="""
..####.. W
.######. W
##.##.## W
##.##.## W
######## W
.######. W
.######. W
.######. W
..####.. W
...##... PU
..#..#.. PU
.#....#. PU"""
SCR_B="""
..####.. W
.######. W
##.##.## W
##.##.## W
######## W
.##..##. W
.######. R
.######. R
..####.. W
...##... PU
.#.##.#. PU
#......# PU"""
EYE_A="""
..####.. PU
.######. W
##.##.## CY
#.####.# CY
#.#..#.# R
#.#..#.# R
#.####.# CY
##.##.## CY
.######. W
..####.. PU
...##... CB
...##... CY"""
EYE_B="""
..####.. PU
.######. W
######## W
##....## CY
#..##..# R
#..##..# R
##....## CY
######## W
.######. W
..####.. PU
..#..#.. CY
.#....#. CB"""
MON_A="""
..####.. SI
.######. DK
.#.##.#. YE
.######. DK
.#.##.#. R
.######. DK
.#.##.#. YE
.######. DK
.#.##.#. CY
.######. DK
######## DK
######## SI"""
MON_B="""
..####.. SI
.######. DK
.##..##. CY
.######. DK
.##..##. YE
.######. DK
.##..##. R
.######. DK
.##..##. YE
.######. DK
######## DK
######## SI"""
BOOM_A="""
........ W
........ W
...#.... YE
.#.##.#. YE
..####.. W
.##..##. W
.##..##. W
..####.. W
.#.##.#. YE
....#... YE
........ W
........ W"""
BOOM_B="""
#..#...# R
.#....#. R
..#.#... OR
#......# OR
.#....#. YE
#......# YE
#......# YE
.#....#. YE
#......# OR
..#.#... OR
.#....#. R
#...#..# R"""
# --- jefes (16 filas, cuadruple ancho) ---
MAW_A="""
.##..##. OR
######## OR
######## YE
######## DR
######## R
##.##.## W
#.####.# R
######## R
######## YE
#.#.#.## W
.#.#.#.# W
######## R
######## DR
.######. OR
..####.. YE
...##... OR"""
MAW_B="""
.##..##. OR
######## OR
######## YE
######## DR
##.##.## W
#.####.# R
######## YE
#.#.#.#. W
........ DR
.......# DR
.#.#.#.# W
######## R
######## DR
.######. OR
..####.. YE
...##... OR"""
VOI_A="""
..####.. PU
.######. W
######## W
##.##.## W
#..##..# W
##.##.## W
######## W
###..### W
##.##.## W
##.##.## W
.######. W
.##..##. W
..####.. W
..####.. PU
...##... PU
..#..#.. PU"""
VOI_B="""
..####.. PU
.######. W
######## W
##.##.## R
#..##..# R
##.##.## R
######## W
.##..##. W
..####.. R
.######. R
.######. R
..####.. R
.##..##. W
..####.. W
...##... PU
..#..#.. PU"""
OCU_A="""
..####.. CB
.######. CY
######## W
#.####.# CY
#.####.# CY
#.#..#.# R
#.#..#.# R
#.#..#.# R
#.#..#.# R
#.####.# CY
#.####.# CY
######## W
.######. CY
..####.. CB
.#.##.#. CY
#..##..# CY"""
OCU_B="""
..####.. CB
.######. CY
######## W
##....## W
#......# CY
#..##..# R
#.####.# R
#.####.# R
#..##..# R
#......# CY
##....## W
######## W
.######. CY
..####.. CB
#..##..# CY
...##... CY"""
VOX_A="""
..####.. DK
.######. GO
.######. DK
##.##.## R
.##..##. W
.#.##.#. W
.#.##.#. YE
.#.##.#. W
.##..##. W
##.##.## R
.######. DK
.######. CY
.######. DK
.######. GO
######## DK
######## SI"""
VOX_B="""
..####.. GO
.######. YE
.######. GO
##....## YE
.#....#. W
.#....#. W
.#....#. YE
.#....#. W
.#....#. W
##....## YE
.######. GO
.######. YE
.######. GO
.######. YE
######## GO
######## YE"""
LEG_A="""
#..##..# 0x4A
##.##.## YE
######## 0x36
######## YE
##....## W
#.#..#.# W
######## YE
######## 0x36
#.####.# 0x4A
.#....#. W
#.####.# 0x4A
######## 0x36
##.##.## 0x4A
#..##..# 0x4A
...##... 0x36
..#..#.. 0x4A"""
LEG_B="""
#..##..# YE
##.##.## 0x4A
######## 0x36
######## YE
#......# W
#.#..#.# 0x4A
######## YE
######## 0x36
#......# 0x4A
.#.##.#. W
#......# 0x4A
######## 0x36
##.##.## 0x4A
.#.##.#. 0x4A
#..##..# 0x36
.#....#. 0x4A"""
PR=66
def rev(s): return [x[0] for x in reversed(s)],[x[1] for x in reversed(s)]
out=[];sizes=[]
def emit(label,data):
    out.append(label)
    for i in range(0,len(data),16): out.append("        .byte "+",".join(f"${v&255:02X}" for v in data[i:i+16]))
# --- escenarios: tablas de 66 filas, indice 0 = abajo ---
def table(fn): return [fn(PR-1-i) for i in range(PR)][:]     # fn(fila desde arriba)
cen=33
def refl(px):   # px: conjunto de bloques 0..19 (izq, incluye PF0=0..3) -> pf1,pf2
    p1=sum(1<<(7-(b-4)) for b in px if 4<=b<12); p2=sum(1<<(b-12) for b in px if 12<=b<20); return p1,p2
def sat(r):
    d=abs(r-32.5); rad=15; half=(rad*rad-d*d)**.5*0.44 if d<rad else 0
    s=set(range(20-round(half),20))
    if 31<=r<=34: s|=set(range(9,20)) if r in(32,33) else set(range(11,20))
    return refl(s)
def satc(r):
    if r in(32,33): return 0x44
    if r in(31,34): return 0x24
    return [0x14,0x22][(r//2)%2]
def dash(r):
    segs={8:(13,17),9:(12,18),20:(5,9),21:(4,10),34:(15,18),35:(14,19),47:(7,12),48:(6,13),57:(14,17),58:(13,18)}
    s=segs.get(r); return refl(set(range(*s))) if s else (0,0)
GAPS=lambda r: 19<=r<=22 or 42<=r<=45
def mono(r):
    s=set()
    if r<14: s|={6,7,8}
    if r>=46: s|={10,11,12}
    if r<20: s|={14,15,16}
    if r>=52: s|={17,18,19}
    return refl(s)
def monoc(r):
    if r in(13,19,46,52): return 0x0A
    return 0x16 if r%6==2 else (0x04 if r%6 in(1,3) else 0x02)
def red(r):
    if GAPS(r) or r<2 or r>63: return 0x00
    return {0:0x40}.get(r%6,0x00)
T={}
T['PF_SAT1']=table(lambda r:sat(r)[0]);T['PF_SAT2']=table(lambda r:sat(r)[1]);T['PC_SAT']=table(satc)
T['PF_DSH1']=table(lambda r:dash(r)[0]);T['PF_DSH2']=table(lambda r:dash(r)[1])
T['PF_MON1']=table(lambda r:mono(r)[0]);T['PF_MON2']=table(lambda r:mono(r)[1]);T['PC_MON']=table(monoc)
T['T_FF']=[255]*PR;T['PC_RED']=table(red)
def page(name,tabname,frames,which):
    out.append("        ALIGN 256"); out.append(f"{name}"); emit(tabname,T[tabname])
    data=[]; off=PR+2
    out.append("        .byte 0,0")
    for lab,s in frames:
        if which==0: out.append(f"{lab} = {off}")
        d=rev(S(s))[which]; data+=d; off+=len(d)
    emit(name+"_D",data); sizes.append((name,off))
E=[('SCR0',SCR_A),('SCR1',SCR_B),('DEM0',DEM_A),('DEM1',DEM_B),('EYE0',EYE_A),('EYE1',EYE_B),('MON0',MON_A),('MON1',MON_B),
   ('BOOM0',BOOM_A),('BOOM1',BOOM_B),('SHIP0',SHIP_A),('SHIP1',SHIP_B),('COM0',COM_A),('COM1',COM_B),('SBOOM',SBOOM)]
B=[('MAW0',MAW_A),('MAW1',MAW_B),('VOI0',VOI_A),('VOI1',VOI_B),('OCU0',OCU_A),('OCU1',OCU_B),('VOX0',VOX_A),('VOX1',VOX_B),('LEG0',LEG_A),('LEG1',LEG_B)]
page('GFX_E','PF_SAT1',E,0);page('COL_E','PF_SAT2',E,1);page('GFX_B','PF_MON1',B,0);page('COL_B','PF_MON2',B,1)
# pagina cero/rayo
out.append("        ALIGN 256"); out.append("ZERO"); emit("BEAM",[0]*66+[255,255]+[0]*66)
emit('T_FF',T['T_FF'])
DIG=["####|#..#|#..#|#..#|####",".##.|..#.|..#.|..#.|.###","####|...#|####|#...|####","####|...#|.###|...#|####","#..#|#..#|####|...#|...#",
"####|#...|####|...#|####","####|#...|####|#..#|####","####|...#|..#.|.#..|.#..","####|#..#|####|#..#|####","####|#..#|####|...#|####"]
digs=[]
for d in DIG:
    rows=d.split('|')
    w=[]
    for r in rows:
        v=0
        b=''.join({'#':'1','.':'0'}[c] for c in r)
        m={'1111':0b01111110,'1001':0b01100110,'0110':0b00111000,'0010':0b00011000,'0111':0b01111110 if False else 0b00111110,'0001':0b00000110,'1000':0b01100000,'0100':0b00110000}[b]
        w.append(m)
    digs+=w[::-1]
emit('DIGITS',digs)     # 5 filas por digito
open('digits.txt','w').write(','.join(map(str,digs)))
out.append("        ALIGN 256"); 
for k in('PC_SAT','PF_DSH1','PF_DSH2'): emit(k,T[k])
out.append("GFX_X")
emit('LIFEG',[0x60,0x70,0x78,0xFF,0x78,0x70,0x60,0x00][::-1])
rom={1:"##|##",}
num=["#...#...|#...#...|#...#...","x"]
def rn(rows): return [int(r.replace('.','0').replace('#','1'),2) for r in rows][::-1]
_I=["...##..."]*8;_II=["..#..#.."]*8;_III=[".#.#.#.."]*8
_IV=["#.#...#."]*4+["#.#.#.#."]*0+["#..#.#.."]*3+["#...#..."];_V=[".#...#.."]*4+["..#.#..."]*3+["...#...."]
nd=[]
for n in(_I,_II,_III,_IV,_V): nd+=rn(n)
emit('ROMAN',nd)
out.append("        ALIGN 256")
for k in('PC_MON','PC_RED'): emit(k,T[k])
open('gfx.asm','w').write("; Generado por tools/gen_gfx.py: no editar a mano\n"+"\n".join(out)+"\n"); print(sizes)
