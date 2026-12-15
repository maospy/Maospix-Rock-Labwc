#!/usr/bin/env python3
"""Genera la fuente de consola de MAOSPIX-ROCK: maospix-rock16.psfu.gz

Herramienta de desarrollo (no va en la ISO; lo que va es la fuente ya generada).
Las fuentes de consola de Linux no traen los caracteres Braille (U+2800-U+28FF) con los que está
dibujado el logo (maospix-rock-tty.ansi). Esta fuente es la de siempre de la consola (default8x16:
la misma letra, tildes, ñ y bloques que ya se ven en el instalador) + los 256 Braille, dibujados
aquí como puntos de 3x3 píxeles en una rejilla de 4 px (2x4 puntos por celda de 8x16), y las
esquinas redondeadas ╭╮╰╯ de los recuadros de gum, que la consola no tenía.

Uso:  python3 generar-fuente-consola.py [BASE.psfu.gz] [SALIDA.psfu.gz]
      (por defecto /usr/share/kbd/consolefonts/default8x16.psfu.gz -> ../maospix-rock16.psfu.gz)
Con 512 caracteres la consola sigue teniendo 16 colores de letra (el fondo, 8).
"""
import gzip, os, sys

base = sys.argv[1] if len(sys.argv) > 1 else '/usr/share/kbd/consolefonts/default8x16.psfu.gz'
salida = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'maospix-rock16.psfu.gz')

d = gzip.open(base).read()
if d[:4] != b'\x72\xb5\x4a\x86':
    sys.exit('La fuente base debe ser PSF2')
_, cab, flags, n, tam, alto, ancho = (int.from_bytes(d[i:i + 4], 'little') for i in range(4, 32, 4))
if (n, tam, alto, ancho) != (256, 16, 16, 8) or not flags & 1:
    sys.exit(f'Se esperaba una fuente 8x16 de 256 caracteres con tabla Unicode (es {ancho}x{alto}, {n})')
glifos = [d[cab + i * tam: cab + (i + 1) * tam] for i in range(n)]

# Tabla Unicode: por glifo, caracteres UTF-8 (y secuencias tras 0xFE) hasta 0xFF
tabla, pos = [], cab + n * tam
for _ in range(n):
    fin = d.index(b'\xff', pos)
    tabla.append(d[pos:fin]); pos = fin + 1
mapeados = set()
for t in tabla:
    mapeados.update(t.split(b'\xfe')[0].decode('utf-8'))

# Esquinas redondeadas: mismos dibujos que las rectas ┌┐└┘
def glifo_de(c):
    return next(i for i, t in enumerate(tabla) if c in t.split(b'\xfe')[0].decode('utf-8'))
for redonda, recta in zip('╭╮╰╯', '┌┐└┘'):
    if redonda not in mapeados:
        i = glifo_de(recta)
        partes = tabla[i].split(b'\xfe', 1)
        partes[0] += redonda.encode()
        tabla[i] = b'\xfe'.join(partes)

# Braille: bit -> (columna, fila) del punto
PUNTOS = [(0, 0), (0, 1), (0, 2), (1, 0), (1, 1), (1, 2), (0, 3), (1, 3)]
for m in range(256):
    filas = [0] * 16
    for bit, (col, fila) in enumerate(PUNTOS):
        if m >> bit & 1:
            for y in range(fila * 4, fila * 4 + 3):
                filas[y] |= 0b11100000 >> (col * 4)
    glifos.append(bytes(filas))
    tabla.append(chr(0x2800 + m).encode())

cabecera = b'\x72\xb5\x4a\x86' + b''.join(v.to_bytes(4, 'little') for v in (0, 32, 1, 512, 16, 16, 8))
datos = cabecera + b''.join(glifos) + b''.join(t + b'\xff' for t in tabla)
with gzip.GzipFile(salida, 'wb', mtime=0) as f:      # mtime=0: el archivo sale igual cada vez
    f.write(datos)
print(f'{os.path.normpath(salida)}: 512 caracteres 8x16 (base {os.path.basename(base)} + Braille)', file=sys.stderr)
