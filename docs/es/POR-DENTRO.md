# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `hero.rom` (32.768 bytes, sha1 `ebb70722f75279911cce79e6bd78b8f514561b0f`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan PIL y numpy)
    make imagenes     # las imágenes de la web
    make gif          # los GIF
    make musica       # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes del cartucho | 16.384 |
| de ellos, código | 9.301 |
| y datos, con nombre | 7.083 |
| bytes sin identificar | 0 |
| instrucciones | 4.435 |
| instrucciones comentadas | 2.275 (51,3 %) |
| rutinas y etiquetas | 580 |

Las 256 salas dibujadas desde la ROM son iguales que las del cartucho ejecutado, con todos sus colores y sus bichos; y también con las paredes rotas y a oscuras. Catorce pantallas enteras de una partida, iguales punto por punto. Todo está medido en nuestro emulador, no en un MSX real.

## Una sala en ocho bytes

Las 256 salas ocupan 2.048 bytes, a ocho cada una (0x37F6): qué bichos hay y dónde, si hay lámpara, por dónde se sigue, y la forma de las paredes. Solo está escrita **la mitad izquierda**: la derecha es su espejo, o la misma otra vez (`dale_la_vuelta`, 0x2E90).

El techo tampoco está: es el suelo de la sala de arriba (`techo_de_la_sala`, 0x2E0A).

## En el sitio de la BIOS

El volcado tiene 32 KB, pero son los mismos 16 KB dos veces. La BIOS encuentra la segunda copia en 0x4000, y salta a la dirección que le dice, que está en la primera, justo donde vive ella. Desde ahí el juego va por su cuenta: su propia interrupción (`interrupcion_z80`, 0x0038), y directo al vídeo, al sonido y al teclado. No llama a la BIOS nunca.

## Todo dentro de la interrupción

El bucle principal solo dice «ya he acabado» y espera (`espera_cuadro`, 0x00FB). El juego entero va en la interrupción (`un_cuadro`, 0x01EB). Pintar una sala dura varios cuadros, y mientras tanto solo siguen los sonidos cortos.

## Nueve cosas que se mueven

La energía, los dos vaivenes de los bichos, la balsa, la altura del héroe, su sitio, el empuje, el largo del láser y el tentáculo son **la misma cosa**: un número con una velocidad y dos topes (`mueve_movil`, 0x1227). Cada uno tiene una rutina para cuando llega a un tope. Salir de la pantalla por un lado, por ejemplo, es llegar al tope.

## 37 sitios

El héroe solo se para en 37 columnas, las que cuadran con las paredes. Al soltar la tecla acaba el paso hasta la siguiente. Así cae siempre recto por los pozos.
