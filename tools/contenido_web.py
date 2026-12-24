#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'H.E.R.O.'
EDITOR = 'Activision'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/HERO-disassembly'
SHA1 = 'ebb70722f75279911cce79e6bd78b8f514561b0f'
TAM = 16384
CODIGO = 9301
DATOS = 7083
RUTINAS = 580
INSTRUCCIONES = 4435
COMENTARIOS = 2275


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>H.E.R.O.</em> es un juego de Activision de 1984 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>H.E.R.O.</em> is a 1984 Activision game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'H.E.R.O. - desensamblado comentado',
        'claim': 'Una h&eacute;lice a la espalda, seis cartuchos de dinamita y un minero atrapado en el fondo. Aqu&iacute; '
                 'est&aacute;n los <b>20 niveles con su mapa entero</b>, 256 salas, todo lo que hay en ellas y tres niveles '
                 'jugados enteros. Y sus secretos: <b>tres niveles donde bajar no basta</b>, una dinamita que no mata si '
                 'est&aacute;s en el aire y un fondo dibujado con el propio programa.',
        'ficha': ['Activision - <b>(c) 1984</b>',
                  'dise&ntilde;o de <b>John Van Ryzin</b>',
                  'adaptado por <b>The Softworks</b>',
                  'en Jap&oacute;n, <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>ebb70722...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un Z80 escrito en Python, y las partidas est&aacute;n jugadas con las teclas.'},
 'en': {'titulo': 'H.E.R.O. - commented disassembly',
        'claim': 'A propeller on your back, six sticks of dynamite and a miner trapped at the bottom. Here are the <b>20 levels '
                 'with their whole maps</b>, 256 rooms, everything there is in them and three levels played from start to '
                 'finish. And its secrets: <b>three levels where going down is not enough</b>, dynamite that does not kill you '
                 'in mid-air and a background drawn with the program itself.',
        'ficha': ['Activision - <b>(c) 1984</b>',
                  'designed by <b>John Van Ryzin</b>',
                  'adapted by <b>The Softworks</b>',
                  'in Japan, <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>ebb70722...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on a Z80 written in Python, and the games are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the propeller, the laser, the dynamite and the points',
   'la h&eacute;lice, el l&aacute;ser, la dinamita y los puntos'),
  ('THE-LEVELS.html', 'LOS-NIVELES.html', 'The levels', 'Los niveles', 'the whole maps of all 20', 'los mapas enteros de los 20'),
  ('THE-MINE.html',
   'LA-MINA.html',
   'The mine',
   'La mina',
   'the creatures, the walls, the lamp, the raft and the tentacle',
   'los bichos, las paredes, la l&aacute;mpara, la balsa y el tent&aacute;culo'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the hero, the miner and the rest',
   'el h&eacute;roe, el minero y lo dem&aacute;s'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'the eight effects, in MP3', 'los ocho efectos, en MP3')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'going back up, the harmless dynamite and the million',
   'volver a subir, la dinamita inofensiva y el mill&oacute;n')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'a room in eight bytes, a cartridge without the BIOS and the memory',
   'una sala en ocho bytes, un cartucho sin BIOS y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_inicio.png'
