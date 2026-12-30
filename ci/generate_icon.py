#!/usr/bin/env python3
"""Generates a crisp 1024x1024 opaque RGB storybook AppIcon for ToothHero."""
import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT_PATH = ROOT / "ToothHero" / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon.png"


def lerp(a, b, t):
    return int(round(a + (b - a) * t))


def draw_star(draw, cx, cy, outer_r, inner_r, fill):
    pts = []
    for i in range(8):
        angle = i * math.pi / 4.0
        r = outer_r if i % 2 == 0 else inner_r
        pts.append((cx + math.cos(angle) * r, cy + math.sin(angle) * r))
    draw.polygon(pts, fill=fill)


def main():
    # Render at 2x (2048x2048) and downsample with LANCZOS for silky antialiasing
    S = 2048
    img = Image.new("RGB", (S, S), (42, 188, 198))
    px = img.load()

    # Cheerful mint-to-sky diagonal gradient
    c1 = (46, 204, 192)
    c2 = (38, 148, 224)
    for y in range(S):
        ty = y / (S - 1)
        for x in range(S):
            t = 0.65 * ty + 0.35 * (x / (S - 1))
            px[x, y] = (lerp(c1[0], c2[0], t), lerp(c1[1], c2[1], t), lerp(c1[2], c2[2], t))

    draw = ImageDraw.Draw(img, "RGBA")

    # Soft radial light halo behind tooth hero
    for step in range(28, 0, -1):
        r = int(S * 0.44 * (step / 28.0))
        alpha = int(8 * (1.0 - step / 30.0))
        draw.ellipse((S // 2 - r, S // 2 - r, S // 2 + r, S // 2 + r), fill=(255, 255, 255, alpha))

    # Hero red-coral cape silhouette behind tooth
    cape_pts = [
        (S * 0.27, S * 0.46),
        (S * 0.73, S * 0.46),
        (S * 0.85, S * 0.80),
        (S * 0.50, S * 0.73),
        (S * 0.15, S * 0.80),
    ]
    draw.polygon(cape_pts, fill=(255, 114, 126, 245))

    # Friendly plump smiling molar tooth body (composed from smooth overlapping circles & polygons)
    white = (255, 255, 255, 255)
    shadow = (218, 238, 250, 255)

    # Subtle drop shadow
    draw.ellipse((S * 0.25, S * 0.78, S * 0.75, S * 0.87), fill=(18, 92, 138, 60))

    # Upper crown lobes
    draw.ellipse((S * 0.22, S * 0.23, S * 0.56, S * 0.59), fill=white)
    draw.ellipse((S * 0.44, S * 0.23, S * 0.78, S * 0.59), fill=white)
    # Center body
    draw.rounded_rectangle((S * 0.25, S * 0.34, S * 0.75, S * 0.68), radius=160, fill=white)
    # Two cute rounded roots
    draw.rounded_rectangle((S * 0.28, S * 0.54, S * 0.475, S * 0.82), radius=92, fill=white)
    draw.rounded_rectangle((S * 0.525, S * 0.54, S * 0.72, S * 0.82), radius=92, fill=white)

    # Glossy white enamel reflection pill
    draw.rounded_rectangle((S * 0.29, S * 0.31, S * 0.345, S * 0.44), radius=28, fill=(224, 246, 255, 220))

    # Golden little hero crown seated snugly on top of the tooth
    crown_pts = [
        (S * 0.39, S * 0.28),
        (S * 0.37, S * 0.15),
        (S * 0.45, S * 0.215),
        (S * 0.50, S * 0.12),
        (S * 0.55, S * 0.215),
        (S * 0.63, S * 0.15),
        (S * 0.61, S * 0.28),
    ]
    draw.polygon(crown_pts, fill=(255, 206, 54, 255))
    draw.ellipse((S * 0.483, S * 0.102, S * 0.517, S * 0.136), fill=(255, 242, 160, 255))

    # Cute rosy cheeks
    draw.ellipse((S * 0.30, S * 0.51, S * 0.40, S * 0.57), fill=(255, 142, 168, 130))
    draw.ellipse((S * 0.60, S * 0.51, S * 0.70, S * 0.57), fill=(255, 142, 168, 130))

    # Bright cheerful eyes with sparkle catchlights
    eye_col = (34, 52, 74, 255)
    for ex in (S * 0.40, S * 0.60):
        ey = S * 0.46
        er = S * 0.036
        draw.ellipse((ex - er, ey - er, ex + er, ey + er), fill=eye_col)
        draw.ellipse((ex - er * 0.45, ey - er * 0.55, ex + er * 0.10, ey), fill=(255, 255, 255, 255))

    # Big friendly smile
    draw.arc((S * 0.42, S * 0.47, S * 0.58, S * 0.60), start=15, end=165, fill=eye_col, width=24)

    # Sparkling stars around the hero tooth
    draw_star(draw, S * 0.18, S * 0.25, S * 0.068, S * 0.024, (255, 232, 92, 255))
    draw_star(draw, S * 0.83, S * 0.22, S * 0.056, S * 0.020, (255, 255, 255, 245))
    draw_star(draw, S * 0.85, S * 0.56, S * 0.044, S * 0.016, (255, 232, 92, 240))
    draw_star(draw, S * 0.15, S * 0.62, S * 0.040, S * 0.015, (255, 255, 255, 230))

    final = img.resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    final.save(OUT_PATH, format="PNG", optimize=True)
    print(f"Saved {OUT_PATH} ({final.size}, mode={final.mode})")


if __name__ == "__main__":
    main()
