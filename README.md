# Yankee Trader

<!-- RECONSTRUCTION_STATUS -->
## Reconstruction Status

- **Version:** v3.6
- **Platform & Compiler:** DOS 16-bit; Microsoft QuickBASIC 3.00 (`QB.EXE`) + `LINK 3.06`
- **Byte-Exact Status:** Byte-exact (`cmp -s` exit 0 on all 7 EXEs: `YT`, `YTMAINT`, `YT-INIT`, `RMT-INIT`, `YTCONFIG`, `PORTNAME`, `LOCAL`).
- **Humanization Status:** Complete — all 9 `.BAS` source files (`YT.BAS`, `YT-SUB.BAS`, `YT-SUB2.BAS`, `YTMAINT.BAS`, `YT-INIT.BAS`, `RMT-INIT.BAS`, `YTCONFIG.BAS`, `PORTNAME.BAS`, `LOCAL.BAS`) have meaningful module/subroutine/variable/label names (0 auto-generated `P*`/`V*`/`AA*` identifiers remaining) and 1990s-style file and subroutine header docblocks, while preserving 100% byte-exact compilation.
<!-- /RECONSTRUCTION_STATUS -->

## Prerequisites

- **Python 3** (standard library only)
- **DOS emulator (`emu2`):** expected at `../../../tools/emu2/emu2` (or override via the `EMU2` environment variable)
- **QuickBASIC 3.00 toolchain** in `toolchain/qb30/`:
  - `QB.EXE` (Microsoft QuickBASIC Compiler 3.00)
  - `LINK.EXE` (Microsoft Overlay Linker 3.06)
  - `BRUN30.LIB`
  - `SMALLERR.OBJ` (used by `YTMAINT.EXE`)
- **Reference archive:** `YT36.ZIP` at `../../../research/door-trials/classic-doors/yankee-trader/YT36.ZIP` (SHA-256 `8c3414059c790f941a5581d45b3d8a977a4a0b1abd074bb8f69da9d843f9379a`, read-only)

## Source Modules & Targets

| Executable | Source Module(s) | Compiler Switches | Extra Objects |
| --- | --- | --- | --- |
| `YT.EXE` | `src/YT.BAS`, `src/YT-SUB.BAS`, `src/YT-SUB2.BAS` | `/C:8192/E/X/W`, `/C:8192/E/X`, `/C:8192/E/X` | — |
| `YTMAINT.EXE` | `src/YTMAINT.BAS` | `/Q` | `SMALLERR.OBJ` |
| `YT-INIT.EXE` | `src/YT-INIT.BAS` | `/Q` | — |
| `RMT-INIT.EXE` | `src/RMT-INIT.BAS` | `/Q` | — |
| `YTCONFIG.EXE` | `src/YTCONFIG.BAS` | *(none)* | — |
| `PORTNAME.EXE` | `src/PORTNAME.BAS` | `/Q` | — |
| `LOCAL.EXE` | `src/LOCAL.BAS` | *(none)* | — |

## Build & Verify

```sh
# Clean, extract reference EXEs from YT36.ZIP, compile, link, and verify cmp -s
python3 build.py

# Remove generated build/ and reference/ directories
python3 build.py clean
```

Every rebuilt executable is the untouched output of `LINK.EXE` 3.06 on `.OBJ` files produced by `QB.EXE` 3.00 (no post-link patching). Note that QuickBASIC 3.00's internal symbol buffer influences alignment pad bytes after odd-length string constants, so variable name lengths (and a small number of final characters) must be preserved when editing `src/*.BAS` to maintain byte-exact output.

### Plain DOS Build

On MS-DOS / FreeDOS / DOSBox with the period toolchain on `PATH`, run [`BUILD.BAT`](BUILD.BAT).

## Preservation & Rights Disclaimer

I claim **no ownership, copyright, or rights of any kind** over this software or this reconstructed source code. All rights remain with the original author(s) and rights holder(s).

This full decompilation is shared solely for historical preservation, education, bug fixing, and keeping decades-old software running on modern systems where the original source code is no longer publicly available. With modern LLMs, anyone can already decompile legacy binaries like this on their own—by sharing the finished reconstruction, I hope to save others from repeating the exact same compute-heavy experiments, wasting time, money, and electricity, and driving up power and GPU prices for everyone else.

- **If you are the original rights holder and lost your source code:** You are completely free to take this reconstruction and make it your own.
- **If you are the original rights holder and do not want this code hosted here:** Please contact me and I will gladly remove the reconstructed source code right away. If removed, I will replace it with a deterministic decompiler and script pipeline so that anyone who already owns an original binary can regenerate the code locally without needing an LLM—avoiding the wasted power, money, time, and hardware/energy cost of repeating the work.
