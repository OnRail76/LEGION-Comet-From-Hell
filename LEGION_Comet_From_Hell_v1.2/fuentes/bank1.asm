; ------------------------------------------------------------
; BANCO 1: cuadro de juego
; ------------------------------------------------------------
        SUBROUTINE
GameLoop
        lda #2
        sta WSYNC
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        lda #43
        sta WSYNC
        ldx #0
        stx VSYNC
        sta TIM64T
        inc frame
        lda rnd
        lsr
        bcc .nx
        eor #$B4
.nx     sta rnd
; --- posiciones de M0, M1, BL y marcador (P0,P1)
        lda #59
        ldx #0
        jsr PosX
        lda #67
        inx
        jsr PosX
        lda m0x
        inx
        jsr PosX
        lda m1x
        inx
        jsr PosX
        lda blx
        inx
        jsr PosX
        sta WSYNC
        sta HMOVE
        lda #>DIGITS
        ldx #11
.hi     sta sp,x
        dex
        dex
        bpl .hi
; --- punteros del marcador: 6 cifras de 5 filas
        ldx #0
        stx t1                  ; indice de byte
        ldy #0
.dg     ldx t1
        lda score,x
        pha
        lsr
        lsr
        lsr
        lsr
        tax
        lda Mul5,x
        sta sp,y
        pla
        and #15
        tax
        lda Mul5,x
        sta sp+2,y
        iny
        iny
        iny
        iny
        inc t1
        cpy #12
        bne .dg
        sta HMCLR
        lda m1y                 ; los disparos alternan dos filas: bola de energia
        bmi .nt1
        eor #1
        sta m1y
.nt1    lda bly
        bmi .nt2
        eor #1
        sta bly
.nt2
; --- escenario
        ldx act
        lda boss
        beq .sc
        cpx #3
        bne .sc
        ldx #5                  ; Vox Dei: vacio
.sc     lda P1lo,x
        sta pf1
        lda P1hi,x
        sta pf1+1
        lda P2lo,x
        sta pf2
        lda P2hi,x
        sta pf2+1
        lda Pclo,x
        sta pfc
        lda Pchi,x
        sta pfc+1
        lda Pmsk,x
        sta pfmask
        ldy beamy               ; rayo de Oculus
        bmi .nobeam
        lda #66
        sec
        sbc beamy
        sta pf1
        sta pf2
.nobeam cpx #1                  ; acto 2: destello sonico
        bne .nof2
        lda flash
        beq .nof2
        lda #$6A
        sta pfmask
.nof2
; --- fondo
        lda #0
        ldy flash
        beq .bk0
        cpx #1
        beq .bk0
        lda fcol
        jmp .bkok
.bk0    cpx #4                  ; acto 5: latido
        bne .bkok
        ldy boss
        beq .bkok
        lda frame
        and #$3F
        lsr
        lsr
        tay
        lda Beat,y
.bkok   sta bkcol
; --- nave
        lda #>GFX_E
        sta p0g+1
        lda #>COL_E
        sta p0c+1
        lda #$1E
        sta lascol
        ldy #SBOOM
        lda dying
        bne .shp
        ldy comet
        beq .normal
        lda frame
        and #4
        beq .c1
        ldy #COM0
        .byte $2C
.c1     ldy #COM1
        lda frame               ; estela: M0 detras de la nave
        asl
        asl
        and #$0C
        ora #$32
        sta lascol
        bne .shp
.normal ldy #SHIP0
        lda frame
        and #4
        beq .shp
        ldy #SHIP1
.shp    tya
        sec
        sbc sy
        sta p0g
        sta p0c
        lda #PR
        sec
        sbc sy
        ldy dying
        beq .nd
        cpy #20
        bcs .vis
        bcc .hid
.nd     ldy inv
        beq .vis
        ldy comet
        bne .vis
        pha
        lda frame
        and #4
        tay
        pla
        cpy #0
        bne .vis
.hid    lda #200
.vis    sta p0d
        lda sx
        jsr Calc
        sta shm
        sty sco
; --- enemigos o jefe
        lda #$36
        sta m1col
        lda #>GFX_E
        sta p1g+1
        lda #>COL_E
        sta p1c+1
        lda boss
        beq DoEnem
        jmp DoBoss
        SUBROUTINE
