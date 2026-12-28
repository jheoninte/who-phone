#!/usr/bin/env python3
"""Place the captured phone screens on App Store canvases with the listing captions."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
RAW = Path("/tmp/store-raw")
FONT = ROOT / "assets/fonts/NotoSansKR.ttf"
SHOTS = [
    ("01_lock", "모르는 사람의 폰이 도착했다"),
    ("02_medical", "긴급 연락처에 당신의 주소가 있다"),
    ("03_thread", "문자와 사진을 직접 열어라"),
    ("04_call", "답하지 않으면 다시 연락이 온다"),
    ("05_choice", "누구에게 줄지 당신이 정한다"),
    ("06_endings", "결말은 하나로 끝나지 않는다"),
]
SIZES = {
    "iphone-6.9": (1320, 2868),
    "iphone-6.3": (1206, 2622),
}


def compose(raw: Image.Image, caption: str, size: tuple[int, int]) -> Image.Image:
    width, height = size
    canvas = Image.new("RGB", size, (11, 12, 16))
    draw = ImageDraw.Draw(canvas)
    title = ImageFont.truetype(str(FONT), 28 if width > 1250 else 26)
    head = ImageFont.truetype(str(FONT), 54 if width > 1250 else 48)
    draw.text((width / 2, 78), "수신인", font=title, fill=(168, 172, 182), anchor="mm")
    draw.text((width / 2, 168), caption, font=head, fill=(255, 255, 255), anchor="mm")
    top = 250
    bottom = 56
    room_h = height - top - bottom
    room_w = width - 72
    scale = min(room_w / raw.width, room_h / raw.height)
    phone = raw.convert("RGB").resize((round(raw.width * scale), round(raw.height * scale)), Image.Resampling.LANCZOS)
    canvas.paste(phone, ((width - phone.width) // 2, top + (room_h - phone.height) // 2))
    return canvas


def main() -> None:
    for folder, size in SIZES.items():
        dest = ROOT / "store" / "screenshots" / folder
        dest.mkdir(parents=True, exist_ok=True)
        for index, (name, caption) in enumerate(SHOTS, start=1):
            raw = Image.open(RAW / f"{name}.png")
            image = compose(raw, caption, size)
            path = dest / f"{index:02d}.png"
            image.save(path, "PNG")
            print(path, image.size, image.mode)


if __name__ == "__main__":
    main()
