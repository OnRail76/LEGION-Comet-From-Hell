; ------------------------------------------------------------
; BANCO 0: pantallas, logica y sonido
; ------------------------------------------------------------
        SUBROUTINE
Boot    ldx #0
        txa
.clr    sta 0,x
        inx
        bne .clr
        lda #$A7
        sta rnd
        lda SWCHB
        and #8
        sta swold
; ============ pantallas de texto ============
        SUBROUTINE
ScreenLoop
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
        lda #59
        ldx #0
        stx PF0
        stx PF1
        stx PF2
        stx COLUBK
        stx ENAM0
        stx ENAM1
        stx ENABL
        stx GRP0
        stx GRP1
        jsr Pos0
        lda #67
        inx
        jsr Pos0
        sta WSYNC
        sta HMOVE
        lda #3
        sta NUSIZ0
        sta NUSIZ1
        sta VDELP0
        sta VDELP1
        jsr Sound
        jsr ScrLogic
        sta HMCLR
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
        lda #230
        sta TIM64T
; lista de textos: lineas de espera, texto*7, color
        ldx state
        lda ScrTab,x
        cpx #ST_ACT
        bne .nact
        ldx act
        lda ActTab,x
.nact   sta zn
.item   ldx zn
        lda List,x
        beq .done
        tay
.wait   sta WSYNC               ; franjas animadas en el color del acto
        tya
        clc
        adc t3
        and #63
        tax
        lda Lum,x
        beq .blk
        ora t4
.blk    sta COLUBK
        dey
        bne .wait
        sty COLUBK
        sta WSYNC
        sty COLUBK
        ldx zn
        ldy List+1,x
        cpy #$FF
        beq .scoretx
        lda TXTAB,y
        ldx #10
.pt     sta sp+1,x
        dex
        dex
        bpl .pt
        sta WSYNC
        ldx #0
.pl     lda TXTAB+1,y
        sta sp,x
        iny
        inx
        inx
        cpx #12
        bne .pl
        beq .col
.scoretx                        ; puntuacion
        sta WSYNC
        sta WSYNC
        sta WSYNC
        jsr ScorePt
.col    sta WSYNC
        ldx zn
        lda List+2,x
        bne .c1
        lda t4                  ; 0 = color del acto, vivo
        ora #$0A
.c1     sta COLUP0
        sta COLUP1
        lda List+1,x
        beq .big
        ldx #9
        .byte $2C
.big    ldx #13
        jsr Text48
        lda zn
        clc
        adc #3
        sta zn
        bne .item
.done   sta WSYNC
        lda #0
        sta COLUBK
.vw     lda INTIM
        bne .vw
        ldx #2
        sta WSYNC
        stx VBLANK
        lda #34
        sta TIM64T
.osw    lda INTIM
        bne .osw
        lda state
        cmp #ST_PLAY
        bne .again
        jmp GoGame
.again  jmp ScreenLoop

        SUBROUTINE
ScorePt ldx #11
        lda #>DIG0
.h      sta sp,x
        dex
        dex
        bpl .h
        ldx #0
        ldy #0
.s      lda score,x
        lsr
        lsr
        lsr
        lsr
        stx t1
        tax
        lda Mul50,x
        sta sp,y
        ldx t1
        lda score,x
        and #15
        tax
        lda Mul50,x
        sta sp+2,y
        iny
        iny
        iny
        iny
        ldx t1
        inx
        cpx #3
        bne .s
        rts
Mul50   .byte <DIG0,<DIG0+5,<DIG0+10,<DIG0+15,<DIG0+20,<DIG0+25,<DIG0+30,<DIG0+35,<DIG0+40,<DIG0+45

        SUBROUTINE
Pos0    sec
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

; ---- logica de las pantallas
        SUBROUTINE
ScrLogic
        lda frame
        lsr
        sta t3                  ; fase de las franjas
        ldx act
        lda Hue,x
        ldx state
        cpx #ST_ACT
        beq .h
        lda #$40
        cpx #ST_WIN
        bne .h
        lda #$90
.h      sta t4
        lda SWCHB
        lsr
        bcc .start              ; RESET
        lda stmr
        beq .ready
        dec stmr
        rts
