"""Jugador automatico: apunta, esquiva y dispara leyendo la RAM."""
def keys(e,i,tap=6):
    sx,sy=e['sx'],e['sy']; k=''
    nose=sy+2; dodge=None
    m1y,m1x=e['m1y'],e['m1x']; bly,blx=e['bly'],e['blx']
    for y,x,on in((m1y,m1x,m1y<128),(bly,blx,bly<128)):
        if on and sx-10<x<sx+60 and sy-3<=y<=sy+9: dodge=y
    if e['act']==2 and e['boss'] and e['btm']>=100 and sy-3<=e['ey',0]+7<=sy+9: dodge=e['ey',0]+7
    want=None
    if e['boss']: want=e['ey',0]+7
    else:
        c=[(e['ex',z],z) for z in range(3) if 0<e['est',z]<0x20 and e['ex',z]>sx+10]
        if c: want=e['ey',min(c)[1]]+5
        for z in range(3):
            if 0<e['est',z]<0x40 and abs(e['ex',z]-sx-8)<30 and -11<=e['ey',z]-sy<=9 and (e['est',z]>=0x20 or e['ex',z]<sx+22):
                dodge=e['ey',z]+5
    up=None
    if dodge is not None:
        up = dodge<=nose
        if sy<8: up=True
        if sy>50: up=False
    elif want is not None and abs(want-nose)>1: up= want>nose
    if up is not None:
        if e['invert']: up=not up
        k+='U' if up else 'D'
    if sx>40: k+='L'
    if e['comet'] and e['boss']: k=k.replace('L','')+'R'
    if e['soul']==8 and (e['boss'] or e['hold']>8): return k+'F'
    return k+('F' if i%tap<tap//2 else '')
