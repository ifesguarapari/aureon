"""Fontes vetoriais originais: Python só compõe SVG editável, sem rasterização."""

from pathlib import Path
import random
from copy import deepcopy
from xml.etree import ElementTree as ET

OUT = Path("assets/art")
OUT.mkdir(parents=True, exist_ok=True)


def svg(name, width, height, content, view_box=None):
    (OUT / f"{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="{view_box or f"0 0 {width} {height}"}">{content}</svg>\n'
    )


rng = random.Random(1550)
ground = """<defs><linearGradient id="g" x2="0.8" y2="1"><stop stop-color="#a4ad72"/><stop offset="1" stop-color="#687b53"/></linearGradient><linearGradient id="s" x2="0" y2="1"><stop stop-color="#253c37"/><stop offset="1" stop-color="#152b2b"/></linearGradient></defs>
<path d="M35 332 445 122 918 350 923 557 527 734 39 522Z" fill="#122b29" opacity=".5"/>
<path d="M42 322 448 136 911 346 909 521 527 703 45 513Z" fill="#40523d"/>
<path d="M42 302 448 116 911 326 909 501 527 683 45 493Z" fill="url(#g)"/>
<path d="M43 493 527 683 527 705 43 515Z" fill="#716d48"/>
<path d="M527 683 909 501 909 523 527 705Z" fill="#4b563b"/>
<path d="M110 409 454 256 830 423 476 602Z" fill="#bdac7b"/>
<path d="M128 410 455 272 807 423 478 585Z" fill="#c9b889"/>
<path d="M277 344 474 432 629 352M474 432 286 548M474 432 660 551" fill="none" stroke="#dfc99b" stroke-width="41" stroke-linejoin="round"/>
<path d="M193 449 286 485 195 528 105 491Z" fill="#6e7950"/>
<path d="M193 453 271 485 194 519 119 489Z" fill="#8d9260"/>
"""
for _ in range(150):
    x, y = rng.randint(85, 845), rng.randint(245, 570)
    ground += f'<path d="M{x} {y}l3 -5 2 4 4 -4" fill="none" stroke="#4e6a49" opacity=".4" stroke-width="1.5"/>'
for row in range(5):
    for col in range(7):
        x, y = 122 + col * 12 + row * 13, 478 + row * 5 - col * 5
        ground += f'<path d="M{x} {y}l-3 -10 6 4 4 -8 -1 12" fill="#3f6543" stroke="#426044" stroke-width="1.5"/>'
svg("ground", 960, 740, ground)
river = """<defs><linearGradient id="w" x2="0" y2="1"><stop stop-color="#659e9b"/><stop offset="1" stop-color="#325e66"/></linearGradient></defs><path d="M763 278 890 325 934 416 902 532 729 625 699 600 847 510 870 425 840 370 733 321Z" fill="#d5c291"/><path d="M781 289 881 331 918 419 887 520 718 613 712 598 864 510 889 425 856 358 759 315Z" fill="url(#w)"/>"""
for x, y in [(836, 352), (886, 408), (867, 471), (811, 545), (766, 573)]:
    river += f'<path d="M{x - 15} {y}q14 -8 29 0m-21 8 20 -2" fill="none" stroke="#b2d6c1" opacity=".65" stroke-width="2"/>'