.ready  cpx #ST_ACT
        beq .play
        lda INPT4
        bmi .up
        lda hold                ; hay que soltar antes el boton
        bne .rt
        cpx #ST_TITLE
        beq .start
        cpx #ST_WIN
        beq .loop
        lda #ST_TITLE
        sta state
        lda #20
        sta stmr
        sta hold
        rts
.up     lda #0
        sta hold
.rt     rts
.loop   lda loopn
        cmp #9
        bcs .l9
        inc loopn
.l9     lda #0
        sta act
        beq ToAct
.play   lda #ST_PLAY
        sta state
        jmp InitAct
.start
NewGame ldx #0
        stx act
        stx loopn
        stx score
        stx score+1
        stx score+2
        lda #4
        sta lives
        lda #8
        sta soul
        SUBROUTINE
ToAct   lda #ST_ACT
        sta state
        lda #140
        sta stmr
        lda #0
        sta sfx
        sta mstep
        rts

        SUBROUTINE
InitAct ldx #0
        stx boss
        stx comet
        stx dying
        stx slow
        stx invert
        stx flash
        stx est
        stx est+1
        stx est+2
        stx etm
        stx eacc
        stx mstep
        lda #1
        sta hold
        lda #$FF
        sta m0y
        sta m1y
        sta bly
        sta beamy
        lda #20
        sta m0x
        sta m1x
        sta blx
        lda #90
        sta inv
        ldx act
        lda Waves,x
        sta bhp
        SUBROUTINE
Respawn lda #24
        sta sx
        sta px
        lda #30
        sta sy
        sta py
        rts

; ============ logica de un cuadro ============
        SUBROUTINE
Logic
        jsr Sound
        lda SWCHB
        lsr
        bcs .norst
        jmp NewGame
.norst  lda flash
        beq .f0
        dec flash
.f0     lda invert
        beq .f1
        dec invert
.f1     lda inv
        beq .f2
        dec inv
.f2     lda slow
        beq .f3
        dec slow
.f3     lda frame               ; el alma se recarga con el tiempo
        and #$7F
        bne .f4
        jsr AddSoul
.f4
; ---- laser contra P1
        lda m0y
        bmi .nolaser
        lda comet
        bne .nolaser
        bit CXM0P
        bpl .nol1
        lda boss
        beq .le
        lda est
        bmi .nol1
        lda etm
        bne .nol1
        jsr OffM0
        jsr HurtBoss
        jmp .nolaser
.le     ldx #0
        lda m0y
        cmp #45
        bcs .lz
        inx
        cmp #22
        bcs .lz
        inx
.lz     lda est,x
        beq .nol1
        cmp #$40
        bcs .nol1
        pha
        jsr OffM0
        pla
        cmp #$20                ; centinela: indestructible
        bcs .clink
        dec est,x
        bne .clink
        jsr KillEn
        jmp .nolaser
.clink  lda #FX_HIT
        jsr PlayFx
        jmp .nolaser
.nol1   bit CXM0FB              ; los monolitos paran los disparos
        bpl .nolaser
        jsr Mono
        bne .nolaser
        jsr OffM0
.nolaser
        bit CXM1FB
        bpl .m1ok
        jsr Mono
        bne .m1ok
        lda #$FF
        sta m1y
.m1ok
; ---- nave
        lda dying
        beq .alive
        dec dying
        bne .shipend
        dec lives
        bne .resp
        lda #ST_OVER
        sta state
        lda #90
        sta stmr
        sta hold
        rts
.resp   jsr Respawn
        lda #120
        sta inv
.shipend jmp ShipDone
.alive  bit CXPPMM
        bpl .nobody
        ldx #0
        lda boss
        beq .fz
        lda est
        bmi .nobody
        lda etm
        bne .nobody
        lda comet
        beq .hit
        lda frame               ; el cometa muerde al jefe
        and #7
        bne .nobody
        jsr HurtBoss
        jmp .nobody
.fz     lda est,x               ; zona viva que solapa con la nave
        beq .fn
        cmp #$40
        bcs .fn
        lda ey,x
        sec
        sbc sy
        clc
        adc #13
        cmp #22
        bcc .found
.fn     inx
        cpx #3
        bne .fz
        beq .nobody
.found  lda comet
        beq .hit
        jsr KillEn
        jmp .nobody
.hit    jsr Die
.nobody bit CXM1P
        bpl .nom1
        lda m1y
        bmi .nom1
        lda #$FF
        sta m1y
        jsr Die
