"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "queensgolf.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "queensgolf.asm"), lee("src", "queensgolf.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "1f72e0cd58afe22075a129ac854bbdce0704b0c8")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x4000)
        for k, a, b in json.loads(lee("work", "queensgolf.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x8000:b - 0x8000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x8000:b - 0x8000]), hex(a))
            dueno[a - 0x8000:b - 0x8000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_el_campo(self):
        """18 hoyos de 40 piezas, 78 piezas y par 72."""
        h, par = ROM[0x19CD:0x1C9D], ROM[0x1D29:0x1D3B]
        self.assertEqual((len(h), max(h) < 78, len(par), sum(par), (0x19CD - 0x14ED) // 16), (720, True, 18, 72, 78))

    def test_el_motor_de_manes(self):
        """La rutina que escribe en el chip de sonido, igual que la de Manes."""
        self.assertEqual(ROM[0x2F38:0x2F50].hex(), "f5e5d5c5cd9300c1d1e1f1e5c54f06002130e4097" + "3c1e1c9")

    def test_la_segunda_vista_sin_hacer(self):
        self.assertEqual(ROM[0x1CC1:0x1CE1], bytes(32))


if __name__ == "__main__":
    unittest.main()
