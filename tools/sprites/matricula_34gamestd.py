"""Sustituye la matrícula legible del fondo del menú por «34GameSTD».

Uso: python3 tools/sprites/matricula_34gamestd.py <entrada.jpg> <salida.jpg>

La placa del fondo (campamento_nocturno_v1.jpg, 1376x768) es un cuadrilátero algo
inclinado. Se rellena con el color medio de la placa, se escribe el texto en píxeles
sin suavizado, con el color oscuro de las letras originales y la misma inclinación.
"""
import sys

from PIL import Image, ImageDraw, ImageFont

TEXT = "34GameSTD"
# Esquinas de la placa blanca (sin la franja azul): sup-izq, sup-der, inf-der, inf-izq.
PLATE = [(370, 516), (433, 518), (433, 534), (370, 532)]
PLATE_COLOR = (146, 134, 133) # gris cálido de la placa bajo la luz del farol
INK_COLOR = (28, 16, 16) # letras oscuras de la placa original
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
FONT_SIZE = 10
MARGIN_X = 2


def main(src: str, dst: str) -> None:
    im = Image.open(src).convert("RGB")
    ImageDraw.Draw(im).polygon(PLATE, fill=PLATE_COLOR)

    (x0, y0), (x1, y1) = PLATE[0], PLATE[1]
    height = PLATE[3][1] - y0
    font = ImageFont.truetype(FONT, FONT_SIZE)
    # Texto en una capa 1 bit (sin antialias), del tamaño de la placa.
    layer = Image.new("1", (x1 - x0, height + 4), 0)
    draw = ImageDraw.Draw(layer)
    draw.fontmode = "1"
    left, top, right, bottom = draw.textbbox((0, 0), TEXT, font=font)
    tw, th = right - left, bottom - top
    if tw > layer.width - 2 * MARGIN_X:
        raise SystemExit(f"el texto no cabe: {tw} px")
    tx = (layer.width - tw) // 2 - left
    ty = (height - th) // 2 - top
    draw.text((tx, ty), TEXT, fill=1, font=font)

    # Misma inclinación que la placa: cada columna baja (y1 - y0) px a lo ancho.
    slope = (y1 - y0) / (x1 - x0)
    px = im.load()
    lp = layer.load()
    for x in range(layer.width):
        dy = round(x * slope)
        for y in range(layer.height):
            if lp[x, y]:
                px[x0 + x, y0 + y + dy] = INK_COLOR
    im.save(dst, quality=95, subsampling=0)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