.nom1   bit CXP0FB
        bvc .noball
        lda bly
        bmi .noball
        lda #$FF
        sta bly
        lda act
        cmp #2
        bne .orb
        lda comet
        ora inv
        bne .noball
        lda #90
        sta slow
        lda #FX_ICE
        jsr PlayFx
        jmp .noball
.orb    jsr Die
.noball bit CXP0FB
        bpl .nopf
        lda beamy
        bmi .nob
        jsr Die
.nob    jsr Mono
        bne .nopf
        lda px                  ; muro: vuelve a la posicion anterior
        sta sx
        lda py
        sta sy
.nopf   lda dying
        beq .ctl
        jmp ShipDone
.ctl    lda sx
        sta px
        lda sy
        sta py
; mando
        lda SWCHA
        ldy invert
        beq .noinv
        pha                     ; Voz de Dios: arriba <-> abajo
        and #$C0
        sta t1
        pla
        and #$30
        cmp #$10
        beq .sw
        cmp #$20
        bne .sw2
.sw     eor #$30
.sw2    ora t1
.noinv  sta t1
        ldx #1                  ; paso vertical
        lda slow
        beq .fast
        bit SWCHB               ; dificultad A: el hielo congela
        bvc .slo
        lda #$F0
        sta t1
.slo    lda frame
        and #3
        beq .fast
        dex
.fast   stx t2
        lda comet
        beq .nc
        inc t2
.nc     lda t1
        and #$10
        bne .nup
        lda sy
        clc
        adc t2
        cmp #PR-SH
        bcc .sup
        lda #PR-SH
.sup    sta sy
.nup    lda t1
        and #$20
        bne .ndn
        lda sy
        sec
        sbc t2
        beq .sdm
        bcs .sdn
.sdm    lda #1
.sdn    sta sy
.ndn    lda frame               ; 1.5 px por cuadro, 2.5 en cometa
        and #1
        clc
        adc #1
        ldy comet
        beq .hc
        adc #1
.hc     sta t2
        bit t1
        bmi .nr
        lda sx
        clc
        adc t2
        cmp #112
        bcc .sr
        lda #112
.sr     sta sx
.nr     bit t1
        bvs .nl
        lda sx
        sec
        sbc t2
        cmp #12
        bcs .sl
        lda #12
.sl     sta sx
.nl
; boton
        lda INPT4
        bmi .rel
        lda hold
        bne .held
        lda m0y
        bpl .held
        lda comet
        bne .held
        lda sx
        clc
        adc #15
        sta m0x
        lda sy
        clc
        adc #2
        sta m0y
        lda #FX_LASER
        jsr PlayFx
.held   lda hold
        cmp #120                ; 2 s a 60 Hz: Comet Overdrive
        bcs .full
        inc hold
        bne .btn
.full   jsr GoComet
        jmp .btn
.rel    lda #0
        sta hold
.btn    lda SWCHB               ; interruptor COLOR/BN
        and #8
        cmp swold
        beq .nosw
        sta swold
        jsr GoComet
.nosw
; cometa: estela
        lda comet
        beq .laser
        dec comet
        beq .cend
        lda sx
        sec
        sbc #8
        sta m0x
        lda frame
        and #3
        clc
        adc sy
        adc #1
        sta m0y
        bne ShipDone
.cend   lda #50
        sta inv
        jsr OffM0
        jmp ShipDone
.laser  lda m0y
        bmi ShipDone
        lda m0x
        clc
        adc #10
        cmp #150
        bcc .lm
        jsr OffM0
        jmp ShipDone
.lm     sta m0x
        SUBROUTINE
ShipDone
; ---- proyectiles enemigos
        lda m1y
        bmi .nm1
        lda m1x
        sec
        sbc #2
        bit SWCHB
        bvc .m1s
        sbc #1
.m1s    cmp #6
        bcc .m1off
        sta m1x
        lda frame
        lsr
        bcc .nm1
        lda m1y
        clc
        adc m1v
        beq .m1off
        cmp #PR
        bcs .m1off
        sta m1y
        bcc .nm1
.m1off  lda #$FF
        sta m1y
.nm1    lda bly
        bmi .nbl
        lda blx
        sec
        sbc #2
        cmp #6
        bcs .blk
        lda #$FF
        sta bly
        bne .nbl
