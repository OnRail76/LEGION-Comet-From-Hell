"""Estres: mandos al azar en todos los actos, vueltas y dificultades. Todos los cuadros deben tener 262 lineas."""
import sys,random; sys.path.insert(0,'tools')
from emu import *; import bot
random.seed(int(sys.argv[1])); e=Emu(); n=int(sys.argv[2]); seen=set(); e.step(); k=''; minsp=0
for i in range(n):
    if i%2500==20: e['act']=random.randrange(5); e['loopn']=random.randrange(4)
    if random.random()<.08: k=random.choice(['','U','D','L','R','UR','DL','UL','DR'])+random.choice(['','F','F'])
    if i%5000>2500: k=bot.keys(e,i) if e['state']==2 else ''
    x='A' if i%4000<2000 else 'B'
    if random.random()<.002: x+=random.choice('bc')
    if random.random()<.0001: x+='T'
    e.step((k if e['state']==2 or i%50<25 else 'F' if i%50==30 else '')+x)
    seen.add((e['state'],e['act'],e['boss']))
print('semilla',sys.argv[1],'cuadros',n,'fuera de 262:',len(e.bad),e.bad[:5],'estados vistos',len(seen))
