#!/usr/bin/env python3
"""Xuất toàn bộ sprite/tile PNG của game từ hình pixel gốc (trước đây vẽ bằng code).

Chạy từ thư mục gốc project:
    python3 tools/bake_tiles.py           # chỉ tạo file còn thiếu
    python3 tools/bake_tiles.py --force   # ghi đè hết (mất chỉnh sửa tay!)

Cần Pillow. Sau khi chạy, mở Godot để nó import PNG mới.
Cách game xài từng file: xem scripts/world_renderer.gd và scripts/sprites.gd.
"""
import math
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FORCE = "--force" in sys.argv

PLAYABLE_HEIGHT = 236
GROUND_HEIGHT = 34
PIPE_WIDTH = 26
CLOUD_WIDTHS = (28, 40, 52)
MOUNTAIN_TILE_H = 64

# ---------------------------------------------------------------- dữ liệu gốc

CAT_FRAME_ORDER = ("flap", "glide", "fall", "blink", "bonk")
CAT_FRAME_GAP = 2  # khoảng trống giữa các frame trong sprite sheet

SKIN_PALETTES = {
    "ginger": {
        "O": "#261710", "B": "#f59e0b", "S": "#c2410c", "D": "#d97706", "W": "#fef3c7",
        "P": "#fb7185", "E": "#15803d", "G": "#ffffff", "C": "#dc2626", "L": "#fde047",
    },
    "calico": {
        "O": "#241b17", "B": "#fffbeb", "S": "#ea580c", "D": "#44403c", "W": "#ffffff",
        "P": "#f472b6", "E": "#b45309", "G": "#ffffff", "C": "#0d9488", "L": "#fde047",
    },
    "tuxedo": {
        "O": "#0f172a", "B": "#27272a", "S": "#3f3f46", "D": "#18181b", "W": "#f8fafc",
        "P": "#fda4af", "E": "#eab308", "G": "#ffffff", "C": "#e11d48", "L": "#fde047",
    },
}

FISH_PALETTE = {"O": "#451a03", "Y": "#facc15", "G": "#fef9c3", "D": "#ea580c", "E": "#1e293b"}

BIOMES = {
    "morning": {
        "skyBands": ["#67b7d1", "#85cce0", "#a9dfeb", "#d2f0eb", "#e9f7df"],
        "celestialType": "sun", "celestialColor": "#fef08a", "celestialGlow": "#fde047",
        "mountainFar": "#7cb5a7", "mountainNear": "#5d998a", "pagodaColor": "#487a6e",
        "bambooFar": "#4c8566", "bambooMid": "#3a6e4c", "bambooMidNode": "#2c573b",
        "cloudMain": "#ffffff", "cloudShade": "#cde8e8",
    },
    "sunset": {
        "skyBands": ["#4f3b69", "#8a4f6d", "#c96b59", "#eb9c5c", "#fcd074"],
        "celestialType": "sunset", "celestialColor": "#ffedd5", "celestialGlow": "#fb923c",
        "mountainFar": "#704c61", "mountainNear": "#54384a", "pagodaColor": "#3b2436",
        "bambooFar": "#453e4d", "bambooMid": "#313638", "bambooMidNode": "#222629",
        "cloudMain": "#fde68a", "cloudShade": "#e89d6b",
    },
    "night": {
        "skyBands": ["#0c152b", "#132242", "#1b3259", "#25446b", "#325a7a"],
        "celestialType": "moon", "celestialColor": "#fefce8", "celestialGlow": "#bae6fd",
        "mountainFar": "#1b354d", "mountainNear": "#14293b", "pagodaColor": "#0c1a26",
        "bambooFar": "#12302c", "bambooMid": "#0d2420", "bambooMidNode": "#071714",
        "cloudMain": "#64748b", "cloudShade": "#475569",
    },
}

