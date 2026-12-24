#!/usr/bin/env python3
"""Un jugador que sigue las reglas del listado, para grabar partidas de verdad con las teclas.

De donde sale cada regla:
  0x0EE5   el heroe ocupa de X+3 a X+12 y mira cuatro puntos: la cabeza en Y-16 y los pies en Y+7
  0x0D16   el empuje va de 0 a 15 y sube o baja un cuarto por cuadro segun se pulse arriba; entre 4 y 11 no se mueve
  0x0E02   solo hay suelo donde pisar con Y = 0x26 e Y = 0x50
  0x046E   la dinamita, con los dos pies en el suelo; 0x03B8: hay que alejarse 18 puntos o estar en el aire
  0x3097   rompe las columnas de pared que tenga a menos de 22 puntos
  0x27E4   el rayo sale de la mano y mide hasta 30 puntos
El camino se busca en las mismas capas de pared que mira el juego (tools/formatos.py).
"""
import heapq
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402

EMPUJE = [b - 256 if b > 127 else b for b in F.ROM[0x0D16:0x0D26]]


# 0x0E56: al soltar, solo se para donde el cuerpo tapa justo dos columnas de pared; una parada por columna
PARADAS = [8] + [x for x in range(9, 0xE8) for c in [F.ROM[0x0FC7 + (x + 2 >> 2)]]
                 if not x + 2 & 3 and (not c & 1 or (x + 2 >> 2 ^ c >> 1) & 1)] + [0xE8]


class NoSale(Exception):
    pass


