# C64 Autoboot Loader

A Commodore 64 autoboot loader written in 6502 assembly. Loads a game file from disk automatically using a stack-manipulation trick, inspired by the technique used in *Where in the World Is Carmen Sandiego?*

## How It Works

The autoboot program loads at `$0110`, overwriting part of the 6502 stack. When the KERNAL `LOAD` routine finishes, its `RTS` reads a crafted return address from the stack, redirecting execution to the loader — which then loads and jumps to the game file at `$C000`.

**Two load paths are supported:**

| Method | Command |
|--------|---------|
| Direct autoboot | `LOAD "*",8,1` |
| BASIC fallback | `LOAD "*",8` then `RUN` |

Both paths work because the stack region (`$0132`–`$0202`) is filled with `$02`. Any `RTS` reads `$02,$02` → address `$0202` → +1 = `$0203`, which hits a `JMP` trampoline back to the loader entry point. This works regardless of stack pointer depth.

## Project Structure

```
src/
  autoboot.asm     - Autoboot loader (loads at $0110, fits in 1 disk block)
  game.asm         - Game payload (loads at $C000)
  constants.asm    - Shared constants (KERNAL routines, VIC-II, colors)
build/             - Build output (gitignored)
project-config.json - VS64 project configuration
```

## Prerequisites

- **Java Runtime** — required by KickAssembler
- **[KickAssembler](http://theweb.dk/KickAssembler/)** — 6502 cross-assembler
- **[VICE](https://vice-emu.sourceforge.io/)** — C64 emulator (provides `c1541` for disk image creation and `x64sc` for testing)

## VS Code Setup

### Recommended Extensions

Open the project in VS Code and install the recommended extensions when prompted, or install manually:

- **[VS64](https://marketplace.visualstudio.com/items?itemName=paulhocker.vs64)** (`paulhocker.vs64`) — C64 development toolkit (build system, debugging)
- **[Kick Assembler](https://marketplace.visualstudio.com/items?itemName=captain-codeman.kick-assembler)** (`captain-codeman.kick-assembler`) — Syntax highlighting for KickAssembler

### Tool Path Configuration

The build tasks reference two environment variables. Set these on your system:

| Variable | Example Value | Purpose |
|----------|--------------|---------|
| `KICKASS_HOME` | `E:\C64\Tools\KickAssembler` | Directory containing `KickAss.jar` |
| `VICE_HOME` | `E:\C64\Tools\GTK3VICE-3.9-win64` | VICE installation root (contains `bin\c1541.exe`) |

**Windows** (System Environment Variables):
```
setx KICKASS_HOME "C:\path\to\KickAssembler"
setx VICE_HOME "C:\path\to\VICE"
```

Restart VS Code after setting environment variables.

### VS64 Configuration

The `project-config.json` file configures VS64. Ensure KickAssembler is set as the toolkit in VS64's extension settings.

## Building

Use the default build task in VS Code (`Ctrl+Shift+B`) which runs **build d64**. This:

1. Assembles `autoboot.prg` via VS64
2. Assembles `game.prg` via KickAssembler
3. Creates `thegame.d64` disk image via `c1541`

## Testing

### In VICE Emulator

Attach `build/thegame.d64` as a disk image, then test both load paths:

```
LOAD "*",8,1
```

Or the BASIC fallback:

```
LOAD "*",8
RUN
```

Both should display "IT WORKED!" in rainbow colors on a black screen.

### On Real Hardware

The **c64: mount d64** task mounts the D64 disk image on drive A of a C64 via an [Ultimate](https://ultimate64.com/) cartridge's REST API. After mounting, type `LOAD "*",8,1` on the C64 to load and run.

## Memory Map

| Address | Content |
|---------|---------|
| `$0110`–`$0121` | Tokenized BASIC program: `10 X=PEEK(186):LOAD"*",X,1` |
| `$0128`–`$012E` | Bank switch code (`SEI; LDA #$26; STA $01; NOP; NOP`) |
| `$012F`–`$0131` | Entry point: `JMP loader` |
| `$0132`–`$0179` | Loader code (clears screen, loads "GAME" file, jumps to `$C000`) |
| `$017A`–`$0202` | Stack fill (`$02` bytes) |
| `$0203`–`$0205` | RTS trampoline: `JMP bankswitch` |
| `$C000`+ | Game payload |

## License

[The Unlicense](LICENSE.md) — public domain.
