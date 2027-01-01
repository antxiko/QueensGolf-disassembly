#!/usr/bin/env python3
"""Un piloto para los 18 hoyos. En cada golpe ensaya palos, direcciones y fuerzas en copias de la maquina y se queda con lo que deja la bola mas
cerca. Lo que hace de verdad lo hace con las teclas: elegir el palo, girar la flecha y apretar cuando el palo esta donde toca."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import Maquina  # noqa: E402

PALO, FLECHA, GOLPE, TURNO, TARJETA, TOTAL = 0x8A69, 0x9D53, 0xA77C, 0x8022, 0xB9A6, 0xBB3A
PALOS = ("W1", "W3", "I1", "I3", "I5", "I7", "I9", "PW", "SW", "PT")


class Partida:
    def __init__(self, hoyo=1, m=None):
        """hoyo: si no es el primero, se escribe su numero en la memoria."""
        m = self.m = m or Maquina()
        self.ve, self.fin = None, None
        for a in (0xBC35, 0xB580, 0xBC35):                                  # uno solo, y el espacio
            self.hasta(a)
            m.cuadros(30)
            self.boton()
        if hoyo > 1:
            m.hasta(0xB291, tope=3000)
            m.mem[0xD012] = hoyo - 1
        self.hasta(PALO)

    def b(self, a):
        return self.m.mem[a]

    def hasta(self, *a, tope=9000):
        for _ in range(tope):
            r = self.m.hasta(*a, tope=1)
            if self.ve:
                self.ve()
            if r is not None:
                return r
        raise AssertionError("no llega a %s: %04X" % ([hex(z) for z in a], self.m.z.pc))

    def boton(self):
        self.m.pulsa("espacio")
        for _ in range(4):
            self.m.cuadros(1)
            if self.ve:
                self.ve()
        self.m.pulsa()

    def bola(self):
        return self.m.w(0xD044), self.m.w(0xD046)

    def bandera(self):
        """El agujero: lo que cabe en 89E8."""
        return 32 * self.b(0xD019) + 14, 32 * self.b(0xD01A) + 14

    def lejos(self):
        (x, y), (a, c) = self.bola(), self.bandera()
        return math.hypot(x - a, y - c)

    def prepara(self, palo, flecha, fuerza, efecto=0):
        """Un golpe entero, con las teclas, desde que se elige el palo. Devuelve cuando se para la bola."""
        m = self.m
        green = self.b(0xD04D) == 3
        if not green or self.b(0xD025) != 9:
            n = (palo - self.b(0xD025)) % 10
            t, n = ("derecha", n) if n <= 5 else ("izquierda", 10 - n)
            for _ in range(n):
                a = self.b(0xD025)
                m.pulsa(t)
                while self.b(0xD025) == a:
                    self.hasta(PALO, 0x8A97)
                m.pulsa()
                self.hasta(PALO)
            self.boton()
        self.hasta(FLECHA)
        m.pulsa()
        n = (flecha - self.b(0xD02A)) % 64
        t, n = ("derecha", n) if n <= 32 else ("izquierda", 64 - n)
        if green and n % 2:                                                 # en el green va de dos en dos
            n += 1
        for _ in range(0 if not n else 200):
            if (self.b(0xD02A) - flecha) % 64 in ((0, 1, 63) if green else (0,)):
                break
            m.pulsa(t)
            self.hasta(FLECHA)
        m.pulsa()
        self.hasta(FLECHA)
        self.boton()
        self.hasta(GOLPE)
        for _ in range(4000):                                               # que suba hasta donde toca
            if self.b(0xD034) == fuerza:
                break
            self.hasta(GOLPE)
        self.boton()
        if efecto:
            m.pulsa("derecha" if efecto < 0 else "izquierda")
        r = self.hasta(TURNO, TARJETA, tope=6000)
        m.pulsa()
        if r == TARJETA:
            self.fin = "hoyo"
        return r

    def vale(self):
        """Cuanto falta, con castigo si ha salido mal."""
        if self.b(0xD04E) or self.fin == "hoyo":
            return -1000
        v = self.v0 if self.b(0xD042) else self.lejos()                      # fuera de limites: se repite desde el mismo sitio
        return v + 1200 * (self.b(0xD004) - self.g0)

    def golpe(self, dice=None):
        m, ve = self.m, self.ve
        self.ve, e0, self.g0, self.v0 = None, m.guarda(), self.b(0xD004), self.lejos()
        (x, y), (a, c) = self.bola(), self.bandera()
        ang = math.atan2(y - c, a - x) / (2 * math.pi) * 64                 # de la derecha, al reves que el reloj
        base = round(ang) % 64 + 1
        green = self.b(0xD005) == 3 or self.b(0xD04D) == 3
        mejor, visto = None, {}

        def prueba(p, f, z, w=0):
            k = p, f, z, w
            if k not in visto:
                m.recupera(e0)
                self.fin = None
                try:
                    self.prepara(p, (f - 1) % 64 + 1, z, w)
                    visto[k] = self.vale()
                except AssertionError:
                    visto[k] = 99999
            return visto[k]
        zs = range(3, 8) if green else range(4, 10)
        ps = (9,) if green else range(0, 9)
        for p in ps:
            for z in zs:
                prueba(p, base, z)
        if not green and min(visto.values()) > self.v0 / 3:                 # por derecho no se va bien: a todos los lados
            for p in (0, 1, 2, 4, 6, 7):
                for df in range(-20, 21, 3):
                    for z in (6, 9):
                        prueba(p, base + df, z)
        if green and min(visto.values()) > -1000:
            for df in range(-32, 32, 4 if self.v0 < 400 else 8):
                for z in zs:
                    prueba(9, base + df, z)
        for vuelta in range(3):
            buenos = sorted(visto, key=visto.get)[:6]
            if visto[buenos[0]] < 0:
                break
            for p, f, z, w in buenos:
                for df in (-4, -2, -1, 1, 2, 4):
                    prueba(p, f + df, z, w)
                for dz in (-1, 1):
                    if z + dz in zs:
                        prueba(p, f, z + dz, w)
                if vuelta and not green:
                    for w2 in (-1, 1):
                        prueba(p, f, z, w2)
        mejor = min(visto, key=visto.get)
        m.recupera(e0)
        self.ve, self.fin = ve, None
        p, f, z, w = mejor
        if dice:
            dice("golpe %d: %s, direccion %d, fuerza %d, efecto %d; quedara a %d (%d ensayos)" % (self.g0, PALOS[p], (f - 1) % 64 + 1, z, w, visto[mejor], len(visto)))
        self.prepara(p, (f - 1) % 64 + 1, z, w)
        return mejor, visto[mejor]