CAT_FRAMES = {
    "flap": [
        ".........OO......OO...",
        "........OBBO....OBBO..",
        "........OBPOOOOOOBPO..",
        ".......OBBBBBBBBBBBBO.",
        ".......OBBSBBBSBBBBBO.",
        ".......OBBGEBBBGEBBBO.",
        "..OO...OBBBBBPBBBBBBO.",
        ".OBBO..OWWWWWWWWWWWWO.",
        ".OBSO.OCCCCCCCCCCCCO..",
        "..OBBOOBBBBBBBBLBBO...",
        "..OBBBBBBSBBBSBBBBO...",
        "...OBBBBBBBBBBBBBO....",
        "...OWWOBBBBBBBOWWO....",
        "....OO.OBBBBBO.OO.....",
        ".......OWWOOWWO.......",
        "........OO..OO........",
    ],
    "glide": [
        ".........OO......OO...",
        "........OBBO....OBBO..",
        "........OBPOOOOOOBPO..",
        ".......OBBBBBBBBBBBBO.",
        ".......OBBSBBBSBBBBBO.",
        ".......OBBGEBBBGEBBBO.",
        ".......OBBBBBPBBBBBBO.",
        ".OOO...OWWWWWWWWWWWWO.",
        "OBBSOOOCCCCCLLLLCCCCO.",
        "OOBBBBBBBBBBBBBBBBO...",
        "..OBBBBSBBBSBBBBBBO...",
        "...OBBBBBBBBBBBBBO....",
        "...OBBBOWWOBBBOWWO....",
        "....OO..OO..OO..OO....",
        "......................",
        "......................",
    ],
    "fall": [
        ".........OO......OO...",
        "........OBBO....OBBO..",
        "........OBPOOOOOOBPO..",
        ".......OBBBBBBBBBBBBO.",
        ".......OBBSBBBSBBBBBO.",
        ".......OBBGEBBBGEBBBO.",
        ".......OBBBBBPBBBBBBO.",
        "....OO.OWWWWWWWWWWWWO.",
        "...OBBOCCCCCCCCCCCCO..",
        "..OBSOOBBBBBBBBLBBO...",
        "..OBBOOBBSBBBSBBBBO...",
        "...OO..OBBBBBBBBBO....",
        ".......OWWOBBBOWWO....",
        "........OOOBBBOOO.....",
        "..........OWWO........",
        "...........OO.........",
    ],
    "blink": [
        ".........OO......OO...",
        "........OBBO....OBBO..",
        "........OBPOOOOOOBPO..",
        ".......OBBBBBBBBBBBBO.",
        ".......OBBSBBBSBBBBBO.",
        ".......OBBOOOBBOOOBBO.",
        ".......OBBBBBPBBBBBBO.",
        ".OOO...OWWWWWWWWWWWWO.",
        "OBBSOOOCCCCCLLLLCCCCO.",
        "OOBBBBBBBBBBBBBBBBO...",
        "..OBBBBSBBBSBBBBBBO...",
        "...OBBBBBBBBBBBBBO....",
        "...OBBBOWWOBBBOWWO....",
        "....OO..OO..OO..OO....",
        "......................",
        "......................",
    ],
    "bonk": [
        ".........OO......OO...",
        "........OBBO....OBBO..",
        "........OBPOOOOOOBPO..",
        ".......OBBBBBBBBBBBBO.",
        ".......OBBSBBBSBBBBBO.",
        ".......OBOOBBBBOOBBBO.",
        ".......OBOBBPBBOBBBBO.",
        ".OOO...OWWWWWWWWWWWWO.",
        "OBBSOOOCCCCCLLLLCCCCO.",
        "OOBBBBBBBBBBBBBBBBO...",
        "..OBBBBSBBBSBBBBBBO...",
        "...OBBBBBBBBBBBBBO....",
        "...OWWOBBBBBBBOWWO....",
        "....OO.OBBBBBO.OO.....",
        "........OO..OO........",
        "......................",
    ],
}

GOLDEN_FISH = [
    "....OOOO....",
    "..OOYYYYOO..",
    "OOGYYYYYEYO.",
    "OYOYYYYYYYO.",
    "OYOYYYYYYDO.",
    "OOGYYYYYDDO.",
    "..OODDDDOO..",
    "....OOOO....",
]


# ---------------------------------------------------------------- tiện ích vẽ

def rnd(v):
    return math.floor(v + 0.5)


def rgba(col, alpha=1.0):
    if isinstance(col, tuple):
        return col[:3] + (round(alpha * 255),)
    col = col.lstrip("#")
    return (int(col[0:2], 16), int(col[2:4], 16), int(col[4:6], 16), round(alpha * 255))


class Canvas:
    def __init__(self, w, h):
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    def rect(self, x, y, w, h, col, alpha=1.0):
        """Tô hình chữ nhật; màu bán trong suốt thì trộn alpha như canvas Godot."""
        if w <= 0 or h <= 0:
            return
        c = rgba(col, alpha)
        x0, y0 = max(0, int(x)), max(0, int(y))
        x1, y1 = min(self.img.width, int(x + w)), min(self.img.height, int(y + h))
        if x1 <= x0 or y1 <= y0:
            return
        if c[3] == 255:
            self.img.paste(c, (x0, y0, x1, y1))
        else:
            layer = Image.new("RGBA", self.img.size, (0, 0, 0, 0))
            layer.paste(c, (x0, y0, x1, y1))
            self.img = Image.alpha_composite(self.img, layer)

    def circle(self, cx, cy, r, col, alpha=1.0):
        for dy in range(-r, r + 1):
            span = int(math.floor(math.sqrt(r * r - dy * dy)))
            self.rect(cx - span, cy + dy, span * 2 + 1, 1, col, alpha)

    def save(self, rel):
        save(self.img, rel)


