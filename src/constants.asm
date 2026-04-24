.const GAME_ADDR = $c000

// KERNAL routines
.const CHROUT = $ffd2
.const SETMSG = $ff90
.const SETNAM = $ffbd
.const SETLFS = $ffba
.const KLOAD = $ffd5

// VIC-II registers
.const BORDER_COLOR = $d020
.const BG_COLOR     = $d021

// Memory-mapped locations
.const SCREEN_RAM   = $0400
.const COLOR_RAM    = $d800
.const LAST_DEVICE  = $ba

// C64 colors
.const BLACK   = 0
.const WHITE   = 1
.const RED     = 2
.const CYAN    = 3
.const PURPLE  = 4
.const GREEN   = 5
.const BLUE    = 6
.const YELLOW  = 7
.const ORANGE  = 8
.const BROWN   = 9
.const LRED    = 10
.const DGREY   = 11
.const GREY    = 12
.const LGREEN  = 13
.const LBLUE   = 14
.const LGREY   = 15
