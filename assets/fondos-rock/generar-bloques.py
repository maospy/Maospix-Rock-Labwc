#!/usr/bin/env python3
# Fondos "de bloques" (pixel art de cubos texturizados) del tema ROCK Brutal, alusivos a Paraguay.
# Arte original generado con código: no usa texturas, personajes ni logos de ningún juego.
# Todo se dibuja en una cuadrícula de 480×270 "téxeles" que luego se agranda ×8 (3840×2160, 4K).
# Un bloque son 8×8 téxeles (64 px en 4K). Mismo resultado en cada ejecución (semillas fijas).
#
# Uso (desde la raíz del repo):  python3 assets/fondos-rock/generar-bloques.py
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

W, H = 480, 270          # téxeles
ESCALA = 8               # 480×8 = 3840
B = 8                    # téxeles por bloque
SALIDA = Path("temas/rock-brutal/backgrounds")
LETRA = "assets/fuentes/chakra-petch/ChakraPetch-BoldItalic.ttf"

ROCK = dict(noche="#0a0c18", isla="#161b2e", contorno="#05060c", texto="#eef2fb", gris="#7d869f",
            cian="#22e8ff", amarillo="#ffe14d", rojo="#ff2d55", granate="#9e1b32")


def rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def var(c, d):
    return tuple(max(0, min(255, v + d)) for v in c)


