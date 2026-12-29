#!/usr/bin/env python3
"""Cut the recorded scenes into the App Store preview: captions, dissolves, game sound and a quiet rain bed.

Run tools/capture_preview.sh first. Needs Pillow, numpy and ffmpeg.
python3 tools/compose_preview.py [output.mp4]
"""

from pathlib import Path
import re
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
RAW = Path("/tmp/preview-raw")
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp/who-phone-preview.mp4")
W, H, FPS, RATE = 886, 1920, 30, 48000
UNIT = H / 844
DISSOLVE = 10
INK, WHITE = (24, 25, 30), (255, 255, 255)


def marks(part: str) -> dict:
    log = (RAW / part / "log.txt").read_text()
    if "PREVIEW CAPTURE OK" not in log:
        sys.exit(f"the {part} recording did not finish cleanly")
    return {name: int(at) for name, at in re.findall(r"MARK (\w+) (\d+)", log)}


def scenes() -> list:
    lock, call, ask = marks("lock"), marks("call"), marks("question")
    # part, first frame, last frame, captions as (from, to, text, centre in phone units, colour, card)
    return [
        ("lock", lock["wake"] - 10, lock["medical"] + 96, [
            (lock["wake"] + 4, lock["wake"] + 96, "모르는 사람의 폰이\n도착했다", 350, WHITE, False),
            (lock["medical"] + 12, lock["medical"] + 999, "긴급 연락처에\n당신의 주소가 있다", 680, INK, False),
        ]),
        ("call", call["home"] + 10, call["answer"] + 14, [
            (call["photo"] + 14, call["ring"] - 6, "문자와 사진을 직접 열어라", 778, INK, False),
            (call["ring"] + 10, call["answer"] - 2, "답하지 않으면\n다시 연락이 온다", 500, WHITE, False),
        ]),
        ("call", call["line3"] - 2, call["line3"] + 68, []),
        ("question", ask["question"] - 22, ask["typed"] + 30, [
            (ask["question"] + 12, ask["choose"] - 2, "뭐라고 답할지\n당신이 정한다", 240, WHITE, True),
        ]),
    ]


def font(size: int, weight: int) -> ImageFont.FreeTypeFont:
    made = ImageFont.truetype(str(ROOT / "assets/fonts/NotoSansKR.ttf"), size)
    made.set_variation_by_axes([weight])
    return made


def text_layer(text: str, centre: float, ink: tuple, card: bool, size: int = 70, weight: int = 700) -> Image.Image:
    layer = Image.new("RGBA", (W, H), (*ink, 0))
    draw = ImageDraw.Draw(layer)
    face = font(size, weight)
    spot = (W / 2, centre * UNIT)
    if card:
        x0, y0, x1, y1 = draw.multiline_textbbox(spot, text, font=face, anchor="mm", align="center", spacing=20)
        draw.rounded_rectangle((x0 - 56, y0 - 44, x1 + 56, y1 + 44), 48, fill=(16, 18, 26, 232))
    draw.multiline_text(spot, text, font=face, fill=(*ink, 255), anchor="mm", align="center", spacing=20)
    return layer


def faded(layer: Image.Image, amount: float) -> Image.Image:
    copy = layer.copy()
    copy.putalpha(layer.getchannel("A").point(lambda a: round(a * amount)))
    return copy


def ease(x: float) -> float:
    x = min(max(x, 0.0), 1.0)
    return x * x * (3 - 2 * x)


def scene_frames(part: str, first: int, last: int, captions: list):
    layers = [(a, min(b, last + 99), text_layer(*rest)) for a, b, *rest in captions]
    for at in range(first, last):
        image = Image.open(RAW / part / f"f{at:08d}.png").convert("RGBA")
        for a, b, layer in layers:
            amount = min(ease((at - a) / 9), ease((b - at) / 9))
            if amount > 0:
                image.alpha_composite(faded(layer, amount))
        yield image.convert("RGB")


