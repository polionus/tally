#!/usr/bin/env python3
"""Draws Tally's app icon and writes App/AppIcon.icns and docs/icon.png.

Requires Pillow:  pip install pillow
"""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
S = 4  # supersampling factor
N = 1024 * S


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def diagonal_gradient(size, c1, c2):
    w, h = size
    small = Image.new("L", (256, 256))
    small.putdata([(x + y) // 2 for y in range(256) for x in range(256)])
    grad = small.resize((w, h), Image.BILINEAR)
    a = Image.new("RGBA", size, c1)
    b = Image.new("RGBA", size, c2)
    return Image.composite(b, a, grad)


def rounded_mask(size, box, radius):
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(box, radius=radius, fill=255)
    return mask


def main():
    canvas = Image.new("RGBA", (N, N), (0, 0, 0, 0))

    # Apple's macOS icon grid: 824pt body centred on a 1024pt canvas.
    inset = 100 * S
    box = (inset, inset, N - inset, N - inset)
    radius = 185 * S
    body = rounded_mask((N, N), box, radius)

    # Soft drop shadow.
    shadow = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    shadow_mask = rounded_mask((N, N), (box[0], box[1] + 14 * S, box[2], box[3] + 14 * S), radius)
    shadow.putalpha(shadow_mask.point(lambda v: int(v * 0.45)))
    shadow = shadow.filter(ImageFilter.GaussianBlur(22 * S))
    canvas.alpha_composite(shadow)

    # Body: deep night gradient with a violet-to-rose glow.
    base = diagonal_gradient((N, N), (40, 26, 92, 255), (16, 14, 30, 255))
    glow = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((N * 0.08, N * 0.02, N * 0.92, N * 0.86), fill=(123, 97, 255, 210))
    glow = glow.filter(ImageFilter.GaussianBlur(150 * S))
    glow2 = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    ImageDraw.Draw(glow2).ellipse((N * 0.45, N * 0.5, N * 1.05, N * 1.1), fill=(255, 92, 147, 170))
    glow2 = glow2.filter(ImageFilter.GaussianBlur(140 * S))
    base.alpha_composite(glow)
    base.alpha_composite(glow2)

    # Top sheen.
    sheen = Image.new("RGBA", (N, N), (255, 255, 255, 0))
    sheen_alpha = Image.linear_gradient("L").resize((N, N)).point(lambda v: int(max(0, 60 - v * 0.5)))
    sheen.putalpha(sheen_alpha)
    base.alpha_composite(sheen)

    body_layer = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    body_layer.paste(base, (0, 0), body)
    canvas.alpha_composite(body_layer)

    # Hairline inner border.
    border = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    ImageDraw.Draw(border).rounded_rectangle(box, radius=radius, outline=(255, 255, 255, 46), width=4 * S)
    canvas.alpha_composite(border)

    # Tally marks: four bars and a diagonal strike.
    marks = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    md = ImageDraw.Draw(marks)
    bar_w = 62 * S
    bar_h = 380 * S
    gap = 66 * S
    total = 4 * bar_w + 3 * gap
    x0 = (N - total) // 2
    y0 = (N - bar_h) // 2
    for i in range(4):
        x = x0 + i * (bar_w + gap)
        md.rounded_rectangle((x, y0, x + bar_w, y0 + bar_h), radius=bar_w // 2, fill=(255, 255, 255, 255))

    strike = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    sd = ImageDraw.Draw(strike)
    sl = total + 150 * S
    sw = 64 * S
    cx, cy = N // 2, N // 2
    sd.rounded_rectangle((cx - sl // 2, cy - sw // 2, cx + sl // 2, cy + sw // 2), radius=sw // 2, fill=(255, 210, 120, 255))
    strike = strike.rotate(28, resample=Image.BICUBIC, center=(cx, cy))
    # Warm gradient on the strike.
    warm = diagonal_gradient((N, N), (255, 214, 120, 255), (255, 107, 94, 255))
    strike_colored = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    strike_colored.paste(warm, (0, 0), strike.getchannel("A"))

    # Shadows under marks.
    mark_shadow = Image.new("RGBA", (N, N), (10, 6, 30, 0))
    combined_alpha = ImageChops.lighter(marks.getchannel("A"), strike.getchannel("A"))
    mark_shadow.putalpha(combined_alpha.point(lambda v: int(v * 0.55)))
    mark_shadow = mark_shadow.filter(ImageFilter.GaussianBlur(18 * S))
    shifted = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    shifted.paste(mark_shadow, (0, 16 * S))

    canvas.alpha_composite(shifted)
    canvas.alpha_composite(marks)
    canvas.alpha_composite(strike_colored)

    icon = canvas.resize((1024, 1024), Image.LANCZOS)

    (ROOT / "docs").mkdir(exist_ok=True)
    icon.save(ROOT / "docs" / "icon.png")
    icon.save(ROOT / "App" / "AppIcon.icns")
    print("wrote App/AppIcon.icns and docs/icon.png")


if __name__ == "__main__":
    main()
