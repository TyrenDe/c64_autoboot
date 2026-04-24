#import "constants.asm"

.pc = $0110 "Autoboot"

// BASIC: 10 X=PEEK(186):LOAD"*",X,1
// When loaded with LOAD"*",8 then RUN, reloads this file
// to $0110 (,1 = use PRG address), triggering autoboot.
.byte $08, $08                  // Next-line pointer (never followed; LOAD replaces program)
.byte $0a, $00                  // Line number: 10
.byte $58, $b2, $c2             // X = PEEK         ($b2 = '=' token, $c2 = PEEK token)
.byte $28, $31, $38, $36, $29   // (186)
.byte $3a                       // :
.byte $93                       // LOAD              ($93 = LOAD token)
.byte $22, $2a, $22             // "*"
.byte $2c, $58, $2c, $31        // ,X,1
.byte $00                       // End of BASIC line
.byte $00, $00                  // End of BASIC program

bankswitch:
    sei
    lda #$26
    sta $01
    nop
    nop

entry:
    jmp loader

.if (entry != $012f) {
    .error "entry must be at $012F for autoboot"
}

loader:
    lda #$37
    sta $01
    sei
    ldx #$ff
    txs

    lda #$93
    jsr CHROUT

    ldx #$00
printLoop:
    lda loadingMsg, x
    beq printed
    jsr CHROUT
    inx
    bne printLoop

printed:
    lda #$00
    jsr SETMSG

    lda #$04
    ldx #<gameName
    ldy #>gameName
    jsr SETNAM

    lda #$01
    ldx LAST_DEVICE
    ldy #$01
    jsr SETLFS

    lda #$00
    jsr KLOAD

    jmp GAME_ADDR

loadingMsg:
    .text "LOADING..."
    .byte 0

gameName:
    .text "GAME"

.if (* > $0203) {
    .error "loader too large, overflows into trampoline"
}

.fill $0203 - *, $02

    jmp bankswitch