"""Writes the game's vector art (app icons, symbols, map).

Run from the project root: python3 tools/make_art.py
"""
import math
import pathlib
import random

ROOT = pathlib.Path(__file__).resolve().parent.parent / "assets"


def save(rel, view, size, body, defs=""):
    path = ROOT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{size[0]}" height="{size[1]}" '
        f'viewBox="0 0 {view[0]} {view[1]}"><defs>{defs}</defs>{body}</svg>\n'
    )


def lin(i, stops, x1=0, y1=0, x2=0, y2=1):
    s = "".join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{a}"/>' for o, c, a in stops)
    return f'<linearGradient id="{i}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{s}</linearGradient>'


def rad(i, stops):
    s = "".join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{a}"/>' for o, c, a in stops)
    return f'<radialGradient id="{i}" cx="0.5" cy="0.5" r="0.5">{s}</radialGradient>'


def rect(x, y, w, h, fill, r=0, extra=""):
    return f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}" fill="{fill}" {extra}/>'


def circ(x, y, r, fill, extra=""):
    return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="{fill}" {extra}/>'


def path(d, fill="none", extra=""):
    return f'<path d="{d}" fill="{fill}" {extra}/>'


def stroke(d, color="#fff", w=2, extra=""):
    return path(d, "none", f'stroke="{color}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" {extra}')


HANDSET = ("M7.2 3.2 L9.6 3 Q10.4 3 10.7 3.8 L11.7 6.7 Q11.9 7.4 11.4 7.9 L9.9 9.4 "
           "Q11.4 12.6 14.6 14.1 L16.1 12.6 Q16.6 12.1 17.3 12.3 L20.2 13.3 Q21 13.6 21 14.4 "
           "L20.8 16.8 Q20.4 20.6 16.8 20.4 Q11.8 20 7.9 16.1 Q4 12.2 3.6 7.2 Q3.4 3.6 7.2 3.2 Z")
CLOUD = "M7 19 Q3 19 3 15.2 Q3 12 6.2 11.5 Q6.8 7 11.2 7 Q14.8 7 16 10.4 Q21 10.4 21 14.8 Q21 19 16.8 19 Z"


def gear(cx, cy, r_out, r_in, teeth):
    pts = []
    for i in range(teeth):
        for frac, r in ((0.0, r_in), (0.18, r_out), (0.42, r_out), (0.6, r_in)):
            a = 2 * math.pi * (i + frac) / teeth
            pts.append(f"{cx + r * math.cos(a):.2f} {cy + r * math.sin(a):.2f}")
    return "M" + " L".join(pts) + " Z"


