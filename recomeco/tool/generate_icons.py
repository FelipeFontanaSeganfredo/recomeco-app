"""Gera o icone do Recomeco para Android e Web, usando Pillow.

Rode a partir de `recomeco/`: python tool/generate_icons.py
"""

import math
from pathlib import Path

from PIL import Image, ImageDraw

CREAM = (251, 245, 236, 255)
TERRACOTTA = (181, 71, 47, 255)
AMBER = (232, 180, 143, 255)
TRANSPARENT = (0, 0, 0, 0)
SCALE = 4


def draw_sunrise(draw, size, box):
    """Desenha o sol nascendo sobre a linha do horizonte dentro de `box`."""
    left, top, width = box
    center_x = left + width / 2
    horizon_y = top + width * 0.66
    radius = width * 0.25
    ray_width = max(1, round(width * 0.05))

    for angle in (-60, -30, 0, 30, 60):
        radians = math.radians(angle)
        start = radius + width * 0.075
        end = radius + width * 0.17
        draw.line(
            [
                (center_x + math.sin(radians) * start,
                 horizon_y - math.cos(radians) * start),
                (center_x + math.sin(radians) * end,
                 horizon_y - math.cos(radians) * end),
            ],
            fill=AMBER,
            width=ray_width,
        )

    draw.pieslice(
        [center_x - radius, horizon_y - radius,
         center_x + radius, horizon_y + radius],
        180,
        360,
        fill=TERRACOTTA,
    )
    line_height = max(1, round(width * 0.05))
    draw.rounded_rectangle(
        [left + width * 0.12, horizon_y,
         left + width * 0.88, horizon_y + line_height],
        radius=line_height / 2,
        fill=TERRACOTTA,
    )


def render(size, inset, background=CREAM):
    """Renderiza com superamostragem para suavizar as bordas."""
    canvas = size * SCALE
    image = Image.new("RGBA", (canvas, canvas), background)
    draw = ImageDraw.Draw(image)
    margin = canvas * inset
    draw_sunrise(draw, canvas, (margin, margin, canvas - 2 * margin))
    return image.resize((size, size), Image.LANCZOS)


def save(image, path):
    target = Path(path)
    target.parent.mkdir(parents=True, exist_ok=True)
    image.save(target)


def main():
    res = "android/app/src/main/res"
    for density, size in {
        "mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192,
    }.items():
        save(render(size, 0.02), f"{res}/mipmap-{density}/ic_launcher.png")

    # Icone adaptativo: a area segura ocupa os 66% centrais da camada.
    save(
        render(432, 0.22, TRANSPARENT),
        f"{res}/drawable-nodpi/ic_launcher_foreground.png",
    )
    # Icone da tela de abertura do Android 12+.
    save(
        render(288, 0.2, TRANSPARENT),
        f"{res}/drawable-nodpi/splash_icon.png",
    )

    # Logotipo usado dentro do app.
    save(render(288, 0.04, TRANSPARENT), "assets/images/brand_mark.png")

    save(render(192, 0.02), "web/icons/Icon-192.png")
    save(render(512, 0.02), "web/icons/Icon-512.png")
    save(render(192, 0.14), "web/icons/Icon-maskable-192.png")
    save(render(512, 0.14), "web/icons/Icon-maskable-512.png")
    save(render(48, 0.0), "web/favicon.png")


if __name__ == "__main__":
    main()
