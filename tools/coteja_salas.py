#!/usr/bin/env python3
"""Las 256 salas dibujadas por tools/formatos.py contra la VRAM que deja el propio cartucho: 0x018B prepara la sala y las
tareas de 0x12B3 y 0x130E la pintan. Compara caracteres, dibujos, colores y bichos."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402


def arranca():
    """El cartucho ya con los graficos en la VRAM (0x00FB: todo listo)."""
    g = Cartucho()
    g.hasta(0x00A0, tope=4000000)
    v, puesto = F.fijos()
    g.fijos_mal = sum(1 for d in puesto if v[d] != g.vdp.vram[d])
    g.hasta(0x00FB, tope=4000000)
    g.iff = False
    return g


def llama(g, d, tope=400000):
    g.iff = False
    g.sp = 0xDF00
    g._push(0xFFF0)
    g.pc = d
    while g.pc != 0xFFF0:
        g.paso()
        g.iff = False
        tope -= 1
        assert tope, hex(d)


def pinta(g, nivel, n, hecho=0, parado=0):
    m = g.mem
    m[0xC001] = 0
    m[0xC039] = m[0xC25D] = 0
    m[0xC172] = parado
    m[0xC280], m[0xC281] = nivel, n
    m[0xC282:0xC292] = bytes(16)
    if n < 16:
        m[0xC282 + n] = hecho
    m[0xC03D] = m[0xC03E] = 0
    llama(g, 0x018B)
    llama(g, 0x12B3)
    m[0xC1AC] = 0xFF
    m[0xC1B0] = 0
    llama(g, 0x130E)


def coteja(g, nivel, n, hecho=0, parado=0):
    pinta(g, nivel, n, hecho, parado)
    s = F.Sala(nivel, n, hecho)
    v = bytes(g.vdp.vram)
    nom = [x for f in s.nombres(0, not parado) for x in f]
    malos = [k for k in range(17 * 32) if v[0x1800 + k] != nom[k]]
    col = s.colores(parpadeo=True)                                     # 0x02B1 con el contador a cero
    mc = [k for k in range(0x2000, 0x3800) if COLOR[k] and col[k] != v[k]]
    ent = []
    for k in range(3):
        a = 0xC26C + 4 * k
        if g.mem[a + 1] < 0xE0:
            ent.append([g.mem[a] // 7, g.mem[a + 2], g.mem[a + 1], 3 - k])
    return malos, mc, sorted(ent), sorted(s.objetos())


def tocados(s):
    """Que bytes de la tabla de colores pone 0x1C88 en esta sala."""
    a, b = s.colores(v=bytearray(0x4000)), s.colores(v=bytearray([255]) * 0x4000)
    return bytearray(1 if x == y else 0 for x, y in zip(a, b))


COLOR = bytearray(0x4000)


def todas(hechos=(0,)):
    global COLOR
    g = arranca()
    out = {"fijos": g.fijos_mal, "salas": 0, "nombres": 0, "colores": 0, "bichos": 0}
    for h in hechos:
        for nivel, n in F.salas():
            if h and n >= 0x0B:
                continue
            COLOR = tocados(F.Sala(nivel, n, h))
            a, b, c, d = coteja(g, nivel, n, h)
            out["salas"] += 1
            out["nombres"] += len(a)
            out["colores"] += len(b)
            out["bichos"] += c != d
            if (a or b or c != d) and __name__ == "__main__":
                print(nivel + 1, n, hex(h), len(a), [(k // 32, k % 32) for k in a[:6]], len(b), [hex(x) for x in b[:4]],
                      (c, d) if c != d else "")
    return out


if __name__ == "__main__":
    print(todas([0] + [int(x, 0) for x in sys.argv[1:]]))
