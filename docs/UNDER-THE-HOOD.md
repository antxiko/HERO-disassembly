# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `hero.rom` (32,768 bytes, sha1 `ebb70722f75279911cce79e6bd78b8f514561b0f`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte for byte reassembly and checks
    make test         # the tests (the game ones need PIL and numpy)
    make imagenes     # the pictures of the site
    make gif          # the GIFs
    make musica       # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes of the cartridge | 16,384 |
| of them, code | 9,301 |
| and data, named | 7,083 |
| unidentified bytes | 0 |
| instructions | 4,435 |
| commented instructions | 2,275 (51.3%) |
| routines and labels | 580 |

The 256 rooms drawn from the ROM are the same as those of the cartridge running, with all their colours and creatures; and also with the walls broken and in the dark. Fourteen whole screens of a game are the same dot by dot. Everything is measured on our own emulator, not on a real MSX.

## A room in eight bytes

The 256 rooms take up 2,048 bytes, eight each (0x37F6): which creatures there are and where, whether there is a lamp, which way you go on, and the shape of the walls. Only **the left half** is written: the right is its mirror image, or the same again (`dale_la_vuelta`, 0x2E90).

The ceiling is not there either: it is the floor of the room above (`techo_de_la_sala`, 0x2E0A).

## In the BIOS's place

The dump is 32 KB, but it is the same 16 KB twice. The BIOS finds the second copy at 0x4000, and jumps to the address it gives, which is in the first, right where the BIOS lives. From there the game goes its own way: its own interrupt (`interrupcion_z80`, 0x0038), and straight to the video, the sound and the keyboard. It never calls the BIOS.

## Everything inside the interrupt

The main loop only says "I have finished" and waits (`espera_cuadro`, 0x00FB). The whole game runs in the interrupt (`un_cuadro`, 0x01EB). Drawing a room takes several frames, and meanwhile only the short sounds carry on.

## Nine things that move

The power, the two swings of the creatures, the raft, the hero's height, his position, the thrust, the length of the laser and the tentacle are **the same thing**: a number with a speed and two limits (`mueve_movil`, 0x1227). Each has a routine for when it reaches a limit. Leaving the screen by one side, for instance, is reaching the limit.

## 37 places

The hero only stops at 37 columns, the ones that line up with the walls. On letting go of the key he finishes the step to the next one. That way he always drops straight down the shafts.
