"""Lo dibujado desde la ROM y lo que se cuenta del juego, contra el cartucho en marcha en tools/cartucho_run.py.
Necesita PIL y numpy para lo demas de tools/, pero no una BIOS: el cartucho no la usa."""
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools"))
import coteja_salas as C  # noqa: E402
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
import vdp  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402
from escenas import en_sala  # noqa: E402
from partida import Partida  # noqa: E402


class Salas(unittest.TestCase):
    def test_las_256_salas(self):
        """Caracteres, colores y cosas de las 256 salas, nuevas y con todo hecho: ni un byte distinto."""
        r = C.todas((0, 0x1F))
        self.assertEqual(r, dict(fijos=0, salas=256 + sum(min(u, 10) + 1 for u in F.ULTIMA), nombres=0, colores=0, bichos=0))


class Pantallas(unittest.TestCase):
    def test_jugando(self):
        """El nivel 4, jugado: 14 cuadros enteros, 256x192, ni un punto distinto."""
        g = Partida(1, 4)
        g.espera_listo()
        antes, cambio, vistos, malos = [None], [0], [], []

        def mira(g):
            m, q = g.mem, antes[0]
            antes[0] = bytes(m)
            if q and q[0xC281] != m[0xC281]:
                cambio[0] = g.cuadro                                   # la sala tarda unos cuadros en pintarse
            if (not q or g.cuadro % 25 or not g.jugando or m[0xC039] or m[0xC260] or g.muerto or m[0xC27B] or g.cuadro < cambio[0] + 8
                    or m[0xC26F + 4] or m[0xC26F]):
                return
            s = F.Sala(g.nivel, g.sala, m[0xC282 + g.sala])
            piernas = "vuela" if m[0xC26B] else "anda" if m[0xC193] else "pie"
            # los sprites se suben con lo calculado en el cuadro anterior (0x01FE)
            v = P.pantalla(s, (q[0xC244], q[0xC24B] + 8 & 255, m[0xC04A] != 0, m[0xC259], piernas, (m[0xC25A] - 1) % 20 // 4),
                           paso=m[0xC165], puntos=g.puntos, vidas=m[0xC031], dinamita=m[0xC032], energia=m[0xC174],
                           movil=dict(corto=q[0xC17A], largo=q[0xC180]))
            a, b = vdp.tela(bytes(v), P.REGS), vdp.tela(bytes(g.vdp.vram), bytes(g.vdp.regs))
            n = sum(x != y for f, h in zip(a, b) for x, y in zip(f, h))
            vistos.append(g.cuadro)
            if n:
                malos.append((g.cuadro, g.sala, n))
            if len(vistos) >= 14:
                raise StopIteration
        try:
            g.juega_nivel(mira)
        except StopIteration:
            pass
        self.assertEqual((len(vistos), malos), (14, []))

    def test_inicio_y_final(self):
        g = Cartucho()
        g.hasta(0x00FB, tope=4000000)
        self.assertEqual(g.mem[0xC001], 0xFF)
        for n in range(4):                                             # los cuatro mensajes del pie, enteros
            while (g.mem[0xC005], g.mem[0xC006]) != (n, 0x50):
                g.un_cuadro()
            self.assertEqual(bytes(g.vdp.vram[0x1AE0:0x1B00]), F.ROM[F.w(0x238C + 2 * n):][:32])
        g = en_sala(5, 1, None)
        g.mem[0xC031] = 0
        g.sigue(g.busca(lambda k, y: y == 0x50))
        while not g.muerto:
            g.cuadro_jugado(None, ["der"])
        g.pulsa()
        while g.mem[0xC001] == 0:
            g.un_cuadro()
        g.cuadros(6)
        v = P.pantalla(F.Sala(4, 1), demo=False, vidas=0, energia=g.energia, game_over=True)
        a, b = vdp.tela(bytes(v), P.REGS), vdp.tela(bytes(g.vdp.vram), bytes(g.vdp.regs))
        self.assertEqual(sum(x != y for f, h in list(zip(a, b))[:136] for x, y in zip(f, h)), 0)


class Reglas(unittest.TestCase):
    def test_no_usa_la_bios(self):
        g = Partida(1)
        g.espera_listo()
        g.cuadro_jugado(None, ["arriba"])
        g.cuadros(300)
        self.assertLess(max(g.ejecutado), 0x4000)

    def test_nivel_1_con_las_teclas(self):
        """Entero, sin tocar la memoria: 75 de la pared, 50 de la aranya, 10 por punto de energia y 50 por cartucho."""
        g = Partida(1)
        fin = {}

        def mira(g):
            if not g.jugando and g.sala == 1 and "energia" not in fin:
                fin.update(energia=g.energia, puntos=g.puntos, dinamita=g.mem[0xC032])
        g.juega_nivel(mira, aguanta=False)
        self.assertEqual((g.nivel, g.muertes, fin["puntos"], fin["dinamita"]), (1, 0, 125, 5))
        self.assertLessEqual(abs(g.puntos - 125 - 250 - 10 * fin["energia"]), 10)

    def test_energia(self):
        """5 entre 256 por cuadro: baja un punto cada 51 cuadros."""
        g = en_sala(1, 0, None)
        e = g.energia
        g.cuadros(512)
        self.assertEqual(e - g.energia, 10)

    def test_sin_energia_se_repite_el_nivel(self):
        g = en_sala(1, 1, None)
        g.mem[0xC174] = 1
        while not g.muerto:
            g.un_cuadro()
        vidas = g.mem[0xC031]
        while g.muerto:
            g.un_cuadro()
        self.assertEqual((g.sala, g.mem[0xC031]), (0, vidas - 1))

    def _bomba(self, volando):
        g = en_sala(1, 0, None)
        while g.y != 0x50 or g.mem[0xC26B]:
            g.cuadro_jugado()
        if volando:                                                    # con el empuje ya en 11 y los pies aun en el suelo
            while g.mem[0xC198] < 11:
                g.cuadro_jugado(None, ["arriba"])
            self.assertEqual(g.y, 0x50)
            g.cuadro_jugado(None, ["abajo"])
            while g.mem[0xC039]:
                g.cuadro_jugado(None, ["arriba"])
        else:
            g.cuadro_jugado(None, ["abajo"])
            self.assertEqual(g.mem[0xC032], 5)
            while g.mem[0xC039] and not g.muerto:
                g.cuadro_jugado()
        return g.muerto

    def test_la_dinamita_no_mata_en_el_aire(self):
        self.assertTrue(self._bomba(False))
        self.assertFalse(self._bomba(True))

    def test_la_pared_a_base_de_rayo(self):
        """Se rompe, y no da puntos."""
        g = en_sala(1, 0, None)
        p = g.mem[0xC29B] >> 2
        g.sigue(g.busca(lambda k, y: k == p - 2 and y == 0x50))
        n = 0
        while g.mem[0xC282] & 3 != 3:
            g.cuadro_jugado(None, ["espacio"])
            n += 1
            self.assertLess(n, 800)
        self.assertEqual((g.puntos, n // 10), (0, 35))

    def test_tocar_un_bicho_lo_quita(self):
        """Cuesta una vida, pero el bicho ya no vuelve, y no da puntos."""
        g = en_sala(3, 2, None)
        while not g.muerto:
            g.cuadro_jugado(None, ["der"] + (["arriba"] if g.y > 0x46 else []))
        while g.muerto:
            g.un_cuadro()
        self.assertEqual((g.mem[0xC282 + 2] & 8, g.puntos, g.sala, g.bichos()), (8, 0, 2, []))

    def test_del_20_al_13(self):
        g = en_sala(20, 15, None, x=0xA2)
        while g.jugando:
            g.juega_sala()
        while g.nivel == 19:
            g.un_cuadro()
        self.assertEqual((g.nivel + 1, g.mem[0xC035]), (13, 0xFF))
        g.cuadros(20)
        self.assertEqual(bytes(g.vdp.vram[0x1AAC:0x1AAE]), F.rle(0x083F)[0])

    def test_opcion_5_al_azar(self):
        """Empieza en el 17 y el siguiente sale del contador de cuadros: (contador + 16) entre 20."""
        g = Partida(5)
        self.assertEqual(g.nivel, 16)
        g.cuadros(100)
        v = set()
        for c in range(0, 256, 7):
            g.mem[0xC03D] = c
            g.iff = False
            g.pc = 0x0102
            while g.pc != 0x0131:
                g.paso()
            self.assertEqual(g.nivel, (c + 16 & 255) % 20)
            v.add(g.nivel)
        self.assertGreater(len(v), 15)

    def test_vida_cada_20000(self):
        g = en_sala(1, 0, None)
        for pts, gana in ((9950, 0), (19950, 1), (29950, 0), (39950, 1), (999950, 1)):
            m = g.mem
            m[0xC150:0xC153] = bytes.fromhex("%06d" % pts)[::-1]
            m[0xC031], m[0xC153] = 2, 0
            g.de = 0x0050
            C.llama(g, 0x07A4)
            self.assertEqual((pts, m[0xC031] - 2), (pts, gana))
        self.assertEqual(m[0xC153], 0xFF)

    def test_la_pared_se_queda_quieta_al_reaparecer(self):
        """La que se cierra solo se mueve si se entra jugando: quien empieza parado en la sala con el paso a cero la para."""
        g = en_sala(14, 5, None, x=0x76)
        self.assertEqual(g.mem[0xC2BC], 0)

    def test_morir_en_la_pared_que_se_cierra_la_deja_abierta(self):
        g = en_sala(14, 5, None, x=0x76)
        for _ in range(60):
            g.cuadro_jugado(None, g.hacia(19, 0x1A))
        g.mem[0xC2BC], g.mem[0xC2BB] = 0xFF, 0                         # como si hubiera llegado andando
        while not g.muerto:
            g.cuadro_jugado(None, g.hacia(19, 0x46))
        while not g.jugando:
            g.cuadro_jugado(None, ["arriba"] if g.listo else [])
        self.assertEqual((g.sala, g.mem[0xC2BC], g.mem[0xC298]), (5, 0, 0x0F))
        for _ in range(130):                                           # dos vueltas largas
            g.cuadro_jugado(None, g.hacia(19, 0x46))
        self.assertEqual((g.sala, g.mem[0xC298], g.muerto), (5, 0x0F, False))

    def test_pausa_sola(self):
        """Quince vueltas del contador de 16 bits sin tocar nada."""
        g = en_sala(1, 0, None)
        g.pulsa()
        g.cuadros(4)
        g.mem[0xC03D] = g.mem[0xC03E] = 0xFF
        g.mem[0xC04E] = 0x0E
        g.cuadros(3)
        self.assertEqual((g.mem[0xC04D], g.vdp.regs[1] & 0x40), (0xFF, 0))
        g.pulsa("arriba")
        g.cuadros(4)
        self.assertEqual(g.mem[0xC04D], 0)

    def test_pausa_con_esc_y_abandono_con_stop(self):
        g = en_sala(1, 0, None)
        g.pulsa("esc")
        g.cuadros(3)
        self.assertEqual(g.mem[0xC04D], 0xFF)
        g.pulsa()
        g.cuadros(3)
        g.pulsa("esc")
        g.cuadros(3)
        self.assertEqual(g.mem[0xC04D], 0)
        g.pulsa()
        g.cuadros(3)
        g.pulsa("stop")
        g.cuadros(3)
        self.assertEqual(g.mem[0xC001], 0xFF)

    def test_el_tentaculo_espera(self):
        g = en_sala(17, 11, None)
        for _ in range(60):
            g.cuadro_jugado(None, g.hacia(9, 0x40))
        x = g.mem[0xC1A4]
        for _ in range(60):
            g.cuadro_jugado(None, g.hacia(6, 0x40))
        for _ in range(60):
            g.cuadro_jugado(None, g.hacia(10, 0x40))
        self.assertEqual(x, 0x33)
        self.assertNotEqual(g.mem[0xC1A4], x)


class Sonidos(unittest.TestCase):
    def test_los_ocho_suenan(self):
        import psg_sintesis as ps
        import sonidos as S
        g = S.prepara()
        for n in S.SONIDOS:
            self.assertFalse(ps.sonido_mudo(S.captura(n, g)), n)


if __name__ == "__main__":
    unittest.main()
