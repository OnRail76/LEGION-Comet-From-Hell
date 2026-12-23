; ============================================================
; LEGION: COMET FROM HELL  -  Atari 2600, 8 KB F8, NTSC
;   banco 0: pantallas de texto, logica de juego y sonido
;   banco 1: cuadro de juego (kernel), graficos y escenarios
; ============================================================
        processor 6502
        include "vcs.h"

PR      = 66            ; filas de la zona de juego (2 lineas cada una)
SH      = 8             ; filas de la nave
EH      = 12            ; filas de un enemigo
BH      = 16            ; filas de un jefe
; estados
ST_TITLE = 0
ST_ACT   = 1
ST_PLAY  = 2
ST_OVER  = 3
ST_WIN   = 4
; efectos (a mayor numero, mayor prioridad)
FX_LASER = 1
FX_HIT   = 2
FX_DRONE = 3
FX_SCREAM= 4
FX_ICE   = 5
FX_BOOM  = 6
FX_READY = 7
FX_VOICE = 8
FX_COMET = 9
FX_DEATH = 10

        SEG.U vars
        ORG $80
frame   ds 1
rnd     ds 1
state   ds 1
stmr    ds 1            ; temporizador de pantallas
act     ds 1            ; 0-4
loopn   ds 1            ; vuelta
boss    ds 1            ; 0 oleadas, 1 jefe
lives   ds 1
soul    ds 1            ; 0-8
score   ds 3            ; BCD, byte alto primero
hold    ds 1            ; cuadros con el boton pulsado
comet   ds 1            ; >0 modo cometa
slow    ds 1            ; >0 nave helada
inv     ds 1            ; >0 invulnerable
dying   ds 1            ; >0 nave explotando
sx      ds 1
sy      ds 1            ; fila de abajo
px      ds 1
py      ds 1
m0x     ds 1
m0y     ds 1            ; $FF = sin disparo
m1x     ds 1
m1y     ds 1
m1v     ds 1            ; 0 recto, 1 sube, $FF baja
blx     ds 1
bly     ds 1
ex      ds 3
ey      ds 3            ; fila de abajo absoluta
est     ds 3            ; 0 vacio, 1-6 vida, $40 en espera, $80+t explosion
etm     ds 3
eacc    ds 1            ; fraccion de velocidad
bhp     ds 1            ; vida del jefe / oleadas que quedan
btm     ds 1
bdir    ds 1
beamy   ds 1            ; fila del rayo, $FF = sin rayo
flash   ds 1
fcol    ds 1
invert  ds 1
swold   ds 1
sfx     ds 1
sfxt    ds 1
mstep   ds 1
mtm     ds 1
; --- zona del kernel / punteros de texto
sp      ds 12
p0g     ds 2
p0c     ds 2
p1g     ds 2
p1c     ds 2
pf1     ds 2
pf2     ds 2
pfc     ds 2
pfmask  ds 1
p0d     ds 1
p1d     ds 1
p1h     ds 1
t1      ds 1
t2      ds 1
t3      ds 1
t4      ds 1
lascol  ds 1
m1col   ds 1
zend    ds 1
zn      ds 1
sco     ds 1
shm     ds 1
z_lo    ds 3
z_d     ds 3
z_hm    ds 3
z_co    ds 3
z_nu    ds 3
bkcol   ds 1
bbar    ds 1            ; barra de vida del jefe ya calculada
FINRAM
        IFCONST DEBUG
dbg1    ds 1
dbg2    ds 1
        ENDIF
        ECHO "RAM usada:",(FINRAM-$80)d," libres para pila:",($100-FINRAM)d

        MAC COMMON              ; identico en los dos bancos
        RORG $FFC0
Reset   sei
        cld
        ldx #$FF
        txs
        sta $FFF8
        jmp Boot
CallLogic
        sta $FFF8
        jsr Logic
        sta $FFF9
        rts
GoGame  sta $FFF9
        jmp GameLoop
GoScreen
        sta $FFF8
        jmp ScreenLoop
        ENDM

        SEG code
        ORG $1000
        RORG $F000
        include "bank0.asm"
        ECHO "Banco 0 libre:",($FFC0-*)d
        ORG $1FC0
        COMMON
        ORG $1FFC
        RORG $FFFC
        .word Reset,Reset

        ORG $2000
        RORG $F000
        include "bank1.asm"
        ECHO "Banco 1 libre:",($FFC0-*)d
        ORG $2FC0
        RORG $FFC0
        sei
        cld
        ldx #$FF
        txs
        sta $FFF8
        jmp Boot
        sta $FFF8
        jsr Logic
        sta $FFF9
        rts
        sta $FFF9
        jmp GameLoop
        sta $FFF8
        jmp ScreenLoop
        ORG $2FFC
        RORG $FFFC
        .word Reset,Reset