svg("river", 244, 356, river, view_box="695 274 244 356")
for role, color in [
    ("carpenter", "#b37a47"),
    ("farmer", "#ad9561"),
    ("smith", "#82786b"),
    ("tailor", "#9b746d"),
]:
    house = f'''<ellipse cx="142" cy="194" rx="126" ry="30" fill="#223e32" opacity=".2"/>
    <path d="M36 128 135 82 234 128 137 179Z" fill="#7b7862"/>
    <path d="M36 128 137 175 137 201 36 155Z" fill="#6c7362"/><path d="M137 175 234 128 234 155 137 201Z" fill="#515f52"/>
    <path d="M45 92 136 52 226 94 226 150 136 193 45 151Z" fill="#bdaa7b"/>
    <path d="M45 92 136 133 136 193 45 151Z" fill="#d2be91"/>
    <path d="M136 133 226 94 226 150 136 193Z" fill="{color}"/>
    <path d="M48 96v54m86 -18v60m90 -94v52M49 145l84 39m7 0 82 -38" stroke="#594b37" stroke-width="6"/>
    <path d="M70 129 98 141 98 172 70 159Z" fill="#514936"/><path d="M75 133 94 141 94 168 75 159Z" fill="#776044"/>
    <path d="M165 135 193 121 193 145 165 158Z" fill="#2c4640"/><path d="M179 128v23m-13 -9 27 -14" stroke="#dbc98d" stroke-width="3"/>
    <path d="M24 89 125 31 246 88 140 144Z" fill="#e0bd75"/>
    <path d="M24 89 44 79 140 124 246 69 246 88 140 144Z" fill="#a97c43"/>
    <path d="M24 89 125 31 246 69 140 124Z" fill="#c69e5b"/>
    <path d="M125 31 140 124 246 69Z" fill="#dbb871"/>
    <path d="M23 90 140 143 247 89" fill="none" stroke="#775937" stroke-width="4"/>
    <path d="M125 31 141 124" stroke="#efd29a" stroke-width="4"/>
    '''
    for i in range(10):
        x = 38 + i * 9
        house += (
            f'<path d="M{x} {84 - i * 4.5}l91 39" stroke="#ecd09a" opacity=".4" stroke-width="2"/>'
        )
    props = {
        "carpenter": '<path d="M187 183 225 166 255 180 216 199Z" fill="#d0a76b"/><path d="M191 185v24m58 -27v24m-33 -9v24" stroke="#71583b" stroke-width="5"/><path d="M207 178l22 8m-14 -12 -8 15" stroke="#4e5c53" stroke-width="4"/>',
        "farmer": '<ellipse cx="230" cy="181" rx="24" ry="14" fill="#816946"/><path d="M208 179v14q23 17 45 -1v-14" fill="#b38c50"/><ellipse cx="230" cy="177" rx="23" ry="11" fill="#d7bc78"/><path d="M218 173q-4 -20 8 -11m2 12q1 -24 13 -15m-5 19 11 -12" fill="none" stroke="#55794d" stroke-width="5"/>',
        "smith": '<path d="M201 167 245 167 249 179 229 184 230 202 212 209 206 193 216 181 194 178Z" fill="#394747"/><path d="M182 144 208 132 219 138 219 165 194 176 181 169Z" fill="#5b6256"/><ellipse cx="199" cy="148" rx="13" ry="8" fill="#e6a35a"/><ellipse cx="199" cy="148" rx="7" ry="4" fill="#ffe0a0"/>',
        "tailor": '<path d="M180 167v47m78 -83v48m-78 -12 78 -36" fill="none" stroke="#6e5a3c" stroke-width="4"/><path d="M190 164 207 157 210 181 194 188Z" fill="#c5b5a3"/><path d="M216 152 237 143 241 166 221 176Z" fill="#739b8d"/><path d="M240 140 249 137 250 157 242 161Z" fill="#c69969"/>',
    }
    svg(f"house_{role}", 280, 235, house + props[role])
svg(
    "well",
    130,
    145,
    """<ellipse cx="65" cy="122" rx="59" ry="18" fill="#233d31" opacity=".2"/><path d="M15 94 62 73 114 94 66 119Z" fill="#abb39c"/><path d="M15 94v25l51 23v-23Z" fill="#87907b"/><path d="M66 119 114 94v25l-48 23Z" fill="#657a6b"/><ellipse cx="65" cy="99" rx="39" ry="16" fill="#334c45"/><ellipse cx="65" cy="101" rx="26" ry="9" fill="#507f7b"/><path d="M26 104V41m78 62V43" stroke="#755b3f" stroke-width="7"/><path d="M16 41 61 13 118 39 70 67Z" fill="#c3a169"/><path d="M16 41 70 67 118 39" fill="none" stroke="#836441" stroke-width="5"/><path d="M66 53v43" stroke="#d6c7a2" stroke-width="2"/><path d="M56 93h20l-3 15H60Z" fill="#b19462"/>""",
)
svg(
    "tree",
    135,
    180,
    """<ellipse cx="68" cy="158" rx="56" ry="17" fill="#213c30" opacity=".25"/><path d="M59 160 61 65 76 58 77 158 68 165Z" fill="#756047"/><path d="M66 124 39 89m32 24 31 -33" stroke="#756047" stroke-width="7"/><path d="M16 89Q-5 58 25 40 21 9 56 13 79 -7 97 26 131 24 126 61 146 95 110 110 90 134 66 115 32 131 16 89Z" fill="#3f6548"/><path d="M21 58Q16 30 46 31 46 9 68 17 94 7 98 38 123 31 118 59 137 86 109 91 94 110 72 95 42 107 35 83 10 83 21 58Z" fill="#628451"/><path d="M40 44Q49 23 65 33 85 19 94 48 112 48 104 65 79 75 65 62 39 76 35 57Z" fill="#82a05e"/>""",
)
for role, tunic, skin, hat in [
    ("carpenter", "#9b704b", "#ba8560", "#c8aa71"),
    ("farmer", "#71835b", "#9c6f4d", "#d6b775"),
    ("smith", "#596e70", "#805b49", "#655044"),
    ("tailor", "#9a7773", "#b48365", "#7f6154"),
    ("courier", "#a49460", "#a17559", "#6c6d4c"),
]:
    accessory = {
        "carpenter": '<path d="M52 49 59 76" stroke="#bda16b" stroke-width="4"/><path d="M49 48 59 44 63 51 53 55Z" fill="#70827a"/>',
        "farmer": '<path d="M12 48 9 83" stroke="#b39c64" stroke-width="3"/><path d="M5 46 15 50 16 41" fill="none" stroke="#6c8070" stroke-width="3"/>',
        "smith": '<path d="M20 49 47 48 51 75 20 75Z" fill="#4a4d43"/><path d="M54 52 57 71" stroke="#ae8c58" stroke-width="4"/><path d="M50 50h13v7H50Z" fill="#536866"/>',
        "tailor": '<path d="M49 51 58 62m-2 -11 -7 12" stroke="#d0bd8d" stroke-width="2"/>',
        "courier": '<path d="M18 38 54 64" stroke="#574d3b" stroke-width="4"/><path d="M40 59 57 55 61 71 45 77Z" fill="#b18e5e"/><path d="M44 62 54 60 56 67 46 69Z" fill="#e6d7ad"/>',
    }[role]
    svg(
        role,
        76,
        100,
        f'''<path d="M24 71 33 70 32 90 20 91 19 86Z" fill="#4b554a"/><path d="M41 70 49 68 53 86 46 91 39 88Z" fill="#39483f"/><path d="M23 38 44 36 52 57 49 77 22 78 18 55Z" fill="{tunic}"/><path d="M23 40 16 46 11 65 17 68 26 53m20 -11 9 8 6 15 -6 4 -11 -16" fill="{tunic}"/><circle cx="14" cy="67" r="4" fill="{skin}"/><circle cx="58" cy="67" r="4" fill="{skin}"/><path d="M26 21q12 -10 22 0v15q-10 12 -22 0Z" fill="{skin}"/><path d="M24 23q-1 -19 17 -18 15 2 11 19l-7 -8 -17 8Z" fill="#51493a"/><path d="M16 21 33 8 53 16 57 24 34 31Z" fill="{hat}"/><path d="M31 9 36 1 48 5 52 17 35 22Z" fill="{hat}"/><path d="M23 66 49 65" stroke="#534c37" stroke-width="4"/><path d="M35 40 36 59" stroke="#d4bf91" stroke-width="2"/>{accessory}<circle cx="42" cy="28" r="1.5" fill="#343c34"/>''',
    )