written = []
skipped = []


def save(img, rel):
    path = os.path.join(ROOT, rel)
    if os.path.exists(path) and not FORCE:
        skipped.append(rel)
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    written.append(rel)


def bake_matrix(matrix, palette):
    img = Image.new("RGBA", (len(matrix[0]), len(matrix)), (0, 0, 0, 0))
    for y, row in enumerate(matrix):
        for x, ch in enumerate(row):
            if ch in palette:
                img.putpixel((x, y), rgba(palette[ch]))
    return img


# ---------------------------------------------------------------- nhân vật

def bake_cats():
    fw, fh = len(CAT_FRAMES["glide"][0]), len(CAT_FRAMES["glide"])
    n = len(CAT_FRAME_ORDER)
    for skin, pal in SKIN_PALETTES.items():
        sheet = Image.new("RGBA", (n * fw + (n - 1) * CAT_FRAME_GAP, fh), (0, 0, 0, 0))
        for i, frame in enumerate(CAT_FRAME_ORDER):
            img = bake_matrix(CAT_FRAMES[frame], pal)
            if skin == "calico":
                patch = rgba("#332924")
                for (x, y, w, h) in ((9, 1, 2, 2), (10, 4, 3, 2), (2, 8, 2, 2), (10, 10, 4, 2)):
                    img.paste(patch, (x, y, x + w, y + h))
            sheet.paste(img, (i * (fw + CAT_FRAME_GAP), 0))
        save(sheet, "assets/sprites/cat_%s.png" % skin)


def bake_fish():
    fish = bake_matrix(GOLDEN_FISH, FISH_PALETTE)
    save(fish, "assets/sprites/golden_fish.png")
    sw, sh = fish.size
    # Lấp lánh quanh cá; vẽ tại (cá.x - 2, cá.y - 2)
    c = Canvas(sw + 4, sh + 4)
    shimmer = (254, 240, 138)
    for (x, y, w, h) in ((-2, 3, 1, 2), (sw + 1, 3, 1, 2), (5, -2, 2, 1), (5, sh + 1, 2, 1)):
        c.rect(x + 2, y + 2, w, h, shimmer, 0.5)
    c.save("assets/sprites/fish_shimmer.png")


def bake_invincible_ring():
    r = 11
    c = Canvas(r * 2 + 1, r * 2 + 1)
    c.circle(r, r, r, (254, 240, 138))
    c.save("assets/sprites/invincible_ring.png")


# ---------------------------------------------------------------- ống tre

