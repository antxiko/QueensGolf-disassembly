#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = "Queen's Golf"
EDITOR = 'ASCII'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/QueensGolf-disassembly'
SHA1 = '1f72e0cd58afe22075a129ac854bbdce0704b0c8'
TAM = 16384
CODIGO = 7961
DATOS = 8423
RUTINAS = 441
INSTRUCCIONES = 3718
COMENTARIOS = 1491


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': "<em>Queen's Golf</em> es un juego de ASCII de 1984 para MSX. Todos los derechos sobre el juego siguen siendo de sus "
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': "<em>Queen's Golf</em> is a 1984 ASCII game for the MSX. All rights in the game remain with their holders. This is "
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': "Queen's Golf - desensamblado comentado",
        'claim': 'Golf visto desde arriba, con viento, cuesta y efecto. Aqu&iacute; est&aacute;n <b>los 18 hoyos con una vuelta '
                 'entera dibujada encima</b>, c&oacute;mo vuela la bola y una tecla escondida que <b>carga otro campo de una '
                 'cinta</b>.',
        'ficha': ['<b>ASCII, 1984</b>', '<b>18 hoyos, par 72</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Volcado <b>1f72e0cd...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': "Queen's Golf - commented disassembly",
        'claim': 'Golf from above, with wind, slopes and spin. Here are <b>all 18 holes with a whole round drawn on top</b>, how '
                 'the ball flies, and a hidden key that <b>loads another course from tape</b>.',
        'ficha': ['<b>ASCII, 1984</b>', '<b>18 holes, par 72</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Dump <b>1f72e0cd...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'clubs, wind, sand and a hidden spin',
   'palos, viento, arena y un efecto escondido'),
  ('THE-HOLES.html',
   'LOS-HOYOS.html',
   'The holes',
   'Los hoyos',
   'all 18, with a round played on them',
   'los 18, con una vuelta jugada'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'fifteen, in MP3', 'quince, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', 'the L key and other courses', 'la tecla L y otros campos')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the physics of a ball',
   'la f&iacute;sica de una bola')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
