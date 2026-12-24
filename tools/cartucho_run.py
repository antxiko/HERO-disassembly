#!/usr/bin/env python3
"""H.E.R.O. ejecutado entero en un Z80 escrito en Python (tools/z80run.py), con los ciclos de tools/ciclos.py.

No hace falta ninguna BIOS: el cartucho ocupa 0x0000-0x7FFF y trae sus vectores. Lo unico que se le da hecho es lo que
la BIOS deja puesto antes de llamar a INIT (0x0041): los registros del VDP con los valores de SCREEN 1 (el juego los
pone luego todos, 0x007A) y la pila en 0xF380.

Un cuadro: 262 lineas de 228 ciclos (59.736, 60 Hz). El aviso del VDP se queda puesto hasta que el programa lee su
estado, como en el de verdad, y mientras sigue puesto vuelve a interrumpir.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from z80run import Z80  # noqa: E402
from ciclos import ciclos  # noqa: E402

CICLOS_CUADRO = 228 * 262
TECLA = {"espacio": (8, 0), "izq": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "der": (8, 7), "esc": (7, 2),
         "stop": (7, 4), "return": (7, 7)}
TECLA.update({str(n): (0, n) for n in range(8)})
MANDO = {"arriba": 0, "abajo": 1, "izq": 2, "der": 3, "boton1": 4, "boton2": 5}


class Cartucho(Z80):
    def __init__(self, en_ram=False, ram=0x00):
        super().__init__()
        with open(os.path.join(RAIZ, "hero.rom"), "rb") as f:
            self.carga(f.read(), 0)
        self.en_ram = en_ram                                           # como una copia cargada en RAM: se puede pisar
        self.mem[0xC000:0x10000] = bytes([ram]) * 0x4000               # la RAM al encender
        self.vdp.regs[:] = bytes([0x00, 0xE0, 0x06, 0x80, 0x00, 0x36, 0x07, 0x04])
        self.iff = False
        self.aviso = False                                             # el bit 7 del estado del VDP
        self.ciclos = self.cuadro = 0
        self.ejecutado = set()
        self.psg_escr = []                                             # lo escrito en el PSG en este cuadro
        self.escrito_en_rom = 0
        self.puertos = [0xFF, 0xFF]                                    # los dos mandos
        self._r15 = 0
        maq = self.maq
        escribe, lee = maq.escribe, maq.lee

        def sale(p, v):
            p &= 0xFF
            if p == 0xA1:
                if maq.psg_reg == 15:
                    self._r15 = v
                elif maq.psg_reg < 14:
                    self.psg_escr.append((maq.psg_reg, v))
            escribe(p, v)

        def entra(p):
            p &= 0xFF
            if p == 0x99:
                self.vdp.medio = None
                v, self.aviso = (0x80 if self.aviso else 0), False
                return v
            if p == 0xA2 and maq.psg_reg == 14:
                return self.puertos[self._r15 >> 6 & 1]
            return lee(p)
        maq.escribe, maq.lee = sale, entra
        self.sp = 0xF380
        self.pc = 0x0041

    def _escribir(self, d, v):
        d &= 0xFFFF
        if d >= 0xC000:
            self.mem[d] = v & 0xFF
        elif d < 0x8000:
            self.escrito_en_rom += 1
            if self.en_ram:
                self.mem[d] = v & 0xFF

    def paso(self):
        pc = self.pc
        op = self.mem[pc]
        self.ejecutado.add(pc)
        bc = self.bc
        self._una()
        if op == 0xF3:
            self.iff = False
        elif op == 0xFB:
            self.iff = True
        elif op == 0xED:                                               # cada vuelta de ldir son otros dos M1
            q = self.mem[(pc + 1) & 0xFFFF]
            if q in (0xB0, 0xB8):
                self.refresco = (self.refresco + 2 * ((bc - 1) & 0xFFFF)) & 0x7F
        self.ciclos += ciclos(self.mem, pc, self.pc, bc, self.bc)
        if self.aviso and self.iff and op != 0xFB and self.vdp.regs[1] & 0x20:
            self.iff = False
            self.refresco = (self.refresco + 1) & 0x7F
            self._push(self.pc)
            self.pc = 0x0038
            self.ciclos += 14

    def un_cuadro(self):
        self.psg_escr = []
        while self.ciclos < CICLOS_CUADRO:
            self.paso()
        self.ciclos -= CICLOS_CUADRO
        self.cuadro += 1
        self.aviso = True

    def cuadros(self, n, cada=None):
        for _ in range(n):
            self.un_cuadro()
            if cada:
                cada(self)

    def hasta(self, pc, que=None, tope=400000):
        """Sigue hasta que toque ejecutar pc (y se cumpla que)."""
        while self.pc != pc or (que and not que(self)):
            self.paso()
            if self.ciclos >= CICLOS_CUADRO:
                self.ciclos -= CICLOS_CUADRO
                self.cuadro += 1
                self.aviso = True
            tope -= 1
            assert tope, "no se llega a 0x%04X" % pc

    def pulsa(self, *teclas):
        """Teclas del MSX."""
        self.maq.teclado[:] = bytes([0xFF]) * 12
        for t in teclas:
            f, b = TECLA[t]
            self.maq.teclado[f] &= ~(1 << b) & 0xFF

    def mando(self, puerto, *que):
        """El mando 1 o 2."""
        v = 0xFF
        for t in que:
            v &= ~(1 << MANDO[t]) & 0xFF
        self.puertos[puerto - 1] = v

    def foto(self, escala=1):
        import vdp
        return vdp.imagen(bytes(self.vdp.vram), bytes(self.vdp.regs), escala)


if __name__ == "__main__":
    g = Cartucho()
    g.cuadros(int(sys.argv[1]) if len(sys.argv) > 1 else 60)
    g.foto(2).save(sys.argv[2] if len(sys.argv) > 2 else "work/cuadro.png")
    print("cuadro", g.cuadro, "pc %04X" % g.pc, "sp %04X" % g.sp, "regs", bytes(g.vdp.regs).hex(" "))