DoEnem  lda #0
        sta bbar
        lda #EH-1
        sta p1h
        lda act
        cmp #1
        bne .novd
        lda flash               ; Void Screamer: negro sin destello
        bne .novd
        lda #>ZERO
        sta p1c+1
.novd   ldx #2                  ; zona 0 arriba .. 2 abajo
.ze     lda #200
        sta z_d,x
        ldy est,x
        bne .z1
.zofj   jmp .zoff
.z1     cpy #$40
        beq .zofj
        bcc .z2
        jmp .zboom
.z2
        ; vivo
        stx t1
        txa
        clc
        adc act
        ldy act
        cpy #4
        beq .mix
        tya
        cpy #3
        bne .mix
        ldx t1
        cpx #1                  ; acto 4: la zona central trae demonios
        bne .mix
        lda #0
.mix    ldx t1
        tay
        lda EnTyp,y
        tay
        lda frame
        and #16
        beq .fa
        lda #EH
.fa     clc
        adc EnGfx,y
        sta t2
        lda EnNus,y
        ldy act
        cpy #2                  ; ojos: el clon desaparece con el dano
        bne .nu
        lda ex,x
        cmp #112
        bcs .sng
        lda est,x
        cmp #2
        bcc .sng
        lda #$32
        bne .nu
.sng    lda #$30
.nu     sta z_nu,x
        jmp .zset
.zboom  tya
        and #8
        beq .b1
        lda #BOOM0
        .byte $2C
.b1     lda #BOOM1
        sta t2
        lda #$35
        ldy act
        cpy #2
        bne .b2
        lda #$30
.b2     sta z_nu,x
.zset   lda t2
        sec
        sbc ey,x
        sta z_lo,x
        lda Zfirst,x
        sec
        sbc ey,x
        sta z_d,x
        lda ex,x
        jsr Calc
        sta z_hm,x
        tya
        sta z_co,x
        jmp .znx
.zoff   lda #$30
        sta z_nu,x
        lda #GFX0
        sta z_lo,x
        lda #0
        sta z_hm,x
        lda #5
        sta z_co,x
.znx    dex
        bmi .zend
        jmp .ze
.zend
        lda #45
        sta zend
        jmp KPrep
; jefe: una sola zona
        SUBROUTINE
DoBoss  lda #BH-1
        sta p1h
        lda #>GFX_B
        sta p1g+1
        lda #>COL_B
        sta p1c+1
        ldx act
        lda BossG,x
        ldy est                 ; abierta la boca / segunda pose
        cpy #2
        bne .bg
        clc
        adc #BH
.bg     sec
        sbc ey
        sta z_lo
        lda #PR
        sec
        sbc ey
        sta z_d
        lda est
        bpl .balive
        and #8                  ; agonia: explosiones gigantes
        beq .bb
        lda #BOOM1-BOOM0
.bb     clc
        adc #BOOM0
        sec
        sbc ey
        sta z_lo
        lda #>GFX_E
        sta p1g+1
        lda #>COL_E
        sta p1c+1
        lda #EH-1
        sta p1h
        bne .bvis
.balive cpx #1                  ; The Screaming Void parpadea en la oscuridad
        bne .bintro
        lda est
        cmp #2
        beq .bvis
        lda frame
        and #$0C
        bne .bvis
        lda #>ZERO
        sta p1c+1
        bne .bvis
.bintro lda etm
        beq .bvis
        lda frame
        and #2
        bne .bvis
.bhid   lda #200
        sta z_d
.bvis   lda #$37
        cpx #4
        bne .bn
        ldy bhp
        cpy #41
        bcs .bn
        lda #$33                ; "We are many": NUSIZ1 = 3 copias
.bn     sta z_nu
        lda ex
        jsr Calc
        sta z_hm
        sty z_co
        lda #$FF
        sta zend
        lda bhp                 ; 8 tramos de 10 puntos
        clc
        adc #9
        ldx #0
.d10    cmp #10
        bcc .d1
        sbc #10
        inx
        bne .d10
.d1     lda Bar,x
        sta bbar
