#!/usr/bin/env python3
"""Render the short launch film from the game's own photos."""

from pathlib import Path
import subprocess

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
PHOTOS = ROOT / "assets" / "photos"
FONT = ROOT / "assets" / "fonts" / "NotoSansKR.ttf"
OUT = ROOT / "assets" / "intro.ogv"
FRAMES = Path("/tmp/intro-frames")
W, H, FPS = 720, 1558, 24


def cover(path: Path, zoom: float, shift: float) -> Image.Image:
    src = Image.open(path).convert("RGB")
    scale = max(W / src.width, H / src.height) * zoom
    sized = src.resize((round(src.width * scale), round(src.height * scale)), Image.Resampling.LANCZOS)
    left = (sized.width - W) // 2 + round(shift)
    top = (sized.height - H) // 2
    left = max(0, min(left, sized.width - W))
    top = max(0, min(top, sized.height - H))
    return sized.crop((left, top, left + W, top + H))


def vignette(image: Image.Image, dark: float) -> Image.Image:
    shade = Image.new("L", (W, H), 0)
    draw = ImageDraw.Draw(shade)
    draw.ellipse((-80, -40, W + 80, H + 40), fill=255)
    shade = shade.filter(ImageFilter.GaussianBlur(90))
    black = Image.new("RGB", (W, H), (8, 9, 12))
    mixed = Image.composite(image, black, shade)
    return Image.blend(mixed, black, dark)


def caption(image: Image.Image, title: str, line: str, alpha: float) -> Image.Image:
    if alpha <= 0.0:
        return image
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    title_font = ImageFont.truetype(str(FONT), 92)
    line_font = ImageFont.truetype(str(FONT), 32)
    ink = (255, 255, 255, round(255 * alpha))
    soft = (255, 255, 255, round(190 * alpha))
    draw.text((W / 2, H * 0.42), title, font=title_font, fill=ink, anchor="mm")
    if line:
        draw.text((W / 2, H * 0.42 + 78), line, font=line_font, fill=soft, anchor="mm")
    return Image.alpha_composite(image.convert("RGBA"), layer).convert("RGB")


def shot(path: Path, t: float, zoom0: float, zoom1: float, shift0: float, shift1: float, dark: float) -> Image.Image:
    zoom = zoom0 + (zoom1 - zoom0) * t
    shift = shift0 + (shift1 - shift0) * t
    frame = cover(path, zoom, shift)
    frame = ImageEnhance.Color(frame).enhance(0.86)
    frame = ImageEnhance.Brightness(frame).enhance(0.78)
    return vignette(frame, dark)


def main() -> None:
    FRAMES.mkdir(parents=True, exist_ok=True)
    for old in FRAMES.glob("*.png"):
        old.unlink()
    beats = [
        (PHOTOS / "wallpaper.jpg", 1.15, 1.05, 1.16, -18, 16),
        (PHOTOS / "door.jpg", 1.05, 1.08, 1.18, 10, -12),
        (PHOTOS / "lost_platform.jpg", 1.0, 1.06, 1.15, -14, 12),
        (PHOTOS / "room_bed.jpg", 1.1, 1.07, 1.16, 8, -10),
    ]
    index = 0
    fade = 8
    previous = None
    for path, seconds, z0, z1, s0, s1 in beats:
        count = round(seconds * FPS)
        for i in range(count):
            t = i / max(count - 1, 1)
            frame = shot(path, t, z0, z1, s0, s1, 0.18)
            if previous is not None and i < fade:
                frame = Image.blend(previous, frame, (i + 1) / fade)
            frame.save(FRAMES / f"{index:04d}.png")
            previous = frame
            index += 1
    hold = round(1.7 * FPS)
    base = shot(PHOTOS / "wallpaper.jpg", 1.0, 1.16, 1.22, 16, 22, 0.42)
    for i in range(hold):
        t = i / max(hold - 1, 1)
        alpha = min(1.0, t / 0.28) if t < 0.78 else max(0.0, (1.0 - t) / 0.22)
        frame = caption(base, "수신인", "주인이 없는 폰", alpha)
        if i < fade:
            frame = Image.blend(previous, frame, (i + 1) / fade)
        frame.save(FRAMES / f"{index:04d}.png")
        previous = frame
        index += 1
    end = round(0.6 * FPS)
    black = Image.new("RGB", (W, H), (8, 9, 12))
    for i in range(end):
        frame = Image.blend(previous, black, (i + 1) / end)
        frame.save(FRAMES / f"{index:04d}.png")
        index += 1
    subprocess.run([
        "ffmpeg", "-y", "-framerate", str(FPS), "-i", str(FRAMES / "%04d.png"),
        "-c:v", "libtheora", "-q:v", "7", "-an", str(OUT),
    ], check=True)
    print(OUT, OUT.stat().st_size, index, "frames")


if __name__ == "__main__":
    main()
