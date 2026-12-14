#!/usr/bin/env python3
# Retoques del fondo rock-brutal.png (4K):
#  1. el nombre "MAOSPIX-ROCK" en una sola línea y más pequeño;
#  2. la franja de la derecha fina y gris acero (#7d869f), para no competir con el botón rojo de apagar.
# Borra lo viejo copiando encima cuadrícula de puntos vacía (se repite cada 56 px).
# Se puede repetir sin problema. Uso (desde la raíz del repo):  python3 assets/fondos-labwc/retocar-fondo.py
from PIL import Image, ImageDraw, ImageFont

FONDO = "assets/fondos-labwc/rock-brutal.png"
LETRA = "assets/fuentes/chakra-petch/ChakraPetch-BoldItalic.ttf"
BLANCO, ROJO, GRANATE = (238, 242, 251), (255, 45, 85), (158, 27, 50)
PASO = 56            # separación de los puntos de la cuadrícula
TAMANO = 150         # antes ~300 px por línea, en dos líneas
SOMBRA = 10          # sombra dura, sin desenfoque

im = Image.open(FONDO).convert("RGBA")

# 1. Borrar el nombre grande (zona x 100–1750, y 1330–2090) con un trozo vacío de arriba,
#    alineado a la cuadrícula para que los puntos sigan en su sitio.
x0, y0, x1, y1 = 112, 1344, 1792, 2112          # múltiplos de 56
alto = y1 - y0
origen = (x0, 56 * 2)                            # zona vacía arriba a la izquierda
trozo = im.crop((origen[0], origen[1], origen[0] + (x1 - x0), origen[1] + alto))
im.paste(trozo, (x0, y0))

# 2. Nombre nuevo en una línea: "MAOSPIX-" blanco con sombra granate y "ROCK" rojo con sombra blanca
letra = ImageFont.truetype(LETRA, TAMANO)
d = ImageDraw.Draw(im)
x, base = 170, 1830                              # abajo a la izquierda, por encima del dock
partes = [("MAOSPIX-", BLANCO, GRANATE), ("ROCK", ROJO, BLANCO)]
for texto, color, sombra in partes:
    d.text((x + SOMBRA, base + SOMBRA), texto, font=letra, fill=sombra, anchor="ls")
    d.text((x, base), texto, font=letra, fill=color, anchor="ls")
    x += d.textlength(texto, font=letra)

# 3. Franja derecha: borrar la ancha (roja, blanca y granate) y dibujar una fina gris acero
FONDO_AZUL, PUNTO, GRIS = (10, 12, 24), (29, 35, 64), (125, 134, 159)
W, H = im.size
desde = 56 * 66                                  # 3696: un poco antes de la franja vieja
d.rectangle((desde, 0, W, H), fill=FONDO_AZUL)
for px in range(desde + 24, W, PASO):
    for py in range(24, H, PASO):
        d.rectangle((px, py, px + 7, py + 7), fill=PUNTO)
ANCHO = 10                                       # unos 4 px en una pantalla de 1366
d.rectangle((W - ANCHO, 0, W, H), fill=GRIS)

im.convert("RGB").save(FONDO, optimize=True)
print("Listo:", FONDO)