; --- preparacion final del kernel
        SUBROUTINE
KPrep   lda #1
        sta zn                  ; siguiente zona a cargar
        lda z_lo
        sta p1g
        sta p1c
        lda z_d
        sta p1d
        lda #0
        sta CTRLPF
        sta REFP0
        sta REFP1
        sta GRP0
        sta GRP1
        sta PF0
        sta PF1
        sta PF2
        lda #1
        sta VDELP0
        sta VDELP1
        lda #$33
        sta NUSIZ0
        sta NUSIZ1
        lda #$1C                ; marcador amarillo
        ldx comet
        beq .sc1
        lda frame
        ora #$42
.sc1    sta COLUP0
        sta COLUP1
        lda #0
        sta COLUBK
        IFCONST DEBUG
        lda INTIM
        sta dbg1
        ENDIF
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
; ======== 192 lineas visibles ========
        sta WSYNC
        sta WSYNC
        ldx #9                  ; 10 lineas = 5 filas dobles
        jsr Text48b1
; ---- banda superior: 14 lineas, coloca P0 y P1
        lda #$31
        sta CTRLPF              ; reflejado, bola de 8
        ldx act
        lda Band0,x
        sta WSYNC
        sta COLUPF
        lda #$FF
        sta PF0
        sta PF1
        sta PF2
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        lda #0
        sta VDELP1
        lda shm
        sta HMP0
        lda z_hm
        sta HMP1
        sta WSYNC               ; 2: P0
        ldx sco
.p0     dex
        bne .p0
        sta RESP0
        sta WSYNC
        ldx act
        lda Band1,x
        sta COLUPF
        lda #$35
        sta NUSIZ0
        lda z_nu
        sta NUSIZ1
        sta WSYNC               ; 4: P1
        ldx z_co
.p1     dex
        bne .p1
        sta RESP1
        sta WSYNC
        sta WSYNC
        ldx act
        lda Band2,x
        sta COLUPF
        sta CXCLR
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda Band1,x
        sta COLUPF
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda Band0,x
        sta COLUPF
        sta WSYNC
        sta WSYNC
        sta WSYNC               ; fin de banda
        sta HMOVE
        lda #0
        sta COLUPF
        sta PF1
        sta PF2
        cpx #4
        beq .pf0
        sta PF0
.pf0    lda bkcol
        sta COLUBK
        ldy #PR-1
        lda (pfc),y
        and pfmask
        sta t2
        lda m1col
        sta t1
        ldx lascol
        lda #0
        sta HMP0                ; si no, cada HMOVE entre zonas vuelve a mover la nave
        jmp KRow
        ALIGN 256
; ============ kernel de 2 lineas ============
        SUBROUTINE
KRow    sta WSYNC
        sta GRP1                ; 3  (saca tambien el GRP0 retardado)
        stx COLUP0              ; 6
        lda t1
        sta COLUP1              ; 12
        lda t2
        sta COLUPF              ; 18
        lda (pf1),y
        sta PF1                 ; 26
        lda (pf2),y
        sta PF2                 ; 34
        ldx #ENABL
        txs                     ; 38
        cpy bly
        php
        cpy m1y
        php
        cpy m0y
        php                     ; 56
        lda (pfc),y
        and pfmask
        sta t2                  ; 67
        SUBROUTINE
KLine2  sta WSYNC
        lda #SH-1
        dcp p0d
        bcs .dr0
        lda #0
        ldx lascol
        jmp .w0
.dr0    lda (p0c),y
        tax
        lda (p0g),y
.w0     sta GRP0
        lda p1h
        dcp p1d
        bcs .dr1
        lda m1col
        sta t1
        lda #0
        beq .w1
.dr1    lda (p1c),y
        sta t1
        lda (p1g),y
.w1     dey
        cpy zend
        bne KRow
        cpy #$FF
        bne .gap
        jmp KEnd