class Partida(Cartucho):
    def __init__(self, opcion=1, nivel=None, sala=None, espera=60, cada=None, x=None, **k):
        """La opcion se elige con su tecla. `nivel` (1 a 20) y `sala` cambian 0xC280 y 0xC281 al empezar: es lo que hay que
        decir en la descripcion de cada GIF."""
        super().__init__(**k)
        self.sonidos = []
        self.cuadros(espera, cada)
        self.pulsa(str(opcion))
        self.hasta(0x00D5, tope=3000000)
        self.pulsa()
        if nivel:
            self.mem[0xC280] = nivel - 1
        if sala:
            self.hasta(0x018B, tope=3000000)
            self.mem[0xC281] = sala
        if x:                                                          # por donde entra (0x0D69 pone 0x3A)
            self.hasta(0x0D73, tope=3000000)
            self.mem[0xC169] = x
        self.muertes = 0
        self.camino = []
        self.cuadros(4, cada)

    # -- lo que hay en la memoria
    x = property(lambda s: s.mem[0xC192])
    y = property(lambda s: s.mem[0xC18C])
    nivel = property(lambda s: s.mem[0xC280])
    sala = property(lambda s: s.mem[0xC281])
    energia = property(lambda s: s.mem[0xC174])
    muerto = property(lambda s: bool(s.mem[0xC25D]))
    jugando = property(lambda s: not s.mem[0xC172])
    listo = property(lambda s: bool(s.mem[0xC173]))
    puntos = property(lambda s: int(s.mem[0xC150:0xC153][::-1].hex()))

    def pared(self, x, y):
        """0x0F5A con las capas que hay ahora en la RAM."""
        m = self.mem
        if y < 7:
            return self.sala == 0
        capa = 0xC29D if y < 0x2E else 0xC2A7 if y < 0x58 else 0xC2B1
        if y >= 0x80 and self.sala >= 10:
            return True
        c = F.ROM[0x0FC7 + ((x & 0xFF) >> 2)]
        return bool(m[capa + (c >> 2)] >> (3 - (c & 3)) & 1)

    def cabe(self, k, y, k2=None):
        """El heroe parado en la columna k (ocupa k y k + 1), o pasando de k a k2, cabe con la Y en y."""
        cols = {k, k + 1} | ({k2, k2 + 1} if k2 is not None else set())
        for dy in (-16, 7):
            yy = y + dy
            if yy < 7:
                if self.sala == 0 and yy + 23 > 0 and dy == 7:
                    return False
                yy = 0x10
            if yy >= 0x80 and self.sala >= 10:
                return False
            capa = 0xC29D if yy < 0x2E else 0xC2A7 if yy < 0x58 else 0xC2B1
            for c in cols:
                if 0 <= c < 40 and self.mem[capa + (c >> 2)] >> (3 - (c & 3)) & 1:
                    return False
        return True

    def k_de(self, x=None):
        x = self.x if x is None else x
        return min(range(39), key=lambda k: abs(PARADAS[k] - x))

    def busca(self, meta, evita=True):
        """El camino mas barato hasta donde `meta(k, y)`, como lista de (columna, Y)."""
        k0, y0 = self.k_de(), max(2, self.y & ~1)
        malos = self.bichos() if evita else []
        quema = self.mem[0xC29B] & 2

        def pena(k, y):
            c = 0
            for _, t, ex, ey, hw, hh in malos:
                dx, dy = abs(PARADAS[k] + 8 - ex), abs(y - 4 - ey)
                if dy < hh + 14 + 10 * (t in (1, 2)):
                    c += 200 if dx < hw + 6 + 20 * (t == 2) else 4 if dx < hw + 14 + 18 * (t == 2) else 0
            return c
        cola, de, hecho = [(0, k0, y0)], {(k0, y0): None}, {(k0, y0): 0}
        while cola:
            d, k, y = heapq.heappop(cola)
            if d > hecho[k, y]:
                continue
            if meta(k, y):
                out, p = [], (k, y)
                while p:
                    out.append(p)
                    p = de[p]
                return out[::-1]
            for dk, dy in ((1, 0), (-1, 0), (0, 2), (0, -2)):
                k2, y2 = k + dk, y + dy
                if not (0 <= k2 <= 38 and 2 <= y2 <= 0x80):
                    continue
                if dk:
                    if not self.cabe(k, y, k2):
                        continue
                    c = 3.0
                    if not self.cabe(k, y - 4, k2):
                        c += 5 if quema else 2
                    if y != 0x50 and not self.cabe(k, y + 4, k2):
                        c += 5 if quema else 2
                else:
                    if not self.cabe(k2, y2) and self.cabe(k, y):
                        continue
                    c = 1.0
                c += pena(k2, y2)
                if d + c < hecho.get((k2, y2), 1e9):
                    hecho[k2, y2] = d + c
                    de[k2, y2] = (k, y)
                    heapq.heappush(cola, (d + c, k2, y2))
        return None

    # -- las teclas para ir hacia un punto
    def hacia(self, k, y, lento=False):
        """Las teclas para ir a la columna k con la Y en y. Al soltar, el heroe sigue solo hasta la parada siguiente (0x0E56)."""
        t = []
        tx = PARADAS[k]
        x = self.x
        if tx != x:
            lado = 1 if tx > x else -1
            entre = [p for p in PARADAS if (p - x) * lado > 0 and (tx - p) * lado > 0]
            anda = self.mem[0xC193]
            va = (anda > 0 and (1 if anda < 0x80 else -1))
            if entre or va != lado or k in (0, 38):
                t.append("der" if lado > 0 else "izq")
        dy = y - self.y
        m = 8 if lento else 16
        v = max(-m, min(m, dy * 3))                                    # en octavos de punto por cuadro
        u = self.mem[0xC198]
        quiero = min(range(16), key=lambda j: abs(EMPUJE[j] - v) + abs(j - 7) * 0.01)
        if u < quiero or (u == quiero and self.mem[0xC19C] < 0x60):
            t.append("arriba")
        return t

    # -- los bichos
    def bichos(self):
        """[(puesto, clase, X del centro, Y del centro, medio ancho, medio alto)] de los que matan y se ven."""
        m, o = self.mem, []
        for k in range(3):
            a = 0xC223 + 8 * k
            t = m[0xC26C + 4 * k]
            if m[a] >= 0xD0 and m[a] < 0xE8 or t not in (0, 7, 14, 21, 49):
                continue
            c = F.ROM[0x2BF8 + m[a + 2]:0x2BFC + m[a + 2]]
            if c[0] >= 0x80:
                continue
            o.append((3 - k, t // 7, m[a + 1] + c[3], (m[a] + c[1]) & 0xFF, c[2], c[0]))
        return o

    def sala_actual(self):
        return F.Sala(self.nivel, self.sala, self.mem[0xC282 + self.sala] if self.sala < 16 else 0)

    def meta(self):
        """El siguiente paso del camino mas corto del nivel (formatos.ruta): (condicion, columna, Y a la que hay que seguir)."""
        n = self.sala
        r = F.ruta(self.nivel, n, self.k_de(), max(2, self.y), bytes(self.mem[0xC282:0xC292]))
        if r is None:
            raise NoSale("sin ruta en %d" % n)
        i = 0
        while i < len(r) and r[i][0] == n:
            i += 1
        _, k, y = r[i - 1]
        if i == len(r):
            izq = self.mem[0xC29B] >> 2 < 0x14                         # 0x0EAF
            return (lambda a, b: (a < 9 if izq else a > 28) and 0x40 <= b <= 0x50), k, y
        if k in (0, 38):
            return (lambda a, b: a == k), k, y
        if y == 2:
            return (lambda a, b: a == k and b <= 2), k, -20
        return (lambda a, b: a == k and b >= 0x80), k, 0xA0

    def dispara_a(self, b):
        """Desde donde se le da: el rayo va 12 puntos por encima de Y y llega a 42 de X (0x0C92 lo recorta antes de 30)."""
        puesto, t, ex, ey, _, _ = b
        op = []
        for k in range(1, 38):
            x = PARADAS[k] + 8
            y = (ey + 12) & ~1
            lado = 1 if ex > x else -1
            if t == 2:                                                 # la polilla va y viene 32 puntos: se la espera fuera
                desde = self.mem[0xC26C + 4 * (3 - puesto) + 2] + 5
                lado = 1 if desde > x else -1
                if not 13 <= (desde - x if lado > 0 else x - desde - 32) <= 30:
                    continue
            elif not 13 <= abs(ex - x) <= 36:
                continue
            if y > 0x50 and not self.cabe(k, 0x5E) and self.cabe(k, 0x50):
                y = 0x50 if ey + 12 < 0x5A else y
            if self.cabe(k, y) and all(not self.pared(q, y - 12) for q in range(min(x, ex), max(x, ex), 4) if abs(q - x) < 34):
                op.append((k, y, lado))
        return op

    def cuadro_jugado(self, cada=None, teclas=()):
        self.pulsa(*teclas)
        self.un_cuadro()
        if cada:
            cada(self)

    def sigue(self, camino, cada=None, tope=400, hasta=None):
        """Sigue un camino hasta el final: a los lados siempre con la Y buena, arriba y abajo siempre en una parada."""
        n, i = 0, 0
        sala, quema = self.sala, bool(self.mem[0xC29B] & 2)
        # tramos: los extremos de cada recta
        tramo = [camino[0]]
        for a, b, c in zip(camino, camino[1:], camino[2:]):
            if (b[0] - a[0], b[1] - a[1]) != (c[0] - b[0], c[1] - b[1]):
                tramo.append(b)
        tramo.append(camino[-1])
        while i < len(tramo) and n < tope and self.sala == sala and not self.muerto and self.jugando:
            k, y = tramo[i]
            if self.x == PARADAS[k] and (abs(self.y - y) <= 2 or y == 0x50 and self.y == y):
                i += 1
                continue
            if i and tramo[i - 1][0] != k and abs(self.y - y) > 3 and (quema or self.x == PARADAS[tramo[i - 1][0]]):  # antes, a la altura
                t = self.hacia(tramo[i - 1][0], y, quema)
            elif i + 1 < len(tramo) and tramo[i + 1][0] == k and self.x == PARADAS[k]:
                i += 1
                continue
            else:
                t = self.hacia(k, y, quema and k == tramo[i - 1][0] if i else False)
            self.cuadro_jugado(cada, t)
            n += 1
            if hasta and hasta(self):
                return True
        return i >= len(tramo) or self.sala != sala or not self.jugando

    def mata(self, b, cada=None, tope=300):
        """Se pone a tiro y dispara hasta que cae."""
        mejor, cam, faltan = None, None, 0
        for n in range(tope):
            v = [z for z in self.bichos() if z[0] == b[0]]
            faltan = 0 if v else faltan + 1
            if faltan > 3 or self.muerto or not self.jugando:
                return not self.muerto
            if not v:                                                  # la lista de sprites puede estar a medio poner
                self.cuadro_jugado(cada, [])
                continue
            op = self.dispara_a(v[0])
            if mejor is None or n % 60 == 59 or not any(o[0] == mejor[0] for o in op):
                cand = []
                for o in op:
                    c = self.busca(lambda k, y: k == o[0] and abs(y - o[1]) <= 2)
                    if c:
                        cand.append((sum(1 for _ in c) + abs(o[0] - self.k_de()) * 2, o, c))
                if not cand:
                    return False
                _, mejor, cam = min(cand, key=lambda z: z[0])
                self.sigue(cam, cada, 200, lambda g: not [z for z in g.bichos() if z[0] == b[0]])
                continue
            aqui = [o for o in op if o[0] == self.k_de()]              # si desde aqui ya le da, no se mueve
            k, y, lado = aqui[0] if aqui else [o for o in op if o[0] == mejor[0]][0]
            t = self.hacia(k, y)
            mira = 1 if self.mem[0xC04A] == 0 else -1
            if aqui:
                t = [z for z in t if z == "arriba"] + (["der" if lado > 0 else "izq"] if mira != lado else [])
            t.append("espacio")
            self.cuadro_jugado(cada, t)
        return False

    def quieto(self, n, cada=None, suelo=False):
        k, y = self.k_de(), self.y
        for _ in range(n):
            self.cuadro_jugado(cada, [] if suelo else self.hacia(k, y))

    def rompe(self, cada=None):
        """Llega a la pared que se rompe y la quita con dinamita."""
        p = self.mem[0xC29B] >> 2
        lado = -1 if self.k_de() < p else 1
        # 0x3097: a menos de 22 puntos de las dos columnas; con suelo bajo los dos pies y sin pegarse a la pared
        sitios = [k for k in range(1, 38) if (k - p) * lado > 1 and abs(PARADAS[k] - 6 * p - 3) < 22
                  and abs(PARADAS[k] - 6 * p - 9) < 22 and self.cabe(k, 0x50) and not self.cabe(k, 0x58)]
        cam = None
        for k in sorted(sitios, key=lambda k: -abs(k - p)):
            cam = self.busca(lambda a, y: a == k and y == 0x50)
            if cam:
                break
        if cam is None:
            return False
        self.sigue(cam, cada)
        for _ in range(60):                                            # que se pose
            if not self.mem[0xC26B] and self.y == 0x50 and self.x == PARADAS[self.k_de()]:
                break
            self.cuadro_jugado(cada)
        antes = self.mem[0xC032]
        self.cuadro_jugado(cada, ["abajo"])
        self.cuadro_jugado(cada)
        if self.mem[0xC032] == antes:
            return False
        lejos = k
        while abs(lejos - k) < 4 and self.cabe(lejos, 0x4E, lejos + lado) and self.cabe(lejos, 0x4A, lejos + lado):
            lejos += lado
        for _ in range(48):
            if self.muerto:
                return False
            t = self.hacia(lejos, 0x4C)
            if abs(PARADAS[lejos] - self.mem[0xC27A]) < 24 and self.y > 0x4C and "arriba" not in t:
                t.append("arriba")                                     # sin sitio para alejarse: en el aire no le hace nada
            self.cuadro_jugado(cada, t)
        return True

    def juega_sala(self, cada=None, matar=True, pausa=0):
        """Una sala entera: mata lo que estorba, rompe la pared si hace falta y sale."""
        sala = self.sala
        t0 = self.cuadro
        while self.cuadro < t0 + 6 and self.sala == sala:              # hasta que se pinta, la capa no lleva la pared que se rompe
            self.cuadro_jugado(cada)
        for vuelta in range(12):
            if self.sala != sala or self.muerto or not self.jugando:
                break
            meta, mk, my = self.meta()
            cam = self.busca(meta)
            if cam is None:
                cerca = [b for b in self.bichos() if b[0] == 2 and abs(b[2] - 6 * (self.mem[0xC29B] >> 2) - 6) < 56
                         and (b[2] > 6 * (self.mem[0xC29B] >> 2)) == (self.x > 6 * (self.mem[0xC29B] >> 2))]
                if matar and cerca and self.mata(cerca[0], cada):
                    continue
                if not self.rompe(cada):
                    raise NoSale("sin camino en %d" % sala)
                continue
            if matar:
                est = []
                for b in self.bichos():
                    d = [i for i, (x, y) in enumerate(cam) if abs(PARADAS[x] + 8 - b[2]) < 30 + 16 * (b[1] == 2) and abs(y - 4 - b[3]) < 30]
                    if d:
                        est.append((d[0], b))
                est.sort(key=lambda z: z[0])
                if est and self.mata(est[0][1], cada):
                    continue
                if self.sala != sala or self.muerto:
                    break
                if est and est[0][1][1] == 3 and self.y < 0x38:        # la serpiente entra y sale: se pasa cuando se mete
                    while self.mem[0xC17A] > 2 and not self.muerto:
                        self.cuadro_jugado(cada, self.hacia(cam[0][0], self.y & ~1))
            self.sigue(cam, cada, 500)
            for _ in range(20):
                if self.sala != sala or self.muerto or not self.jugando or not meta(self.k_de(), self.y & ~1):
                    break
                self.cuadro_jugado(cada, self.hacia(mk, my if mk not in (0, 38) else self.y))
            if self.sala == sala:
                self.cuadro_jugado(cada)
        if self.muerto:
            raise NoSale("muerto en %d" % sala)
        return self.sala != sala or not self.jugando

    def espera_listo(self, cada=None):
        while not self.listo:
            self.cuadro_jugado(cada)

    def juega_nivel(self, cada=None, aguanta=True, **k):
        self.espera_listo(cada)
        self.quieto(12, cada, True)
        while not self.jugando:                                        # la primera tecla lo pone en marcha
            self.cuadro_jugado(cada, ["arriba"])
        n = self.nivel
        while self.jugando or self.muerto:
            try:
                self.juega_sala(cada, **k)
            except NoSale:
                if not (aguanta and self.muerto and self.mem[0xC031]):
                    raise
                self.muertes += 1
                while self.muerto or not self.listo and not self.jugando:
                    self.cuadro_jugado(cada)
                while not self.jugando:
                    self.cuadro_jugado(cada, ["arriba"])
        while self.nivel == n:
            self.cuadro_jugado(cada)


if __name__ == "__main__":
    g = Partida(int(sys.argv[1]), *[int(a) for a in sys.argv[2:4]])
    v = []

    def mira(g):
        if g.cuadro % 30 == 0:
            v.append((g.sala, g.x, g.y, g.energia, g.puntos))
    try:
        g.juega_nivel(mira)
    except NoSale as e:
        print("NO SALE", e)
        g.foto(2).save("work/f1.png")
    print(v)
