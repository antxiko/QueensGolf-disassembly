#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Los hoyos se dibujan con las tablas de la ROM; la vuelta de 18 hoyos
la juega el piloto de partida.py, seguida y solo con las teclas.
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))




def portada():
    m = Maquina()
    m.cuadros(120)
    c = Cinta(m, 4)
    while m.hasta(0xBC35, tope=1) is None:
        c()
    for _ in range(60):
        m.cuadros(1)
        c()
    png(m, "portada")
    gif(c.t, "portada", pausa=1500)


def hoyo(v, n, e=3):
    """El plano de un hoyo: 8 por 5 piezas de 4 por 4 caracteres, con la bandera en su sitio."""
    im = Image.new("RGB", (256, 160))
    px = im.load()
    for q in range(40):
        p = ROM[0x19CD + 40 * (n - 1) + q]
        for k in range(16):
            t = ROM[0x14ED + 16 * p + k]
            x0, y0 = 8 * (4 * (q % 8) + k % 4), 8 * (4 * (q // 8) + k // 4)
            for r in range(8):
                a, b = v[8 * t + r], v[0x2000 + 8 * t + r]
                for z in range(8):
                    px[x0 + z, y0 + r] = tuple(vdp.PALETA[(b >> 4 if a >> (7 - z) & 1 else b & 15) or 1])
    return im.resize((256 * e, 160 * e), Image.NEAREST)


def vuelta():
    """Los 18, seguidos: un GIF y un plano con los golpes de cada uno, y la tarjeta."""
    p = J.Partida()
    m = p.m
    v = bytes(m.vram)
    hechos = []
    while True:
        n = p.b(0xD012)
        c, tra, ini = Cinta(m, 3), [[p.bola()]], m.cuadro

        def ve():
            c()
            if p.bola() != tra[-1][-1]:
                tra[-1].append(p.bola())
        p.ve = ve
        palos = []
        while True:
            r = p.golpe()
            palos.append((J.PALOS[r[0][0]],) + r[0][1:])
            if p.fin:
                break
            tra.append([p.bola()])
            p.hasta(J.PALO, J.FLECHA)
        g = p.b(0xD004)
        for _ in range(90):
            m.cuadros(1)
            c()
        p.ve = None
        hechos.append(g)
        print("hoyo", n, "par", ROM[0x1D29 + n - 1], "golpes", g, palos, "%.0f s" % ((m.cuadro - ini) / 60), "viento", p.b(0xD016), p.b(0xD018), flush=True)
        gif(c.t, "hoyo_%02d" % n)
        im = hoyo(v, n)
        d = ImageDraw.Draw(im)
        for k, t in enumerate(tra):
            r = [(3 * x / 32, 3 * y / 32) for x, y in t]
            if len(r) > 1:
                d.line(r, fill=(0, 0, 0), width=7)
                d.line(r, fill=((255, 255, 255), (255, 230, 60), (255, 150, 90), (120, 230, 255))[k % 4], width=3)
            d.ellipse((r[0][0] - 6, r[0][1] - 6, r[0][0] + 6, r[0][1] + 6), fill=(255, 255, 255), outline=(0, 0, 0))
        x, y = 3 * ROM[0x1C9D + 2 * (n - 1)], 3 * ROM[0x1C9E + 2 * (n - 1)]
        d.line((x, y, x, y - 30), fill=(0, 0, 0), width=3)
        d.polygon((x, y - 30, x + 20, y - 23, x, y - 15), fill=(230, 40, 40), outline=(0, 0, 0))
        im.save(os.path.join(CAR, "golpes_%02d.png" % n), optimize=True)
        im.resize((384, 240), Image.LANCZOS).save(os.path.join(CAR, "golpes_%02d_peq.png" % n), optimize=True)
        p.fin = None
        p.hasta(0xBC35)
        m.cuadros(40)
        if n in (9, 18):
            png(m, "tarjeta_%d" % n)
        p.boton()
        if n == 18:
            break
        p.hasta(J.PALO)
    m.cuadros(300)
    png(m, "total")
    print("total", sum(hechos), hechos, flush=True)


def total():
    """La misma vuelta, con los golpes ya sabidos (tools/vuelta.json), para la tarjeta final."""
    import json
    with open(os.path.join(AQUI, "vuelta.json")) as f:
        g = json.load(f)
    p = J.Partida()
    m, hechos = p.m, []
    for n, golpes in enumerate(g, 1):
        for k, q in enumerate(golpes):
            p.prepara(*q)
            if p.fin:
                break
            p.hasta(J.PALO, J.FLECHA)
        hechos.append(p.b(0xD004))
        m.cuadros(90)
        p.fin = None
        p.hasta(0xBC35)
        m.cuadros(40)
        p.boton()
        if n < 18:
            p.hasta(J.PALO)
    m.cuadros(300)
    png(m, "total")
    print("total", sum(hechos), hechos, flush=True)


def cinta():
    """La tecla L en el menu: pide una cinta con otro recorrido."""
    m = Maquina()
    for a in (0xBC35, 0xB580):
        m.hasta(a, tope=3000)
        m.cuadros(30)
        if a == 0xBC35:
            m.pulsa("espacio")
            m.cuadros(6)
            m.pulsa()
    m.pulsa("l")
    m.hasta(0xB5D4, tope=900)
    m.pulsa()
    m.cuadros(20)
    png(m, "cinta")


def figuras():
    """Las diez posturas de la golfista, cada una con sus cinco sprites donde van."""
    p = J.Partida()
    m = p.m
    p.boton()
    p.hasta(J.FLECHA)
    p.boton()
    w = Image.new("RGB", (9 * 76 + 8, 124), (70, 70, 70))
    vistas = {}
    for _ in range(4000):
        p.hasta(J.GOLPE)
        k = p.b(0xD034)
        if k not in vistas:
            m.cuadros(1)
            vistas[k] = imagen(m.indices()).crop((112, 160, 148, 192)).convert("RGB").resize((72, 64), Image.NEAREST)
        if len(vistas) == 7:
            break
    for i, k in enumerate(sorted(vistas)):
        w.paste(vistas[k], (8 + 76 * i, 8))
    w = w.crop((0, 0, 8 + 76 * len(vistas), 80))
    w.save(os.path.join(CAR, "figuras.png"))


TOCA = {"portada": (0xAF5D, 0xAF8D, 0xAFC2), "otro_hoyo": (0xB075, 0xB090, 0xB0AB), "bajo_par": (0xB0C6, 0xB0DA, 0xB109), "par": (0xB143, 0xB152, 0xB161), "sobre_par": (0xB170, 0xB177, 0xB17E),
        "golpe": (0xAFE9,), "vuela": (0xAFF3,), "elige": (0xB041,), "rocas": (0xB04B,), "agua": (0xB055,), "arena": (0xB061,), "arbol": (0xB06B,), "entra": (0xB0FB,), "palo": (0xB11E,), "rueda": (0xB132,)}


def sonidos():
    """Cada uno por su tabla, con la rutina del juego; despues la maquina se queda en un bucle y solo corre la interrupcion."""
    p = J.Partida()
    m = p.m
    m.mem[0xD800], m.mem[0xD801] = 0x18, 0xFE
    e = m.guarda()
    for n, a in TOCA.items():
        m.recupera(e)
        m.mem[0xE408] = 0
        for r in (8, 9, 10):
            m.psg[r] = 0
        m.z.sp = 0xF300
        m.mem[0xF300], m.mem[0xF301] = 0x00, 0xD8
        if len(a) == 3:
            m.z.h, m.z.l, m.z.d, m.z.e, m.z.b, m.z.c = a[0] >> 8, a[0] & 255, a[1] >> 8, a[1] & 255, a[2] >> 8, a[2] & 255
            m.z.pc = 0xBF57
        else:
            m.z.d, m.z.e = a[0] >> 8, a[0] & 255
            m.z.pc = 0xBF80

        def corre():
            for k in range(60 * 25):
                m.cuadros(1)
                if k > 3 and not m.mem[0xE408]:
                    break
        graba(m, n, corre)


if __name__ == "__main__":
    for d in (CAR, SON):
        os.makedirs(d, exist_ok=True)
    for q in sys.argv[3:] or ["portada", "vuelta", "cinta", "figuras", "sonidos"]:
        globals()[q]()