.blk    sta blx
.nbl
        lda boss
        beq Enemies
        jmp Boss
; ============ oleadas ============
        SUBROUTINE
Enemies ldx act
        lda EInt,x
        sta t2                  ; pixeles enteros
        lda ESpd,x
        ldy loopn
        beq .l0
        clc
        adc #$50
        bcc .l0
        inc t2
.l0     clc
        adc eacc
        sta eacc
        bcc .na
        inc t2
.na     lda #0
        sta t3                  ; hay alguien?
        ldx #2
.en     lda est,x
        beq .nxt
        inc t3
        cmp #$40
        beq .pend
        bcs .boom
        lda ex,x
        sec
        sbc t2
        cmp #6
        bcs .stay
        lda #0
        sta est,x
        beq .nxt
.stay   sta ex,x
        ; zigzag
        lda frame
        lsr
        lsr
        ldy act
        cpy #3
        bne .zz
        cpx #1
        beq .zz
        lsr                     ; el centinela patrulla despacio
.zz     clc
        adc ZPh,x
        and #15
        cmp #8
        bcc .up
        eor #15
.up     clc
        adc ZBase,x
        sta ey,x
        bne .nxt
.pend   dec etm,x
        bne .nxt
        lda #138
        sta ex,x
        lda ZBase,x
        sta ey,x
        ldy act
        cpy #3
        bne .hp
        cpx #1
        beq .hp1
        lda #$3F                ; centinela
        bne .shp
.hp1    ldy #0
.hp     lda EHp,y
.shp    sta est,x
        bne .nxt
.boom   dec est,x
        lda est,x
        cmp #$81
        bcs .nxt
        lda #0
        sta est,x
.nxt    dex
        bpl .en
        lda t3
        bne .fire
; oleada terminada
        lda bhp
        beq .toboss
        dec bhp
        lda rnd
        and #$0C
        tay
        ldx #2
.sp     lda WavT,y
        sta etm,x
        lda #$40
        sta est,x
        iny
        dex
        bpl .sp
        rts
.toboss jmp StartBoss
; disparo de las oleadas
.fire   ldy act
        cpy #1
        bne .nof
        lda frame               ; acto 2: destello sonico, luego disparo
        and #$7F
        bne .nofl
        lda #40
        sta flash
        lda #FX_SCREAM
        jsr PlayFx
.nofl   lda flash
        cmp #24
        beq .shoot
        bit SWCHB
        bvc .r
        cmp #8
        beq .shoot
.r      rts
.nof    lda frame
        bit SWCHB
        bvc .nh
        asl                     ; dificultad A: el doble de disparos
.nh     and #$3F
        cmp #$20
        bne .r
.shoot  lda rnd
        and #3
        tax
        cpx #3
        bne .try
        ldx #0
.try    ldy #3
.t1     lda est,x
        beq .tn
        cmp #$40
        bcs .tn
        lda ex,x
        cmp #60
        bcs .go
.tn     dex
        bpl .t2
        ldx #2
.t2     dey
        bne .t1
        rts
.go     lda act
        cmp #2
        beq .ice
        lda m1y
        bpl .r
        lda ex,x
        sta m1x
        lda ey,x
        clc
        adc #5
        sta m1y
        ldy loopn               ; desde la vuelta 2 apuntan
        bne AimM1
        sty m1v
        rts
.ice    lda bly
        bpl .r2
        lda ex,x
        sta blx
        lda ey,x
        clc
        adc #5
        sta bly
        lda #FX_LASER
        jmp PlayFx
.r2     rts

        SUBROUTINE
AimM1   ldy #0
        lda sy
        clc
        adc #3
        sec
        sbc m1y
        bcs .pos
        cmp #$FA                ; menos de 6 filas: recto
        bcs .st
        dey
        bne .st
.pos    cmp #6
        bcc .st
        iny
.st     sty m1v
        rts

; ============ jefes ============
        SUBROUTINE
StartBoss
        ldx act
        lda BossHp,x
        sta bhp
        lda #1
        sta boss
        sta est
        sta bdir
        lda #0
        sta btm
        sta est+1
        sta est+2
        sta mstep
        lda #70
        sta etm
        lda #116
        sta ex
        lda #25
        sta ey
        rts
        SUBROUTINE