svg("shadow", 80, 28, '<ellipse cx="40" cy="14" rx="34" ry="11" fill="#213c30" opacity=".24"/>')
svg(
    "glow",
    128,
    128,
    '<defs><radialGradient id="g"><stop stop-color="#fff5d5"/><stop offset=".3" stop-color="#fff5d5" stop-opacity=".5"/><stop offset="1" stop-color="#fff5d5" stop-opacity="0"/></radialGradient></defs><circle cx="64" cy="64" r="63" fill="url(#g)"/>',
)
svg(
    "mark",
    64,
    64,
    '<path d="M32 3 59 18v29L32 61 5 47V18Z" fill="none" stroke="#dbbd7b" stroke-width="2"/><path d="m17 43 15 -28 15 28m-23 -9h16m-8 -19v37" fill="none" stroke="#dbbd7b" stroke-width="3"/>',
)
print("SVGs originais gerados em", OUT)

# Atlas de objetos: um único Texture2D permite batching entre nós do mundo.
# Os SVGs individuais continuam sendo as fontes editáveis.

ET.register_namespace("", "http://www.w3.org/2000/svg")
ns = "{http://www.w3.org/2000/svg}"
items = [
    "carpenter",
    "farmer",
    "smith",
    "tailor",
    "courier",
    "house_carpenter",
    "house_farmer",
    "house_smith",
    "house_tailor",
    "tree",
    "well",
    "shadow",
]
cell_w, cell_h, columns, padding = 296, 251, 4, 8
atlas = ET.Element(ns + "svg", width="1184", height="753", viewBox="0 0 1184 753")
resource_dir = Path("resources/atlas")
resource_dir.mkdir(parents=True, exist_ok=True)
for index, name in enumerate(items):
    source = ET.parse(OUT / f"{name}.svg").getroot()
    width, height = int(source.attrib["width"]), int(source.attrib["height"])
    x = (index % columns) * cell_w + padding
    y = (index // columns) * cell_h + padding
    group = ET.SubElement(atlas, ns + "g", transform=f"translate({x} {y})")
    for child in source:
        group.append(deepcopy(child))
    (resource_dir / f"{name}.tres").write_text(
        '[gd_resource type="AtlasTexture" load_steps=2 format=3]\n\n'
        '[ext_resource type="Texture2D" path="res://assets/art/world_atlas.svg" id="atlas"]\n\n'
        '[resource]\natlas = ExtResource("atlas")\n'
        f"region = Rect2({x}, {y}, {width}, {height})\nfilter_clip = true\n"
    )
ET.ElementTree(atlas).write(OUT / "world_atlas.svg", encoding="unicode")
