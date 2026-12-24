#!/usr/bin/env python3
"""Los formatos de H.E.R.O., leidos de la ROM sin ejecutar nada. Lo que sale de aqui se compara con la VRAM del cartucho
en marcha en tests/test_juego.py.

    rle(d)            un bloque comprimido (0x0755): (bytes, direccion siguiente)
    fijos()           la VRAM que no cambia: caracteres, colores del marcador y panel (0x1B48)
    Sala(nivel, n)    los ocho bytes de una sala y todo lo que sale de ellos (0x2F6C)
    Sala.nombres()    los 17 x 32 caracteres (0x1325)
    Sala.colores()    la tabla de colores (0x1C88)
    Sala.objetos()    los tres bichos o cosas de la sala: que son y donde (0x2CB3)
    sprite(d)         un dibujo de sprite descomprimido
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "hero.rom"), "rb") as _f:
    ROM = _f.read()[:0x4000]

NIVELES = 20
PRIMERA = list(ROM[0x37CE:0x37E2])                                     # la primera sala de cada nivel
ULTIMA = list(ROM[0x37E2:0x37F6])                                      # la sala del minero
TIPOS = ["aranya", "murcielago", "polilla", "serpiente", "lampara", "puntos", "balsa", "tentaculo"]
FILA_OBJETO = (0x63, 0x3B, 0x13)                                       # 0x2CB3: abajo, en medio y arriba


def w(a):
    return ROM[a] | ROM[a + 1] << 8


def alreves(b):
    return int("{:08b}".format(b & 0xFF)[::-1], 2)


def rle(p):
    o = bytearray()
    while ROM[p]:
        n = ROM[p]
        p += 1
        if n & 0x80:
            o += ROM[p:p + (n & 0x7F)]
            p += n & 0x7F
        else:
            o += bytes([ROM[p]]) * n
            p += 1
    return bytes(o), p + 1


def sprite(d):
    return rle(d)[0]


def espejo(b):
    """0x2AF5: los sprites, vistos al otro lado."""
    o = bytearray()
    for k in range(0, len(b) // 32 * 32, 32):
        o += bytes(alreves(x) for x in b[k + 16:k + 32]) + bytes(alreves(x) for x in b[k:k + 16])
    return bytes(o)


def olas(a):
    """0x195C: 16 caracteres; cada byte de `a` deja ver u oculta las ocho filas de los cuatro bytes de 0x335F."""
    o = bytearray()
    for k in range(4):
        for c in range(4):
            for f in range(8):
                o.append(ROM[0x335F + c] if ROM[a + k] << f & 0x80 else 0)
    return bytes(o)


def fijos():
    """Un trozo de VRAM de 16 KB con lo que pone 0x1B48, y las direcciones que toca."""
    v, puesto = bytearray(0x4000), set()

    def pon(d, b):
        v[d:d + len(b)] = b
        puesto.update(range(d, d + len(b)))
        return d + len(b)

    def cadena(d, *origen):
        for p, veces in origen:
            for _ in range(veces):
                b, p = rle(p)
                d = pon(d, b)
        return d
    cadena(0x0000, (0x1991, 2))
    cadena(0x0800, (0x1991, 2))
    cadena(0x05B0, (0x1C07, 1), (0x21B0, 1))
    d = cadena(0x0DB0, (0x1C07, 1), (0x21B0, 1), (0x22BC, 1))
    pon(d, espejo(rle(0x22BC)[0]))
    pon(0x0700, olas(0x1989))
    pon(0x0F00, olas(0x1989))
    cadena(0x25B0, (0x1C49, 1), (0x2243, 1))
    cadena(0x2DB0, (0x1C49, 1), (0x2243, 1))
    pon(0x2E80, rle(0x22FC)[0] * 8)
    cadena(0x1000, (0x30DA, 3))
    cadena(0x3000, (0x32D8, 3))
    cadena(0x1A20, (0x3320, 1))
    pon(0x1780, olas(0x198D))
    return v, puesto


class Sala:
    """nivel de 0 a 19, sala desde 0. `hecho` es el byte de 0xC282 de esa sala: bit 0 y 1 las dos columnas de la pared rota,
    2 y 3 los bichos de abajo y de en medio, 4 la lampara apagada."""

    def __init__(self, nivel, n, hecho=0):
        self.nivel, self.n, self.hecho = nivel, n, hecho
        self.ultima = ULTIMA[nivel]
        a = PRIMERA[nivel] + n
        p = [ROM[0x37F6 + 256 * k + a] for k in range(8)]
        self.crudo = bytes(p)
        honda = n == 0 or n >= 0x0B
        suelo_antes = ROM[0x37F6 + 256 * 4 + a - 1]
        bajo_antes = ROM[0x37F6 + 256 * 6 + a - 1]
        c = [p[0], p[1], p[2], p[3], p[4],
             (0xC0 if n < 0x0B else 0xFF) if honda else suelo_antes,
             p[5], p[6],
             (0xFE if n < 0x0B else 0xFF) if honda else bajo_antes,
             p[7]]                                                     # 0xC292 a 0xC29B
        if n == 0:
            c[9] = c[9] & 3 | 0x3C
        self.agua = n == self.ultima or n >= 0x0A                      # 0xC2C0
        self.muros = c[3] == 0xFF and c[6] == 0x7F and bool(c[9] & 2)  # 0xC2BC: la pared que se abre y se cierra
        if self.muros:
            c[6] = 0x0F
        abierto = c[4] << 8 | c[7]
        self.balsa = abierto == 0xC000 and n >= 0x0B and nivel >= 8
        self.tentaculo = abierto == 0xE000 and n >= 0x0B and nivel >= 0x0A
        if hecho & 4:
            c[0] &= 3
        if hecho & 8:
            c[1] &= 3
        self.c = c
        self.arde = bool(c[9] & 2)                                     # la pared que mata
        self.pared = c[9] >> 2                                         # la columna, 0 a 39, de la pared que se rompe
        self._capas()
        self.oscura = bool(hecho & 0x10)

    # -- las tres capas de pared: diez medios bytes cada una, 40 columnas
    def _capa(self, i):
        c, o = self.c, [0x0F]
        for b in (c[i], alreves(c[i + 3])):
            o += [b >> 4, b & 15]
        return o

    @staticmethod
    def _vuelta(o):
        return o + [alreves(x) >> 4 for x in reversed(o)]              # 0x2EA9

    def _capas(self):
        c, n = self.c, self.n
        techo = self._capa(5)
        techo = techo + [0x0F] * 5 if n == 0 else self._vuelta(techo)  # 0x2EC4
        medio = self._capa(3)
        if n >= 0x0A:
            medio[0] = 0
        if not (n < 0x0A and n == self.ultima):                        # 0x2EEF
            if self.pared and not 4 <= self.pared < 0x24:
                medio[0] = 0
        medio = medio + medio if c[9] & 1 else self._vuelta(medio)
        if self.pared:                                                 # 0x2F0C
            if self.pared < 4:
                medio[0] = 0x0F
            elif self.pared >= 0x24:
                medio[9] = 0x0F
        suelo = self._vuelta(self._capa(4))
        self.medio_visto = list(medio)                                 # al pintar, 0x136C aun no tiene la pared que se rompe
        if 4 <= self.pared < 0x24:                                     # 0x2F1D: solo se abre con las dos columnas rotas
            for col in (self.pared, self.pared + 1):
                m = 8 >> (col & 3)
                medio[col >> 2] = medio[col >> 2] & ~m & 15 | (0 if self.hecho & 3 == 3 else m)
        self.techo, self.medio, self.suelo = techo, medio, suelo

    def choca(self, capa, col):
        """0x102A: hay pared en esa columna (0 a 39) de la capa."""
        return col < 40 and bool(capa[col >> 2] >> (3 - (col & 3)) & 1)

    def salida(self):
        """Por donde se sigue: "abajo" si el suelo tiene hueco; si no, el lado que dice el bit 0 de la lampara (0x1058)."""
        if self.n == self.ultima:
            return None
        if self.n < 10 and any(m != 15 for m in self.suelo):
            return "abajo"
        return "izquierda" if self.c[2] & 1 else "derecha"

    # -- los 32 caracteres de una capa (0x1765)
    @staticmethod
    def _tira_de(capa, vecino):
        """Cada medio byte son tres caracteres; los bordes miran al de al lado, y en las puntas al byte que haya (0x17AD)."""
        o, b = [], 1
        for k in range(10):
            a = 0x17C9 + 3 * capa[k]
            x, y, z = ROM[a:a + 3]
            if x == 1 and not (capa[k - 1] if k else vecino[0]) & 1:
                x = 1 if b == 1 else 5
            if z == 1 and not (capa[k + 1] if k < 9 else vecino[1]) & 8:
                z = 1 if b + 2 == 0x1E else 4
            o += [x, y, z]
            b += 3
        return [o[0]] + o + [o[-1]]

    def _tiras(self):
        # en 0xC29C esta el numero de la ultima sala; las tres capas van seguidas desde 0xC29D y detras viene 0xC2BB
        t = self._tira_de(self.techo, (self.ultima, self.medio_visto[0]))
        m = self._tira_de(self.medio_visto, (self.techo[9], self.suelo[0]))
        s = self._tira_de(self.suelo, (self.medio_visto[9], 0))
        return t, m, s

    def _borde(self, tira, base, fase=3):
        """0x1843: la fila de arriba (0xE0) y la de abajo (0xF0)."""
        o = []
        c = fase
        for k, x in enumerate(tira):
            b = 32 - k
            x += base
            if x & 4:
                x = x & 0xF8 | 1
            if b & 7:
                if not b & 8:
                    c += 2
                c -= 1
            v = (~c if c & 4 else c) & 3
            o.append(x + 4 * v & 0xFF)
        return o

    def nombres(self, fase=0, minero_vivo=True):
        """17 filas de 32. `fase` es 0xC03D, que mueve el agua."""
        t, m, s = self._tiras()
        g = [self._borde(t, 0xE0)]
        banda = [t, t, m, s, s]
        for q in range(3):
            i = 0
            for fila in range(5):
                g.append([])
                for col in range(32):
                    g[-1].append(self._caracter(banda[q + 1], banda[q], banda[q + 2], q, fila, col, i))
                    i += 1
        g.append(self._borde(s, 0xF0, (-fase & 0xFF) >> 2 if self.agua else 3))
        if self.n == self.ultima:                                      # 0x2279: el minero
            c, x = (0xD8, 6) if self.pared < 0x14 else (0xD0, 0x18)
            if not minero_vivo:
                c += 4
            f, x = 9, x
            g[f][x], g[f][x + 1], g[f + 1][x], g[f + 1][x + 1] = c, c + 2, c + 1, c + 3
        if 4 <= self.pared < 0x24:
            self._pared(g)
        return g

    def _caracter(self, tira, arriba, abajo, q, fila, col, i):
        """0x1394 a 0x15EA: que caracter toca segun la capa y sus vecinas. `i` es 0xC1B3."""
        x = tira[col]
        j = (i + 8 * q & 0x1F) | (i & 0xE0)                            # 0x174D
        arde = self.arde
        if x == 0:
            v = abajo[col] if fila >= 3 else arriba[col]               # 0x1485
            if v == 1:
                return 0x0C + ROM[0x14C7 + j]
            r = ROM[0x1000 + 4 * q + i] & 15                           # las motas del fondo salen del propio programa
            return 0x16 + (r if r < 3 else 0)
        if arde and q == 1:
            if x == 1:
                return 0x27 + ROM[0x16AD + j]
            return 0x27 + ROM[0x1471 + 5 * (x - 2) + fila]
        borde = None
        if fila == 0 and (arriba[col] == 0 or arde and q == 2):       # la pared que mata siempre deja borde en las otras
            borde = 0
        elif fila == 4 and (abajo[col] == 0 or arde and q == 0):
            borde = 1
        if x == 1:
            if borde == 0:
                return ROM[0x168D + (i & 0x1F)]
            if borde == 1:
                return ROM[0x168D + (-i & 0x1F)] + 3
            return ROM[0x15ED + j]
        if borde is None:
            return 0x19 + ROM[0x1455 + 5 * (x - 2) + fila]
        return 0x19 + ROM[(0x1469, 0x146D)[borde] + x - 2]

    def _pared(self, g):
        """0x189A: la pared que se rompe, dos columnas de cinco caracteres."""
        b = self.pared & 0x3F
        x = 6 * b + 8 - (2 if b * 2 & 2 else 0)
        col = x >> 3
        rotas = (self.hecho & 1) + (self.hecho >> 1 & 1)
        if rotas == 2:
            a1, a2 = 0x1930, 0x1935
        else:
            a1 = 0x1908 if rotas == 0 else 0x191C
            if not x & 4:
                a1 += 10
            a2 = a1 + 5
        for k in range(5):
            g[6 + k][col] = ROM[a1 + k]
            g[6 + k][col + 1] = ROM[a2 + k]

    # -- los colores
    def paleta(self, luz=False):
        """(0xC216, 0xC218): los colores de la sala y los del nivel. Con la lampara apagada, 0x211A; al estallar, 0x20FA."""
        lvl = w(0x1CE5 + 2 * (self.nivel & 3))
        if self.oscura:
            return (0x20FA if luz else 0x211A), lvl
        return lvl, lvl

    def colores(self, parpadeo=False, luz=False, v=None):
        """Lo que 0x1C88 escribe en la tabla de colores."""
        v = bytearray(0x4000) if v is None else v
        sala, nivel = self.paleta(luz)

        def orden(p, base):
            d = w(p)
            p += 2
            while ROM[p]:
                n, k = ROM[p], ROM[p + 1]
                g = ROM[base + 8 * k:base + 8 * k + 8]
                for b in (0, 0x800):
                    v[d + b:d + b + 8 * n] = g * n
                d += 8 * n
                p += 2
            return p + 1
        orden(0x1D02 if self.oscura else 0x1D07, sala)
        if self.arde:
            q = orden(0x1D71, 0x214A if parpadeo else 0x213A)
            orden(orden(q, 0x214A if parpadeo else 0x213A), 0x214A if parpadeo else 0x213A)
        else:
            orden(orden(0x1D67, sala), sala)
        orden(0x1D8A, sala)
        if self.n < 0x0A and self.n != self.ultima:
            orden(0x1DC6, sala)
        else:
            orden((0x1DD0 if luz else 0x1DD5) if self.oscura else 0x1DCB, nivel)
        return v

    def color_banda(self):
        """0xC21A a 0xC21C: el color de la pared de cada banda, el que tapa a la serpiente."""
        c = ROM[self.paleta()[0] + 8]
        return [c, 0x60 if self.arde else c, c]

    # -- los bichos
    def objetos(self):
        """[(tipo, X, Y, puesto)] de los que se ven, con X e Y como en 0xC26C, sin animar."""
        o = []
        for k in range(3):
            v = self.c[k]
            t = 4 if k == 2 else v & 3
            y, col = FILA_OBJETO[k], v >> 2
            if 4 <= col < 0x24:
                x = 6 * col + 8 - (2 if col * 2 & 2 else 0)
                if not self.dentro_de_pared(x + 0x0C if t == 3 else x, y):
                    if t == 4:
                        y -= 2                                         # 0x2D75
                    elif k == 0 and self.tentaculo:
                        y -= 2                                         # 0x2D5B
                    elif k == 0 and t in (1, 2):
                        y += 3                                         # 0x2D64
                    o.append([t, x, y, 3 - k])
        if self.balsa:
            o = [z for z in o if z[3] != 1] + [[6, 0, 0x7E, 1]]
        elif self.tentaculo:
            o = [z for z in o if z[3] != 1] + [[7, 0, 0x71, 1]]
        return o

    def dentro_de_pared(self, x, y):
        """0x0F5A: que hay en el punto (x, y)."""
        if y < 7 and self.n == 0:
            return True
        if y < 0x2E:
            capa = self.techo
        elif y < 0x58:
            capa = self.medio
        else:
            if y >= 0x80 and self.n >= 0x0A:
                return True
            capa = self.suelo
        return self.choca(capa, ROM[0x0FC7 + (x >> 2)])


    def sprites(self, corto=4, largo=4, balsa=0x31, tentaculo=0x33, con=(1, 2, 3)):
        """Los dos sprites de cada cosa, como 0x29CB: [(Y, X, dibujo, color)]. Los vaivenes, donde los deja 0x10AD."""
        movil = {0: 0, 6: corto, 12: largo, 18: balsa, 0x30: tentaculo}
        o = []
        for t, x, y, puesto in self.objetos():
            if puesto not in con:
                continue
            f = ROM[0x2C58 + 7 * t:0x2C5F + 7 * t]
            yy = (y - movil[f[0]]) & 0xFF
            dx = movil[f[1] & 0x7F]
            xx = x + (-dx - 4 if f[1] & 0x80 else dx) & 0xFF
            for k in range(2):
                c, xk = f[3 + 2 * k], xx
                if self.oscura and c & 0x80:
                    c = 0x0E
                if k == 0 and c & 15 == 0:                             # 0x2A45: la tapa de la serpiente
                    c, xk = self.color_banda()[puesto - 1] >> 4, x
                o.append((yy, xk, f[2] + 4 * k, c & 15))
        return o


# que dibujo lleva cada sprite (0x2B61) con las animaciones en el paso `a`
def dibujos(a=0, tentaculo=0):
    """{numero de sprite: 32 bytes} con todo lo que no es el heroe."""
    d = {}

    def pon(p, k=0):
        b = sprite(w(p + 1 + 2 * k))
        for i in range(0, len(b), 32):
            d[ROM[p] + i // 8] = b[i:i + 32].ljust(32, b"\0")
    for k in range(10):
        pon(0x2B7A + 3 * k)
    pon(0x2BB4, a & 3)
    for p in (0x2BAA, 0x2BAF, 0x2BBD):
        pon(p, a >> 1 & 1)
    pon(0x2BED, tentaculo)
    return d


def _hueco(s, k, y):
    """El cuerpo, en las columnas k y k + 1 con la Y en y, no toca pared (0x0EE5). La pared que se rompe no cuenta."""
    capas = s.techo, Sala(s.nivel, s.n, 3).medio, s.suelo
    for yy in (y - 16, y + 7):
        if yy < 7:
            if s.n == 0 and yy > 0:
                return False
            yy = 0x10
        if yy >= 0x80 and s.n >= 10:
            return False
        capa = capas[0 if yy < 0x2E else 1 if yy < 0x58 else 2]
        if any(s.choca(capa, c) for c in (k, k + 1) if 0 <= c < 40):
            return False
    return True


ALTURAS = (2, 0x20, 0x26, 0x30, 0x40, 0x50, 0x58, 0x64, 0x70, 0x80)
_libres = {}


def libres(nivel, n):
    """Los sitios (columna, altura) de una sala en los que cabe el heroe."""
    if (nivel, n) not in _libres:
        s = Sala(nivel, n)
        _libres[nivel, n] = {(a, b) for a in range(39) for b in range(len(ALTURAS)) if _hueco(s, a, ALTURAS[b])}
    return _libres[nivel, n]


def vecinos(nivel, n, a, b):
    """A donde se puede pasar desde ese sitio: por la sala y a las de al lado (0x1042 a 0x1071)."""
    for z in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
        if z in libres(nivel, n):
            yield n, *z
    ult = ULTIMA[nivel]
    if b == len(ALTURAS) - 1 and n < min(ult, 10) and (a, 0) in libres(nivel, n + 1):
        yield n + 1, a, 0
    if b == 0 and n and (a, len(ALTURAS) - 1) in libres(nivel, n - 1):
        yield n - 1, a, len(ALTURAS) - 1
    if a in (0, 38):
        m = n + 1 if (ROM[0x37F6 + 0x200 + PRIMERA[nivel] + n] & 1) == (a == 0) else n - 1
        if 0 <= m <= ult and (38 - a, b) in libres(nivel, m):
            yield m, 38 - a, b


PASO = [6 * k + 8 - (2 if k & 1 else 0) for k in range(40)]


def ruta(nivel, n=0, k=9, y=2, hechos=bytes(16)):
    """El camino hasta el minero que menos bichos roza: [(sala, columna, altura)]. None si no lo hay."""
    import heapq
    s = Sala(nivel, ULTIMA[nivel])
    malos = {}

    def pena(m, a, b):
        if m not in malos:
            malos[m] = [(x + 5 + 16 * (t == 2), yy + (16 if t == 3 else 6), 16 * (t == 2)) for t, x, yy, q in Sala(nivel, m, hechos[m] if m < 16 else 0).objetos()
                        if t < 4]
        # de lado se les dispara; cayendo encima, no
        return sum((8 if ALTURAS[b] >= 0x40 and yy < 0x58 else 200) if abs(PASO[a] + 5 - x) < 11 + an else 5 for x, yy, an in malos[m]
                   if abs(PASO[a] + 5 - x) < 22 + an and abs(ALTURAS[b] - 4 - yy) < 24)
    b0 = min((abs(ALTURAS[b] - y) + 40 * ((k, b) not in libres(nivel, n)), b) for b in range(len(ALTURAS)))[1]
    ini = (n, k, b0)
    de, coste, cola = {ini: None}, {ini: 0}, [(0, ini)]
    while cola:
        d, p = heapq.heappop(cola)
        if d > coste[p]:
            continue
        if p[0] == s.ultima and 4 <= p[2] <= 5 and (p[1] < 9 if s.pared < 0x14 else p[1] > 28):
            out = []
            while p:
                out.append((p[0], p[1], ALTURAS[p[2]]))
                p = de[p]
            return out[::-1]
        for q in vecinos(nivel, *p):
            c = d + 1 + pena(*q)
            if c < coste.get(q, 1e9):
                coste[q] = c
                de[q] = p
                heapq.heappush(cola, (c, q))
    return None


def salas():
    for nivel in range(NIVELES):
        for n in range(ULTIMA[nivel] + 1):
            yield nivel, n
