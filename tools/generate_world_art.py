"""
Generates all environment tilesets, multi-size trees, ruins, cottages,
animated water/waterfalls, bridges, flowers, rocks, campfires, chests,
and props for THE LAST MEMORY.
"""
import os
import math
import random
from PIL import Image, ImageDraw
from pixel_lib import (
    hex_rgb, rgba, lerp_color, shade_color, fbm, hash2d,
    apply_outline, draw_leaf_cluster, draw_shadow_ellipse, draw_shaded_blob
)

OUT_ENV = "/home/antigravity/the_last_memory/assets/sprites/environment"
os.makedirs(OUT_ENV, exist_ok=True)

# ---------------------------------------------------------------------------
# 1. Ground Tilesets (32x32 tiles in an 8x4 atlas = 256x128 per biome or unified)
# Let's generate a rich unified ground & water & path atlas (32x32 tiles, 16 cols x 8 rows = 512x256)
# Rows:
# 0: Whispering Forest grass variants (4), moss path (4), stone ruin floor (4), dark forest floor (4)
# 1: Valley of Waters lush grass (4), pebble bank (4), wet stone (4), cave floor (4)
# 2: Village cobblestones (4), worn dirt road (4), overgrown plaza (4), timber floor (4)
# 3: Ashen Forest ash soil (4), scorched earth (4), ember cracks (4), dead turf (4)
# 4: Mountains slate rock (4), snow-dusted stone (4), ancient rune tile (4), sanctuary marble (4)
# 5: Animated Water frames (4 forest river, 4 valley clear water, 4 sanctuary astral water, 4 deep abyss/void)
# 6: Waterfall cascade frames (4 clear waterfall, 4 astral cascade, wooden bridge H/V/rails/ends)
# 7: Cliff edges, borders, stairs, archway stones
# ---------------------------------------------------------------------------

def make_textured_tile(base_hex, accent_hex, dark_hex, seed, scale=7.0, speckles=18, kind="grass"):
    img = Image.new("RGBA", (32, 32), hex_rgb(base_hex))
    px = img.load()
    base = hex_rgb(base_hex)
    acc = hex_rgb(accent_hex)
    dark = hex_rgb(dark_hex)
    hi = shade_color(acc, 1.18)

    for y in range(32):
        for x in range(32):
            # Seamless periodic noise approximation using toroidal mix
            n = fbm((x % 32) + seed * 37, (y % 32) + seed * 19, scale, 3, seed)
            if kind == "cobble":
                # Brick / cobblestone pattern
                row = y // 8
                ox = (x + (row % 2) * 8) % 16
                oy = y % 8
                if ox == 0 or oy == 0:
                    px[x, y] = dark
                elif ox == 1 or oy == 1:
                    px[x, y] = shade_color(base, 1.14)
                else:
                    px[x, y] = lerp_color(dark, acc, n)
            elif kind == "marble":
                vein = abs(math.sin((x * 0.25 + y * 0.18) + n * 4.5))
                col = lerp_color(base, acc, n * 0.6)
                if vein > 0.92:
                    col = hi
                if x == 0 or y == 0 or x == 31 or y == 31:
                    col = shade_color(col, 0.85)
                px[x, y] = col
            elif kind == "wood":
                plank = y // 8
                py_in = y % 8
                if py_in == 0 or ((x + plank * 11) % 32 == 0):
                    px[x, y] = dark
                else:
                    grain = fbm(x * 0.35 + plank * 13, y * 1.8, 4.0, 2, seed)
                    px[x, y] = lerp_color(dark, acc, 0.35 + grain * 0.6)
            elif kind == "rune_tile":
                col = lerp_color(dark, base, n)
                if x in (0, 31) or y in (0, 31):
                    col = shade_color(dark, 0.82)
                # glowing inlaid border
                if (x in (4, 27) and 4 <= y <= 27) or (y in (4, 27) and 4 <= x <= 27):
                    col = acc
                if (x in (15, 16) and 10 <= y <= 21) or (y in (15, 16) and 10 <= x <= 21):
                    col = hi
                px[x, y] = col
            else:
                if n > 0.66:
                    px[x, y] = acc
                elif n < 0.32:
                    px[x, y] = dark
                else:
                    px[x, y] = lerp_color(dark, acc, n)

    if kind == "grass":
        rng = random.Random(seed)
        for _ in range(speckles):
            gx = rng.randint(1, 30)
            gy = rng.randint(2, 30)
            px[gx, gy] = hi
            if gy > 0 and rng.random() < 0.6:
                px[gx, gy - 1] = acc
            if gy < 31:
                px[gx, gy + 1] = dark
    elif kind == "pebble":
        rng = random.Random(seed)
        for _ in range(14):
            gx = rng.randint(2, 28)
            gy = rng.randint(2, 28)
            r = rng.randint(1, 2)
            for dy in range(-r, r + 1):
                for dx in range(-r, r + 1):
                    if dx * dx + dy * dy <= r * r and 0 <= gx + dx < 32 and 0 <= gy + dy < 32:
                        px[gx + dx, gy + dy] = hi if dx + dy < 0 else (dark if dx + dy > 0 else acc)
    elif kind == "ember":
        rng = random.Random(seed)
        for _ in range(8):
            gx = rng.randint(3, 28)
            gy = rng.randint(3, 28)
            px[gx, gy] = rgba(255, 130, 50)
            if gx + 1 < 32:
                px[gx + 1, gy] = rgba(210, 70, 25)
    return img

