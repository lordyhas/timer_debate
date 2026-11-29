"""Draws the Timer LiDUC logo and writes every image the app needs.

The logo is a white stopwatch on the brand teal. Its ring is split like the
app's timer dial: protected time (amber), questions allowed (green), then
protected time again. The hand points into the question period.

The same geometry produces:

* ``assets/logo/logo.svg``      vector source (README, docs, future use);
* ``assets/logo/logo.png``      rounded square, transparent corners (in-app,
                                desktop and web icons);
* ``assets/logo/icon.png``      full-bleed square (iOS, legacy Android);
* ``assets/logo/foreground.png`` glyph only, inside the Android adaptive-icon
                                safe zone;
* ``web/favicon.png`` and ``web/icons/*``.

Platform launcher icons are then generated from these PNGs by
``dart run flutter_launcher_icons`` (configured in ``pubspec.yaml``).

Usage, from the project root (needs Pillow)::

    python tool/generate_logo.py
    dart run flutter_launcher_icons
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

# Colors, kept in sync with lib/core/theme.dart (AppColors).
TEAL_TOP = (0x00, 0xA9, 0xBB)
TEAL_BOTTOM = (0x00, 0x7C, 0x8A)
AMBER = (0xE0, 0x9A, 0x00)
GREEN = (0x0E, 0x9F, 0x6E)
HAND = (0x0B, 0x3B, 0x44)
WHITE = (0xFF, 0xFF, 0xFF)

# Geometry on a 1024 x 1024 canvas, glyph centered on it.
SIZE = 1024
CORNER = 230  # rounded-square corner radius
CX, CY = 512, 560  # dial center
FACE_R = 330  # white face
RING_R = 250  # center line of the colored ring
RING_W = 70
CROWN = (452, 140, 572, 196, 22)  # x0, y0, x1, y1, radius
STEM = (490, 186, 534, 240)
# Ring segments, in degrees clockwise from 12 o'clock.
SEGMENTS = [(5, 47, AMBER), (55, 305, GREEN), (313, 355, AMBER)]
HAND_ANGLE = 130
HAND_LEN = 175
HAND_W = 38
HUB_R = 42
HUB_DOT_R = 15

SS = 4  # supersampling factor for smooth edges


def _hex(c: tuple[int, int, int]) -> str:
    return "#%02X%02X%02X" % c


def _gradient(size: int) -> Image.Image:
    """Vertical teal gradient, size x size."""
    img = Image.new("RGB", (size, size))
    draw = ImageDraw.Draw(img)
    for y in range(size):
        t = y / (size - 1)
        c = tuple(round(a + (b - a) * t) for a, b in zip(TEAL_TOP, TEAL_BOTTOM))
        draw.line([(0, y), (size, y)], fill=c)
    return img


def _draw_glyph(img: Image.Image, scale: float) -> None:
    """Draws the stopwatch on [img] (RGBA, size SIZE*SS), scaled around the
    canvas center so that [scale] = 1 fills the 1024 box as designed."""
    draw = ImageDraw.Draw(img)
    k = SS

    def p(x: float, y: float) -> tuple[float, float]:
        return ((512 + (x - 512) * scale) * k, (512 + (y - 512) * scale) * k)

    def r(v: float) -> float:
        return v * scale * k

    x0, y0, x1, y1, rad = CROWN
    draw.rounded_rectangle([*p(x0, y0), *p(x1, y1)], radius=r(rad), fill=WHITE)
    draw.rectangle([*p(STEM[0], STEM[1]), *p(STEM[2], STEM[3])], fill=WHITE)

    cx, cy = p(CX, CY)
    fr = r(FACE_R)
    draw.ellipse([cx - fr, cy - fr, cx + fr, cy + fr], fill=WHITE)

    outer = r(RING_R + RING_W / 2)
    for start, end, color in SEGMENTS:
        draw.arc(
            [cx - outer, cy - outer, cx + outer, cy + outer],
            start=start - 90,
            end=end - 90,
            fill=color,
            width=round(r(RING_W)),
        )

    a = math.radians(HAND_ANGLE - 90)
    hx, hy = cx + math.cos(a) * r(HAND_LEN), cy + math.sin(a) * r(HAND_LEN)
    hw = r(HAND_W)
    draw.line([(cx, cy), (hx, hy)], fill=HAND, width=round(hw))
    draw.ellipse([hx - hw / 2, hy - hw / 2, hx + hw / 2, hy + hw / 2], fill=HAND)
    hub = r(HUB_R)
    draw.ellipse([cx - hub, cy - hub, cx + hub, cy + hub], fill=HAND)
    dot = r(HUB_DOT_R)
    draw.ellipse([cx - dot, cy - dot, cx + dot, cy + dot], fill=WHITE)


def _render(background: str, scale: float) -> Image.Image:
    """Renders a 1024 px RGBA image.

    [background] is "rounded" (teal rounded square), "square" (full-bleed teal)
    or "none" (transparent).
    """
    big = SIZE * SS
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    if background != "none":
        grad = _gradient(big).convert("RGBA")
        mask = Image.new("L", (big, big), 0)
        if background == "rounded":
            ImageDraw.Draw(mask).rounded_rectangle(
                [0, 0, big - 1, big - 1], radius=CORNER * SS, fill=255
            )
        else:
            mask.paste(255, (0, 0, big, big))
        img.paste(grad, (0, 0), mask)
    _draw_glyph(img, scale)
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def _svg(scale: float) -> str:
    """Vector version of the rounded logo."""

    def arc(start: float, end: float) -> str:
        def pt(deg: float) -> str:
            a = math.radians(deg - 90)
            return f"{CX + math.cos(a) * RING_R:.2f} {CY + math.sin(a) * RING_R:.2f}"

        large = 1 if end - start > 180 else 0
        return f"M {pt(start)} A {RING_R} {RING_R} 0 {large} 1 {pt(end)}"

    a = math.radians(HAND_ANGLE - 90)
    hx, hy = CX + math.cos(a) * HAND_LEN, CY + math.sin(a) * HAND_LEN
    x0, y0, x1, y1, rad = CROWN
    t = 512 * (1 - scale)
    segs = "\n".join(
        f'    <path d="{arc(s, e)}" stroke="{_hex(c)}" stroke-width="{RING_W}" fill="none"/>'
        for s, e, c in SEGMENTS
    )
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {SIZE} {SIZE}" width="{SIZE}" height="{SIZE}">
  <title>Timer LiDUC</title>
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="{_hex(TEAL_TOP)}"/>
      <stop offset="1" stop-color="{_hex(TEAL_BOTTOM)}"/>
    </linearGradient>
  </defs>
  <rect width="{SIZE}" height="{SIZE}" rx="{CORNER}" fill="url(#bg)"/>
  <g transform="translate({t:.2f} {t:.2f}) scale({scale})">
    <rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="{rad}" fill="#FFFFFF"/>
    <rect x="{STEM[0]}" y="{STEM[1]}" width="{STEM[2] - STEM[0]}" height="{STEM[3] - STEM[1]}" fill="#FFFFFF"/>
    <circle cx="{CX}" cy="{CY}" r="{FACE_R}" fill="#FFFFFF"/>
{segs}
    <line x1="{CX}" y1="{CY}" x2="{hx:.2f}" y2="{hy:.2f}" stroke="{_hex(HAND)}" stroke-width="{HAND_W}" stroke-linecap="round"/>
    <circle cx="{CX}" cy="{CY}" r="{HUB_R}" fill="{_hex(HAND)}"/>
    <circle cx="{CX}" cy="{CY}" r="{HUB_DOT_R}" fill="#FFFFFF"/>
  </g>
</svg>
"""


