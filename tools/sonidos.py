#!/usr/bin/env python3
"""Los ocho sonidos de H.E.R.O., sacados ejecutando sus propias rutinas: la que pone cada efecto en marcha y despues, una vez
por cuadro, las dos que los llevan (0x0955 y 0x0966). Lo que escriben en el PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)

# nombre: (rutina que lo empieza, cuadros, rutina que lo calla o None, que lo para)
SONIDOS = {
    "carga": (0x0A8F, 69, 0x0AAB),                                     # la energia: de 0 a 103 a punto y medio por cuadro
    "helice": (0x0A37, 120, 0x0A57),
    "laser": (0x0AD2, 60, 0x0AEB),
    "mecha": (0x09FA, 29, 0x0B20),                                     # la corta la explosion, 29 cuadros despues
    "explosion": (0x0B20, 48, None),
    "muerte": (0x09AE, 105, 0x09C7),                                   # lo que dura la cuenta de 0xC25D
    "recuento_energia": (0x0B5D, 165, 0x0B99),                         # 103 puntos a 0,625 por cuadro
    "recuento_dinamita": (0x0977, 40, None),
}


def llama(g, d):
    g.iff = False
    g.sp = 0xDF00
    g._push(0xFFF0)
    g.pc = d
    while g.pc != 0xFFF0:
        g.paso()
        g.iff = False


def prepara():
    from coteja_salas import arranca
    g = arranca()
    g.mem[0xC001] = g.mem[0xC04D] = 0
    llama(g, 0x0949)
    return g


def captura(nombre, g=None):
    """Las escrituras al PSG, cuadro a cuadro."""
    empieza, largo, acaba = SONIDOS[nombre]
    g = g or prepara()
    llama(g, 0x0949)
    g.psg_escr = [(7, 0x9C)]
    llama(g, empieza)
    out = [g.psg_escr]
    for n in range(largo):
        g.psg_escr = []
        g.mem[0xC03D] = n & 0xFF
        llama(g, 0x0955)
        llama(g, 0x0966)
        out.append(g.psg_escr)
    g.psg_escr = []
    if acaba:
        llama(g, acaba)
        if acaba == 0x0B20:                                            # solo se queria callar la mecha
            g.psg_escr = [(10, 0)]
        elif acaba == 0x0B99:
            g.psg_escr = [(8, 0)]
    out.append(g.psg_escr)
    return out


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    g = prepara()
    for n in SONIDOS:
        c = captura(n, g)
        assert not ps.sonido_mudo(c), n
        ps.a_mp3(ps.sintetiza(c + [[]] * 12, 60, {7: 0x9C}), os.path.join(carpeta, n + ".mp3"))
        print(n, len(c), "cuadros, %.1f s" % (len(c) / 60))


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
