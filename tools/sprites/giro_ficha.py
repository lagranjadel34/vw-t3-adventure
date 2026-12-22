"""Giro del escaparate (garaje) a partir de las fichas de la dirección: 8 vistas recortadas.

Solo recorta, quita el fondo, tapa los logos con el color de alrededor, escala (nearest) y
alinea en una línea de suelo común. No dibuja nada nuevo.

Orden del giro (el morro va girando hacia la derecha del que mira):
frontal → 3/4 delantera (morro a la dcha.) → lateral (morro a la dcha.) → 3/4 trasera
(morro al fondo dcha.) → trasera → 3/4 trasera (morro al fondo izda.) → lateral (morro a la
izda.) → 3/4 delantera (morro a la izda.).

Uso: python3 tools/sprites/giro_ficha.py   (necesita Pillow)
Salida: godot/assets/vehicles/furgoneta_azul_giro/giro.png (8 frames en fila).
"""
from pathlib import Path
import sys

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
REF = Path.home() / "34GameStudio/referencias/vw-t3-adventure"
OUT = ROOT / "godot/assets/vehicles/furgoneta_azul_giro"
PREVIEW = Path(sys.argv[1]) if len(sys.argv) > 1 else None

VISTAS = "ficha-furgoneta-azul-1985-v2.jpeg"  # frontal, trasera, superior, laterales
TRES_CUARTOS = "ficha-furgoneta-azul-1985_34_v2.jpeg"  # las cuatro 3/4

# (archivo, recorte en la ficha, logos a tapar (x, y, radio) en coordenadas de la ficha)
FRAMES = [
    (VISTAS, (60, 45, 350, 352), [(207, 236, 11)]),  # frontal
    (TRES_CUARTOS, (140, 108, 578, 382), [(501, 283, 9)]),  # «vista frontal izquierda»
    (VISTAS, (705, 400, 1268, 700), []),  # «vista lateral derecha»
    (TRES_CUARTOS, (760, 400, 1205, 668), [(845, 578, 9)]),  # «vista trasera derecha»
    (VISTAS, (380, 45, 655, 352), [(515, 236, 10)]),  # trasera
    (TRES_CUARTOS, (140, 400, 585, 668), [(498, 578, 9)]),  # «vista trasera izquierda»
    (VISTAS, (78, 400, 632, 700), []),  # «vista lateral izquierda»
    (TRES_CUARTOS, (768, 108, 1205, 382), [(842, 283, 9)]),  # «vista frontal derecha»
]

FRAME = (96, 56)  # px del juego por frame
BODY_H = 44  # alto de la furgo en px del juego (todas igual: misma escala aparente)
GROUND_PAD = 3  # px libres bajo las ruedas (línea de suelo común)
BG_TOL = 34  # diferencia de color para considerar fondo (rejilla y sombra clara incluidas)
# Sombras del suelo de cada ficha (medidas): se quitan como el fondo; la plataforma la pone el juego.
SHADOWS = [(160, 190, 195), (170, 193, 199), (201, 222, 226)]
SHADOW_TOL = 45  # suma de diferencias RGB
# Las sombras son azuladas (azul - rojo >= 25); las llantas plateadas no (~16): sin esto la
# rueda trasera de las 3/4 traseras se quedaba con un agujero.
SHADOW_MIN_BLUE = 21
MIN_PART = 0.04  # trozos sueltos menores que esto (fracción del mayor) se quitan: restos de rótulos


