"""Writes the game's vector art (app icons, symbols, wallpaper, map, photo scenes).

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


def symbols():
    def sym(name, body):
        save(f"symbols/{name}.svg", (24, 24), (96, 96), body)

    sym("back", stroke("M15 4.5 L7.5 12 L15 19.5", w=2.4))
    sym("forward", stroke("M9 5 L16 12 L9 19", w=2.4))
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


def wallpaper():
    rnd = random.Random(302)
    defs = lin("sky", [(0, "#0b1430", 1), (0.45, "#1d2450", 1), (0.72, "#3b2b55", 1), (1, "#120f22", 1)])
    colors = ["#ffb35c", "#ff7a59", "#ffd98a", "#7fb2ff", "#c78bff", "#ff9fb0"]
    for i, c in enumerate(colors):
        defs += rad(f"b{i}", [(0, c, 0.55), (0.72, c, 0.4), (0.9, c, 0.26), (1, c, 0)])
        defs += rad(f"g{i}", [(0, c, 0.42), (1, c, 0)])
    defs += rad("drop", [(0, "#ffffff", 0.02), (0.75, "#cfe0ff", 0.10), (1, "#ffffff", 0.34)])
    body = rect(0, 0, 390, 844, "url(#sky)")
    for _ in range(9):
        i = rnd.randrange(6)
        body += circ(rnd.uniform(-20, 410), rnd.uniform(440, 760), rnd.uniform(90, 170), f"url(#g{i})")
    for _ in range(34):
        i = rnd.choice([0, 0, 1, 2, 2, 3, 4, 5])
        body += circ(rnd.uniform(-10, 400), rnd.gauss(600, 85), rnd.uniform(9, 34), f"url(#b{i})")
    for _ in range(120):
        r = abs(rnd.gauss(0, 2.2)) + 0.8
        x, y = rnd.uniform(0, 390), rnd.uniform(0, 844)
        body += f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{r:.1f}" ry="{r * 1.2:.1f}" fill="url(#drop)"/>'
    for _ in range(9):
        x, y, h = rnd.uniform(10, 380), rnd.uniform(0, 560), rnd.uniform(60, 190)
        body += rect(x, y, 2.2, h, "#cfe0ff", 1.1, 'fill-opacity="0.09"')
        body += f'<ellipse cx="{x + 1:.1f}" cy="{y + h:.1f}" rx="3.4" ry="4.6" fill="url(#drop)"/>'
    save("photos/wallpaper.svg", (390, 844), (780, 1688), body, defs)


def city_map():
    body = rect(0, 0, 720, 640, "#f2efe9")
    rnd = random.Random(12)
    for gx in range(12):
        for gy in range(8):
            x, y = gx * 62 + 6, gy * 62 + 6
            if rnd.random() < 0.82:
                w, h = rnd.uniform(26, 48), rnd.uniform(26, 46)
                body += rect(x + rnd.uniform(0, 8), y + rnd.uniform(0, 8), w, h, rnd.choice(["#e6e1d8", "#e2ddd3", "#eae5dc"]), 3)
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


def phone_on(cx, cy, w, h, angle, glow):
    return (f'<g transform="rotate({angle} {cx} {cy})">' + rect(cx - w / 2 - 1, cy - h / 2 + 2, w + 4, h + 3, "#000", w * 0.16, 'fill-opacity="0.45"')
            + rect(cx - w / 2, cy - h / 2, w, h, "#17181c", w * 0.16)
            + rect(cx - w / 2 + w * 0.05, cy - h / 2 + w * 0.05, w * 0.9, h - w * 0.1, f"url(#{glow})", w * 0.12)
            + rect(cx - w * 0.16, cy - h / 2 + w * 0.1, w * 0.32, w * 0.09, "#000", w * 0.045) + "</g>")


def photos():
    V, S = (300, 400), (750, 1000)
    screen = lin("scr", [(0, "#a9c4ff", 1), (0.5, "#5568b8", 1), (1, "#7b5c96", 1)])

    # 창밖: the building opposite, one lit window, rain.
    rnd = random.Random(1842)
    defs = lin("sky", [(0, "#070b18", 1), (1, "#1a2238", 1)]) + rad("lit", [(0, "#ffca6a", 0.75), (1, "#ffca6a", 0)])
    defs += rad("lamp", [(0, "#ffb15a", 0.7), (1, "#ffb15a", 0)]) + lin("wall", [(0, "#23283a", 1), (1, "#141826", 1)])
    defs += lin("road", [(0, "#10131d", 1), (1, "#1d2232", 1)]) + lin("ref", [(0, "#ffc062", 0.4), (1, "#ffc062", 0)])
    b = rect(0, 0, 300, 400, "url(#sky)") + rect(0, 120, 46, 220, "#0c101b") + rect(250, 90, 50, 250, "#0d111d")
    b += rect(44, 40, 208, 292, "url(#wall)") + rect(40, 34, 216, 9, "#2d3348")
    for r in range(5):
        b += rect(44, 92 + r * 54, 208, 3, "#0e111b")
        for c in range(4):
            x, y = 58 + c * 48, 54 + r * 54
            on = r == 2 and c == 2
            b += rect(x - 2, y - 2, 36, 34, "#0b0e17", 1) + rect(x, y, 32, 30, "#ffd27a" if on else rnd.choice(["#1a2136", "#182033", "#1e2640"]))
            b += rect(x + 15, y, 2, 30, "#0b0e17")
            if on:
                b += path(f"M{x} {y} L{x + 9} {y} L{x + 7} {y + 30} L{x} {y + 30} Z", "#e9a94c") + circ(x + 16, y + 15, 58, "url(#lit)")
            elif rnd.random() < 0.4:
                b += rect(x, y, 32, rnd.uniform(6, 20), "#28314c")
    b += rect(0, 330, 300, 70, "url(#road)") + rect(168, 332, 20, 62, "url(#ref)") + rect(18, 210, 3, 124, "#07090f")
    b += circ(20, 208, 62, "url(#lamp)") + circ(20, 208, 5, "#ffe3b0") + rect(8, 334, 26, 58, "url(#ref)")
    for _ in range(90):
        x, y, l = rnd.uniform(0, 300), rnd.uniform(-10, 390), rnd.uniform(8, 24)
        b += stroke(f"M{x:.0f} {y:.0f} L{x - l * 0.16:.1f} {y + l:.1f}", "#c7d6f5", 0.7, f'stroke-opacity="{rnd.uniform(0.1, 0.38):.2f}"')
    save("photos/window.svg", V, S, b, defs)

    # 현관 앞: corridor, steel door, phone on the floor.
    defs = lin("w", [(0, "#8d8672", 1), (0.6, "#6a6455", 1), (1, "#474237", 1)]) + lin("d", [(0, "#5f7468", 1), (1, "#33443d", 1)], 0, 0, 1, 1)
    defs += lin("f", [(0, "#5b564b", 1), (1, "#2a2823", 1)]) + rad("l", [(0, "#fff0c4", 0.6), (1, "#fff0c4", 0)]) + screen
    defs += rad("pg", [(0, "#8fb0ff", 0.55), (1, "#8fb0ff", 0)]) + lin("side", [(0, "#000", 0.6), (1, "#000", 0)], 0, 0, 1, 0)
    b = rect(0, 0, 300, 400, "url(#w)") + rect(66, 34, 168, 270, "#2b2a26") + rect(72, 40, 156, 264, "url(#d)")
    b += rect(86, 56, 128, 96, "#4d6156", 2, 'fill-opacity="0.7"') + rect(86, 168, 128, 118, "#4d6156", 2, 'fill-opacity="0.7"')
    b += circ(150, 104, 4.5, "#1c2622") + circ(150, 104, 2.4, "#9fb0a8")
    b += rect(200, 164, 17, 48, "#17181b", 4) + rect(203, 168, 11, 14, "#30343c", 2) + circ(208.5, 175, 1.6, "#5fe08a") + rect(194, 196, 24, 6, "#b9bcc0", 3)
    b += rect(122, 62, 56, 24, "#e9e4d4", 2) + rect(0, 300, 300, 100, "url(#f)") + rect(0, 298, 300, 5, "#38352e")
    for x in (-60, 20, 100, 180, 260, 340):
        b += stroke(f"M{150 + (x - 150) * 0.72:.0f} 303 L{x} 400", "#23211d", 1.2)
    b += rect(0, 344, 300, 1.4, "#23211d") + rect(94, 306, 112, 15, "#4a3a2e", 2)
    b += circ(150, 6, 190, "url(#l)") + circ(154, 352, 64, "url(#pg)") + phone_on(154, 350, 32, 62, 74, "scr") + rect(0, 0, 70, 400, "url(#side)")
    save("photos/door.svg", V, S, b, defs)

    # 충전 케이블: phone from above with the cable wound around it.
    defs = lin("t", [(0, "#4b463e", 1), (1, "#282521", 1)], 0, 0, 1, 1) + screen + rad("pg", [(0, "#8fb0ff", 0.5), (1, "#8fb0ff", 0)])
    b = rect(0, 0, 300, 400, "url(#t)")
    for i in range(5):
        b += rect(0, i * 92 + 20, 300, 1.6, "#1f1d19") + rect((i * 77) % 260 + 20, i * 92 + 20, 1.6, 92, "#1f1d19")
    b += circ(150, 190, 170, "url(#pg)") + phone_on(150, 186, 124, 252, -8, "scr")
    for i, y in enumerate((132, 152, 172, 236, 252)):
        b += stroke(f"M72 {y + 13} Q150 {y - 14 + i} 232 {y - 9}", "#000", 6.4, 'stroke-opacity="0.35"')
        b += stroke(f"M72 {y + 10} Q150 {y - 17 + i} 232 {y - 12}", "#e9e9e6", 5) + stroke(f"M72 {y + 9} Q150 {y - 18 + i} 232 {y - 13}", "#fff", 1.4)
    b += stroke("M232 240 C284 262 270 330 206 330 C150 330 96 338 92 376", "#000", 7, 'stroke-opacity="0.3"')
    b += stroke("M232 237 C284 258 270 326 206 326 C150 326 96 334 92 372", "#e9e9e6", 5)
    b += rect(83, 362, 18, 26, "#f4f4f2", 4) + rect(87, 386, 10, 12, "#b9bcc0", 1.5)
    save("photos/cable.svg", V, S, b, defs)

    # 메모 사진: paper on a desk. The handwriting is drawn at runtime.
    defs = lin("wd", [(0, "#6f4f37", 1), (1, "#3e2b1f", 1)], 0, 0, 1, 1) + lin("p", [(0, "#fbf7ea", 1), (1, "#ddd4bd", 1)], 0, 0, 1, 1)
    defs += rad("l", [(0, "#ffe9b8", 0.5), (1, "#ffe9b8", 0)])
    b = rect(0, 0, 300, 400, "url(#wd)")
    for i in range(16):
        b += stroke(f"M0 {i * 27 + 6} Q120 {i * 27 + rnd.uniform(-8, 16):.0f} 300 {i * 27 + rnd.uniform(-4, 14):.0f}", "#2f2017", rnd.uniform(0.6, 1.8), 'stroke-opacity="0.45"')
    b += '<g transform="rotate(-4 150 200)">' + rect(50, 62, 210, 278, "#000", 2, 'fill-opacity="0.35"') + rect(44, 54, 210, 278, "url(#p)", 2)
    b += "".join(rect(58, 98 + i * 30, 182, 0.9, "#a9b6c9", 0, 'fill-opacity="0.6"') for i in range(8)) + rect(74, 54, 0.9, 278, "#d98c8c", 0, 'fill-opacity="0.7"') + "</g>"
    b += f'<g transform="rotate(38 236 330)">{rect(180, 324, 124, 10, "#1c2f55", 5)}{rect(180, 324, 26, 10, "#c9ccd2", 4)}</g>' + circ(80, 60, 190, "url(#l)")
    save("photos/paper.svg", V, S, b, defs)

    # 버스 창: reflection over city lights.
    rnd = random.Random(1831)
    defs = lin("n", [(0, "#0a1120", 1), (1, "#1c2438", 1)]) + lin("fr", [(0, "#30343b", 1), (1, "#15171b", 1)])
    defs += rad("face", [(0, "#c79c82", 0.5), (0.7, "#a77d68", 0.34), (1, "#7b5a4c", 0)])
    for i, c in enumerate(("#ffb35c", "#ff6d5a", "#8fc0ff", "#ffe2a0")):
        defs += rad(f"b{i}", [(0, c, 0.7), (0.75, c, 0.5), (1, c, 0)])
    b = rect(0, 0, 300, 400, "url(#n)")
    for _ in range(40):
        b += circ(rnd.uniform(10, 290), rnd.gauss(210, 50), rnd.uniform(4, 17), f"url(#b{rnd.randrange(4)})")
    b += path("M116 400 Q108 300 158 286 Q142 270 142 236 Q142 176 188 176 Q236 176 236 238 Q236 272 218 288 Q270 304 280 400 Z", "#0c0f16", 'fill-opacity="0.62"')
    b += f'<ellipse cx="184" cy="236" rx="38" ry="48" fill="url(#face)"/>'
    b += path("M144 226 Q142 168 190 168 Q242 170 238 240 L234 290 Q226 250 224 220 Q190 214 166 200 Q150 208 148 250 L142 286 Q138 256 144 226 Z", "#080a10", 'fill-opacity="0.72"')
    b += circ(170, 238, 2.6, "#0a0a0e", 'fill-opacity="0.7"') + circ(198, 238, 2.6, "#0a0a0e", 'fill-opacity="0.7"') + stroke("M176 264 Q184 267 192 264", "#4a2f2a", 2, 'stroke-opacity="0.6"')
    for _ in range(46):
        x, y, l = rnd.uniform(0, 300), rnd.uniform(20, 350), rnd.uniform(5, 26)
        b += stroke(f"M{x:.0f} {y:.0f} L{x - l:.0f} {y + l * 0.34:.0f}", "#dbe6ff", 0.9, f'stroke-opacity="{rnd.uniform(0.12, 0.42):.2f}"')
    b += rect(0, 0, 300, 24, "url(#fr)") + rect(0, 352, 300, 48, "url(#fr)") + rect(0, 0, 16, 400, "#1b1e23") + rect(0, 350, 300, 3, "#474c55")
    b += rect(238, 24, 6, 34, "#8a8f98") + path("M224 58 L258 58 L252 88 L230 88 Z", "none", 'stroke="#e0a63a" stroke-width="6" stroke-linejoin="round"')
    save("photos/bus.svg", V, S, b, defs)

    # 빈 방: one lamp left on.
    defs = lin("w", [(0, "#1a1720", 1), (1, "#2a232a", 1)]) + lin("f", [(0, "#332822", 1), (1, "#15110f", 1)]) + rad("l", [(0, "#ffcf7d", 0.85), (0.35, "#ffb655", 0.34), (1, "#ffb655", 0)])
    defs += lin("cu", [(0, "#3a3a4c", 1), (1, "#20202c", 1)], 0, 0, 1, 0) + lin("ng", [(0, "#121a30", 1), (1, "#26304c", 1)])
    b = rect(0, 0, 300, 400, "url(#w)") + rect(0, 276, 300, 124, "url(#f)") + rect(0, 272, 300, 5, "#3c3131")
    for x in (-120, -20, 70, 150, 230, 320, 420):
        b += stroke(f"M{150 + (x - 150) * 0.6:.0f} 277 L{x} 400", "#0f0c0a", 1)
    b += rect(38, 70, 104, 118, "#0b0c12") + rect(43, 75, 45, 108, "url(#ng)") + rect(92, 75, 45, 108, "url(#ng)") + rect(26, 62, 30, 142, "url(#cu)") + rect(128, 62, 28, 142, "url(#cu)")
    b += path("M30 252 L176 252 L196 306 L18 306 Z", "#3d3a48") + path("M30 252 L176 252 L178 262 L28 262 Z", "#54506a") + rect(18, 304, 178, 22, "#231f29") + path("M42 240 Q70 232 92 242 L92 256 L42 256 Z", "#716d86")
    b += rect(232, 250, 48, 4, "#5a4433") + rect(236, 254, 4, 60, "#3e2f24") + rect(272, 254, 4, 60, "#3e2f24") + rect(254, 212, 4, 38, "#7b6a55") + path("M240 180 L272 180 L282 214 L230 214 Z", "#ffe0a0")
    b += circ(256, 206, 150, "url(#l)") + circ(256, 330, 70, "url(#l)", 'fill-opacity="0.35"')
    save("photos/room.svg", V, S, b, defs)

    # 안에서: the same door seen from inside, mail on the shoe shelf.
    defs = lin("w", [(0, "#2a2629", 1), (1, "#3b3231", 1)]) + lin("d", [(0, "#66786e", 1), (1, "#33413a", 1)], 1, 0, 0, 1) + rad("l", [(0, "#ffc873", 0.6), (1, "#ffc873", 0)])
    defs += lin("f", [(0, "#4b433d", 1), (1, "#1c1816", 1)]) + lin("sh", [(0, "#7a5a3f", 1), (1, "#3f2d20", 1)])
    b = rect(0, 0, 300, 400, "url(#w)") + rect(112, 30, 148, 276, "#1a1819") + rect(118, 36, 136, 270, "url(#d)") + rect(118, 36, 136, 270, "none", 0, 'stroke="#25302b" stroke-width="3"')
    b += circ(186, 110, 5, "#1b2320") + circ(186, 110, 2.4, "#c4d2ca") + rect(124, 160, 20, 58, "#1b1c20", 4) + circ(134, 176, 5, "#7e858f") + rect(128, 194, 34, 6, "#c0c3c8", 3)
    b += rect(126, 128, 30, 3, "#d9c37a", 1) + rect(152, 124, 5, 11, "#d9c37a", 1) + rect(0, 302, 300, 98, "url(#f)") + rect(92, 326, 208, 74, "#6d675f") + rect(92, 326, 208, 3, "#938b80")
    b += path("M132 352 Q150 340 166 352 L168 366 L128 366 Z", "#e7e3da") + path("M176 352 Q194 340 210 352 L212 366 L172 366 Z", "#e7e3da")
    b += rect(0, 208, 84, 124, "url(#sh)") + rect(0, 204, 90, 8, "#8f6b4c") + rect(4, 262, 78, 2, "#2c1f16") + rect(38, 234, 10, 3, "#d2c3a4") + rect(38, 290, 10, 3, "#d2c3a4")
    b += path("M8 186 L70 180 L76 204 L6 204 Z", "#f1ecdf") + stroke("M10 187 L40 197 L70 181", "#c9c1ac", 1) + circ(40, 120, 180, "url(#l)")
    save("photos/inside.svg", V, S, b, defs)

    # 아침 창밖: grey morning, someone standing below the lit window.
    rnd = random.Random(1850)
    defs = lin("sky", [(0, "#8ea3b8", 1), (1, "#d3d6d2", 1)]) + lin("wall", [(0, "#9a948a", 1), (1, "#7b766f", 1)]) + lin("road", [(0, "#6d7175", 1), (1, "#4a4e53", 1)])
    defs += rad("lit", [(0, "#ffd27a", 0.7), (1, "#ffd27a", 0)]) + lin("fog", [(0, "#dfe5e8", 0), (1, "#dfe5e8", 0.5)])
    b = rect(0, 0, 300, 400, "url(#sky)") + rect(0, 96, 48, 210, "#8d949b") + rect(248, 70, 52, 236, "#868d95") + rect(46, 26, 206, 280, "url(#wall)") + rect(42, 20, 214, 8, "#b3ada3")
    for r in range(4):
        b += rect(46, 86 + r * 58, 206, 3, "#6b665f")
        for c in range(4):
            x, y = 58 + c * 48, 44 + r * 58
            on = r == 1 and c == 2
            b += rect(x - 2, y - 2, 36, 36, "#5f5b55", 1) + rect(x, y, 32, 32, "#ffe09a" if on else rnd.choice(["#5d6c7a", "#66747f", "#54626f"])) + rect(x + 15, y, 2, 32, "#5f5b55")
            if on:
                b += circ(x + 16, y + 16, 46, "url(#lit)")
            else:
                b += path(f"M{x} {y + 32} L{x + 14} {y} L{x + 22} {y} L{x + 8} {y + 32} Z", "#a9b9c6", 'fill-opacity="0.35"')
    b += rect(0, 304, 300, 96, "url(#road)") + rect(0, 300, 300, 12, "#9b9a96") + rect(0, 210, 300, 100, "url(#fog)")
    for i in range(5):
        b += rect(14 + i * 62, 358, 34, 4, "#d8d8d2", 0, 'fill-opacity="0.7"')
    b += '<ellipse cx="152" cy="334" rx="20" ry="4" fill="#23262b" fill-opacity="0.5"/>' + circ(150, 262, 7.4, "#2b2624")
    b += path("M138 280 Q139 270 150 270 Q161 270 162 280 L164 306 L160 306 L159 334 L152 334 L150 312 L148 334 L141 334 L140 306 L136 306 Z", "#1f242c")
    save("photos/watch.svg", V, S, b, defs)

    # 카메라 화면: the dark entrance, brighter when the torch is on.
    defs = lin("w", [(0, "#4c4740", 1), (1, "#2b2824", 1)]) + lin("d", [(0, "#4f6057", 1), (1, "#26322d", 1)]) + lin("f", [(0, "#4a443c", 1), (1, "#191714", 1)])
    b = rect(0, 0, 300, 400, "url(#w)") + rect(74, 26, 152, 262, "#1c1b19") + rect(80, 32, 140, 256, "url(#d)") + circ(150, 104, 5, "#111") + circ(150, 104, 2.2, "#cfd8d2")
    b += rect(84, 150, 18, 54, "#17181b", 4) + rect(88, 184, 32, 6, "#aeb1b6", 3) + rect(0, 284, 300, 116, "url(#f)") + rect(60, 316, 180, 3, "#6f675c")
    b += path("M96 340 Q116 326 134 340 L138 360 L92 360 Z", "#8d8577") + path("M150 338 Q170 326 188 340 L190 360 L146 358 Z", "#8d8577")
    save("photos/hall.svg", V, S, b, defs)


if __name__ == "__main__":
    app_icons()
    symbols()
    wallpaper()
    city_map()
    photos()
