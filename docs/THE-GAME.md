# The game

A miner is trapped at the bottom of a mine. A man with a propeller on his back goes down to get him.

![the first level](imagenes/nivel_1.gif)

*The whole first level. It is played by a program that only presses keys (`tools/partida.py`). Nothing touched in memory.*

## Flying

**Up** spins the propeller. It does not lift you at once: the thrust builds up little by little, and on letting go it drops just as slowly. That is why it is hard to stop. With a medium thrust, he hangs still in the air.

## The laser and the dynamite

![the laser](imagenes/aranya.gif) ![the dynamite](imagenes/dinamita.gif)

- **The laser** does not run out. It kills the creatures and, with patience, breaks the rock.
- **The dynamite**: six sticks per level, with the down key. You have to be standing, and then get away: it takes less than a second.

![too close](imagenes/bomba_al_lado.gif) ![by laser alone](imagenes/laser_pared.gif)

*Staying next to it, and the same wall by laser alone: it takes six seconds.*

| What | Keyboard | Joystick |
|---|---|---|
| go up | cursor up | up |
| sideways | cursor keys | sideways |
| dynamite | cursor down | down |
| laser | space | button 1 |
| pause | ESC, and the screen goes off | |
| leave the game | STOP | |

**It starts with a number**, though the screen does not say so: 1 to 4 are levels 1, 5, 9 and 13. 5 is **PRO**: it starts at 17, and then each level comes up at random.

## The power

The POWER bar is 88 seconds. If it runs out, you lose a life and the level starts again. Dying of anything else, you carry on in the same room.

![no power](imagenes/sin_energia.gif)

*The power has been set almost to zero, by hand.*

## The points

| | Points |
|---|---|
| a creature | 50 |
| a rock wall, with dynamite | 75 |
| the same, with the laser | 0 |
| saving the miner, for each point of power | 10 on level 1, rising to 300 from 13 on |
| and for each stick left | 50 |

![one more life](imagenes/vida_extra.gif)

*There is a life every 20,000 points, with six spares at most. The 19,950 have been set by hand.*

## Two more levels

![level 2](imagenes/nivel_2.gif) ![level 4](imagenes/nivel_4.gif)

*2 and 4, whole and without losing a life. In 4 there is a room in the dark. They are started from by changing memory.*

## The demo

![the demo](imagenes/demo.gif)

*It really plays: it has written down which way to go in each room, and sometimes it dies.*

![GAME OVER](imagenes/game_over.gif)