def app_icons():
    def icon(name, top, bottom, body, defs=""):
        save(f"icons/{name}.svg", (120, 120), (256, 256),
             rect(0, 0, 120, 120, "url(#bg)", 27) + f'<g clip-path="url(#shape)">{body}</g>',
             lin("bg", [(0, top, 1), (1, bottom, 1)]) + defs
             + '<clipPath id="shape"><rect width="120" height="120" rx="27"/></clipPath>')

    icon("messages", "#6bf07f", "#0bbd2b",
         path("M60 25 C35 25 18 40 18 58 C18 69 24 78 34 84 C33 91 29 96 25 99 C35 99 43 95 48 90 "
              "C52 91 56 91 60 91 C85 91 102 76 102 58 C102 40 85 25 60 25 Z", "#fff"))
    icon("phone", "#6bf07f", "#0bbd2b",
         f'<g transform="translate(13 14) scale(3.85)">{path(HANDSET, "#fff")}</g>')
    icon("photos", "#ffffff", "#e9eef5",
         rect(18, 26, 84, 68, "url(#sky)", 10) + circ(82, 44, 8, "#fff4c2")
         + path("M18 84 L44 54 L64 76 L76 64 L102 88 Q102 94 92 94 L28 94 Q18 94 18 84 Z", "#2c6e8f")
         + path("M18 86 L38 70 L62 94 L28 94 Q18 94 18 86 Z", "#1d4f6c"),
         lin("sky", [(0, "#ff9f5a", 1), (1, "#ffd9a0", 1)]))
    icon("camera", "#e6e7ea", "#b9bcc3",
         path("M22 42 Q22 34 30 34 L42 34 L48 26 L72 26 L78 34 L90 34 Q98 34 98 42 L98 82 Q98 90 90 90 "
              "L30 90 Q22 90 22 82 Z", "#2a2b30")
         + circ(60, 61, 20, "#e2e4e8") + circ(60, 61, 15, "#2a2b30") + circ(55, 56, 4, "#7d8696")
         + circ(87, 45, 3.5, "#ffcf3f"))
    icon("notes", "#ffffff", "#f3f2ee",
         path("M0 27 Q0 0 27 0 L93 0 Q120 0 120 27 L120 38 L0 38 Z", "#ffcc2f")
         + rect(0, 38, 120, 1.5, "#d9d4c4")
         + "".join(rect(20, y, w, 3, "#c9c8c4", 1.5) for y, w in ((56, 80), (73, 80), (90, 52))))
    icon("settings", "#a9adb5", "#6d7179",
         path(gear(60, 60, 42, 35, 16), "#e8eaee") + circ(60, 60, 25, "#7b8089") + circ(60, 60, 19, "#e8eaee")
         + "".join(stroke(f"M60 60 L{60 + 24 * math.cos(a):.1f} {60 + 24 * math.sin(a):.1f}", "#7b8089", 5)
                   for a in (math.pi / 2, math.pi / 2 + 2.094, math.pi / 2 + 4.189))
         + circ(60, 60, 7, "#7b8089"))
    icon("map", "#eef3e4", "#d6e6c8",
         path("M0 78 L120 40 L120 93 Q120 120 93 120 L27 120 Q0 120 0 93 Z", "#a9d4f5")
         + stroke("M-6 66 L126 26", "#fff", 14) + stroke("M34 -6 L62 126", "#ffd25e", 11)
         + path("M78 22 C64 22 55 32 55 44 C55 60 78 82 78 82 C78 82 101 60 101 44 C101 32 92 22 78 22 Z", "#f0453a")
         + circ(78, 44, 9, "#fff"))
    icon("mail", "#4fc0ff", "#1769f0",
         rect(20, 34, 80, 54, "#fff", 9)
         + stroke("M24 40 L55 65 Q60 69 65 65 L96 40", "#3c93f5", 4.5))
    icon("cloud", "#ffffff", "#dbe9fb",
         f'<g transform="translate(6 4) scale(4.5)">{path(CLOUD, "url(#c)")}</g>',
         lin("c", [(0, "#6cc4ff", 1), (1, "#2a7df2", 1)]))
    icon("weather", "#2f6fc4", "#79b8ee",
         circ(46, 48, 19, "#ffd84d")
         + f'<g transform="translate(26 26) scale(3.4)">{path(CLOUD, "#fff")}</g>')
    icon("calculator", "#3a3a3d", "#1b1b1d",
         rect(24, 18, 72, 22, "#6d6e73", 6)
         + "".join(circ(33 + c * 18, 56 + r * 18, 6.8, "#ff9f0a" if c == 3 else "#d5d6da")
                   for r in range(3) for c in range(4)))
    icon("browser", "#38c5e8", "#1467d8",
         circ(60, 60, 37, "none", 'stroke="#fff" stroke-width="5"')
         + stroke("M23 60 L97 60 M60 23 Q36 60 60 97 M60 23 Q84 60 60 97", "#fff", 4.5))
    icon("clock", "#2b2b2f", "#0f0f11",
         circ(60, 60, 41, "#fff")
         + "".join(stroke(f"M{60 + 33 * math.cos(a):.1f} {60 + 33 * math.sin(a):.1f} L{60 + 37 * math.cos(a):.1f} {60 + 37 * math.sin(a):.1f}", "#1c1c1e", 3)
                   for a in [i * math.pi / 6 for i in range(12)])
         + stroke("M60 60 L43 50", "#1c1c1e", 5.5) + stroke("M60 60 L60 32", "#1c1c1e", 4) + stroke("M60 66 L60 30", "#ff9f0a", 1.8)
         + circ(60, 60, 3.6, "#ff9f0a"))
    icon("feed", "#fbf3e4", "#ead9bb",
         rect(24, 40, 72, 42, "#b98a3e", 6) + rect(27, 43, 66, 36, "#d6a957", 4)
         + circ(34, 61, 2.6, "#5a3f16") + circ(86, 61, 2.6, "#5a3f16")
         + path("M60 72 C51 65 47 61 47 56.5 C47 53 49.6 51 52.6 51 C55.4 51 58.4 52.4 60 55 C61.6 52.4 64.6 51 67.4 51 C70.4 51 73 53 73 56.5 C73 61 69 65 60 72 Z", "#fff"))
    icon("voice", "#ffffff", "#eceef2",
         "".join(rect(x, 60 - h / 2, 5, h, "#ff3b30" if x == 57.5 else "#1c1c1e", 2.5)
                 for x, h in ((21.5, 12), (30.5, 26), (39.5, 46), (48.5, 30), (57.5, 62), (66.5, 40), (75.5, 24), (84.5, 34), (93.5, 10))))
    icon("contacts", "#f4f1ec", "#d9d3c8",
         rect(28, 24, 64, 72, "#fff", 9) + rect(28, 24, 12, 72, "#b9b2a5", 5)
         + circ(66, 51, 10.5, "#8d8678") + path("M46 82 Q47 66 66 66 Q85 66 86 82 Z", "#8d8678")
         + "".join(rect(92, y, 5, 14, c, 2) for y, c in ((32, "#ff9f0a"), (50, "#34a5f8"), (68, "#5ac466"))))
    icon("market", "#ffb347", "#f2711c",
         path("M30 46 L90 46 L95 92 Q95.5 98 89 98 L31 98 Q24.5 98 25 92 Z", "#fff")
         + stroke("M45 54 L45 40 Q45 25 60 25 Q75 25 75 40 L75 54", "#fff", 6)
         + stroke("M47 74 Q60 85 73 74", "#f2711c", 5))


