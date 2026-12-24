#!/usr/bin/env python3
"""Las imagenes de H.E.R.O. dibujadas desde la ROM con tools/formatos.py, sin ejecutar el juego.

Uso: imagenes.py <carpeta>
"""
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from vdp import PALETA  # noqa: E402

VRAM, _ = F.fijos()


def lienzo(an, al, fondo=0):
    im = Image.new("P", (an, al), fondo)
    im.putpalette([x for c in PALETA for x in c])
    return im


def pinta_sprite(p, x, y, dib, color, an=256, al=136):
    """Un sprite de 16x16 sobre los puntos `p` (la Y del sprite es la de la tabla: se ve una linea mas abajo)."""
    for c in range(2):
        for f in range(16):
            b = dib[c * 16 + f]
            for k in range(8):
                if b >> (7 - k) & 1:
                    xx, yy = x + c * 8 + k, y + 1 + f
                    if 0 <= xx < an and 0 <= yy < al:
                        p[xx, yy] = color


def sala(s, parpadeo=False, luz=False, cosas=True, paso=0, minero_vivo=True, **k):
    """Una sala de 256x136."""
    im = lienzo(256, 136)
    p = im.load()
    col = s.colores(parpadeo, luz)
    nom = s.nombres(0, minero_vivo)
    v = bytes(VRAM)
    for f in range(17):
        t = f // 8 * 0x800
        for c in range(32):
            n = nom[f][c]
            for r in range(8):
                b = v[t + 8 * n + r]
                q = col[0x2000 + t + 8 * n + r] or v[0x2000 + t + 8 * n + r]
                for x in range(8):
                    p[c * 8 + x, f * 8 + r] = (q >> 4 if b >> (7 - x) & 1 else q & 15)
    if cosas:
        d = F.dibujos(paso, 4)
        for y, x, n, c in reversed(s.sprites(**k)):
            if c:
                pinta_sprite(p, x, y, d[n], c)
    return im


def plano(nivel):
    """Donde va cada sala: [(sala, columna, fila)], siguiendo la salida de cada una."""
    x = y = 0
    out = [(0, 0, 0)]
    for n in range(F.ULTIMA[nivel]):
        q = F.Sala(nivel, n).salida()
        x += {"abajo": 0, "izquierda": -1, "derecha": 1}[q]
        y += q == "abajo"
        out.append((n + 1, x, y))
    return out


def mapa(nivel):
    pl = plano(nivel)
    x0 = min(x for _, x, _ in pl)
    an = max(x for _, x, _ in pl) - x0 + 1
    al = max(y for _, _, y in pl) + 1
    im = lienzo(256 * an, 136 * al)
    for n, x, y in pl:
        im.paste(sala(F.Sala(nivel, n)), (256 * (x - x0), 136 * y))
    return im


def guarda(im, ruta, reducida=0):
    im.save(ruta + ".png", optimize=True)
    if reducida:
        im.convert("RGB").reduce(reducida).save(ruta + "_peq.png", optimize=True)


# -- dibujos sueltos, sobre negro, ampliados sin suavizar
def recorte(lista, dib, an=32, al=40, dx=8, dy=8):
    """`lista`: [(Y, X, dibujo, color)]; el primero va encima."""
    im = lienzo(an, al)
    p = im.load()
    for y, x, n, c in reversed(lista):
        if c:
            pinta_sprite(p, x + dx, y + dy - 1, dib[n], c, an, al)
    return im


def cosa(t, corto=0, largo=0, paso=0, tent=0, explosion=0, base=0x2C58, oscura=False):
    """Los dos sprites de la forma t de la tabla 0x2C58 (o de la que se diga)."""
    f = R[base + 7 * t:base + 7 * t + 7]
    d = F.dibujos(paso, tent)
    d.update({0x50: F.sprite(F.w(0x2B99 + 2 * explosion)), 0x40: F.sprite(F.w(0x2BA2 + 2 * (paso & 3))).ljust(32, b"\0")})
    mv = {0: 0, 6: corto, 12: largo}
    y, x = -mv.get(f[0], 0), mv.get(f[1] & 0x7F, 0)
    o = []
    for k in range(2):
        c = f[3 + 2 * k]
        o.append((y, x, f[2] + 4 * k, 0x0E if oscura and c & 0x80 else c & 15))
    return [z for z in o if z[2] in d and z[3]], d


R = F.ROM


def hero(izq=0, aspas=0, piernas="pie", paso=0):
    import pinta as P
    d = {}
    P.heroe(d, izq, aspas, piernas, paso)
    return recorte([(y - 0x18 + 0x18, x, n, c) for y, x, n, c in P.sprites_heroe(0, 0x18)], d, 24, 40, 4, 4)


def muerto():
    import pinta as P
    b = F.sprite(0x357B)
    d = {4 * k: b[32 * k:32 * k + 32] for k in range(4)}
    return recorte(P.sprites_heroe(0, 0x18), d, 24, 40, 4, 4)