def end_frames(count: int):
    """The lock screen's own wallpaper, dimmed, with the title."""
    wall = Image.open(ROOT / "assets/photos/wallpaper.jpg").convert("RGB")
    zoom = max(W / wall.width, H / wall.height)
    wall = wall.resize((round(wall.width * zoom) + 1, round(wall.height * zoom) + 1), Image.Resampling.LANCZOS).crop((0, 0, W, H))
    wall = Image.blend(wall, Image.new("RGB", (W, H), (8, 9, 14)), 0.5).convert("RGBA")
    title = text_layer("수신인", 360, WHITE, False, 176, 700)
    line = text_layer("결말은 하나로 끝나지 않는다", 440, WHITE, False, 52, 500)
    for i in range(count):
        image = wall.copy()
        image.alpha_composite(faded(title, ease((i - 4) / 12)))
        image.alpha_composite(faded(line, ease((i - 16) / 12)))
        yield image.convert("RGB")


def read_wav(part: str) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(RAW / part / "f.wav"), "-f", "f32le", "-ac", "2", "-ar", str(RATE), "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, np.float32).reshape(-1, 2)


def rain(samples: int) -> np.ndarray:
    """Soft rain and a low hum, made here so nothing needs a licence."""
    rng = np.random.default_rng(518)
    t = np.arange(samples) / RATE
    freq = np.fft.rfftfreq(samples, 1 / RATE)
    shape = np.exp(-((np.log2(np.maximum(freq, 1) / 1400)) ** 2) / 3.2)
    out = np.empty((samples, 2), np.float32)
    for side in range(2):
        hiss = np.fft.irfft(np.fft.rfft(rng.standard_normal(samples)) * shape, samples)
        hiss *= 0.010 / hiss.std()
        hum = sum(level * np.sin(2 * np.pi * (pitch + side * 0.15) * t) * (0.75 + 0.25 * np.sin(2 * np.pi * drift * t))
                  for pitch, level, drift in ((55.0, 0.016, 0.07), (82.4, 0.010, 0.11), (110.0, 0.006, 0.05), (130.8, 0.004, 0.09)))
        out[:, side] = hiss + hum
    fade = np.minimum(np.minimum(t / 0.8, (t[-1] - t) / 1.4), 1.0)
    return out * fade[:, None]


def main() -> None:
    parts = scenes()
    tail = 84
    lengths = [last - first for _, first, last, _ in parts] + [tail]
    total = sum(lengths) - DISSOLVE * (len(lengths) - 1)
    print(f"{total / FPS:.2f} seconds")
    if not 15 * FPS <= total <= 30 * FPS:
        sys.exit("App Store previews must run 15 to 30 seconds")

    per = RATE // FPS
    sound = np.zeros((total * per, 2), np.float32)
    start = 0
    for (part, first, last, _), length in zip(parts, lengths):
        clip = read_wav(part)[first * per:last * per].copy()
        ramp = DISSOLVE * per
        clip[:ramp] *= np.linspace(0, 1, ramp)[:, None]
        clip[-ramp:] *= np.linspace(1, 0, ramp)[:, None]
        sound[start * per:start * per + len(clip)] += clip * 0.8
        start += length - DISSOLVE
    sound += rain(len(sound))
    sound *= 0.7 / np.abs(sound).max()
    wav = RAW / "mix.f32"
    sound.astype("<f4").tofile(wav)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    encode = subprocess.Popen([
        "ffmpeg", "-v", "error", "-y",
        "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
        "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", str(wav),
        "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p",
        "-c:v", "libx264", "-profile:v", "high", "-level", "4.0", "-preset", "medium",
        "-b:v", "11M", "-minrate", "11M", "-maxrate", "11M", "-bufsize", "11M", "-x264-params", "nal-hrd=cbr",
        "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
        "-c:a", "aac", "-b:a", "256k", "-ac", "2", "-movflags", "+faststart", str(OUT)], stdin=subprocess.PIPE)
    sources = [scene_frames(*part) for part in parts] + [end_frames(tail)]
    held = []
    for index, source in enumerate(sources):
        frames = lengths[index]
        keep = frames - DISSOLVE if index < len(sources) - 1 else frames
        leaving, held = held, []
        for i, image in enumerate(source):
            if i < len(leaving):
                image = Image.blend(leaving[i], image, ease((i + 1) / (DISSOLVE + 1)))
            if i < keep:
                encode.stdin.write(image.tobytes())
            else:
                held.append(image)
    encode.stdin.close()
    if encode.wait():
        sys.exit("ffmpeg failed")
    print(OUT)


if __name__ == "__main__":
    main()
