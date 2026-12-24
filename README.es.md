# H.E.R.O. - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **H.E.R.O.** (Activision / Pony Canyon, 1984) para MSX, un cartucho de 16 KB que se pone en el sitio de la BIOS.

- **100 %** del binario explicado: 9.301 bytes de código y 7.083 de datos con nombre; ni un byte sin asignar.
- **51,3 %** de las instrucciones comentadas, 580 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los mapas de los 20 niveles, enteros: [LOS NIVELES](docs/es/LOS-NIVELES.md). Lo que hay en la mina, con sus reglas: [LA MINA](docs/es/LA-MINA.md).
- Los niveles que obligan a volver a subir, las motas que son programa y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un Z80 escrito en Python.

La web: <https://antxiko.github.io/HERO-disassembly/es/>
(en inglés: <https://antxiko.github.io/HERO-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `hero.rom` (sha1 `ebb70722...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