def tira(ims, sep=2):
    ims = apura(ims)
    o = lienzo(sum(i.width for i in ims) + sep * (len(ims) - 1), max(i.height for i in ims))
    x = 0
    for i in ims:
        o.paste(i, (x, 0))
        x += i.width + sep
    return o


def apura(ims):
    """Todas con el mismo recorte: lo que ocupa el dibujo en cualquiera de ellas, y dos puntos de margen."""
    c = [i.getbbox() for i in ims if i.getbbox()]
    w, h = ims[0].size
    caja = (max(0, min(b[0] for b in c) - 2), max(0, min(b[1] for b in c) - 2),
            min(w, max(b[2] for b in c) + 2), min(h, max(b[3] for b in c) + 2))
    return [i.crop(caja) for i in ims]


def amplia(im, e=6):
    return im.resize((im.width * e, im.height * e), Image.NEAREST)


def anima(ruta, ims, cuadros, e=6):
    from vdp import Gif
    g = Gif()
    for i in apura(ims):
        g.pon(amplia(i, e).convert("RGB").convert("P", palette=Image.ADAPTIVE), cuadros)
    g.guarda(ruta + ".gif")


def minero():
    """Los cuatro dibujos: dos posturas, mirando a cada lado (0x22BC y su espejo)."""
    v = VRAM
    out = []
    for c0 in (0xD8, 0xDC, 0xD0, 0xD4):
        im = lienzo(16, 16)
        p = im.load()
        for k, (cx, cy) in enumerate(((0, 0), (0, 1), (1, 0), (1, 1))):
            for r in range(8):
                b, q = v[0x800 + 8 * (c0 + k) + r], v[0x2800 + 8 * (c0 + k) + r]
                for x in range(8):
                    p[cx * 8 + x, cy * 8 + r] = q >> 4 if b >> (7 - x) & 1 else q & 15
        out.append(im)
    return out


