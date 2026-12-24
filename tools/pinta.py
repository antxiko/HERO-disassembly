#!/usr/bin/env python3
"""Pantallas enteras de H.E.R.O. dibujadas desde la ROM: la sala (tools/formatos.py), el panel, los bichos y el heroe.
Lo que sale es una VRAM; tests/test_juego.py la compara punto a punto con la del cartucho en marcha."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

REGS = bytes([2, 0xE2, 6, 0xFF, 3, 0x38, 7, 1])
R = F.ROM


def panel(v, nivel=0, puntos=0, vidas=3, dinamita=6, energia=103, pro=False, demo=False, mensaje=None):
    """Las filas 17 a 23."""
    def iconos(d, n, c):                                               # 0x0885
        for f in (0, 1):
            for k in range(6):
                v[d + 32 * f + k] = c + f if n + k >= 6 else 0
    iconos(0x1A68, vidas, 0x16)
    iconos(0x1A72, dinamita, 0x18)

    def cifras(d, n, cuantas):                                         # 0x084C
        t = "%d" % n
        v[d:d + cuantas] = bytes([0] * (cuantas - len(t)) + [2 + int(c) for c in t])
    if puntos > 999999:
        v[0x1AB2:0x1AB8] = F.rle(0x080A)[0]
    else:
        cifras(0x1AB2, puntos, 6)
    if pro:
        v[0x1AAC:0x1AAE] = F.rle(0x083F)[0]
    else:
        cifras(0x1AAC, nivel + 1, 2)
    e = energia >> 3                                                   # 0x08C8
    v[0x1A4B:0x1A58] = bytes(([0x1C] * e + [0x1B] + [0x1A] * 13)[:13])
    v[0x10D8:0x10DD] = bytes([0xFF00 >> (energia & 7) & 0xFF]) * 5
    b, _ = F.rle(0x219C if demo else 0x219F)
    v[0x3010:0x3010 + len(b)] = b
    if mensaje is None:
        v[0x1AE0:0x1B00] = F.rle(0x3352)[0]
    else:
        n, letras = mensaje
        v[0x1AE0:0x1B00] = R[F.w(0x238C + 2 * n):][:letras] + F.rle(0x2389)[0][letras:]


def heroe(d, izq=0, aspas=0, piernas="pie", paso=0):
    """Los cuatro dibujos del heroe, en la tabla de dibujos `d` {numero: 32 bytes}."""
    cuerpo = F.sprite(0x3428 if izq else 0x3405)
    a = R[0x3365 + (8 if izq else 0) + 2 * (aspas & 3):][:2]           # 0x24EB: E y D
    for k in range(3):
        b = bytearray(cuerpo[32 * k:32 * k + 32])
        if k < 2:
            b[8], b[0x18] = a[1], a[0]
        d[4 * k] = bytes(b)
    t = {"pie": (0x2BD1, 0x2BD4), "vuela": (0x2BCB, 0x2BCE), "anda": (0x2BD7, 0x2BE2)}[piernas][1 if izq else 0]
    d[0x0C] = F.sprite(F.w(t + 1 + 2 * (paso if piernas == "anda" else 0))).ljust(32, b"\0")


def sprites_heroe(x, y):
    c = R[0x3375:0x337D]
    return [((y - 0x18 + 16 * (k // 2)) & 0xFF, x, c[2 * k], c[2 * k + 1]) for k in range(4)]


def pantalla(s, hero=None, fase=0, parpadeo=False, luz=False, minero_vivo=True, paso=0, tent=0, movil=None, parado=False,
             game_over=False, **marcador):
    """La VRAM entera. hero: (x, y, izq, aspas, piernas, paso)."""
    v, _ = F.fijos()
    for f, fila in enumerate(s.nombres(fase, minero_vivo)):
        v[0x1800 + 32 * f:0x1820 + 32 * f] = bytes(fila)
    s.colores(parpadeo, luz, v)
    panel(v, s.nivel, **marcador)
    if game_over:                                                      # 0x2267
        for d, p in ((0x190C, 0x2248), (0x192C, 0x2253)):
            b = F.rle(p)[0]
            v[d:d + len(b)] = b
    d = F.dibujos(paso, tent)
    lista = [] if game_over else s.sprites(**(movil or {}))
    if hero:
        x, y, izq, aspas, piernas, p = hero
        heroe(d, izq, aspas, piernas, p)
        lista = lista + sprites_heroe(x, y)
    for n, b in d.items():
        v[0x3800 + 8 * n:0x3820 + 8 * n] = b
    for k, z in enumerate(lista):
        v[0x1C00 + 4 * k:0x1C04 + 4 * k] = bytes(z)
    v[0x1C00 + 4 * len(lista)] = 0xD0
    return v


def imagen(v, escala=1):
    import vdp
    return vdp.imagen(bytes(v), REGS, escala)