def symbols():
    def sym(name, body):
        save(f"symbols/{name}.svg", (24, 24), (96, 96), body)

    sym("back", stroke("M15 4.5 L7.5 12 L15 19.5", w=2.4))
    sym("forward", stroke("M9 5 L16 12 L9 19", w=2.4))
    sym("plus", stroke("M12 5 L12 19", w=2.2) + stroke("M5 12 L19 12", w=2.2))
    sym("phone", path(HANDSET, "#fff"))
    sym("hangup", f'<g transform="rotate(135 12 12)">{path(HANDSET, "#fff")}</g>')
    sym("wifi", stroke("M3.2 9.6 Q12 2 20.8 9.6", w=2.6) + stroke("M6.7 13.3 Q12 8.8 17.3 13.3", w=2.6)
        + circ(12, 17.6, 2.1, "#fff"))
    sym("bluetooth", stroke("M7 7.5 L17 16.5 L12 21 L12 3 L17 7.5 L7 16.5", w=1.9))
    sym("torch", path("M7 3 L17 3 L17 6 L14.5 10 L14.5 20 Q14.5 21.5 13 21.5 L11 21.5 Q9.5 21.5 9.5 20 L9.5 10 L7 6 Z", "#fff")
        + rect(11, 12, 2, 4, "#5a5d66", 1))
    sym("camera", path("M3 8.6 Q3 6.8 4.8 6.8 L7.4 6.8 L9 4.6 L15 4.6 L16.6 6.8 L19.2 6.8 Q21 6.8 21 8.6 L21 17.4 "
                       "Q21 19.2 19.2 19.2 L4.8 19.2 Q3 19.2 3 17.4 Z", "#fff")
        + circ(12, 12.8, 4, "#5a5d66") + circ(12, 12.8, 2.6, "#fff"))
    sym("lock", stroke("M8 11 L8 7.6 Q8 3.6 12 3.6 Q16 3.6 16 7.6 L16 11", w=2) + rect(5.6, 10.6, 12.8, 10, "#fff", 2.6))
    sym("bell_off", path("M12 3 Q17 3 17 9 L17 13 L19 16.6 L5 16.6 L7 13 L7 9 Q7 3 12 3 Z", "#fff")
        + path("M9.6 18.4 L14.4 18.4 Q14 20.8 12 20.8 Q10 20.8 9.6 18.4 Z", "#fff")
        + stroke("M4 3.6 L20 20.4", "#fff", 1.8))
    sym("moon", path("M19.6 14.6 A8 8 0 1 1 9.4 4.4 A6.4 6.4 0 0 0 19.6 14.6 Z", "#fff"))
    sym("sun", circ(12, 12, 4.4, "#fff")
        + "".join(stroke(f"M{12 + 7 * math.cos(a):.2f} {12 + 7 * math.sin(a):.2f} L{12 + 9.6 * math.cos(a):.2f} {12 + 9.6 * math.sin(a):.2f}", w=1.8)
                  for a in [i * math.pi / 4 for i in range(8)]))
    sym("speaker", path("M4 9.4 L7.6 9.4 L12 5.4 L12 18.6 L7.6 14.6 L4 14.6 Z", "#fff")
        + stroke("M15 9 Q17.4 12 15 15", w=1.8) + stroke("M17.8 6.6 Q21.8 12 17.8 17.4", w=1.8))
    sym("mic", rect(9, 3, 6, 11, "#fff", 3) + stroke("M6 11.4 Q6 17 12 17 Q18 17 18 11.4 M12 17 L12 20.6 M9 20.6 L15 20.6", w=1.8))
    sym("send", stroke("M12 19 L12 5.6 M6.4 11 L12 5.4 L17.6 11", w=2.8))
    sym("delete", stroke("M8.4 5.6 L20 5.6 Q21.4 5.6 21.4 7 L21.4 17 Q21.4 18.4 20 18.4 L8.4 18.4 L2.6 12 Z", w=1.7)
        + stroke("M11.4 9.4 L16.6 14.6 M16.6 9.4 L11.4 14.6", w=1.7))
    sym("trash", stroke("M4.6 6.6 L19.4 6.6 M9.4 6.6 L9.4 4 L14.6 4 L14.6 6.6 M6.4 6.6 L7.4 20 L16.6 20 L17.6 6.6 M10.2 10 L10.4 16.6 M13.8 10 L13.6 16.6", w=1.6))
    sym("pin", path("M12 2.6 C7.8 2.6 5 5.6 5 9.4 C5 14.4 12 21.4 12 21.4 C12 21.4 19 14.4 19 9.4 C19 5.6 16.2 2.6 12 2.6 Z", "#fff")
        + circ(12, 9.4, 2.7, "#f0453a"))
    sym("location", path("M20.6 3.4 L13.4 20.6 L11 13 L3.4 10.6 Z", "#fff"))
    sym("person", circ(12, 8.4, 4.4, "#fff") + path("M3.6 21 Q4 14.4 12 14.4 Q20 14.4 20.4 21 Z", "#fff"))
    sym("missed", stroke("M4 7 L11 14 L20 5 M14.6 5 L20 5 L20 10.4", w=2))
    sym("file", path("M6 3 L14 3 L19 8 L19 21 L6 21 Z", "#fff") + stroke("M9 12 L16 12 M9 15.6 L16 15.6", "#4a90e8", 1.4))
    sym("info", circ(12, 12, 9.6, "none", 'stroke="#fff" stroke-width="1.8"') + circ(12, 7.6, 1.3, "#fff") + stroke("M12 11 L12 17", w=2))
    sym("clock", circ(12, 12, 9.4, "#fff") + stroke("M12 6.6 L12 12 L16 14", "#1c1c1e", 1.8))
    sym("keypad", "".join(circ(5.5 + c * 6.5, 5.5 + r * 6.5, 2.1, "#fff") for r in range(3) for c in range(3)))
    sym("power", stroke("M12 3 L12 11 M7 6 Q3.4 9 3.4 13 Q3.8 20.6 12 20.8 Q20.2 20.6 20.6 13 Q20.6 9 17 6", w=2.2))
    save("symbols/tail.svg", (20, 20), (60, 60), path("M6 0 C6 10 9 16 19 19 C11 21 3 18 0 13 L0 0 Z", "#fff"))
    # Hides the square screen corner: transparent inside r=54, bezel to r=66, desk colour beyond that.
    save("symbols/corner.svg", (56, 56), (224, 224),
         path("M0 0 H56 V0 A56 56 0 0 0 0 56 Z", "#0d0e12") + path("M56 -10 A66 66 0 0 0 -10 56 L2 56 A54 54 0 0 1 56 2 Z", "#050506"))
    sym("cloud", path(CLOUD, "#fff"))
    sym("heart", path("M12 20.4 C5 15.6 3 12 3 8.8 C3 6 5 4.2 7.4 4.2 C9.4 4.2 11 5.2 12 7 C13 5.2 14.6 4.2 16.6 4.2 C19 4.2 21 6 21 8.8 C21 12 19 15.6 12 20.4 Z", "#fff"))