def letras():
    """Los caracteres del marcador y el abecedario, 0x30DA, con sus colores."""
    v = bytearray(VRAM)
    b, _ = F.rle(0x219F)
    v[0x3010:0x3010 + len(b)] = b
    im = lienzo(16 * 9, 5 * 9)
    p = im.load()
    for c in range(0x48):
        for r in range(8):
            q, w = v[0x1000 + 8 * c + r], v[0x3000 + 8 * c + r]
            for x in range(8):
                p[c % 16 * 9 + x, c // 16 * 9 + r] = w >> 4 if q >> (7 - x) & 1 else w & 15
    return im


def paredes():
    """La pared que se rompe: entera, media y rota; en la sala 1 del nivel 1."""
    ims = []
    for h in (0, 1, 3):
        ims.append(sala(F.Sala(0, 0, h)).crop((72, 40, 136, 96)))
    return tira(ims, 4)


def todas(d):
    import pinta as P
    for n in range(F.NIVELES):
        guarda(mapa(n), d + "nivel_%02d" % (n + 1), 2)
    # pantallas enteras
    s = F.Sala(0, 0)
    h = (0x3A, 0x40, 0, 0, "vuela", 0)
    P.imagen(P.pantalla(s, h, demo=True, vidas=3, mensaje=(0, 32))).save(d + "pantalla_inicio.png")
    P.imagen(P.pantalla(F.Sala(0, 1), (0x76, 0x44, 1, 1, "vuela", 0), puntos=75, dinamita=5, energia=99)).save(d + "pantalla_juego.png")
    P.imagen(P.pantalla(F.Sala(4, 1), demo=True, vidas=0, game_over=True)).save(d + "pantalla_game_over.png")
    # los cuatro juegos de colores, la sala a oscuras y alumbrada, los dos rojos
    for k in range(4):
        sala(F.Sala(k, 0)).save(d + "colores_%d.png" % (k + 1))
    sala(F.Sala(2, 1)).save(d + "lampara_encendida.png")
    sala(F.Sala(2, 1, 0x10)).save(d + "lampara_apagada.png")
    sala(F.Sala(2, 1, 0x10), luz=True).save(d + "lampara_apagada_explosion.png")
    for k in (0, 1):
        sala(F.Sala(4, 1), parpadeo=bool(k)).save(d + "pared_quema_%d.png" % (k + 1))
    amplia(paredes(), 4).save(d + "pared_que_se_rompe.png")
    # el agua: la fila de abajo en cuatro pasos
    from vdp import Gif
    g = Gif()
    for k in range(4):
        o = F.Sala(0, 1)
        nom = o.nombres(4 * k)
        im = sala_de(o, nom).crop((0, 112, 256, 136))
        g.pon(amplia(im, 3).convert("RGB").convert("P", palette=Image.ADAPTIVE), 4)
    g.guarda(d + "anima_agua.gif")
    # la pared que se cierra: los ocho pasos de 0x2E1D
    ims = []
    for v in R[0x2E1D:0x2E25]:
        o = F.Sala(13, 5)
        o.c[6] = v
        o._capas()
        ims.append(sala(o, cosas=False))
    g = Gif()
    for i in ims:
        g.pon(i.convert("RGB").convert("P", palette=Image.ADAPTIVE), 8)
    g.guarda(d + "anima_pared_que_se_cierra.gif")
    # bichos y cosas

    def de(t, **k):
        return recorte(*cosa(t, **k), an=32, al=40, dx=8, dy=16)
    guarda(amplia(tira([de(0, paso=0), de(0, paso=2)])), d + "bicho_aranya")
    guarda(amplia(tira([de(1, paso=0), de(1, paso=2)])), d + "bicho_murcielago")
    guarda(amplia(tira([de(2, paso=k) for k in range(4)])), d + "bicho_polilla")
    guarda(amplia(tira([de(3, paso=0), de(3, paso=2)])), d + "bicho_serpiente")
    guarda(amplia(tira([de(7, tent=k) for k in range(5)])), d + "bicho_tentaculo")
    x, y = [(x, y) for t, x, y, _ in F.Sala(2, 1).objetos() if t == 4][0]
    guarda(amplia(tira([sala(F.Sala(2, 1, h)).crop((x - 12, y - 4, x + 24, y + 20)) for h in (0, 0x10)])), d + "lampara")
    guarda(amplia(tira([de(6)])), d + "balsa")
    guarda(amplia(tira([de(5), recorte(*cosa(1, base=0x2C9E), dx=8, dy=16)])), d + "rotulos_50_75")
    guarda(amplia(tira([recorte(*cosa(0, base=0x2C9E, paso=k), dx=8, dy=16) for k in range(4)])), d + "dinamita_mecha")
    guarda(amplia(tira([recorte(*cosa(2, base=0x2C9E, explosion=k), dx=8, dy=16) for k in range(3)])), d + "dinamita_explosion")
    anima(d + "anima_aranya", [de(0, paso=0), de(0, paso=2)], 8)
    # los bichos cambian de dibujo cada 4 cuadros (0x0CD3) y el vaiven anda 21/64 de punto por cuadro en el nivel 1 (0x10B8)
    n = 72
    pos = [min(z, 24 - z) for z in ((k * 21 / 64) % 24 for k in range(0, n * 2 + 4, 2))]
    anima(d + "anima_murcielago", [de(1, corto=int(z), paso=k * 2 // 4) for k, z in enumerate(pos)], 2, 4)
    lar = [min(z, 64 - z) for z in ((k * 21 / 64) % 64 for k in range(0, 196, 2))]
    anima(d + "anima_polilla", [recorte(*cosa(2, corto=int(min(z, 24 - z)), largo=int(q), paso=k * 2 // 4), an=64, al=40, dx=8, dy=18)
                                for k, (z, q) in enumerate(zip([(j * 21 / 64) % 24 for j in range(0, 196, 2)], lar))], 2, 4)

    def ser(z, paso):
        o, dd = cosa(3, corto=int(z), paso=paso)
        im = recorte(o, dd, 40, 24, 12, 4)
        p = im.load()
        for y in range(24):                                            # la pared de la que sale: 0x2A45 la tapa
            for x in range(19):
                p[x, y] = 14
        return im
    anima(d + "anima_serpiente", [ser(z, k * 2 // 4) for k, z in enumerate(pos)], 2, 4)
    anima(d + "anima_tentaculo", [de(7, tent=k) for k in (0, 1, 2, 3, 4, 3, 2, 1)], 8)
    anima(d + "anima_mecha", [recorte(*cosa(0, base=0x2C9E, paso=k), dx=8, dy=16) for k in range(4)], 2)
    anima(d + "anima_explosion", [recorte(*cosa(2, base=0x2C9E, explosion=(0, 1, 2, 1)[k]), dx=8, dy=16) for k in range(4)], 2)
    # el heroe
    guarda(amplia(tira([hero(0), hero(1), hero(0, piernas="vuela"), hero(1, piernas="vuela"), muerto()])), d + "heroe")
    guarda(amplia(tira([hero(0, piernas="anda", paso=k) for k in range(5)])), d + "heroe_anda")
    anima(d + "anima_heroe_anda", [hero(0, aspas=k // 2, piernas="anda", paso=k % 5) for k in range(40)], 4)
    anima(d + "anima_heroe_vuela", [hero(0, aspas=k, piernas="vuela") for k in range(4)], 2)
    guarda(amplia(tira(minero())), d + "minero")
    guarda(amplia(letras(), 4), d + "letras")
    im = P.imagen(P.pantalla(F.Sala(4, 1), demo=True, vidas=0, game_over=True)).crop((92, 60, 172, 92))
    amplia(im, 4).save(d + "rotulo_game_over.png")


def sala_de(s, nom):
    """La sala con esos caracteres, sin bichos."""
    viejo = s.nombres
    s.nombres = lambda *a: nom
    im = sala(s, cosas=False)
    s.nombres = viejo
    return im


if __name__ == "__main__":
    dd = sys.argv[1].rstrip("/") + "/"
    os.makedirs(dd, exist_ok=True)
    todas(dd)
