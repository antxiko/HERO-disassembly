# H.E.R.O. - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **H.E.R.O.** (Activision / Pony Canyon, 1984) for the MSX, a 16 KB cartridge that takes the BIOS's place.

- **100 %** of the binary explained: 9,301 bytes of code and 7,083 of named data; not one byte unassigned.
- **51.3 %** of the instructions commented, 580 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The maps of all 20 levels, whole: [THE LEVELS](docs/THE-LEVELS.md). What there is in the mine, with its rules: [THE MINE](docs/THE-MINE.md).
- The levels that make you go back up, the specks that are program and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on a Z80 written in Python.

The site: <https://antxiko.github.io/HERO-disassembly/>
(in Spanish: <https://antxiko.github.io/HERO-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `hero.rom` (sha1 `ebb70722...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