def blocks(seed):
    body = rect(0, 0, 720, 640, "#f2efe9")
    rnd = random.Random(seed)
    for gx in range(12):
        for gy in range(8):
            x, y = gx * 62 + 6, gy * 62 + 6
            if rnd.random() < 0.82:
                w, h = rnd.uniform(26, 48), rnd.uniform(26, 46)
                body += rect(x + rnd.uniform(0, 8), y + rnd.uniform(0, 8), w, h, rnd.choice(["#e6e1d8", "#e2ddd3", "#eae5dc"]), 3)
    return body


def city_map():
    body = blocks(12)
    body += path("M470 60 Q560 30 620 90 Q650 160 580 190 Q500 200 474 140 Z", "#c5e3b4")
    body += path("M40 250 L120 240 L130 320 L50 330 Z", "#cfe8c0")
    body += path("M-10 540 Q200 490 380 530 T730 510 L730 650 L-10 650 Z", "#a6d3f2")
    for d, w in (("M-10 120 L730 96", 7), ("M-10 300 L730 330", 7), ("M-10 430 L730 440", 7), ("M90 -10 L120 520", 7),
                 ("M330 -10 L346 510", 7), ("M560 -10 L520 510", 6), ("M660 -10 L640 505", 7)):
        body += stroke(d, "#d8d2c6", w + 3) + stroke(d, "#ffffff", w)
    for d, w in (("M-10 200 L730 214", 13), ("M210 -10 L232 520", 13), ("M452 -10 Q470 260 430 512", 15)):
        body += stroke(d, "#e8b84a", w + 3) + stroke(d, "#ffdf8e", w)
    body += stroke("M-10 482 Q200 452 380 482 T730 470", "#e0a33e", 12) + stroke("M-10 482 Q200 452 380 482 T730 470", "#ffd070", 9)
    body += stroke("M228 520 L250 650", "#d8d2c6", 13) + stroke("M228 520 L250 650", "#fff", 10)
    save("photos/city_map.svg", (720, 640), (1440, 1280), body)


