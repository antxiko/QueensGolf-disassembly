# Queen's Golf - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Queen's Golf** (ASCII, 1984) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 7,961 bytes of code and 8,423 of named data; not one byte unassigned.
- **40.1 %** of the instructions commented, 441 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The whole round, shot by shot: [THE HOLES](docs/THE-HOLES.md).
- The L key, which loads another course from tape: [SECRETS](docs/SECRETS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/QueensGolf-disassembly/>
(in Spanish: <https://antxiko.github.io/QueensGolf-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `queensgolf.rom` (sha1 `1f72e0cd...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