Boss    lda est
        bpl .alive
        dec est                 ; agonia
        lda est
        cmp #$80
        beq .dead
        and #15
        bne .r
        lda #FX_BOOM
        jmp PlayFx
.r      rts
.dead   lda #8
        sta soul
        inc act
        lda act
        cmp #5
        bcs .win
        jmp ToAct
.win    lda #4
        sta act
        lda #ST_WIN
        sta state
        lda #120
        sta stmr
        sta hold
        rts
.alive  lda etm
        beq .fight
        dec etm
        rts
.fight  inc btm
        lda #1
        sta est
; movimiento
        ldx act
        lda beamy               ; Oculus se queda quieto al disparar
        bpl .nomove
        cpx #2
        bne .mv
        lda btm
        cmp #100
        bcs .nomove
.mv     cpx #3
        bcs .follow
        lda frame
        lsr
        bcc .nomove
        lda ey
        clc
        adc bdir
        sta ey
        cmp #2
        bcc .bup
        cmp #PR-BH-1
        bcc .nomove
        lda #$FF
        .byte $2C
.bup    lda #1
        sta bdir
        bne .nomove
.follow lda frame
        and #3
        bne .nomove
        lda sy
        sec
        sbc #4
        bcs .f1
        lda #1
.f1     cmp #PR-BH
        bcc .f2
        lda #PR-BH-1
.f2     cmp ey
        beq .nomove
        bcc .fd
        inc ey
        .byte $2C
.fd     dec ey
.nomove cpx #0
        beq BMaw
        dex
        beq BVoid
        dex
        bne .no2
        jmp BOcu
.no2
        dex
        bne .leg
        jmp BVox
.leg    jmp BLeg
; Saturnus Maw: abre la boca y escupe en diagonal
        SUBROUTINE
BMaw    lda btm
        and #64
        bne .open
        lda btm
        and #63
        bne .r
        lda bly                 ; esfera de energia
        bpl .r
        lda ex
        sta blx
        lda ey
        clc
        adc #7
        sta bly
.r      rts
.open   inc est
        lda btm
        and #31
        cmp #12
        bne .r
        jmp BFire
; The Screaming Void: empuja a la izquierda
        SUBROUTINE
BVoid   lda btm
        and #$7F
        cmp #56
        bcs .cl
        inc est
        lsr
        bcc .nop
        lda dying
        ora comet
        bne .nop
        lda sx
        cmp #13
        bcc .nop
        dec sx
.nop    lda btm
        and #7
        bne .nz
        lda #FX_DRONE
        jsr PlayFx
.nz     lda btm
.cl     and #31
        cmp #8
        beq BFire
        rts
; Vox Dei: invierte el mando
        SUBROUTINE
BVox    lda btm
        bne .nv
        lda #24
        sta flash
        lda #$12
        sta fcol
        lda #130
        sta invert
        lda #FX_VOICE
        jsr PlayFx
.nv     lda flash
        beq .nf
        inc est
.nf     lda btm
        and #31
        cmp #16
        beq BFire
        rts
; Legion
        SUBROUTINE
BLeg    lda btm
        and #32
        beq .p
        inc est
.p      lda bhp
        cmp #41
        lda btm
        and #31
        bcs .sl
        and #15
.sl     cmp #8
        beq BFire
        rts
        SUBROUTINE
BFire   lda m1y
        bpl .no
        lda ex
        sec
        sbc #2
        sta m1x
        lda ey
        clc
        adc #7
        sta m1y
        lda #FX_LASER
        jsr PlayFx
        jmp AimM1
.no     rts
; Oculus Glacies: aviso helado y rayo continuo
        SUBROUTINE
BOcu    lda btm
        cmp #100
        bcs .tele
        and #31
        bne .no
        lda bly
        bpl .no
        lda ex
        sta blx
        lda ey
        clc
        adc #7
        sta bly
        rts
.no     rts
.tele   inc est
        ldy #$90
        sty fcol
        ldy #2
        sty flash
        cmp #145
        bcc .no
        cmp #200
        bcs .end
        ldy ey
        iny
        iny
        iny
        iny
        iny
        iny
        iny
        sty beamy
        and #7
        bne .no
        lda #FX_DRONE
        jmp PlayFx
