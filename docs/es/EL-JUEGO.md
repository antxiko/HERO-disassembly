# El juego

Un minero está atrapado en el fondo de una mina. Un hombre con una hélice a la espalda baja a por él.

![el primer nivel](../imagenes/nivel_1.gif)

*El primer nivel entero. Lo juega un programa que solo pulsa teclas (`tools/partida.py`). Nada tocado en la memoria.*

## Volar

**Arriba** hace girar la hélice. No sube al momento: el empuje crece poco a poco, y al soltar baja igual de despacio. Por eso cuesta parar. Con un empuje medio, se queda quieto en el aire.

## El láser y la dinamita

![el láser](../imagenes/aranya.gif) ![la dinamita](../imagenes/dinamita.gif)

- **El láser** no se gasta. Mata a los bichos y, con paciencia, rompe la piedra.
- **La dinamita**: seis cartuchos por nivel, con la tecla de abajo. Hay que estar de pie, y después, alejarse: tarda menos de un segundo.

![demasiado cerca](../imagenes/bomba_al_lado.gif) ![a base de láser](../imagenes/laser_pared.gif)

*Quedarse al lado, y la misma pared a base de láser: son seis segundos.*

| Qué | Teclado | Mando |
|---|---|---|
| subir | cursor arriba | arriba |
| a los lados | cursores | a los lados |
| dinamita | cursor abajo | abajo |
| láser | barra | botón 1 |
| pausa | ESC, y se apaga la pantalla | |
| dejar la partida | STOP | |

**Se empieza con un número**, sin que la pantalla lo diga: del 1 al 4 son los niveles 1, 5, 9 y 13. El 5 es **PRO**: empieza en el 17, y después cada nivel sale al azar.

## La energía

La barra POWER son 88 segundos. Si se acaba, se pierde una vida y el nivel empieza de nuevo. Muriendo de otra cosa, se sigue en la misma sala.

![sin energía](../imagenes/sin_energia.gif)

*La energía está puesta casi a cero, a mano.*

## Los puntos

| | Puntos |
|---|---|
| un bicho | 50 |
| una pared de piedra, con dinamita | 75 |
| la misma, con el láser | 0 |
| salvar al minero, por cada punto de energía | 10 en el nivel 1, y subiendo hasta 300 desde el 13 |
| y por cada cartucho que quede | 50 |

![una vida más](../imagenes/vida_extra.gif)

*Dan una vida cada 20.000 puntos, con seis de reserva como mucho. Los 19.950 están puestos a mano.*

## Dos niveles más

![el nivel 2](../imagenes/nivel_2.gif) ![el nivel 4](../imagenes/nivel_4.gif)

*El 2 y el 4, enteros y sin perder una vida. En el 4 hay una sala a oscuras. Se empieza en ellos cambiando la memoria.*

## La demostración

![la demostración](../imagenes/demo.gif)

*Juega de verdad: lleva apuntado hacia dónde ir en cada sala, y a veces muere.*

![GAME OVER](../imagenes/game_over.gif)
