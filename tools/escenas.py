#!/usr/bin/env python3
"""Los GIF: el cartucho ejecutado y jugado con las teclas (tools/partida.py). Lo que se cambia en la memoria para que una
escena salga antes lo dice la descripcion de cada una, y tambien work/INFORME-WEB.md.

Uso: escenas.py <carpeta> [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vdp  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402
from partida import PARADAS, NoSale, Partida  # noqa: E402

CADA = 3                                    # un fotograma cada tres cuadros: 20 por segundo


class Camara:
    def __init__(self, cada=CADA):
        self.t, self.n, self.cada = [], 0, cada

    def __call__(self, g):
        if self.n % self.cada == 0 and (self.t or g.vdp.regs[1] & 0x40):
            self.t.append((bytes(g.vdp.vram), bytes(g.vdp.regs)))
        self.n += 1

    def guarda(self, ruta, ultimos=None):
        v = self.t[-(ultimos // self.cada):] if ultimos else self.t
        gf = vdp.Gif()
        for vram, regs in v:
            gf.pon(vdp.imagen(vram, regs, 1), self.cada)
        gf.guarda(ruta)
        print(os.path.basename(ruta), len(v), "fotogramas, %.1f s," % (len(v) * self.cada / 60),
              os.path.getsize(ruta) // 1024, "KB", flush=True)


def intenta(f, veces=40):
    """Repite la escena con otra espera antes de empezar (los bichos estan en otro sitio) hasta que sale bien."""
    for k in range(veces):
        try:
            return f(60 + 7 * k)
        except NoSale as e:
            print("   otra vez:", e, flush=True)
    raise RuntimeError("no sale")


def en_sala(nivel, sala, cam, espera=60, x=None):
    """Una partida puesta en esa sala (0xC280 y 0xC281), con el heroe dentro y en marcha. `x` cambia por donde entra
    (0xC169)."""
    g = Partida(1, nivel, sala, espera=espera, x=x)
    g.espera_listo()
    g.cuadros(12)
    while not g.jugando:
        g.cuadro_jugado(None, ["arriba"])
    return g


def demo(d):
    """Sin tocar nada, desde que se enciende: los cuatro mensajes (256 cuadros cada uno) y la demostracion, que se juega sola."""
    g, cam = Cartucho(), Camara(4)
    while not g.vdp.regs[1] & 0x40:
        g.un_cuadro()
    g.cuadros(2048, cam)
    print("   nivel", g.mem[0xC280] + 1, "sala", g.mem[0xC281] + 1)
    cam.guarda(d + "demo.gif")


def _nivel(d, n, opcion=1, poke=None):
    def f(e):
        cam = Camara()
        g = Partida(opcion, poke, espera=e)
        g.juega_nivel(cam, aguanta=False)
        g.cuadros(60, cam)
        cam.guarda(d + "nivel_%d.gif" % n)
    intenta(f)


def nivel_1(d):
    """El nivel 1 entero con las teclas, sin tocar nada: bajada, dinamita, aranya, minero y recuento."""
    _nivel(d, 1)


def nivel_2(d):
    """El nivel 2 entero (0xC280 = 1)."""
    _nivel(d, 2, poke=2)


def nivel_4(d):
    """El nivel 4 entero (0xC280 = 3)."""
    _nivel(d, 4, poke=4)


def _bicho(d, nombre, nivel, sala, puesto, x=None):
    """Lo mata con el rayo: 50 puntos."""
    def f(e):
        cam = Camara()
        g = en_sala(nivel, sala, cam, e, x)
        for _ in range(6):
            g.cuadro_jugado(None)
        g.quieto(70, cam)
        v = [b for b in g.bichos() if b[0] == puesto]
        if not v or not g.mata(v[0], cam, 700) or g.puntos != 50:
            raise NoSale(nombre)
        g.quieto(50, cam)
        if g.muerto:
            raise NoSale("muerto")
        cam.guarda(d + nombre + ".gif")
    intenta(f)


def aranya(d):
    """Sala 2 del nivel 1."""
    _bicho(d, "aranya", 1, 1, 2)


def murcielago(d):
    """Sala 4 del nivel 2."""
    _bicho(d, "murcielago", 2, 3, 2)


def polilla(d):
    """Sala 6 del nivel 3."""
    _bicho(d, "polilla", 3, 5, 2)


def serpiente(d):
    """Sala 4 del nivel 4, entrando por la derecha (0xC169 = 0xCA): la serpiente sale de la pared."""
    _bicho(d, "serpiente", 4, 3, 2, 0xCA)


def dinamita(d):
    """La primera sala: la dinamita rompe la pared, 75 puntos."""
    g, cam = en_sala(1, 0, None), Camara()
    g.rompe(cam)
    g.quieto(30, cam)
    cam.guarda(d + "dinamita.gif")


def laser_pared(d):
    """La misma pared, a base de rayo: 180 pasos por columna, y sin puntos (0x02DB)."""
    g, cam = en_sala(1, 0, None), Camara(4)
    p = g.mem[0xC29B] >> 2
    c = g.busca(lambda k, y: k == p - 2 and y == 0x50)
    g.sigue(c, cam)
    n = 0
    while g.mem[0xC282] & 3 != 3 and n < 2500:
        g.cuadro_jugado(cam, ["espacio"])
        n += 1
    print("   cuadros de rayo", n, "puntos", g.puntos)
    for _ in range(40):
        g.cuadro_jugado(cam)
    cam.guarda(d + "laser_pared.gif")


def lampara(d):
    """Sala 2 del nivel 3: toca la lampara, se hace de noche, y la dinamita alumbra un momento."""
    def f(e):
        cam = Camara()
        g = en_sala(3, 1, None, e)
        g.cuadros(6)
        m = g.mem
        lx, ly = m[0xC276], m[0xC275]
        k = min(range(39), key=lambda q: abs(PARADAS[q] - lx) + (0 if g.cabe(q, ly + 0x10) else 99))
        c = g.busca(lambda a, y: a == k and abs(y - ly - 0x10) < 4)
        if c:
            g.sigue(c, cam)
        for _ in range(200):
            if m[0xC215]:
                break
            g.cuadro_jugado(cam, g.hacia(k, ly + 0x10))
        if not m[0xC215] or g.muerto:
            raise NoSale("no toca la lampara")
        c = g.busca(lambda a, y: y == 0x50 and not g.cabe(a, 0x58))
        if not c:
            raise NoSale("sin suelo")
        g.sigue(c, cam)
        for _ in range(30):
            g.cuadro_jugado(cam)
        antes = m[0xC032]
        g.cuadro_jugado(cam, ["abajo"])
        g.cuadro_jugado(cam)
        if m[0xC032] == antes or g.muerto:
            raise NoSale("sin dinamita")
        k0 = g.k_de()
        k1 = min((k for k in range(1, 38) if g.busca(lambda a, y: a == k and y == 0x4C)), key=lambda k: abs(abs(k - k0) - 4))
        for _ in range(100):
            g.cuadro_jugado(cam, g.hacia(k1, 0x4C))
            if g.muerto:
                raise NoSale("muerto x%02X y%02X %s dinamita %02X" % (g.x, g.y, g.bichos(), m[0xC27A]))
        cam.guarda(d + "lampara.gif")
    intenta(f)


def quema(d):
    """Sala 2 del nivel 5: la pared roja mata con tocarla."""
    g, cam = en_sala(5, 1, None), Camara()
    c = g.busca(lambda k, y: y == 0x50)
    g.sigue(c, cam)
    for _ in range(300):
        if g.muerto:
            break
        g.cuadro_jugado(cam, ["der"])
    while g.muerto:
        g.cuadro_jugado(cam)
    g.cuadros(60, cam)
    cam.guarda(d + "quema.gif")


def pared_que_se_cierra(d):
    """Sala 6 del nivel 14, entrando por el centro (0xC169 = 0x76): la pared se abre y se cierra cada 64 cuadros. Se mira
    desde la boca y se cruza en cuanto se vuelve a abrir. Al empezar la partida dentro de la sala la pared se queda quieta
    (0x2E36): 0xC2BC = FF la pone en marcha, como cuando se llega andando."""
    def f(e):
        g, cam = en_sala(14, 5, None, e, x=0x76), Camara(2)
        for n in range(60):
            g.cuadro_jugado(None, g.hacia(19, 0x1A))
        g.mem[0xC2BC], g.mem[0xC2BB] = 0xFF, 0
        for _ in range(140):
            g.cuadro_jugado(cam, g.hacia(19, 0x1A))
        while g.mem[0xC2BB] != 0x10 and not g.muerto:                  # tarda 24 cuadros en coger velocidad: llega al abrirse
            g.cuadro_jugado(cam, g.hacia(19, 0x1A))
        n = 0
        while g.sala == 5 and not g.muerto and n < 300:
            g.cuadro_jugado(cam, [])
            n += 1
        if g.sala != 6 or g.muerto:
            raise NoSale("muere")
        for _ in range(14):
            g.cuadro_jugado(cam, ["arriba"])
        cam.guarda(d + "pared_que_se_cierra.gif")
    intenta(f)


def pared_que_aplasta(d):
    """La misma sala: con la pared cerrandose encima, muere."""
    g, cam = en_sala(14, 5, None, x=0x76), Camara(2)
    for n in range(60):
        g.cuadro_jugado(None, g.hacia(19, 0x1A))
    g.mem[0xC2BC], g.mem[0xC2BB] = 0xFF, 0
    n = 0
    while not g.muerto and n < 400:
        g.cuadro_jugado(cam, g.hacia(19, 0x46))
        n += 1
    print("   muerto", g.muerto, "sala", g.sala + 1, "paso", g.mem[0xC2BB] >> 3)
    for _ in range(110):
        g.cuadro_jugado(cam)
    cam.guarda(d + "pared_que_aplasta.gif")


def balsa(d):
    """Sala 15 del nivel 9: baja a la balsa, que lo cruza."""
    def f(e):
        cam = Camara()
        g = en_sala(9, 14, None, e)
        for _ in range(500):
            if g.mem[0xC258] or g.muerto:
                break
            g.cuadro_jugado(cam)
        if not g.mem[0xC258]:
            raise NoSale("no sube")
        for _ in range(240):
            g.cuadro_jugado(cam)
            if g.muerto or g.sala != 14:
                break
        cam.guarda(d + "balsa.gif")
    intenta(f)


def tentaculo(d):
    """Sala 12 del nivel 17: el tentaculo no se mueve hasta que el heroe anda; luego lo sigue por el agua y, si lo toca, lo
    hunde."""
    def f(e):
        g, cam = en_sala(17, 11, None, e), Camara()
        m = g.mem
        for k, n in ((9, 50), (6, 70), (10, 90), (8, 60)):             # de un lado a otro, por encima
            for _ in range(n):
                g.cuadro_jugado(cam, g.hacia(k, 0x44))
        n = 0
        while not g.muerto and n < 400:
            g.cuadro_jugado(cam, g.hacia(8, 0x44 if abs(m[0xC1A4] - g.x) > 6 and n < 200 else 0x72))
            n += 1
        print("   muerto", g.muerto, "hundido", m[0xC25C], n, "tentaculo %02X heroe %02X,%02X" % (m[0xC1A4], g.x, g.y))
        if not m[0xC25C] or g.y > 0x7A:
            raise NoSale("no lo coge")
        while g.muerto:
            g.cuadro_jugado(cam)
        for _ in range(40):
            g.cuadro_jugado(cam)
        cam.guarda(d + "tentaculo.gif")
    intenta(f, 12)


def agua(d):
    """Sala 12 del nivel 11: cae al agua y se hunde."""
    g, cam = en_sala(11, 11, None), Camara()
    n = 0
    while not g.muerto and n < 400:
        g.cuadro_jugado(cam)
        n += 1
    print("   muerto", g.muerto, "hundido", g.mem[0xC25C], n, hex(g.y))
    while g.muerto:
        g.cuadro_jugado(cam)
    for _ in range(40):
        g.cuadro_jugado(cam)
    cam.guarda(d + "agua.gif")


def bomba_al_lado(d):
    """La dinamita mata a quien se queda al lado, con los pies en el suelo."""
    g, cam = en_sala(1, 0, None), Camara()
    while g.y != 0x50:
        g.cuadro_jugado(cam)
    g.cuadros(12, cam)
    g.cuadro_jugado(cam, ["abajo"])
    while g.mem[0xC039] or g.muerto:
        g.cuadro_jugado(cam)
    for _ in range(30):
        g.cuadro_jugado(cam)
    cam.guarda(d + "bomba_al_lado.gif")


def sin_energia(d):
    """Se acaba la energia (0xC174 = 4): una vida menos y el nivel desde el principio."""
    g, cam = en_sala(1, 1, None), Camara()
    g.mem[0xC174] = 4
    n = 0
    while n < 700 and not (n > 300 and g.jugando):
        g.cuadro_jugado(cam)
        n += 1
        if g.listo and n > 330:
            break
    cam.guarda(d + "sin_energia.gif")


def game_over(d):
    """La ultima vida (0xC031 = 0) en la sala 2 del nivel 5: GAME OVER y vuelta a la demostracion."""
    g, cam = en_sala(5, 1, None), Camara()
    g.mem[0xC031] = 0
    g.sigue(g.busca(lambda k, y: y == 0x50), cam)
    while not g.muerto:
        g.cuadro_jugado(cam, ["der"])
    g.pulsa()
    g.cuadros(420, cam)
    cam.guarda(d + "game_over.gif")


def _acaba(nivel, cam, **pon):
    g = en_sala(nivel, [u for u in __import__("formatos").ULTIMA][nivel - 1], None, x=pon.pop("x"))
    for a, v in pon.items():
        g.mem[int(a[1:], 16)] = v
    for vuelta in range(3):
        if g.jugando:
            try:
                g.juega_sala(cam)
            except NoSale:
                pass
    return g


def pro(d):
    """Se salva al minero del nivel 20 (0xC280 = 19, en su ultima sala, junto a el): sigue en el 13, y el marcador pone PRO."""
    cam = Camara()
    g = _acaba(20, cam, x=0xA2)
    n = 0
    while g.nivel == 19 and n < 900:
        g.cuadro_jugado(cam)
        n += 1
    print("   nivel", g.nivel + 1, "0xC035", g.mem[0xC035])
    g.cuadros(100, cam)
    cam.guarda(d + "pro.gif")


def vida_extra(d):
    """Con 19.950 puntos (0xC150 = 50 99 01), la aranya del nivel 1 da la vida de los 20.000."""
    def f(e):
        cam = Camara()
        g = en_sala(1, 1, None, e)
        g.mem[0xC150:0xC153] = bytes([0x50, 0x99, 0x01])
        vidas = g.mem[0xC031]
        g.quieto(30, cam)
        if not g.mata(g.bichos()[0], cam, 700):
            raise NoSale("aranya")
        g.quieto(60, cam)
        print("   vidas", vidas, g.mem[0xC031], "puntos", g.puntos)
        cam.guarda(d + "vida_extra.gif")
    intenta(f)


def millon(d):
    """Con 999.950 puntos, los 50 de la aranya pasan del millon: el marcador se queda en "!!!!!!"."""
    def f(e):
        cam = Camara()
        g = en_sala(1, 1, None, e)
        g.mem[0xC150:0xC153] = bytes([0x50, 0x99, 0x99])
        g.quieto(30, cam)
        if not g.mata(g.bichos()[0], cam, 700):
            raise NoSale("aranya")
        g.quieto(60, cam)
        print("   puntos", g.puntos, hex(g.mem[0xC153]))
        cam.guarda(d + "millon.gif")
    intenta(f)


TODAS = [demo, nivel_1, nivel_2, nivel_4, aranya, murcielago, polilla, serpiente, dinamita, laser_pared, lampara,
         quema, pared_que_se_cierra, pared_que_aplasta, balsa, tentaculo, agua, bomba_al_lado, sin_energia, game_over, pro,
         vida_extra, millon]

if __name__ == "__main__":
    dd = sys.argv[1].rstrip("/") + "/"
    os.makedirs(dd, exist_ok=True)
    for f_ in TODAS:
        if len(sys.argv) < 3 or f_.__name__ in sys.argv[2:]:
            f_(dd)