.gap
; ---- separacion entre zonas: recoloca P1 (3 filas)
        sta WSYNC
        sta GRP1
        stx COLUP0
        lda t1
        sta COLUP1
        lda t2
        sta COLUPF
        lda (pf1),y
        sta PF1
        lda (pf2),y
        sta PF2
        ldx #ENABL
        txs
        cpy bly
        php
        cpy m1y
        php
        cpy m0y
        php                     ; 56
        ldx zn
        lda z_co,x
        sta t4                  ; 66
        lda z_d,x
        sta p1d                 ; 73
        sta WSYNC
        lda #SH-1
        dcp p0d
        bcs .dr2
        lda #0
        ldx lascol
        jmp .w2
.dr2    lda (p0c),y
        tax
        lda (p0g),y
.w2     sta GRP0                ; 25
        stx t3
        ldx zn
        lda z_lo,x
        sta p1g
        sta p1c
        lda z_hm,x
        sta HMP1
        lda z_nu,x
        sta t1
        dey
        nop
        sta WSYNC               ; fila 2
        lda #0
        sta GRP1
        lda t3
        sta COLUP0              ; 11
        lda t1
        sta NUSIZ1
        ldx #ENABL
        txs
        cpy bly
        php
        cpy m1y
        php
        cpy m0y
        php                     ; 39
        lda #SH-1
        dcp p0d
        bcs .dr3
        lda #0
        ldx lascol
        jmp .w3
.dr3    lda (p0c),y
        tax
        lda (p0g),y
.w3     sta GRP0                ; 64
        stx t3
        lda #0
        sta WSYNC               ; colocacion
        ldx t4
.pz     dex
        bne .pz
        sta RESP1
        ldx t3
        sta WSYNC               ; fila 3
        sta HMOVE
        sta GRP1
        stx COLUP0
        dey
        ldx #ENABL
        txs
        cpy bly
        php
        cpy m1y
        php
        cpy m0y
        php
        lda m1col
        sta COLUP1
        lda (pfc),y
        and pfmask
        sta t2
        ldx zn
        lda Zend,x
        sta zend
        inc zn
        jmp KLine2
        SUBROUTINE
KEnd    sta WSYNC
        sta GRP1
        stx COLUP0
        lda t1
        sta COLUP1
        ldx #$FF
        txs
        lda #0
        sta ENAM0
        sta ENAM1
        sta ENABL
        sta PF1
        sta PF2
        sta WSYNC
        sta PF0
        ldx act
        lda Band0,x
        sta COLUPF
        lda #0
        ldy #$FF
        sta WSYNC
        sty PF0
        sty PF1
        sty PF2
        sta COLUBK
        sta GRP0
        sta GRP1
; ---- banda inferior: 10 lineas
        sta WSYNC
        sta WSYNC
        lda Band1,x
        sta COLUPF
        sta WSYNC
        sta WSYNC
        lda Band2,x
        sta COLUPF
        sta WSYNC
        sta WSYNC
        lda Band1,x
        sta COLUPF
        sta WSYNC
        sta WSYNC
        lda Band0,x
        sta COLUPF
        sta WSYNC
        sta WSYNC
; ---- panel: vidas, alma, acto, vida del jefe
        lda #0
        sta PF0
        sta PF1
        sta PF2
        sta COLUPF
        sta VDELP0
        lda #4
        ldx #0
        jsr PosX
        lda #128
        inx
        jsr PosX
        sta WSYNC
        sta HMOVE
        ldx lives
        lda LifeN,x
        sta NUSIZ0
        lda #0
        sta NUSIZ1
        lda #$9C
        sta COLUP0
        ldx act
        lda ActCol,x
        sta COLUP1
        txa
        asl
        asl
        asl
        clc
        adc #<ROMAN
        sta p1g
        lda #>ROMAN
        sta p1g+1
        sta WSYNC
        ldx soul
        lda #$42                ; alma: rojo oscuro cargando
        cpx #8
        bne .s1
        lda frame               ; lista: SOUL RED
        and #8
        ora #$46
.s1     sta t1
        lda comet
        beq .s2
        lsr
        lsr
        lsr
        lsr
        tax
        lda #$2A
        sta t1
.s2     lda Bar,x
 
        sta t2
        ldy #7
.hud    sta WSYNC
        ldx lives
        lda LIFEG,y
        cpx #2
        bcs .hl
        lda #0