def lost_map():
    body = blocks(31)
    body += path("M560 40 Q640 10 700 70 Q730 150 660 190 Q590 210 552 150 Q530 90 560 40 Z", "#c5e3b4")
    body += path("M-10 520 Q60 470 90 540 Q110 610 40 650 L-10 650 Z", "#c5e3b4")
    body += stroke("M424 -10 Q400 160 440 300 T410 650", "#a6d3f2", 34)
    for d, w in (("M-10 90 L730 120", 7), ("M-10 250 L730 230", 7), ("M-10 560 L730 540", 7), ("M70 -10 L96 650", 7),
                 ("M300 -10 L286 650", 7), ("M520 -10 L548 650", 6), ("M650 -10 L668 650", 7)):
        body += stroke(d, "#d8d2c6", w + 3) + stroke(d, "#ffffff", w)
    for d, w in (("M-10 420 L730 352", 13), ("M190 -10 L176 650", 13)):
        body += stroke(d, "#e8b84a", w + 3) + stroke(d, "#ffdf8e", w)
    line = "M-10 500 L110 474 Q190 452 250 380 L470 210 Q520 172 600 160 L730 148"
    body += stroke(line, "#ffffff", 9) + stroke(line, "#b5651d", 5)
    save("photos/lost_map.svg", (720, 640), (1440, 1280), body)


def dorm_map():
    body = blocks(47)
    body += path("M70 70 L250 70 L250 230 L70 230 Z", "#d5e4c8")
    body += path("M430 360 L680 360 L680 560 L430 560 Z", "#d7e0ea")
    for d, w in (("M-10 280 L730 270", 7), ("M-10 470 L730 490", 7), ("M180 -10 L200 650", 7),
                 ("M520 -10 L500 650", 7)):
        body += stroke(d, "#d8d2c6", w + 3) + stroke(d, "#ffffff", w)
    body += stroke("M-10 150 L730 170", "#e8b84a", 16) + stroke("M-10 150 L730 170", "#ffdf8e", 13)
    save("photos/dorm_map.svg", (720, 640), (1440, 1280), body)


def taxi_map():
    body = blocks(63)
    body += path("M-10 430 Q180 390 360 430 T730 410 L730 650 L-10 650 Z", "#a6d3f2")
    for d, w in (("M-10 120 L730 100", 7), ("M-10 300 L730 320", 7), ("M120 -10 L140 650", 7),
                 ("M400 -10 L380 650", 7), ("M620 -10 L640 650", 6)):
        body += stroke(d, "#d8d2c6", w + 3) + stroke(d, "#ffffff", w)
    body += stroke("M-10 220 L730 200", "#e8b84a", 16) + stroke("M-10 220 L730 200", "#ffdf8e", 13)
    body += stroke("M40 560 L700 520", "#d8d2c6", 10) + stroke("M40 560 L700 520", "#fff", 7)
    save("photos/taxi_map.svg", (720, 640), (1440, 1280), body)


if __name__ == "__main__":
    app_icons()
    symbols()
    city_map()
    lost_map()
    dorm_map()
    taxi_map()