def mezcla(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


# ---------- materiales: cada uno da la textura 8×8 de un bloque ----------

MATERIALES = {
    "pasto":   ("#4caf3a", 18), "tierra": ("#7a4e2d", 16), "piedra": ("#7d869f", 14),
    "tronco":  ("#5b3a22", 12), "rosa":   ("#f072ae", 20), "amarillo": ("#f0c168", 20),
    "agua":    ("#2a5bd7", 10), "arena":  ("#d9c27a", 12), "rojo": ("#d52b1e", 10),
    "blanco":  ("#eef2fb", 6),  "azul":   ("#0038a8", 10), "cuero": ("#8a5a34", 12),
    "metal":   ("#b8c0d4", 8),  "hoja":   ("#3e8e2f", 18), "granate": ("#9e1b32", 12),
}


def textura(mat, rnd, x0=0, y0=0, arriba=False):
    """Devuelve 8×8 colores. 'arriba': bloque de pasto con cielo encima (franja verde)."""
    base_hex, ruido = MATERIALES[mat]
    base = rgb(base_hex)
    t = [[var(base, rnd.randint(-ruido, ruido)) for _ in range(B)] for _ in range(B)]
    if mat == "pasto" and not arriba:
        base = rgb(MATERIALES["tierra"][0])
        t = [[var(base, rnd.randint(-16, 16)) for _ in range(B)] for _ in range(B)]
    if mat == "pasto" and arriba:
        tierra = rgb(MATERIALES["tierra"][0])
        for y in range(B):
            for x in range(B):
                verde = y < 2 or (y < 4 and rnd.random() < 0.45)
                t[y][x] = var(rgb("#4caf3a"), rnd.randint(-18, 18)) if verde else var(tierra, rnd.randint(-16, 16))
    elif mat == "tronco":
        for y in range(B):
            for x in range(B):
                if x in (1, 4, 6):
                    t[y][x] = var(t[y][x], -22)
    elif mat == "piedra":
        for _ in range(3):
            x, y = rnd.randrange(B), rnd.randrange(B)
            t[y][x] = var(t[y][x], -35)
    elif mat == "agua":
        for y in range(B):
            if (y + y0) % 4 == 0:
                for x in range(B):
                    if (x + x0 + y) % 5 < 2:
                        t[y][x] = var(t[y][x], 40)
    elif mat in ("rosa", "amarillo", "hoja"):
        for _ in range(6):
            x, y = rnd.randrange(B), rnd.randrange(B)
            t[y][x] = var(t[y][x], -40)
        for _ in range(3):
            x, y = rnd.randrange(B), rnd.randrange(B)
            t[y][x] = var(t[y][x], 30)
    # relieve: borde de abajo y derecha un poco más oscuro
    for i in range(B):
        t[B - 1][i] = var(t[B - 1][i], -14)
        t[i][B - 1] = var(t[i][B - 1], -10)
    return t


class Lienzo:
    def __init__(self, semilla):
        self.im = Image.new("RGB", (W, H))
        self.px = self.im.load()
        self.rnd = random.Random(semilla)
        self.mundo = {}   # (bx, by) -> material

    def cielo(self, colores, paso=6):
        """Degradado escalonado de arriba abajo (franjas de 'paso' téxeles)."""
        cs = [rgb(c) for c in colores]
        for y in range(H):
            t = (y // paso * paso) / (H - 1)
            k = min(int(t * (len(cs) - 1)), len(cs) - 2)
            c = mezcla(cs[k], cs[k + 1], t * (len(cs) - 1) - k)
            for x in range(W):
                self.px[x, y] = c

    def estrellas(self, n, hasta):
        for _ in range(n):
            x, y = self.rnd.randrange(W), self.rnd.randrange(hasta)
            self.px[x, y] = rgb("#eef2fb") if self.rnd.random() < 0.7 else rgb("#ffe14d")

    def bloque(self, bx, by, mat):
        if 0 <= bx < W // B + 1 and 0 <= by < H // B + 2:
            self.mundo[(bx, by)] = mat

    def texel(self, x, y, color):
        if 0 <= x < W and 0 <= y < H:
            self.px[x, y] = rgb(color) if isinstance(color, str) else color

    def rect(self, x0, y0, x1, y1, color):
        for y in range(y0, y1):
            for x in range(x0, x1):
                self.texel(x, y, color)

    def pintar_mundo(self):
        for (bx, by), mat in sorted(self.mundo.items()):
            arriba = mat == "pasto" and (bx, by - 1) not in self.mundo
            t = textura(mat, self.rnd, bx * B, by * B, arriba)
            for y in range(B):
                for x in range(B):
                    self.texel(bx * B + x, by * B + y, t[y][x])

    def guardar(self, nombre, firma=True):
        im = self.im.resize((W * ESCALA, H * ESCALA), Image.NEAREST)
        if firma:   # nombre pequeño abajo a la izquierda, como en el fondo de serie
            d = ImageDraw.Draw(im)
            f = ImageFont.truetype(LETRA, 96)
            x, y = 150, 2160 - 150
            for txt, col, sombra in (("MAOSPIX-", ROCK["texto"], ROCK["granate"]), ("ROCK", ROCK["rojo"], ROCK["texto"])):
                d.text((x + 7, y + 7), txt, font=f, fill=sombra, anchor="ls")
                d.text((x, y), txt, font=f, fill=col, anchor="ls")
                x += d.textlength(txt, font=f)
        SALIDA.mkdir(parents=True, exist_ok=True)
        im.save(SALIDA / nombre, optimize=True)
        print("Listo:", SALIDA / nombre)


# ---------- relieve y árboles ----------

def alturas(rnd, base, amplitud, n):
    """Lomas suaves: suma de senos con fase al azar (en bloques)."""
    fases = [rnd.random() * 6.28 for _ in range(3)]
    return [round(base + amplitud * (0.6 * math.sin(i / 7 + fases[0]) + 0.3 * math.sin(i / 3.3 + fases[1])
                                     + 0.1 * math.sin(i / 1.7 + fases[2]))) for i in range(n)]


def suelo(lz, alt, hasta, agua_nivel=None):
    for bx, h in enumerate(alt):
        for by in range(h, hasta):
            prof = by - h
            lz.bloque(bx, by, "pasto" if prof == 0 else "tierra" if prof < 3 else "piedra")
        if agua_nivel is not None and h > agua_nivel:
            for by in range(agua_nivel, h):
                lz.bloque(bx, by, "agua")


def arbol(lz, bx, suelo_by, alto, copa, mat):
    for i in range(1, alto + 1):
        lz.bloque(bx, suelo_by - i, "tronco")
    cy = suelo_by - alto
    for dy in range(-copa, copa // 2 + 1):
        for dx in range(-copa - 1, copa + 2):
            if (dx / (copa + 1.2)) ** 2 + (dy / (copa * 0.85)) ** 2 <= 1 and lz.rnd.random() > 0.06:
                if (bx + dx, cy + dy) not in lz.mundo or lz.mundo[(bx + dx, cy + dy)] != "tronco" or dy < 0:
                    lz.bloque(bx + dx, cy + dy, mat)


# ---------- escenas ----------

def lapachos():
    lz = Lienzo(595)
    lz.cielo(["#0a0c18", "#26214a", "#9e1b32", "#ff6b4a", "#ffc46b"], paso=5)
    lz.estrellas(70, 70)
    lz.rect(330, 150, 362, 182, "#ffe14d")            # sol de bloques
    lz.rect(334, 154, 358, 178, "#fff08a")
    filas = H // B + 2
    lejos = alturas(lz.rnd, 24, 2, W // B + 1)          # lomas del fondo, en silueta
    for bx, h in enumerate(lejos):
        lz.rect(bx * B, h * B, bx * B + B, H, "#3a1f3d")
    alt = alturas(lz.rnd, 28, 2, W // B + 1)
    for bx in range(36, 50):                           # arroyo
        alt[bx] = max(alt[bx], 31)
    suelo(lz, alt, filas, agua_nivel=30)
    for bx, alto, copa, mat in ((8, 7, 4, "rosa"), (19, 6, 3, "amarillo"), (27, 8, 4, "rosa"), (55, 6, 3, "amarillo")):
        arbol(lz, bx, alt[bx], alto, copa, mat)
    lz.pintar_mundo()
    lz.guardar("02-lapachos-bloques.png")


def terere():
    lz = Lienzo(1811)
    lz.cielo(["#05060c", "#0a0c18", "#161b2e", "#1d2340"], paso=6)
    lz.estrellas(160, 200)
    lz.rect(395, 30, 419, 54, "#eef2fb")              # luna
    lz.rect(399, 34, 415, 50, "#c8cee6")
    filas = H // B + 2
    suelo(lz, [29] * (W // B + 1), filas)
    # termo: cuerpo forrado (cuero) con franjas de los colores de la bandera, tapa de metal
    x0, y0 = 15, 13
    for by in range(y0, 29):
        for bx in range(x0, x0 + 7):
            mat = "cuero"
            if by in (y0 + 5, y0 + 9):
                mat = "rojo"
            elif by == y0 + 6 or by == y0 + 8:
                mat = "blanco"
            elif by == y0 + 7:
                mat = "azul"
            lz.bloque(bx, by, mat)
    for bx in range(x0 + 1, x0 + 6):
        lz.bloque(bx, y0 - 1, "metal")
    lz.bloque(x0 + 2, y0 - 2, "metal"); lz.bloque(x0 + 3, y0 - 2, "metal"); lz.bloque(x0 + 4, y0 - 2, "metal")
    for by in range(y0 + 2, y0 + 12):                  # asa
        lz.bloque(x0 + 8, by, "cuero")
    lz.bloque(x0 + 7, y0 + 2, "cuero"); lz.bloque(x0 + 7, y0 + 11, "cuero")
    # guampa con yuyos y hielo
    gx, gy = 28, 20
    for by in range(gy, 29):
        for bx in range(gx, gx + 5):
            lz.bloque(bx, by, "cuero" if by != gy + 4 else "granate")
    for bx in range(gx, gx + 5):
        lz.bloque(bx, gy - 1, "hoja")
    lz.pintar_mundo()
    # bombilla de metal en diagonal (a nivel de téxel) y cubitos de hielo
    for i in range(44):
        lz.texel((gx + 3) * B + i // 2, (gy - 1) * B - i + 6, "#dfe5f2")
        lz.texel((gx + 3) * B + i // 2 + 1, (gy - 1) * B - i + 6, "#9aa3bb")
    lz.rect((gx + 3) * B + 20, (gy - 1) * B - 42, (gx + 3) * B + 27, (gy - 1) * B - 36, "#ffe14d")
    for cx in (gx * B + 6, gx * B + 22):
        lz.rect(cx, (gy - 1) * B - 3, cx + 6, (gy - 1) * B + 3, "#a8f6ff")
    lz.guardar("03-terere-bloques.png")


def bandera():
    lz = Lienzo(1811 + 595)
    lz.cielo(["#1d2340", "#2a5bd7", "#5fa8ff", "#a8f6ff"], paso=6)
    for nx, ny, n in ((60, 40, 9), (250, 25, 12), (380, 70, 8)):    # nubes de bloques
        for i in range(n):
            lz.rect(nx + i * 6, ny + (i % 3) * 3, nx + i * 6 + 14, ny + 12, "#eef2fb")
    filas = H // B + 2
    alt = alturas(lz.rnd, 28, 1, W // B + 1)
    suelo(lz, alt, filas)
    arbol(lz, 50, alt[50], 6, 3, "rosa")
    arbol(lz, 9, alt[9], 5, 3, "amarillo")
    lz.pintar_mundo()
    # mástil
    mx = 15 * B
    lz.rect(mx, 30, mx + 6, alt[15] * B, "#b8c0d4")
    lz.rect(mx + 4, 30, mx + 6, alt[15] * B, "#7d869f")
    lz.rect(mx - 2, 24, mx + 8, 30, "#ffe14d")
    # bandera ondeando: franjas roja, blanca y azul; escudo simplificado en el centro
    ancho, alto = 22 * B, 13 * B
    fx0, fy0 = mx + 6, 34
    for x in range(ancho):
        onda = round(5 * math.sin(x / 22) * (x / ancho))
        sombra = -18 if math.cos(x / 22) < -0.3 else 0
        for y in range(alto):
            col = "#d52b1e" if y < alto / 3 else "#eef2fb" if y < 2 * alto / 3 else "#0038a8"
            c = var(rgb(col), sombra + lz.rnd.randint(-6, 6))
            lz.texel(fx0 + x, fy0 + y + onda, c)
    cx, cy, r = fx0 + ancho // 2, fy0 + alto // 2 + round(5 * math.sin((ancho // 2) / 22) * 0.5), 13
    for y in range(-r, r + 1):
        for x in range(-r, r + 1):
            d = math.hypot(x, y)
            if r - 3 <= d <= r:
                lz.texel(cx + x, cy + y, "#3e8e2f")        # corona de ramas
            elif d < r - 3 and abs(x) + abs(y) <= 5 or (abs(x) <= 1 and abs(y) <= 6) or (abs(y) <= 1 and abs(x) <= 6):
                lz.texel(cx + x, cy + y, "#ffe14d")        # estrella
    lz.guardar("04-bandera-bloques.png")


if __name__ == "__main__":
    lapachos()
    terere()
    bandera()