def make_water_tile(c_deep, c_mid, c_foam, frame, variant=0):
    img = Image.new("RGBA", (32, 32), hex_rgb(c_deep))
    px = img.load()
    deep = hex_rgb(c_deep)
    mid = hex_rgb(c_mid)
    foam = hex_rgb(c_foam)
    phase = frame * (math.pi / 2.0)
    for y in range(32):
        for x in range(32):
            wave = math.sin((x * 0.28 + y * 0.16) + phase + variant) * 0.5 + 0.5
            n = fbm((x + frame * 4) % 32, y, 6.0, 2, 700 + variant)
            v = wave * 0.55 + n * 0.45
            if v > 0.78:
                px[x, y] = foam
            elif v > 0.46:
                px[x, y] = mid
            else:
                px[x, y] = deep
    return img

def make_waterfall_tile(c_deep, c_mid, c_foam, frame):
    img = Image.new("RGBA", (32, 32), hex_rgb(c_deep))
    px = img.load()
    deep = hex_rgb(c_deep)
    mid = hex_rgb(c_mid)
    foam = hex_rgb(c_foam)
    for y in range(32):
        for x in range(32):
            streak = math.sin(x * 0.85) * 0.35 + fbm(x * 1.5, (y - frame * 8) % 64, 5.0, 2, 901) * 0.65
            if y > 26 and (x + frame * 2) % 5 < 3:
                px[x, y] = foam
            elif streak > 0.64:
                px[x, y] = foam
            elif streak > 0.38:
                px[x, y] = mid
            else:
                px[x, y] = deep
    return img

def make_bridge_tile(horizontal=True):
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    wood_d = hex_rgb("#4a2e1d")
    wood_m = hex_rgb("#734a2d")
    wood_l = hex_rgb("#96653f")
    rail = hex_rgb("#b07c4f")
    if horizontal:
        for y in range(2, 30):
            for x in range(32):
                if y in (2, 3, 28, 29):
                    px[x, y] = rail if x % 8 != 0 else wood_l
                elif y in (4, 27):
                    px[x, y] = wood_d
                else:
                    plank_sep = (x % 6 == 0)
                    px[x, y] = wood_d if plank_sep else (wood_l if (x + y) % 5 == 0 else wood_m)
    else:
        for y in range(32):
            for x in range(2, 30):
                if x in (2, 3, 28, 29):
                    px[x, y] = rail if y % 8 != 0 else wood_l
                elif x in (4, 27):
                    px[x, y] = wood_d
                else:
                    plank_sep = (y % 6 == 0)
                    px[x, y] = wood_d if plank_sep else (wood_l if (x + y) % 5 == 0 else wood_m)
    return img

