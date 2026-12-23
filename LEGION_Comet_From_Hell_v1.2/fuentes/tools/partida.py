"""Partida entera con el jugador automatico. uso: partida.py [reponer]  (reponer = no baja de 3 naves)"""
import sys; sys.path.insert(0,'tools')
from emu import *; import bot
e=Emu(); rep=len(sys.argv)>1; last=None
for i in range(30): e.step()
e.step('F');e.step()
for i in range(60000):
    st=(e['state'],e['act'],e['boss'],e['lives'])
    if st!=last: print('%4.0fs'%(i/60),'pantalla %d acto %d jefe %d naves %d'%(st[0],st[1]+1,st[2],st[3]),'%02X%02X%02X'%tuple(e['score',j] for j in range(3))); last=st
    if e['state'] in(3,4): break
    if rep and e['lives']<3 and e['state']==2: e['lives']=3
    e.step(bot.keys(e,i) if e['state']==2 else '')
print('fuera de 262:',len(e.bad))
