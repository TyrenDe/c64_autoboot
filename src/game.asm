// game.asm
// Simple C64 program loaded at $C000:
// - Black background + black border
// - Clear the screen
// - Print "IT WORKED!" centered on row 12 in rainbow colors
// - Loop forever.

#import "constants.asm"

.pc = GAME_ADDR "Main"

// Screen is 40x25. "IT WORKED!" is 10 chars wide.
// Centered column = (40-10)/2 = 15, row = 12.
// Offset = 12*40 + 15 = 495 = $01EF
.const SCREEN = SCREEN_RAM + 495
.const COLRAM = COLOR_RAM + 495
.const MSGLEN = 10

main:
    lda #BLACK
    sta BORDER_COLOR
    sta BG_COLOR

    lda #$93
    jsr CHROUT

    ldx #MSGLEN - 1
copy_loop:
    lda message,x
    sta SCREEN,x
    lda colors,x
    sta COLRAM,x
    dex
    bpl copy_loop

loop:
    jmp loop

.encoding "screencode_upper"
message:
    .text "IT WORKED!"

// Rainbow colors (space char color is ignored)
colors:
    .byte RED, ORANGE, BLACK, YELLOW, GREEN, LGREEN, CYAN, LBLUE, PURPLE, LRED