def main() -> None:
    logo_dir = ROOT / "assets" / "logo"
    logo_dir.mkdir(parents=True, exist_ok=True)
    web_icons = ROOT / "web" / "icons"

    icon_scale = 0.86
    rounded = _render("rounded", icon_scale)
    square = _render("square", icon_scale)
    # Android adaptive icons only show the central 66 %; keep the glyph in it.
    foreground = _render("none", 0.76)

    rounded.save(logo_dir / "logo.png", optimize=True)
    square.convert("RGB").save(logo_dir / "icon.png", optimize=True)
    foreground.save(logo_dir / "foreground.png", optimize=True)
    (logo_dir / "logo.svg").write_text(_svg(icon_scale), encoding="utf-8")

    rounded.resize((32, 32), Image.LANCZOS).save(ROOT / "web" / "favicon.png")
    for px in (192, 512):
        rounded.resize((px, px), Image.LANCZOS).save(web_icons / f"Icon-{px}.png")
        # Maskable icons get cropped to a circle: full bleed, glyph in the
        # 80 % safe zone.
        _render("square", 0.8).convert("RGB").resize(
            (px, px), Image.LANCZOS
        ).save(web_icons / f"Icon-maskable-{px}.png")

    print(f"Wrote logo files to {logo_dir.relative_to(ROOT)} and web/.")


if __name__ == "__main__":
    main()