.end    lda #$FF
        sta beamy
        lda #0
        sta btm
        rts

; ============ utilidades ============
Mono    lda boss                ; Z=1 si los monolitos son solidos
        bne .r
        lda act
        cmp #3
.r      rts
        SUBROUTINE
OffM0   lda #$FF
        sta m0y
        rts
        SUBROUTINE
Die     lda inv
        ora comet
        ora dying
        bne .r
        lda #50
        sta dying
        lda #0
        sta slow
        sta invert
        sta hold
        lda #$FF
        sta m0y
        sta m1y
        sta bly
        lda #FX_DEATH
        jmp PlayFx
.r      rts
        SUBROUTINE
GoComet lda soul
        cmp #8
        bne .r
        lda comet
        ora dying
        bne .r
        sta soul
        sta slow
        lda #140
        sta comet
        lda #FX_COMET
        jmp PlayFx
.r      rts
        SUBROUTINE
AddSoul lda comet
        bne .r
        lda soul
        cmp #8
        bcs .r
        inc soul
        lda soul
        cmp #8
        bne .r
        lda #FX_READY
        jmp PlayFx
.r      rts
KillEn  lda #$98                ; X = zona
        sta est,x
        lda #FX_BOOM
        jsr PlayFx
        jsr AddSoul
        ldy act
        lda Points,y
        SUBROUTINE
AddSc   sed
        clc
        adc score+1
        sta score+1
        bcc .nc
        lda score
        adc #0
        sta score
        lda lives               ; vida extra cada 10.000
        cmp #5
        bcs .nc
        inc lives
.nc     cld
        rts
        SUBROUTINE
HurtBoss
        dec bhp
        beq .kill
        lda #FX_HIT
        jmp PlayFx
.kill   lda #$80+90
        sta est
        lda #$FF
        sta m1y
        sta bly
        sta beamy
        lda #0
        sta invert
        sta flash
        lda #150
        sta inv
        ldy act
        lda BPts,y
        jmp AddSc

; ============ sonido ============
        SUBROUTINE
PlayFx  cmp sfx                 ; respeta X; prioridad por numero
        bcc .r
        sta sfx
        tay
        lda FxL,y
        sta sfxt
.r      rts
        SUBROUTINE
Sound   lda sfx
        beq .mus
        ldy sfx
        lda FxC,y
        sta AUDC1
        lda sfxt
        and FxM,y               ; vibracion
        clc
        adc FxF,y
        sta t1
        lda FxL,y               ; barrido: base + tiempo/4 * delta
        sec
        sbc sfxt
        lsr
        lsr
        ldx FxD,y
        beq .nd
        bmi .dn
        clc
        adc t1
        jmp .sf
.dn     eor #$FF
        sec
        adc t1
        jmp .sf
.nd     lda t1
.sf     sta AUDF1
        lda sfxt
        lsr
        cmp #13
        bcc .v
        lda #13
.v      sta AUDV1
        dec sfxt
        bne .mus
        lda #0
        sta sfx
        sta AUDV1
; musica
.mus    lda state
        cmp #ST_OVER
        beq .quiet
        lda dying
        bne .quiet
        dec mtm
        bpl .env
        lda #7
        ldx boss
        beq .t
        lda #5
.t      sta mtm
        inc mstep
.env    lda mstep
        and #31
        sta t1
        ldx #0
        lda state
        cmp #ST_PLAY
        bne .song               ; titulo, actos y final: estribillo
        ldx act
        inx
        lda boss
        beq .song
        ldx #6
.song   lda SongO,x
        clc
        adc t1
        ldx t1
        cpx #16
        bcc .half
        sbc #16                 ; segunda vuelta del patron
.half   tay
        lda Songs,y
        beq .rest
        ldx #12                 ; bajo cuadrado grave
        asl
        bpl .bass
        ldx #4                  ; voz aguda, AUDC0 = 4
.bass   stx AUDC0
        lsr
        and #31
        sta AUDF0
        lda mtm
        clc
        adc #3
        cpx #4
        bne .vol
        lsr
.vol    sta AUDV0
        jmp .perc
.rest   sta AUDV0
.perc   lda sfx
        bne .pr
        lda mstep
        and #7
        tay
        lda Perc,y
        beq .poff
        sta AUDF1
        lda #8
        sta AUDC1
        lda mtm
        sec
        sbc #2
        bcs .pv
