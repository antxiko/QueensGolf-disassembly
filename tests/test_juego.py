"""El cartucho ejecutado. Hace falta la BIOS de un MSX1 japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_la_tecla_L_pide_una_cinta(self):
        m = J.Maquina()
        m.hasta(0xBC35, tope=3000)
        m.cuadros(30)
        m.pulsa("espacio")
        m.cuadros(6)
        m.pulsa()
        m.hasta(0xB580, tope=3000)
        m.pulsa("l")
        self.assertEqual(m.hasta(0xB5D4, tope=900), 0xB5D4)

    def test_el_primer_hoyo_con_las_teclas(self):
        p = J.Partida()
        for _ in range(6):
            p.golpe()
            if p.fin:
                break
            p.hasta(J.PALO, J.FLECHA)
        self.assertEqual(p.fin, "hoyo")
        self.assertLessEqual(p.b(0xD004), 4)

    def test_ocho_vientos(self):
        """La fuerza del viento sale de la direccion: se leen de R con la misma distancia."""
        vistos = {}
        for espera in range(0, 24, 3):
            m = J.Maquina()
            for a in (0xBC35, 0xB580, 0xBC35):
                m.hasta(a, tope=3000)
                m.cuadros(30 + espera)
                m.pulsa("espacio")
                m.cuadros(4)
                m.pulsa()
            m.hasta(J.PALO, tope=6000)
            vistos.setdefault(m.mem[0xD016], set()).add(m.mem[0xD018])
        self.assertTrue(all(f == {(d - 2) % 8} for d, f in vistos.items()), vistos)


if __name__ == "__main__":
    unittest.main()
