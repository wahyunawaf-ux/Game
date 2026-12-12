#!/usr/bin/env python3
"""Measured image metrics for matched-angle Frostbound vs reference.

Reads a reference image and a game capture (both fit to 960x540), then prints
palette, gradient, dark-subject, sky-band, and moon-crack metrics. This script
does not judge semantics; it supplies reproducible measurements for the
strict visual rubric scoring in docs/STRICT_VISUAL_SCORE.md.
"""

import sys
from pathlib import Path

from PIL import Image, ImageStat

ROOT = Path(__file__).resolve().parents[1]
REF_PATH = Path("/data/tmp/opencode/permafrost-ref-images/steam-1.jpg")
GAME_PATH = Path("/data/tmp/opencode/frostbound-previews/matched-game.png")


def fit_169(img: Image.Image) -> Image.Image:
    w, h = img.size
    target = 16 / 9
    ratio = w / h
    if ratio > target:
        new_w = int(h * target)
        x = (w - new_w) // 2
        img = img.crop((x, 0, x + new_w, h))
    else:
        new_h = int(w / target)
        y = (h - new_h) // 2
        img = img.crop((0, y, w, y + new_h))
    return img.resize((960, 540), Image.LANCZOS)


def mean_gradient(gray: Image.Image) -> float:
    px = list(gray.getdata())
    w, h = gray.size
    total = 0.0
    count = 0
    for y in range(h):
        row = y * w
        for x in range(w):
            v = px[row + x]
            if x + 1 < w:
                total += abs(v - px[row + x + 1])
                count += 1
            if y + 1 < h:
                total += abs(v - px[row + w + x])
                count += 1
    return total / max(1, count)


def band_mean(img: Image.Image, box) -> list:
    return [round(v, 1) for v in ImageStat.Stat(img.crop(box).resize((80, 45))).mean]


def orange_fraction(img: Image.Image, box) -> float:
    crop = img.crop(box).resize((160, 110))
    data = list(crop.getdata())
    hits = sum(1 for r, g, b in data if r > 140 and 45 < g < 180 and b < 130 and (r - g) > 45)
    return round(hits / max(1, len(data)) * 100, 3)


def dark_fraction(img: Image.Image, box=None) -> float:
    crop = img.crop(box) if box else img
    gray = crop.resize((320, 180)).convert("L")
    data = list(gray.getdata())
    return round(sum(1 for v in data if v < 80) / max(1, len(data)) * 100, 2)


def analyze(name: str, img: Image.Image) -> dict:
    small = img.resize((160, 90))
    rgb = [round(v, 1) for v in ImageStat.Stat(small).mean]
    hsv = [round(v, 1) for v in ImageStat.Stat(small.convert("HSV")).mean]
    gray = img.resize((320, 180)).convert("L")
    return {
        "name": name,
        "mean_rgb": rgb,
        "mean_hsv": hsv,
        "mean_gradient": round(mean_gradient(gray), 2),
        "dark_lt80_pct": dark_fraction(img),
        "foreground_dark_pct": dark_fraction(img, (0, 270, 960, 540)),
        "player_roi_dark_pct": dark_fraction(img, (120, 220, 430, 540)),
        "dog_roi_dark_pct": dark_fraction(img, (430, 240, 700, 540)),
        "skyline_roi_dark_pct": dark_fraction(img, (0, 40, 420, 220)),
        "sky_band_rgb": band_mean(img, (0, 0, 960, 135)),
        "horizon_band_rgb": band_mean(img, (0, 135, 960, 270)),
        "moon_roi_orange_pct": orange_fraction(img, (560, 70, 780, 230)),
    }


def main() -> int:
    ref = fit_169(Image.open(REF_PATH).convert("RGB"))
    game = fit_169(Image.open(GAME_PATH).convert("RGB"))
    r = analyze("reference", ref)
    g = analyze("game", game)
    diffs = []
    rs = ref.resize((160, 90))
    gs = game.resize((160, 90))
    rp = list(rs.getdata())
    gp = list(gs.getdata())
    mad = sum(abs(int(a[0]) - int(b[0])) + abs(int(a[1]) - int(b[1])) + abs(int(a[2]) - int(b[2])) for a, b in zip(rp, gp)) / (len(rp) * 3)
    palette = max(0.0, 100.0 - mad / 255.0 * 100.0)
    print("reference:", r)
    print("game:     ", g)
    print(f"palette_similarity_percent: {palette:.1f}")
    print(f"mean_abs_rgb_diff: {mad:.2f}")
    print(f"gradient_ratio_game_ref: {g['mean_gradient'] / max(0.01, r['mean_gradient']):.2f}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