def tapar_logos(im: Image.Image, logos):
    """Rellena cada logo con la mediana del anillo de alrededor (limpieza mecánica)."""
    px = im.load()
    for cx, cy, r in logos:
        ring = []
        for y in range(cy - r - 6, cy + r + 7):
            for x in range(cx - r - 6, cx + r + 7):
                d2 = (x - cx) ** 2 + (y - cy) ** 2
                if (r + 3) ** 2 < d2 <= (r + 6) ** 2:
                    ring.append(px[x, y])
        med = tuple(sorted(c[i] for c in ring)[len(ring) // 2] for i in range(3))
        for y in range(cy - r - 2, cy + r + 3):
            for x in range(cx - r - 2, cx + r + 3):
                if (x - cx) ** 2 + (y - cy) ** 2 <= (r + 2) ** 2:
                    px[x, y] = med


def quitar_fondo(im: Image.Image) -> Image.Image:
    """Fondo transparente: relleno desde los bordes de todo lo parecido al color del borde."""
    w, h = im.size
    px = im.load()
    border = [px[x, 0] for x in range(w)] + [px[x, h - 1] for x in range(w)]
    bg = tuple(sorted(c[i] for c in border)[len(border) // 2] for i in range(3))

    def near(c):
        if sum(abs(c[i] - bg[i]) for i in range(3)) <= BG_TOL * 3 and max(abs(c[i] - bg[i]) for i in range(3)) <= BG_TOL * 1.6:
            return True
        if c[2] - c[0] < SHADOW_MIN_BLUE:
            return False
        return any(sum(abs(c[i] - s[i]) for i in range(3)) <= SHADOW_TOL for s in SHADOWS)

    seen = bytearray(w * h)
    stack = [(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)]
    while stack:
        x, y = stack.pop()
        i = y * w + x
        if seen[i] or not near(px[x, y]):
            continue
        seen[i] = 1
        if x > 0:
            stack.append((x - 1, y))
        if x < w - 1:
            stack.append((x + 1, y))
        if y > 0:
            stack.append((x, y - 1))
        if y < h - 1:
            stack.append((x, y + 1))
    # Trozos sueltos (letras de los rótulos): se queda la furgo, que es el trozo grande.
    parts = []
    label = [0] * (w * h)
    for start in range(w * h):
        if seen[start] or label[start]:
            continue
        idx = len(parts) + 1
        members = []
        stack = [start]
        label[start] = idx
        while stack:
            i = stack.pop()
            members.append(i)
            x, y = i % w, i // w
            for j in ((i - 1) if x > 0 else -1, (i + 1) if x < w - 1 else -1, i - w, i + w):
                if 0 <= j < w * h and not seen[j] and not label[j]:
                    label[j] = idx
                    stack.append(j)
        parts.append(members)
    biggest = max(len(m) for m in parts)
    for m in parts:
        if len(m) < biggest * MIN_PART:
            for i in m:
                seen[i] = 1
    out = im.convert("RGBA")
    data = [(0, 0, 0, 0) if seen[i] else (*c[:3], 255) for i, c in enumerate(out.getdata())]
    out.putdata(data)
    return out


def main():
    sheet = Image.new("RGBA", (FRAME[0] * len(FRAMES), FRAME[1]), (0, 0, 0, 0))
    for n, (name, box, logos) in enumerate(FRAMES):
        src = Image.open(REF / name).convert("RGB")
        tapar_logos(src, logos)
        crop = quitar_fondo(src.crop(box))
        crop = crop.crop(crop.getbbox())
        scale = BODY_H / crop.height
        size = (max(1, round(crop.width * scale)), BODY_H)
        # Primero BOX (media) para no perder detalle y luego alfa a todo o nada (bordes nítidos).
        small = crop.resize(size, Image.Resampling.BOX)
        small.putdata([(r, g, b, 255 if a >= 128 else 0) for r, g, b, a in small.getdata()])
        if small.width > FRAME[0]:
            raise SystemExit(f"frame {n}: {small.width} px no cabe en {FRAME[0]}")
        x = n * FRAME[0] + (FRAME[0] - small.width) // 2
        y = FRAME[1] - GROUND_PAD - small.height
        sheet.alpha_composite(small, (x, y))
        print(f"frame {n}: {name} {box} -> {small.size}")
    OUT.mkdir(parents=True, exist_ok=True)
    sheet.save(OUT / "giro.png")
    print("guardado", OUT / "giro.png")
    if PREVIEW:
        sheet.resize((sheet.width * 4, sheet.height * 4), Image.Resampling.NEAREST).save(PREVIEW)


if __name__ == "__main__":
    main()
