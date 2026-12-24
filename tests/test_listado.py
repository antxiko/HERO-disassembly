"""El listado y los formatos, sin ejecutar el juego y sin numpy ni PIL: lo corre cualquier python3."""
import hashlib
import json
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "hero.rom"), "rb") as _f:
    VOLCADO = _f.read()
ASM = lee("src", "hero.asm")
NOTAS = lee("src", "hero.notes")


def w(a):
    return VOLCADO[a] | VOLCADO[a + 1] << 8


def instrucciones():
    """[(direccion, texto, comentario)] de lo que el listado da como programa."""
    out = []
    for ln in ASM.splitlines():
        m = re.match(r"^\t([^;]*?)\s*;([0-9a-f]{4})\b(.*)$", ln)
        if m and not m.group(1).startswith("def"):
            out.append((int(m.group(2), 16), m.group(1), m.group(3).strip(" ;")))
    return out


INS = instrucciones()
TXT = {a: t for a, t, _ in INS}


class Rom(unittest.TestCase):
    def test_volcado(self):
        self.assertEqual(hashlib.sha256(VOLCADO).hexdigest(),
                         "3ccbe823d9518f72212e1fd0d840935309a8f1bf3c528b2707e9bd83308f27cf")

    def test_las_dos_mitades_son_iguales(self):
        self.assertEqual(len(VOLCADO), 0x8000)
        self.assertEqual(VOLCADO[:0x4000], VOLCADO[0x4000:])

    def test_cabecera(self):
        self.assertEqual(VOLCADO[:4], b"AB\x41\x00")
        self.assertEqual(TXT[0x41], "ld sp,0e000h")
        self.assertEqual(TXT[0x38], "jp interrupcion")

    def test_ningun_salto_a_la_segunda_mitad(self):
        for a, t, _ in INS:
            m = re.match(r"(?:call|jp|jr|djnz)\b.*\b0([4-7][0-9a-f]{3})h$", t)
            self.assertIsNone(m, "%04X %s" % (a, t))


class Listado(unittest.TestCase):
    def test_los_bytes_de_datos_del_listado_son_los_de_la_rom(self):
        n = 0
        for ln in ASM.splitlines():
            m = re.match(r"^\tdef([bw]) ([^;\t]*)\s*; ([0-9a-f]{4})", ln)
            if not m:
                continue
            a = int(m.group(3), 16)
            for v in re.findall(r"0([0-9a-f]+)h", m.group(2)):
                if m.group(1) == "b":
                    self.assertEqual(VOLCADO[a], int(v, 16), hex(a))
                    a, n = a + 1, n + 1
                else:
                    self.assertEqual(w(a), int(v, 16), hex(a))
                    a, n = a + 2, n + 2
        traza = json.loads(lee("work", "hero.trace.json"))
        self.assertEqual(n, 0x4000 - traza["report"]["code_bytes"])

    def test_mitad_comentada(self):
        con = sum(1 for _, _, c in INS if c)
        self.assertGreaterEqual(100 * con / len(INS), 50)

    def test_rutinas_con_nombre(self):
        self.assertEqual([t for _, t, _ in INS if re.match(r"call .*L_[0-9A-F]{4}", t)], [])

    def test_datos_con_nombre(self):
        self.assertNotIn("DATOS sin identificar", ASM)

    def test_nada_de_otros_juegos(self):
        malas = re.compile(r"butamaru|eggerland|beamrider|platillo|torpedo|huevo|pollito|\bconsola\b|\bHAL\b", re.I)
        for carpeta in ("src", "tools", "tests"):
            for f in sorted(os.listdir(os.path.join(RAIZ, carpeta))):
                if f.endswith((".py", ".notes", ".asm", ".entries")) and f not in ("test_listado.py", "test_web.py"):
                    m = malas.search(lee(carpeta, f))
                    self.assertIsNone(m, "%s: %s" % (f, m and m.group()))


