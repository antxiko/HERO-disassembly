# Secretos y fallos

## Bajar no siempre basta

En los niveles **11, 13 y 18**, quien baja siempre por el hueco más a mano acaba en un sitio sin salida. El camino pasa por volver a subir a una sala por la que ya se ha pasado, y salir por otro lado. Están marcados en [LOS NIVELES](LOS-NIVELES.html).

En el nivel 2 hay otro engaño: el pozo de la derecha de la segunda sala da a un hueco cerrado.

## La dinamita no mata en el aire

Solo mira a quien está **en el suelo**, a la misma altura y cerca (`mata_al_de_al_lado`, 0x03B8). En el aire no hace nada, ni pegada al cuerpo. Se puede encender, pulsar arriba y salir vivo de encima de la explosión.

## Morir abre la pared

La pared que se abre y se cierra solo se mueve con la partida en marcha. Si se muere delante de ella, sigue hasta quedar abierta, y ahí se para (`cierra_pared`, 0x2E25). **En esa visita ya no se vuelve a cerrar.**

## El tentáculo espera

El tentáculo no se mueve hasta que el héroe anda o vuela de lado. Entrando en la sala y quedándose quieto, él también se queda quieto (0x0EE1).

## El fondo es el propio programa

Los huecos de la mina tienen motas sueltas que parecen puestas al azar. No hay ningún dibujo de eso en la ROM: **son los bytes del programa**, desde la dirección 0x1000, leídos como si fueran un dibujo (`caracter_hueco`, 0x1485). Donde un byte acaba en 0, 1 o 2, hay una mota.

## El millón

![el millón](../imagenes/millon.gif)

Al pasar de 999.999, el marcador se queda en **!!!!!!**. Ya no suma, ni da más vidas (`pinta_millon`, 0x080D). Los puntos están puestos a mano.

## Un paso cojo

![los pasos](../imagenes/heroe_anda.png)

El cuarto dibujo de andar a la derecha, comprimido, da 30 bytes en vez de 32. Las dos últimas filas son lo que hubiera antes en la memoria. Lo más fácil es que haya una cuenta mal puesta (0x34CD), pero es una suposición.

## Cosas menores

- **Pausa sola.** Tras unas cuatro horas y media sin tocar nada se pone en pausa (`pausa_sola`, 0x0251). Comprobado adelantando el contador.
- **La tecla 6** repite la última opción con la que se empezó (`misma_opcion`, 0x05F0). Leído, no ejecutado.
- **Dejar caer dinamita al cambiar de sala.** Si le falta poco, hace sus destrozos en el momento de salir (`remata_dinamita`, 0x0391). También leído, no ejecutado.