def generate_tileset():
    atlas = Image.new("RGBA", (512, 256), (0, 0, 0, 0))
    def put(col, row, tile):
        atlas.paste(tile, (col * 32, row * 32))

    # Row 0: Whispering Forest
    for i in range(4):
        put(i, 0, make_textured_tile("#2f5c39", "#468049", "#20402a", 10 + i, 6.5, 22, "grass"))
        put(4 + i, 0, make_textured_tile("#5e4d3a", "#78644c", "#423428", 20 + i, 6.0, 14, "pebble"))
        put(8 + i, 0, make_textured_tile("#596661", "#76877d", "#3a4542", 30 + i, 5.5, 10, "cobble"))
        put(12 + i, 0, make_textured_tile("#1e3d2b", "#2d573a", "#13291d", 40 + i, 7.0, 16, "grass"))

    # Row 1: Valley of Waters
    for i in range(4):
        put(i, 1, make_textured_tile("#2d6b56", "#45916e", "#1e4a3d", 50 + i, 6.5, 24, "grass"))
        put(4 + i, 1, make_textured_tile("#6a7378", "#8d989e", "#495157", 60 + i, 5.0, 18, "pebble"))
        put(8 + i, 1, make_textured_tile("#445a69", "#5c7a8c", "#2d3d4a", 70 + i, 6.0, 12, "cobble"))
        put(12 + i, 1, make_textured_tile("#2b333d", "#3c4654", "#1b2029", 80 + i, 6.0, 10, "pebble"))

    # Row 2: Village of the Forgotten
    for i in range(4):
        put(i, 2, make_textured_tile("#5c5a63", "#797682", "#3e3c45", 90 + i, 5.5, 8, "cobble"))
        put(4 + i, 2, make_textured_tile("#6b5949", "#87725e", "#4d3e32", 100 + i, 6.5, 14, "pebble"))
        put(8 + i, 2, make_textured_tile("#48574b", "#647a63", "#313d34", 110 + i, 5.5, 16, "cobble"))
        put(12 + i, 2, make_textured_tile("#5e412c", "#7d583b", "#3d281a", 120 + i, 6.0, 6, "wood"))

    # Row 3: Ashen Forest
    for i in range(4):
        put(i, 3, make_textured_tile("#3d3a40", "#545059", "#27252b", 130 + i, 6.5, 14, "pebble"))
        put(4 + i, 3, make_textured_tile("#2e292d", "#453e42", "#1c181c", 140 + i, 5.5, 10, "pebble"))
        put(8 + i, 3, make_textured_tile("#362a2d", "#523b3b", "#21171a", 150 + i, 5.0, 10, "ember"))
        put(12 + i, 3, make_textured_tile("#47443e", "#615c52", "#2e2c28", 160 + i, 6.5, 18, "grass"))

    # Row 4: Mountains & Sanctuary
    for i in range(4):
        put(i, 4, make_textured_tile("#484f5c", "#626b7d", "#2f3540", 170 + i, 5.5, 12, "pebble"))
        put(4 + i, 4, make_textured_tile("#8b9bb0", "#b8cae0", "#5d6b7d", 180 + i, 6.0, 14, "pebble"))
        put(8 + i, 4, make_textured_tile("#334459", "#5cc8e6", "#1e2938", 190 + i, 5.0, 8, "rune_tile"))
        put(12 + i, 4, make_textured_tile("#768299", "#98a6bf", "#4e586b", 200 + i, 7.0, 8, "marble"))

    # Row 5: Animated Water
    for f in range(4):
        put(f, 5, make_water_tile("#1d4d6b", "#2b7394", "#75c9d9", f, 0))
        put(4 + f, 5, make_water_tile("#1a6378", "#2d92a6", "#a8f0f5", f, 1))
        put(8 + f, 5, make_water_tile("#232959", "#3d4c9c", "#94b8ff", f, 2))
        put(12 + f, 5, make_water_tile("#14121f", "#26203b", "#5c4d82", f, 3))

    # Row 6: Waterfalls & Bridges
    for f in range(4):
        put(f, 6, make_waterfall_tile("#24718f", "#4cb5cc", "#d1fbff", f))
        put(4 + f, 6, make_waterfall_tile("#354185", "#697fe0", "#d4e3ff", f))
    put(8, 6, make_bridge_tile(True))
    put(9, 6, make_bridge_tile(False))
    # Stone bridge H / V
    sb_h = make_bridge_tile(True)
    px = sb_h.load()
    for y in range(32):
        for x in range(32):
            if px[x, y][3] > 0:
                lum = (px[x, y][0] + px[x, y][1] + px[x, y][2]) // 3
                px[x, y] = rgba(lum * 0.92, lum * 0.96, lum * 1.08)
    put(10, 6, sb_h)
    sb_v = make_bridge_tile(False)
    px = sb_v.load()
    for y in range(32):
        for x in range(32):
            if px[x, y][3] > 0:
                lum = (px[x, y][0] + px[x, y][1] + px[x, y][2]) // 3
                px[x, y] = rgba(lum * 0.92, lum * 0.96, lum * 1.08)
    put(11, 6, sb_v)

    # Row 7: Cliff walls & stairs
    for i in range(4):
        c = make_textured_tile("#3c404a", "#555b69", "#24272e", 300 + i, 5.0, 10, "cobble")
        put(i, 7, c)
    # Stairs
    st = Image.new("RGBA", (32, 32), hex_rgb("#484f5c"))
    d = ImageDraw.Draw(st)
    for step in range(4):
        y0 = step * 8
        d.rectangle([2, y0, 29, y0 + 5], fill=hex_rgb("#7e8a9c"))
        d.rectangle([2, y0 + 6, 29, y0 + 7], fill=hex_rgb("#313742"))
    put(4, 7, st)

    atlas.save(os.path.join(OUT_ENV, "world_tileset.png"))