class Hallazgos(unittest.TestCase):
    def test_ninguna_llamada_a_la_bios(self):
        """Todo destino de salto cae en codigo que da el listado: no queda ninguna direccion de la BIOS."""
        dirs = set(TXT)
        etiquetas = {}
        ult = None
        for ln in ASM.splitlines():
            m = re.match(r"^(\w+):", ln)
            if m:
                ult = (ult or []) + [m.group(1)]
            m = re.match(r"^\t[^;]*;([0-9a-f]{4})\b", ln)
            if m and ult:
                for e in ult:
                    etiquetas[e] = int(m.group(1), 16)
                ult = None
        for a, t, _ in INS:
            m = re.match(r"(?:call|jp|jr|djnz)\s+(?:n?[zc],|p[oe],|p,|m,)?(\w+)$", t)
            if m and not m.group(1).startswith("("):
                e = m.group(1)
                d = etiquetas.get(e, int(e.strip("h"), 16) if re.match(r"0[0-9a-f]+h$", e) else None)
                self.assertIn(d, dirs, "%04X %s" % (a, t))

    def test_niveles(self):
        self.assertEqual([u + 1 for u in F.ULTIMA], [2, 4, 6, 8, 8, 10, 12, 14] + [16] * 12)
        self.assertEqual(sum(u + 1 for u in F.ULTIMA), 256)
        self.assertEqual(F.PRIMERA, [sum(u + 1 for u in F.ULTIMA[:k]) for k in range(20)])

    def test_puntos_del_recuento(self):
        v = [(b & 15) * 100 + (b >> 4) * 10 for b in VOLCADO[0x11C1:0x11D5]]
        self.assertEqual(v, [10, 20, 40, 60, 80, 100, 120, 150, 180, 210, 240, 270] + [300] * 8)

    def test_tras_el_20_vuelve_al_13(self):
        self.assertEqual([TXT[a] for a in (0x011A, 0x011B, 0x011F, 0x0121, 0x0124)],
                         ["inc a", "cp 014h", "ld a,0ffh", "ld (0c035h),a", "ld a,00ch"])

    def test_que_hay_en_cada_nivel(self):
        n = dict.fromkeys(F.TIPOS + ["quema", "se_cierra", "se_rompe"], 0)
        antes = {}
        for nivel, k in F.salas():
            s = F.Sala(nivel, k)
            for o in s.objetos():
                n[F.TIPOS[o[0]]] += 1
                antes.setdefault(F.TIPOS[o[0]], nivel + 1)
            for c, v in (("quema", s.arde), ("se_cierra", s.muros), ("se_rompe", 4 <= s.pared < 0x24)):
                n[c] += v
                if v:
                    antes.setdefault(c, nivel + 1)
        self.assertEqual(n, dict(aranya=118, murcielago=84, polilla=134, serpiente=34, lampara=149, puntos=0, balsa=13,
                                 tentaculo=6, quema=186, se_cierra=8, se_rompe=112))
        self.assertEqual(antes, dict(aranya=1, murcielago=2, polilla=3, serpiente=4, lampara=3, balsa=9, tentaculo=17,
                                     quema=5, se_cierra=14, se_rompe=1))

    def test_todos_los_niveles_tienen_camino(self):
        """Y en tres de ellos, el 11, el 13 y el 18, hay que volver a subir a una sala ya pasada."""
        suben = []
        for nivel in range(20):
            r = F.ruta(nivel)
            self.assertIsNotNone(r, nivel + 1)
            if any(b[0] < a[0] for a, b in zip(r, r[1:])):
                suben.append(nivel + 1)
        self.assertEqual(suben, [11, 13, 18])

    def test_las_motas_salen_del_programa(self):
        self.assertEqual(TXT[0x14A8], "ld hl,01000h")
        self.assertIn(0x1007, TXT)

    def test_un_dibujo_mal_cerrado(self):
        """El cuarto paso andando a la derecha da 30 bytes y no 32, y deja un cero sin leer."""
        b, fin = F.rle(0x34BF)
        self.assertEqual((len(b), fin, VOLCADO[0x34D8]), (30, 0x34D8, 0))
        for p in (0x34EE, 0x348D, 0x34A7, 0x34D9):
            self.assertEqual(len(F.rle(p)[0]), 32)

    def test_textos(self):
        letra = {0x24 + k: chr(65 + k) for k in range(26)}
        letra.update({0x3E: " ", 0x3F: ".", 0x40: "(T", 0x41: "M)", 0x42: "1", 0x43: "9", 0x44: "8", 0x45: "4", 0x1D: "", 0x1E: "",
                      0x1F: "A", 0x20: "CTI", 0x21: "VISI", 0x22: "ON"})
        v = ["".join(letra[c] for c in VOLCADO[w(0x238C + 2 * k):][:32]).split() for k in range(3)]
        self.assertEqual([" ".join(x) for x in v],
                         ["H.E.R.O.(TM)", "DESIGNED BY JOHN VAN RYZIN", "ADAPTED BY THE SOFTWORKS"])


if __name__ == "__main__":
    unittest.main()