def bake_pipe():
    d = "assets/tiles/bamboo_pipe/"
    w = PIPE_WIDTH
    dark = "#142607"

    # Thân ống: lặp theo chiều dọc
    c = Canvas(w, 8)
    h = 8
    c.rect(0, 0, w, h, dark)
    c.rect(1, 0, 3, h, "#365314")
    c.rect(4, 0, 3, h, "#4d7c0f")
    c.rect(7, 0, w - 14, h, "#65a30d")
    c.rect(8, 0, 3, h, "#a3e635")
    c.rect(9, 0, 1, h, "#d9f99d")
    c.rect(w - 7, 0, 4, h, "#3f6212")
    c.rect(w - 3, 0, 2, h, "#263d0b")
    c.save(d + "shaft.png")

    # Đốt tre: vẽ tại (x - 1, ny)
    c = Canvas(w + 2, 3)
    c.rect(0, 0, w + 2, 3, dark)
    c.rect(1, 0, w, 1, "#29420b")
    c.rect(2, 1, w - 3, 1, "#a3e635")
    c.rect(9, 1, 3, 1, "#ecfccb")
    c.save(d + "node_ring.png")

    # Miệng ống (cap): rộng w + 4, cao 8 + 1 dòng viền tối
    cap_w, cap_h = w + 4, 8
    for is_top in (True, False):
        c = Canvas(cap_w, cap_h + 1)
        oy = 1 if is_top else 0
        c.rect(0, oy, cap_w, cap_h, dark)
        c.rect(1, oy + 1, 4, cap_h - 2, "#365314")
        c.rect(5, oy + 1, cap_w - 11, cap_h - 2, "#65a30d")
        c.rect(9, oy + 1, 4, cap_h - 2, "#bef264")
        c.rect(10, oy + 1, 1, cap_h - 2, "#ecfccb")
        c.rect(cap_w - 6, oy + 1, 5, cap_h - 2, "#3f6212")
        c.rect(2, oy + (cap_h - 2 if is_top else 1), cap_w - 4, 1, "#d9f99d")
        c.rect(3, 0 if is_top else cap_h, w - 2, 1, "#1a2e05")
        c.save(d + ("cap_top.png" if is_top else "cap_bottom.png"))

    # Vạch báo ống di chuyển (2 màu nhấp nháy): vẽ tại (cap_x + 4, cap_y + 2)
    for name, col in (("marker_yellow.png", "#fef08a"), ("marker_blue.png", "#38bdf8")):
        c = Canvas(cap_w - 8, 4)
        c.rect(0, 1, cap_w - 8, 2, col)
        c.rect(9, 0, 4, 4, dark)
        c.rect(10, 1, 2, 2, "#fef08a")
        c.save(d + name)

    # Lá mọc trên thân: cuống (đứng yên), phiến (đung đưa), chồi (variant 1)
    c = Canvas(4, 3); c.rect(0, 0, 4, 3, dark); c.save(d + "leaf_stem_left.png")
    c = Canvas(4, 3); c.rect(0, 0, 4, 3, dark); c.save(d + "leaf_stem_right.png")
    c = Canvas(5, 3)
    c.rect(0, 0, 5, 3, dark); c.rect(1, 1, 4, 1, "#65a30d"); c.rect(2, 1, 2, 1, "#a3e635")
    c.save(d + "leaf_blade_left.png")
    c = Canvas(5, 3)
    c.rect(0, 0, 5, 3, dark); c.rect(0, 1, 4, 1, "#65a30d"); c.rect(1, 1, 2, 1, "#a3e635")
    c.save(d + "leaf_blade_right.png")
    c = Canvas(4, 2); c.rect(0, 0, 4, 2, "#4d7c0f"); c.save(d + "leaf_bud_left.png")
    c = Canvas(4, 2); c.rect(0, 0, 4, 2, "#4d7c0f"); c.save(d + "leaf_bud_right.png")


# ---------------------------------------------------------------- mặt đất

def bake_ground():
    tw = 32
    c = Canvas(tw, GROUND_HEIGHT)
    c.rect(0, 0, tw, 2, "#142607")
    c.rect(0, 2, tw, 6, "#4d7c0f")
    for x in (0, 16):
        c.rect(x, 2, 8, 3, "#84cc16")
        c.rect(x + 1, 2, 5, 1, "#bef264")
        c.rect(x + 4, 7, 3, 2, "#365314")
        c.rect(x + 11, 7, 4, 3, "#365314")
    c.rect(0, 8, tw, GROUND_HEIGHT - 8, "#5c3c24")
    c.rect(0, 16, tw, GROUND_HEIGHT - 16, "#462c19")
    c.rect(4, 12, 4, 2, "#7c5335")
    c.rect(19, 20, 5, 2, "#7c5335")
    c.rect(13, 14, 3, 2, "#362112")
    c.rect(26, 24, 4, 2, "#362112")
    c.save("assets/tiles/ground.png")


# ---------------------------------------------------------------- hiệu ứng

def bake_fx():
    c = Canvas(1, 1); c.rect(0, 0, 1, 1, "#ffffff"); c.save("assets/tiles/fx/dot.png")
    c = Canvas(3, 3)
    c.rect(0, 1, 3, 1, "#ffffff"); c.rect(1, 0, 1, 3, "#ffffff")
    c.save("assets/tiles/fx/star.png")
    c = Canvas(3, 2)
    c.rect(0, 0, 3, 1, "#ffffff"); c.rect(1, 1, 2, 1, "#ffffff")
    c.save("assets/tiles/fx/leaf.png")


# ---------------------------------------------------------------- cảnh nền theo biome