# ---------------------------------------------------------------------------
# 2. Trees (Lush Oak, Tall Pine, Willow, Spirit Tree, Ashen Dead Tree, Frost Pine)
# ---------------------------------------------------------------------------
def make_oak_tree(w, h, leaf_hex, trunk_hex, seed, spirit_glow=False):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_shadow_ellipse(img, w // 2, h - 8, w * 0.34, 8, 120)
    d = ImageDraw.Draw(img)
    cx = w // 2
    # Rooted trunk
    trunk = hex_rgb(trunk_hex)
    trunk_d = shade_color(trunk, 0.6)
    trunk_l = shade_color(trunk, 1.25)
    d.polygon([(cx - 6, h - 8), (cx - 4, h // 2), (cx + 4, h // 2), (cx + 7, h - 8)], fill=trunk)
    d.line([(cx - 3, h - 9), (cx - 3, h // 2)], fill=trunk_l, width=2)
    d.line([(cx + 4, h - 9), (cx + 3, h // 2)], fill=trunk_d, width=2)
    # Canopy clusters
    base = hex_rgb(leaf_hex)
    clusters = [
        (cx - w * 0.22, h * 0.46, w * 0.24, h * 0.18),
        (cx + w * 0.22, h * 0.46, w * 0.24, h * 0.18),
        (cx, h * 0.50, w * 0.26, h * 0.18),
        (cx - w * 0.15, h * 0.30, w * 0.23, h * 0.19),
        (cx + w * 0.15, h * 0.30, w * 0.23, h * 0.19),
        (cx, h * 0.22, w * 0.24, h * 0.18),
    ]
    for i, (lx, ly, rx, ry) in enumerate(clusters):
        draw_leaf_cluster(img, lx, ly, rx, ry, base, seed=seed + i * 17)
    if spirit_glow:
        px = img.load()
        rng = random.Random(seed)
        for _ in range(28):
            gx = rng.randint(int(w * 0.2), int(w * 0.8))
            gy = rng.randint(int(h * 0.15), int(h * 0.55))
            if px[gx, gy][3] > 128:
                px[gx, gy] = rgba(160, 245, 255)
    return apply_outline(img)

def make_pine_tree(w, h, leaf_hex, trunk_hex, seed, snow=False):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_shadow_ellipse(img, w // 2, h - 7, w * 0.30, 7, 115)
    d = ImageDraw.Draw(img)
    cx = w // 2
    trunk = hex_rgb(trunk_hex)
    d.rectangle([cx - 4, h - 20, cx + 4, h - 7], fill=trunk)
    base = hex_rgb(leaf_hex)
    tiers = [
        (cx, h * 0.62, w * 0.36, h * 0.14),
        (cx, h * 0.45, w * 0.30, h * 0.14),
        (cx, h * 0.30, w * 0.22, h * 0.13),
        (cx, h * 0.17, w * 0.14, h * 0.11),
    ]
    for i, (lx, ly, rx, ry) in enumerate(tiers):
        draw_leaf_cluster(img, lx, ly, rx, ry, base, seed=seed + i * 31)
    if snow:
        px = img.load()
        for y in range(h):
            for x in range(w):
                if px[x, y][3] > 200 and (y == 0 or px[x, y - 1][3] < 50):
                    for dy in range(3):
                        if y + dy < h and px[x, y + dy][3] > 150:
                            px[x, y + dy] = rgba(220, 236, 250) if dy < 2 else rgba(160, 185, 212)
    return apply_outline(img)

def make_dead_ashen_tree(w, h, seed):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_shadow_ellipse(img, w // 2, h - 7, w * 0.28, 7, 100)
    d = ImageDraw.Draw(img)
    cx = w // 2
    bark = hex_rgb("#3b3538")
    bark_hi = hex_rgb("#5e5459")
    # Gnarled trunk & twisted branches
    d.polygon([(cx - 6, h - 7), (cx - 3, h * 0.42), (cx + 3, h * 0.42), (cx + 6, h - 7)], fill=bark)
    branches = [
        [(cx, h * 0.48), (cx - 14, h * 0.32), (cx - 20, h * 0.18)],
        [(cx, h * 0.44), (cx + 13, h * 0.29), (cx + 19, h * 0.15)],
        [(cx - 2, h * 0.42), (cx - 5, h * 0.20), (cx - 2, h * 0.10)],
        [(cx + 2, h * 0.52), (cx + 10, h * 0.40), (cx + 15, h * 0.34)],
    ]
    for br in branches:
        d.line(br, fill=bark, width=3)
        d.line([(br[0][0] - 1, br[0][1]), (br[1][0] - 1, br[1][1])], fill=bark_hi, width=1)
    # Glowing embers in crevices
    px = img.load()
    px[cx - 1, int(h * 0.65)] = rgba(255, 115, 45)
    px[cx, int(h * 0.64)] = rgba(255, 175, 80)
    return apply_outline(img)

# ---------------------------------------------------------------------------
# 3. Props: Ruins, Cottages, Campfire, Chest, Memory Echo, Rocks, Flowers, Bushes
# ---------------------------------------------------------------------------
def make_ancient_ruin_pillar():
    img = Image.new("RGBA", (32, 64), (0, 0, 0, 0))
    draw_shadow_ellipse(img, 16, 58, 12, 5, 115)
    d = ImageDraw.Draw(img)
    stone = hex_rgb("#68757a")
    stone_l = hex_rgb("#8fa1a6")
    stone_d = hex_rgb("#3e484d")
    d.rectangle([7, 16, 24, 57], fill=stone)
    d.rectangle([5, 50, 26, 58], fill=stone_l)
    d.rectangle([6, 12, 25, 18], fill=stone_l)
    d.line([(8, 18), (8, 50)], fill=stone_l, width=2)
    d.line([(23, 18), (23, 50)], fill=stone_d, width=2)
    # Cracks & moss
    moss = hex_rgb("#48824d")
    d.rectangle([7, 12, 14, 19], fill=moss)
    d.rectangle([16, 40, 24, 52], fill=moss)
    # Glowing faint rune in center
    px = img.load()
    for y in range(28, 38):
        px[15, y] = rgba(120, 220, 245)
        px[16, y] = rgba(120, 220, 245)
    px[13, 31] = rgba(120, 220, 245)
    px[18, 31] = rgba(120, 220, 245)
    return apply_outline(img)

def make_cottage(ruined=True):
    w, h = 96, 96
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_shadow_ellipse(img, w // 2, h - 10, 40, 10, 120)
    d = ImageDraw.Draw(img)
    wall = hex_rgb("#8c8379")
    wall_d = hex_rgb("#5e564f")
    roof = hex_rgb("#495869")
    roof_hi = hex_rgb("#6c8096")
    wood = hex_rgb("#4a3121")
    # Body
    d.rectangle([14, 44, 82, 86], fill=wall)
    d.rectangle([64, 44, 82, 86], fill=wall_d)
    # Timber framing
    for x in (14, 48, 80):
        d.rectangle([x, 44, x + 2, 86], fill=wood)
    d.rectangle([14, 44, 82, 47], fill=wood)
    # Door & warm candle window
    d.rectangle([28, 62, 42, 86], fill=wood)
    d.rectangle([31, 65, 39, 85], fill=hex_rgb("#382316"))
    d.rectangle([54, 56, 68, 68], fill=wood)
    d.rectangle([56, 58, 66, 66], fill=rgba(245, 190, 95) if not ruined else rgba(35, 38, 48))
    # Roof
    d.polygon([(8, 48), (48, 14), (88, 48)], fill=roof)
    for y in range(16, 48, 4):
        span = int((y - 14) * 1.15)
        d.line([(48 - span, y), (48, y)], fill=roof_hi, width=1)
    if ruined:
        # Missing shingle gap + moss
        d.rectangle([52, 26, 64, 34], fill=hex_rgb("#2e2c33"))
        draw_leaf_cluster(img, 24, 44, 9, 6, hex_rgb("#487a46"), seed=55)
        draw_leaf_cluster(img, 72, 80, 10, 6, hex_rgb("#487a46"), seed=56)
    return apply_outline(img)

def make_campfire_sheet():
    # 4 frames of 32x32
    sheet = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
    for f in range(4):
        tile = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        d = ImageDraw.Draw(tile)
        # Stones ring
        for a in range(8):
            ang = a * math.pi / 4.0
            sx = 16 + int(math.cos(ang) * 9)
            sy = 23 + int(math.sin(ang) * 4)
            d.ellipse([sx - 3, sy - 2, sx + 3, sy + 2], fill=hex_rgb("#646c75"))
        # Crossed logs
        d.line([(9, 25), (23, 19)], fill=hex_rgb("#54341e"), width=3)
        d.line([(9, 19), (23, 25)], fill=hex_rgb("#402514"), width=3)
        # Animated flame
        sway = int(math.sin(f * math.pi / 2.0) * 2)
        d.polygon([(11, 22), (16 + sway, 6 - (f % 2)), (21, 22)], fill=hex_rgb("#e85d22"))
        d.polygon([(13, 22), (16 + sway // 2, 11), (19, 22)], fill=hex_rgb("#ffae33"))
        d.polygon([(14, 22), (16, 15), (18, 22)], fill=hex_rgb("#fff1a8"))
        # Rising sparks
        px = tile.load()
        px[14 + (f % 3), 5 + (f % 2) * 2] = rgba(255, 210, 110)
        tile = apply_outline(tile)
        sheet.paste(tile, (f * 32, 0))
    return sheet

def make_memory_crystal_sheet():
    sheet = Image.new("RGBA", (128, 48), (0, 0, 0, 0))
    for f in range(4):
        tile = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
        draw_shadow_ellipse(tile, 16, 42, 8, 3, 100)
        d = ImageDraw.Draw(tile)
        bob = int(round(math.sin(f * math.pi / 2.0) * 2))
        cy = 22 + bob
        # Crystal facets
        d.polygon([(16, cy - 13), (23, cy - 2), (16, cy + 12), (9, cy - 2)], fill=hex_rgb("#48c6e8"))
        d.polygon([(16, cy - 13), (16, cy + 12), (9, cy - 2)], fill=hex_rgb("#96f2ff"))
        d.polygon([(16, cy - 6), (20, cy - 2), (16, cy + 6), (12, cy - 2)], fill=hex_rgb("#e8fdff"))
        tile = apply_outline(tile, rgba(22, 60, 88))
        sheet.paste(tile, (f * 32, 0))
    return sheet

def make_chest_sheet():
    sheet = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
    for open_state in (0, 1):
        tile = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        draw_shadow_ellipse(tile, 16, 27, 11, 4, 115)
        d = ImageDraw.Draw(tile)
        wood = hex_rgb("#784b2a")
        wood_d = hex_rgb("#4a2d18")
        gold = hex_rgb("#e8b848")
        if open_state == 0:
            d.rectangle([6, 12, 26, 26], fill=wood)
            d.rectangle([6, 11, 26, 16], fill=shade_color(wood, 1.2))
            d.rectangle([6, 17, 26, 18], fill=wood_d)
            d.rectangle([14, 15, 18, 20], fill=gold)
            d.rectangle([6, 12, 8, 26], fill=gold)
            d.rectangle([24, 12, 26, 26], fill=gold)
        else:
            d.rectangle([6, 16, 26, 26], fill=wood)
            d.rectangle([6, 7, 26, 13], fill=wood_d)
            d.rectangle([8, 13, 24, 17], fill=rgba(255, 225, 130))
            d.rectangle([6, 16, 8, 26], fill=gold)
            d.rectangle([24, 16, 26, 26], fill=gold)
        tile = apply_outline(tile)
        sheet.paste(tile, (open_state * 32, 0))
    return sheet

def make_nature_props():
    # Rocks, Flowers, Bushes, Herbs, Ore Veins, Letters, Statues
    # 1. Mossy Boulder 32x32
    rock = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw_shadow_ellipse(rock, 16, 26, 12, 4, 110)
    draw_shaded_blob(rock, 16, 19, 11, 8, hex_rgb("#68727a"), seed=12)
    draw_leaf_cluster(rock, 12, 13, 6, 4, hex_rgb("#487d4a"), seed=13)
    apply_outline(rock).save(os.path.join(OUT_ENV, "boulder_mossy.png"))

    # 2. Flower patches (Bluebell, Gold, Lavender) 32x32 each
    for name, petal in [("flowers_blue", "#63b8ff"), ("flowers_gold", "#ffd252"), ("flowers_violet", "#c48aff")]:
        fl = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        d = ImageDraw.Draw(fl)
        rng = random.Random(hash(name) & 0xFFFF)
        for _ in range(9):
            fx = rng.randint(4, 27)
            fy = rng.randint(5, 27)
            d.rectangle([fx, fy + 1, fx, fy + 3], fill=hex_rgb("#356b38"))
            d.rectangle([fx - 1, fy - 1, fx + 1, fy + 1], fill=hex_rgb(petal))
            d.point((fx, fy), fill=hex_rgb("#fff7d1"))
        fl.save(os.path.join(OUT_ENV, f"{name}.png"))

    # 3. Berry Bush & Healing Herb
    bush = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw_shadow_ellipse(bush, 16, 26, 11, 4, 100)
    draw_leaf_cluster(bush, 16, 18, 11, 9, hex_rgb("#387544"), seed=41)
    d = ImageDraw.Draw(bush)
    for bx, by in [(11, 15), (19, 14), (15, 20), (21, 19), (10, 20)]:
        d.ellipse([bx - 1, by - 1, bx + 1, by + 1], fill=hex_rgb("#e04356"))
    apply_outline(bush).save(os.path.join(OUT_ENV, "berry_bush.png"))

    herb = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(herb)
    for dx, dy in [(-4, 0), (0, -3), (4, 0), (-2, 3), (2, 3)]:
        d.polygon([(16, 22), (16 + dx - 2, 16 + dy), (16 + dx + 2, 14 + dy)], fill=hex_rgb("#5bd18a"))
    d.ellipse([14, 12, 18, 16], fill=hex_rgb("#b8fff0"))
    apply_outline(herb).save(os.path.join(OUT_ENV, "healing_herb.png"))

    # 4. Star-Iron Ore Vein
    ore = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw_shadow_ellipse(ore, 16, 26, 11, 4, 105)
    draw_shaded_blob(ore, 16, 19, 10, 8, hex_rgb("#4b5361"), seed=88)
    d = ImageDraw.Draw(ore)
    for ox, oy in [(12, 15), (19, 17), (15, 21)]:
        d.rectangle([ox, oy, ox + 2, oy + 2], fill=hex_rgb("#7ce3ff"))
    apply_outline(ore).save(os.path.join(OUT_ENV, "ore_vein.png"))

    # 5. Dropped Letter / Diary Page
    ltr = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(ltr)
    d.rectangle([5, 6, 18, 18], fill=hex_rgb("#f0dfb4"))
    d.line([(7, 9), (16, 9)], fill=hex_rgb("#8c734b"))
    d.line([(7, 12), (15, 12)], fill=hex_rgb("#8c734b"))
    d.line([(7, 15), (13, 15)], fill=hex_rgb("#8c734b"))
    d.ellipse([14, 14, 17, 17], fill=hex_rgb("#b83535"))
    apply_outline(ltr).save(os.path.join(OUT_ENV, "letter_prop.png"))

    # 6. Ancient Statue (Sanctuary / Mountains) 48x64
    statue = Image.new("RGBA", (48, 64), (0, 0, 0, 0))
    draw_shadow_ellipse(statue, 24, 58, 15, 5, 120)
    d = ImageDraw.Draw(statue)
    st = hex_rgb("#7c8a99")
    stl = hex_rgb("#a8b8c9")
    std = hex_rgb("#4c5663")
    d.rectangle([10, 48, 38, 58], fill=st)
    d.rectangle([12, 46, 36, 50], fill=stl)
    # Cloaked figure sculpture
    d.polygon([(15, 48), (19, 20), (29, 20), (33, 48)], fill=st)
    d.polygon([(15, 48), (19, 20), (24, 20), (22, 48)], fill=stl)
    d.ellipse([19, 10, 29, 21], fill=stl)
    # Glowing lantern held in hands
    d.ellipse([21, 28, 27, 34], fill=rgba(120, 235, 255))
    apply_outline(statue).save(os.path.join(OUT_ENV, "ancient_statue.png"))

    # 7. Swaying Tall Grass 24x24 (2 frames)
    tg = Image.new("RGBA", (48, 24), (0, 0, 0, 0))
    for f in range(2):
        g = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        d = ImageDraw.Draw(g)
        lean = 2 if f == 1 else -1
        for bx in (6, 10, 14, 18):
            d.line([(bx, 21), (bx + lean, 9)], fill=hex_rgb("#4f9452"), width=2)
            d.point((bx + lean, 8), fill=hex_rgb("#7ec972"))
        tg.paste(g, (f * 24, 0))
    tg.save(os.path.join(OUT_ENV, "tall_grass.png"))

def generate_all():
    generate_tileset()
    make_oak_tree(64, 80, "#32753d", "#5c3b28", 101).save(os.path.join(OUT_ENV, "tree_oak_lush.png"))
    make_oak_tree(48, 64, "#3f8745", "#66432e", 102).save(os.path.join(OUT_ENV, "tree_oak_small.png"))
    make_oak_tree(64, 80, "#2f7872", "#473b42", 103, spirit_glow=True).save(os.path.join(OUT_ENV, "tree_spirit.png"))
    make_pine_tree(48, 72, "#245c43", "#4d3224", 104).save(os.path.join(OUT_ENV, "tree_pine.png"))
    make_pine_tree(48, 72, "#32586b", "#45373d", 105, snow=True).save(os.path.join(OUT_ENV, "tree_frost_pine.png"))
    make_dead_ashen_tree(56, 72, 106).save(os.path.join(OUT_ENV, "tree_ashen.png"))
    make_ancient_ruin_pillar().save(os.path.join(OUT_ENV, "ruin_pillar.png"))
    make_cottage(ruined=True).save(os.path.join(OUT_ENV, "cottage_ruined.png"))
    make_cottage(ruined=False).save(os.path.join(OUT_ENV, "cottage_lit.png"))
    make_campfire_sheet().save(os.path.join(OUT_ENV, "campfire_sheet.png"))
    make_memory_crystal_sheet().save(os.path.join(OUT_ENV, "memory_crystal_sheet.png"))
    make_chest_sheet().save(os.path.join(OUT_ENV, "chest_sheet.png"))
    make_nature_props()
    print("Generated all environment pixel art assets.")

if __name__ == "__main__":
    generate_all()