.poff   lda #0
.pv     sta AUDV1
.pr     rts
.quiet  lda #0
        sta AUDV0
        rts

; ---- datos
Waves   .byte 8,8,8,8,10
BossHp  .byte 25,35,45,55,80
EHp     .byte 2,2,3,1,2
EInt    .byte 1,1,0,0,1
ESpd    .byte $20,$00,$E0,$D0,$60
Points  .byte $01,$02,$03,$05,$04
BPts    .byte $10,$20,$30,$40,$90
ZBase   .byte 46,23,1
ZPh     .byte 0,4,8
WavT    .byte 1,1,1,0, 1,24,48,0, 30,1,30,0, 48,24,1,0
;             -   laser hit dron grito hielo boom lista voz cometa muerte
FxC     .byte 0,  4,   8,  6,  7,  4,   8,  4,  6,  8,   8
FxF     .byte 0,  6,   4, 26, 28,  4,  12, 14, 20, 24,  10
FxD     .byte 0,  1,   0,  0,$FF,  1,   1,$FF,  1,$FF,   1
FxM     .byte 0,  0,   0,  1,  3,  2,   0,  0,  3,  3,   1
FxL     .byte 0, 10,   6,  8, 40, 20,  24, 24, 60,100,  60
Perc    .byte 30,0,0,0,7,0,30,0
SongO   .byte 0,16,32,0,48,64,80
; $80 = grave (AUDC 12), $C0 = agudo (AUDC 4), riff original en mi frigio
Songs   .byte $9F,$9F,$DF,$9D,$9F,$9F,$DD,$DA,$9A,$9A,$D7,$9D,$9F,$DD,$DF,0      ; estribillo
        .byte $9F,0,$9F,$9F,$9D,0,$9F,0,$9A,0,$9A,$9D,$9F,0,$97,$9A             ; acto 1
        .byte $9F,0,0,0,$DD,0,0,$DF,$9D,0,0,0,$DA,0,$DD,0                       ; acto 2
        .byte $9F,0,$97,0,$9F,0,$96,0,$9F,0,$95,0,$96,$97,$9A,$9D               ; acto 4
        .byte $9F,$9F,$9F,$9D,$9F,$9F,$9F,$9A,$9F,$9F,$97,$96,$97,$9A,$9D,$9D   ; acto 5
        .byte $9F,$9D,$9F,$9A,$9F,$9D,$9F,$96,$9F,$9D,$9F,$95,$D7,$D9,$DD,$DF   ; jefes
Hue     .byte $30,$60,$90,$10,$40
Lum     .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        .byte 0,0,0,0,0,0,0,0,2,2,2,2,4,4,6,6,8,8,6,6,4,4,2,2,2,2,0,0,0,0,0,0
; listas: espera, texto*7 ($FF = puntos), color (0 = del acto)
List
L_TI    .byte 26,T_LEGION*7,$46, 8,T_S5A*7,$1C, 1,T_S5B*7,$2A, 44,T_FIRE*7,$0E, 8,T_Y26*7,$06, 0
L_A1    .byte 50,T_A1*7,$0E, 24,T_S1A*7,$1C, 5,T_S1B*7,$1C, 0
L_A2    .byte 50,T_A2*7,$0E, 24,T_S2A*7,$68, 5,T_S2B*7,$68, 0
L_A3    .byte 50,T_A3*7,$0E, 24,T_S3A*7,$9C, 5,T_S3B*7,$9C, 0
L_A4    .byte 50,T_A4*7,$0E, 24,T_S4A*7,$1A, 5,T_S4B*7,$1A, 0
L_A5    .byte 50,T_A5*7,$0E, 24,T_S5A*7,$46, 5,T_S5B*7,$46, 0
L_GO    .byte 50,T_GO1*7,$46, 16,T_GO2*7,$0E, 24,$FF,$1C, 0
L_WI    .byte 40,T_WI1*7,$9C, 5,T_WI2*7,$9C, 24,$FF,$1C, 24,T_LEGION*7,$42, 0
ScrTab  .byte L_TI-List,0,0,L_GO-List,L_WI-List
ActTab  .byte L_A1-List,L_A2-List,L_A3-List,L_A4-List,L_A5-List
        include "text48.asm"
        include "text.asm"