def bake_biome(name, b):
    d = "assets/tiles/%s/" % name

    # Bầu trời: dải màu + răng cưa chuyển dải, lặp ngang mỗi 4px
    bands = b["skyBands"]
    bh = int(math.ceil(PLAYABLE_HEIGHT / float(len(bands))))
    c = Canvas(4, PLAYABLE_HEIGHT)
    for i, col in enumerate(bands):
        y = i * bh
        c.rect(0, y, 4, bh + 1, col)
        if i < len(bands) - 1:
            seam = y + bh - 2
            c.rect(0, seam, 2, 1, bands[i + 1])
            c.rect(2, seam + 1, 2, 1, bands[i + 1])
    c.save(d + "sky.png")

    # Mặt trời / trăng: vẽ canh giữa tâm
    if b["celestialType"] == "moon":
        c = Canvas(28, 28)
        cx = cy = 14
        c.rect(cx - 14, cy - 12, 28, 24, "#bae6fd", 0.14)
        c.rect(cx - 12, cy - 14, 24, 28, "#bae6fd", 0.14)
        c.circle(cx, cy, 10, b["celestialColor"])
        c.circle(cx + 4, cy - 2, 8, bands[1])
        c.save(d + "celestial.png")
    else:
        glow = (251, 146, 60) if b["celestialType"] == "sunset" else (253, 224, 71)
        for pulse, fname in ((0, "celestial.png"), (1, "celestial_pulse.png")):
            c = Canvas(33, 33)
            c.circle(16, 16, 15 + pulse, glow, 0.24)
            c.circle(16, 16, 12, b["celestialGlow"])
            c.circle(16, 16, 9, b["celestialColor"])
            c.save(d + fname)

    # Núi xa: tile rộng 160, đáy chạm mép dưới
    base = MOUNTAIN_TILE_H
    span = 160
    c = Canvas(span, MOUNTAIN_TILE_H)
    for dx in range(0, span, 2):
        t = dx / span
        h = rnd(34 + math.sin(t * math.pi * 2) * 18 + math.cos(t * math.pi * 4) * 7)
        c.rect(dx, base - h, 2, h, b["mountainFar"])
    c.save(d + "mountains_far.png")

    # Núi gần + chùa: tile rộng 240
    span = 240
    c = Canvas(span, MOUNTAIN_TILE_H)
    for dx in range(0, span, 2):
        t = dx / span
        h = rnd(24 + math.sin(t * math.pi * 2 + 1.1) * 14)
        c.rect(dx, base - h, 2, h, b["mountainNear"])
    p = b["pagodaColor"]
    px, py = 68, base - 36
    for (x, y, w, h) in ((px - 6, py + 12, 12, 16), (px - 10, py + 10, 20, 2), (px - 11, py + 9, 2, 1),
                         (px + 9, py + 9, 2, 1), (px - 5, py + 5, 10, 5), (px - 8, py + 4, 16, 2),
                         (px - 9, py + 3, 2, 1), (px + 7, py + 3, 2, 1), (px - 3, py, 6, 4),
                         (px - 6, py - 1, 12, 2), (px - 1, py - 6, 2, 5)):
        c.rect(x, y, w, h, p)
    c.save(d + "mountains_near.png")

    # Mây: 1 tile cho mỗi độ rộng mây trong game; vẽ tại (x, y - 2)
    for w in CLOUD_WIDTHS:
        c = Canvas(w, 12)
        c.rect(2, 8, w - 4, 4, b["cloudShade"])
        c.rect(0, 6, w, 4, b["cloudMain"])
        c.rect(4, 3, w - 8, 5, b["cloudMain"])
        c.rect(rnd(w * 0.25), 0, rnd(w * 0.45), 4, b["cloudMain"])
        c.save(d + "cloud_%d.png" % w)

    # Rừng tre nền: thân cao hết khung chơi
    for w in (7, 8):
        c = Canvas(w, PLAYABLE_HEIGHT); c.rect(0, 0, w, PLAYABLE_HEIGHT, b["bambooFar"])
        c.save(d + "bamboo_far_%d.png" % w)
    for w in (11, 12):
        c = Canvas(w, PLAYABLE_HEIGHT); c.rect(0, 0, w, PLAYABLE_HEIGHT, b["bambooMid"])
        c.save(d + "bamboo_mid_%d.png" % w)
        c = Canvas(w + 2, 2); c.rect(0, 0, w + 2, 2, b["bambooMidNode"])
        c.save(d + "bamboo_mid_node_%d.png" % w)
    c = Canvas(7, 3)
    c.rect(0, 0, 6, 2, b["bambooMid"]); c.rect(2, 2, 5, 1, b["bambooMid"])
    c.save(d + "bamboo_mid_leaf_right.png")
    c = Canvas(8, 3)
    c.rect(2, 0, 6, 2, b["bambooMid"]); c.rect(0, 2, 5, 1, b["bambooMid"])
    c.save(d + "bamboo_mid_leaf_left.png")


if __name__ == "__main__":
    bake_cats()
    bake_fish()
    bake_invincible_ring()
    bake_pipe()
    bake_ground()
    bake_fx()
    for name, b in BIOMES.items():
        bake_biome(name, b)
    print("Đã ghi %d file." % len(written))
    if skipped:
        print("Bỏ qua %d file đã có (thêm --force để ghi đè)." % len(skipped))
