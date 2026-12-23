"""Comprueba que nave y enemigos se dibujan enteros y en su sitio en TODAS las posiciones.
uso: formas.py [rom]   (acto III, fondo negro)"""
import sys; sys.path.insert(0,'tools'); from emu import *; import numpy as np
e=Emu(sys.argv[1] if len(sys.argv)>1 else 'LEGION.bin')
for i in range(20): e.step()
e.step('F');e.step(); e['act']=2
while e['state']!=2: e.step()
def cuadro(sx,sy,ex,ey=(48,25,3),laser=None):
    e['inv']=12; e['m1y']=e['bly']=e['m0y']=255; e['m0x']=20; e['hold']=1
    for v in('comet','slow','dying','flash','invert'): e[v]=0
    if laser: e['m0x'],e['m0y']=laser
    for z in range(3): e['est',z]=1; e['ex',z]=ex[z]; e['ey',z]=ey[z]
    e['frame']=11; e['sx']=sx; e['sy']=sy; e.step(shot=True)
    w,h,p,d=e.img; return (np.frombuffer(d,'<u4').reshape(h,p//4)[:,:w]&0xffffff)[45:177]   # 132 lineas de juego
def corre(m):
    ys=np.where(m.any(1))[0]; xs=np.where(m.any(0))[0]
    return (m[ys[0]:ys[-1]+1,xs[0]:xs[-1]+1],xs[0],ys[0]) if len(ys) else None
a=cuadro(12,30,(140,140,140))
if '-v' in sys.argv:
    for y,r in enumerate(a): print(y,int((r!=0).sum()),int(np.argmax(r!=0)))
ref=None; mal=n=0
for sy in range(1,59):
    for sx in range(12,113):
        x=140 if sx<70 else 8
        a=cuadro(sx,sy,(x,x,x)); m=a!=0; m[:,130 if x==140 else 0:]=False if x==140 else m[:,0:]
        if x==8: m[:,:26]=False
        r=corre(m); n+=1
        if ref is None: ref=(r[0],r[1]-sx,r[2]+2*sy)
        if r is None or r[0].shape!=ref[0].shape or (r[0]!=ref[0]).any() or r[1]-sx!=ref[1] or r[2]+2*sy!=ref[2]: mal+=1
print('nave: %d posiciones, %d mal'%(n,mal))
mal=n=0
for z in range(3):
    ref=None; y0,y1=((0,42),(44,88),(92,132))[z]
    for x in range(30,139):
        a=cuadro(12,1 if z!=2 else 58,(x,x,x)); m=a[y0:y1]!=0; r=corre(m); n+=1
        if ref is None: ref=(r[0],r[1]-x)
        if r[0].shape!=ref[0].shape or (r[0]!=ref[0]).any() or r[1]-x!=ref[1]: mal+=1
print('enemigos: %d posiciones, %d mal'%(n,mal))
sys.exit(1 if mal else 0)