.hl     sta GRP0
        lda t1
        sta COLUPF
        lda t2
        sta PF2
        lda (p1g),y
        sta GRP1
        dey
        bpl .hud
        sta WSYNC
        iny
        sty GRP0
        sty GRP1
        sty PF2
        lda bbar
        ldx act
        ldy ActCol,x
        sta WSYNC
        sty COLUPF
        sta PF2
        sta WSYNC
        sta WSYNC
        sta WSYNC
        sta WSYNC
        lda #0
        sta PF2
        sta WSYNC
; ======== overscan ========
        ldx #2
        lda #34
        sta WSYNC
        stx VBLANK
        sta TIM64T
        jsr CallLogic
        IFCONST DEBUG
        lda INTIM
        sta dbg2
        ENDIF
.osw    lda INTIM
        bne .osw
        lda state
        cmp #ST_PLAY
        bne .scr
        jmp GameLoop
.scr    jmp GoScreen

; coloca el objeto X en A (linea completa, HMOVE aparte)
        SUBROUTINE
PosX    sec
        sta WSYNC
.l      sbc #15
        bcs .l
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0,x
        sta RESP0,x
        rts
; A = x (4-152) -> Y vueltas de bucle, A = HMxx
        SUBROUTINE
Calc    sec
        sbc #3
        ldy #3
.l2     iny
        sbc #15
        bcs .l2
        eor #7
        asl
        asl
        asl
        asl
        rts

        ALIGN 256
; texto de 48 px: X = lineas-1, punteros en sp
        SUBROUTINE
Text48b1  stx t1
        sta WSYNC
        ldx #11
.w      dex
        bne .w
        nop
        nop
        nop
.tl     lda t1                  ; 76 ciclos exactos por linea
        lsr
        tay
        lda (sp),y
        sta GRP0
        lda (sp+2),y
        sta GRP1
        lda (sp+4),y
        sta GRP0
        lda (sp+6),y
        sta t2
        lda (sp+8),y
        tax
        lda (sp+10),y
        tay
        lda t2
        sta GRP1
        stx GRP0
        sty GRP1
        sta GRP0
        dec t1
        bpl .tl
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        rts

Mul5    .byte <DIGITS,<DIGITS+5,<DIGITS+10,<DIGITS+15,<DIGITS+20,<DIGITS+25,<DIGITS+30,<DIGITS+35,<DIGITS+40,<DIGITS+45
Zfirst  .byte 66,44,21
Zend    .byte 45,22,$FF
GFX0    = 68
EnTyp   .byte 0,1,2,3,0,1,2     ; tipo por acto; acto 5 mezcla por zona
EnGfx   .byte DEM0,SCR0,EYE0,MON0
EnNus   .byte $35,$35,$30,$35
BossG   .byte MAW0,VOI0,OCU0,VOX0,LEG0
P1lo    .byte <PF_SAT1,<PF_DSH1,<ZERO,<PF_MON1,<T_FF,<ZERO
P1hi    .byte >PF_SAT1,>PF_DSH1,>ZERO,>PF_MON1,>T_FF,>ZERO
P2lo    .byte <PF_SAT2,<PF_DSH2,<ZERO,<PF_MON2,<T_FF,<ZERO
P2hi    .byte >PF_SAT2,>PF_DSH2,>ZERO,>PF_MON2,>T_FF,>ZERO
Pclo    .byte <PC_SAT,<T_FF,<T_FF,<PC_MON,<PC_RED,<T_FF
Pchi    .byte >PC_SAT,>T_FF,>T_FF,>PC_MON,>PC_RED,>T_FF
Pmsk    .byte $FF,$60,$AC,$FF,$FF,$1A
Beat    .byte $42,$40,0,$40,0,0,0,0,0,0,0,0,0,0,0,0
Band0   .byte $32,$60,$90,$02,$40
Band1   .byte $26,$62,$94,$06,$42
Band2   .byte $1A,$66,$9A,$1A,$46
ActCol  .byte $1A,$66,$9C,$1A,$46
LifeN   .byte 0,0,0,1,3,3,3,3,3,3
Bar     .byte 0,$80,$C0,$E0,$F0,$F8,$FC,$FE,$FF
        include "gfx.asm"
