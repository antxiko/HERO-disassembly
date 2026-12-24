# Secrets and bugs

## Going down is not always enough

In levels **11, 13 and 18**, whoever keeps going down by the handiest gap ends up in a dead end. The way through means going back up to a room already passed, and leaving by another side. They are marked in [THE LEVELS](THE-LEVELS.html).

In level 2 there is another trick: the shaft on the right of the second room leads to a closed hole.

## Dynamite does not kill in mid-air

It only checks whoever is **on the ground**, at the same height and close by (`mata_al_de_al_lado`, 0x03B8). In the air it does nothing, not even right against you. You can light it, press up and come out alive on top of the explosion.

## Dying opens the wall

The wall that opens and closes only moves while the game is running. If you die in front of it, it carries on until it is open, and stops there (`cierra_pared`, 0x2E25). **On that visit it never closes again.**

## The tentacle waits

The tentacle does not move until the hero walks or flies sideways. If you enter the room and keep still, it keeps still too (0x0EE1).

## The background is the program itself

The hollows of the mine have loose specks that seem to be placed at random. There is no drawing of that in the ROM: **they are the bytes of the program**, from address 0x1000, read as if they were a drawing (`caracter_hueco`, 0x1485). Where a byte ends in 0, 1 or 2, there is a speck.

## The million

![the million](imagenes/millon.gif)

On going past 999,999, the panel sticks at **!!!!!!**. It adds no more, and gives no more lives (`pinta_millon`, 0x080D). The points have been set by hand.

## A lame step

![the steps](imagenes/heroe_anda.png)

The fourth drawing of walking to the right, compressed, gives 30 bytes instead of 32. The last two rows are whatever was in memory before. Most likely there is a wrong count (0x34CD), but that is a guess.

## Smaller things

- **It pauses by itself.** After some four and a half hours without touching anything it pauses (`pausa_sola`, 0x0251). Checked by moving the counter forward.
- **Key 6** repeats the last option you started with (`misma_opcion`, 0x05F0). Read, not run.
- **Leaving dynamite behind when changing room.** If it has little time left, it does its damage at the moment you leave (`remata_dinamita`, 0x0391). Also read, not run.
