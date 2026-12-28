"""
Generates all character, NPC, enemy, boss spritesheets, dialogue portraits,
and UI / item icons for THE LAST MEMORY.
"""
import os
import math
import random
from PIL import Image, ImageDraw
from pixel_lib import hex_rgb, rgba, shade_color, apply_outline, draw_shadow_ellipse

OUT_CHAR = "/home/antigravity/the_last_memory/assets/sprites/characters"
OUT_ENEMY = "/home/antigravity/the_last_memory/assets/sprites/enemies"
OUT_PORT = "/home/antigravity/the_last_memory/assets/sprites/portraits"
OUT_UI = "/home/antigravity/the_last_memory/assets/sprites/ui"
for p in (OUT_CHAR, OUT_ENEMY, OUT_PORT, OUT_UI):
    os.makedirs(p, exist_ok=True)

# ---------------------------------------------------------------------------
# Humanoid Rig Renderer (48x48 per frame)
# ---------------------------------------------------------------------------
def draw_humanoid_frame(
    style, direction, state, frame, total_frames
):
    """
    direction: 'down', 'side', 'up'
    state: 'idle', 'walk', 'run', 'attack', 'dodge', 'interact', 'hurt', 'death'
    """
    img = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, base_y = 24, 41

    # Shadow
    if state != "death" or frame < 2:
        draw_shadow_ellipse(img, cx, base_y + 1, 9, 4, 110)

    skin = hex_rgb(style["skin"])
    skin_d = shade_color(skin, 0.78)
    hair = hex_rgb(style["hair"])
    hair_l = shade_color(hair, 1.25)
    cloak = hex_rgb(style["cloak"])
    cloak_d = shade_color(cloak, 0.65)
    cloak_l = shade_color(cloak, 1.22)
    tunic = hex_rgb(style["tunic"])
    boots = hex_rgb(style["boots"])
    accent = hex_rgb(style["accent"])

    t = frame / max(1, total_frames)
    phase = t * math.pi * 2.0

    # Motion offsets
    bob = 0
    lean_x = 0
    leg_l_dy, leg_r_dy = 0, 0
    leg_l_dx, leg_r_dx = 0, 0
    arm_swing = 0
    cloak_sway = 0

    if state == "idle":
        bob = 1 if (frame % 4) in (1, 2) else 0
        cloak_sway = 1 if (frame % 4) >= 2 else 0
    elif state == "walk":
        bob = -1 if abs(math.sin(phase)) > 0.6 else 0
        s = math.sin(phase)
        if direction == "side":
            leg_l_dx = int(round(s * 4))
            leg_r_dx = -leg_l_dx
        else:
            leg_l_dy = int(round(s * 2))
            leg_r_dy = -leg_l_dy
        arm_swing = int(round(s * 3))
        cloak_sway = int(round(math.cos(phase) * 1.5))
    elif state == "run":
        bob = -2 if abs(math.sin(phase)) > 0.45 else 0
        s = math.sin(phase)
        lean_x = 2 if direction == "side" else 0
        if direction == "side":
            leg_l_dx = int(round(s * 6))
            leg_r_dx = -leg_l_dx
        else:
            leg_l_dy = int(round(s * 3))
            leg_r_dy = -leg_l_dy
        arm_swing = int(round(s * 5))
        cloak_sway = int(round(-2 + math.cos(phase) * 2))
    elif state == "attack":
        lean_x = 3 if (direction == "side" and frame in (1, 2)) else 0
        bob = 1 if frame in (1, 2) else 0
        cloak_sway = -3 if frame >= 1 else 0
    elif state == "dodge":
        # Low crouched roll/dash
        bob = 4
        lean_x = (frame - 1) * 2 if direction == "side" else 0
        cloak_sway = -4
    elif state == "interact":
        bob = 2 if frame == 1 else 1
    elif state == "hurt":
        lean_x = -2
        bob = -1
    elif state == "death":
        fall = min(1.0, frame / 3.0)
        # Draw fallen silhouette for frames 2-3
        if frame >= 2:
            d.ellipse([12, 34, 34, 42], fill=cloak_d)
            d.ellipse([14, 32, 32, 39], fill=cloak)
            d.ellipse([11, 31, 19, 38], fill=hair)
            if style.get("has_lantern"):
                d.ellipse([32, 35, 37, 40], fill=rgba(180, 140, 80, 180 if frame == 2 else 90))
            return apply_outline(img)
        bob = int(fall * 6)

    ox = cx + lean_x
    oy = base_y + bob

    # Back cape/cloak behind body when facing down or side
    if direction == "down":
        d.polygon([
            (ox - 7, oy - 18),
            (ox + 7, oy - 18),
            (ox + 9 + cloak_sway, oy - 4),
            (ox - 9 + cloak_sway, oy - 4),
        ], fill=cloak_d)
    elif direction == "side":
        d.polygon([
            (ox - 3, oy - 19),
            (ox - 10 + cloak_sway, oy - 5),
            (ox - 1, oy - 4),
        ], fill=cloak_d)

    # Legs & Boots
    if direction == "side":
        d.rectangle([ox - 3 + leg_l_dx, oy - 9, ox + leg_l_dx, oy - 1], fill=boots)
        d.rectangle([ox + leg_r_dx, oy - 9, ox + 3 + leg_r_dx, oy - 1], fill=shade_color(boots, 0.8))
    else:
        d.rectangle([ox - 5, oy - 9 + leg_l_dy, ox - 1, oy - 1 + leg_l_dy], fill=boots)
        d.rectangle([ox + 1, oy - 9 + leg_r_dy, ox + 5, oy - 1 + leg_r_dy], fill=boots)

    # Torso / Tunic
    if direction == "side":
        d.rectangle([ox - 4, oy - 20, ox + 4, oy - 9], fill=tunic)
        d.rectangle([ox - 4, oy - 12, ox + 4, oy - 10], fill=boots)
        # Scarf/shoulder mantle
        d.polygon([(ox - 5, oy - 21), (ox + 5, oy - 21), (ox + 3, oy - 15), (ox - 6, oy - 14)], fill=cloak)
    else:
        d.rectangle([ox - 6, oy - 20, ox + 6, oy - 9], fill=tunic)
        d.rectangle([ox - 6, oy - 12, ox + 6, oy - 10], fill=boots)
        # Belt buckle
        d.rectangle([ox - 1, oy - 12, ox + 1, oy - 10], fill=accent)
        # Scarf / Mantle
        d.polygon([(ox - 7, oy - 21), (ox + 7, oy - 21), (ox + 5, oy - 15), (ox - 5, oy - 15)], fill=cloak)
        if direction == "up":
            # Full back cloak
            d.polygon([
                (ox - 7, oy - 20),
                (ox + 7, oy - 20),
                (ox + 9 + cloak_sway, oy - 4),
                (ox - 9 + cloak_sway, oy - 4),
            ], fill=cloak)
            d.line([(ox - 4, oy - 19), (ox - 6 + cloak_sway, oy - 5)], fill=cloak_l)

    # Arms
    if direction == "side":
        d.rectangle([ox - 1 + arm_swing, oy - 18, ox + 3 + arm_swing, oy - 11], fill=cloak_l)
        d.rectangle([ox - 1 + arm_swing, oy - 11, ox + 2 + arm_swing, oy - 9], fill=skin)
    else:
        d.rectangle([ox - 8, oy - 19 + arm_swing // 2, ox - 5, oy - 11 + arm_swing // 2], fill=cloak)
        d.rectangle([ox - 8, oy - 11 + arm_swing // 2, ox - 6, oy - 9 + arm_swing // 2], fill=skin)
        d.rectangle([ox + 5, oy - 19 - arm_swing // 2, ox + 8, oy - 11 - arm_swing // 2], fill=cloak)
        d.rectangle([ox + 6, oy - 11 - arm_swing // 2, ox + 8, oy - 9 - arm_swing // 2], fill=skin)

    # Head & Face
    hx, hy = ox, oy - 27
    if direction == "side":
        d.ellipse([hx - 5, hy - 6, hx + 6, hy + 6], fill=skin)
        # Hair (spiky swept back)
        d.ellipse([hx - 6, hy - 8, hx + 5, hy + 1], fill=hair)
        d.polygon([(hx - 7, hy - 5), (hx - 2, hy - 7), (hx - 4, hy + 3)], fill=hair)
        d.line([(hx - 4, hy - 6), (hx + 3, hy - 6)], fill=hair_l)
        # Eye
        d.rectangle([hx + 2, hy - 1, hx + 3, hy + 1], fill=hex_rgb("#1c2433"))
    elif direction == "down":
        d.ellipse([hx - 6, hy - 6, hx + 6, hy + 6], fill=skin)
        # Shading on chin
        d.line([(hx - 4, hy + 5), (hx + 4, hy + 5)], fill=skin_d)
        # Hair bangs
        d.ellipse([hx - 7, hy - 8, hx + 7, hy], fill=hair)
        d.polygon([(hx - 6, hy - 3), (hx - 2, hy - 1), (hx + 2, hy - 3), (hx + 6, hy - 1), (hx + 6, hy - 5), (hx - 6, hy - 5)], fill=hair)
        d.line([(hx - 4, hy - 6), (hx + 3, hy - 6)], fill=hair_l)
        # Eyes
        d.rectangle([hx - 3, hy, hx - 2, hy + 2], fill=hex_rgb("#1c2433"))
        d.rectangle([hx + 2, hy, hx + 3, hy + 2], fill=hex_rgb("#1c2433"))
    else:  # up
        d.ellipse([hx - 6, hy - 7, hx + 6, hy + 5], fill=hair)
        d.line([(hx - 4, hy - 5), (hx + 3, hy - 5)], fill=hair_l)

    # Optional Hat/Hood for certain NPCs
    if style.get("hood"):
        d.arc([hx - 7, hy - 9, hx + 7, hy + 4], 160, 20, fill=cloak_d, width=3)

    # Elian's Memory Lantern (or NPC prop)
    if style.get("has_lantern") and state not in ("attack", "death"):
        lx = ox + (6 if direction == "side" else -8)
        ly = oy - 11 + (arm_swing // 2)
        if state == "interact":
            lx += 3 if direction == "side" else 2
            ly -= 2
        if direction != "up":
            d.rectangle([lx - 2, ly, lx + 2, ly + 5], fill=hex_rgb("#3b2e26"))
            d.rectangle([lx - 1, ly + 1, lx + 1, ly + 4], fill=rgba(255, 224, 128))

    # Attack Echo Blade Slash Arc!
    if state == "attack":
        slash_c1 = rgba(125, 240, 255, 235)
        slash_c2 = rgba(255, 248, 200, 255)
        if frame == 1:
            if direction == "down":
                d.arc([ox - 16, oy - 12, ox + 16, oy + 6], 15, 165, fill=slash_c1, width=4)
                d.arc([ox - 14, oy - 10, ox + 14, oy + 4], 25, 155, fill=slash_c2, width=2)
            elif direction == "up":
                d.arc([ox - 16, oy - 36, ox + 16, oy - 14], 195, 345, fill=slash_c1, width=4)
                d.arc([ox - 14, oy - 34, ox + 14, oy - 16], 205, 335, fill=slash_c2, width=2)
            else:
                d.arc([ox - 4, oy - 28, ox + 20, oy - 2], 285, 75, fill=slash_c1, width=4)
                d.arc([ox - 2, oy - 26, ox + 18, oy - 4], 295, 65, fill=slash_c2, width=2)
        elif frame == 2:
            if direction == "down":
                d.arc([ox - 15, oy - 10, ox + 15, oy + 5], 60, 175, fill=rgba(125, 240, 255, 140), width=2)
            elif direction == "up":
                d.arc([ox - 15, oy - 34, ox + 15, oy - 16], 240, 355, fill=rgba(125, 240, 255, 140), width=2)
            else:
                d.arc([ox - 2, oy - 26, ox + 19, oy - 3], 330, 85, fill=rgba(125, 240, 255, 140), width=2)

    if state == "hurt":
        # Tint flash
        px = img.load()
        for y in range(48):
            for x in range(48):
                if px[x, y][3] > 128:
                    r, g, b, a = px[x, y]
                    px[x, y] = (min(255, r + 95), max(0, g - 20), max(0, b - 20), a)

    return apply_outline(img)

def generate_elian():
    style = {
        "skin": "#f0c8a8",
        "hair": "#5c3b28",
        "cloak": "#265c6b",
        "tunic": "#3a3545",
        "boots": "#4d3222",
        "accent": "#f5c556",
        "has_lantern": True,
    }
    rows = [
        ("down", "idle", 4),
        ("side", "idle", 4),
        ("up", "idle", 4),
        ("down", "walk", 6),
        ("side", "walk", 6),
        ("up", "walk", 6),
        ("down", "run", 6),
        ("side", "run", 6),
        ("up", "run", 6),
        ("down", "attack", 4),
        ("side", "attack", 4),
        ("up", "attack", 4),
        ("side", "dodge", 4),
        ("down", "interact", 3),
        ("down", "hurt", 2),
        ("down", "death", 4),
    ]
    sheet = Image.new("RGBA", (48 * 6, 48 * len(rows)), (0, 0, 0, 0))
    for r_idx, (direction, state, count) in enumerate(rows):
        for f in range(count):
            frame_img = draw_humanoid_frame(style, direction, state, f, count)
            sheet.paste(frame_img, (f * 48, r_idx * 48))
    sheet.save(os.path.join(OUT_CHAR, "elian_sheet.png"))

def generate_npcs():
    npcs = {
        "bram": {
            "skin": "#deb496", "hair": "#c9ccd1", "cloak": "#4a5c3d",
            "tunic": "#3b2f26", "boots": "#332218", "accent": "#e0a94f",
            "has_lantern": True, "hood": True
        },
        "vesper": {
            "skin": "#d4ad92", "hair": "#3c4b5c", "cloak": "#2a4e73",
            "tunic": "#253140", "boots": "#262229", "accent": "#70d6ff",
            "has_lantern": True
        },
        "mira": {
            "skin": "#f2cdb3", "hair": "#6b3e35", "cloak": "#8f4b5a",
            "tunic": "#cfc4b4", "boots": "#47332b", "accent": "#ffd980",
            "has_lantern": True
        },
        "garret": {
            "skin": "#cfa080", "hair": "#2e2725", "cloak": "#5c3b28",
            "tunic": "#45424a", "boots": "#2b2019", "accent": "#e67b3c",
            "has_lantern": False
        },
        "soren": {
            "skin": "#d6b8a7", "hair": "#75727a", "cloak": "#3d373d",
            "tunic": "#262226", "boots": "#1e1a1e", "accent": "#ff7a45",
            "has_lantern": False, "hood": True
        },
        "lyra": {
            "skin": "#f5d7c4", "hair": "#d9e3f5", "cloak": "#4b5ea8",
            "tunic": "#dce6fa", "boots": "#39446e", "accent": "#9ceeff",
            "has_lantern": True
        },
    }
    for name, style in npcs.items():
        sheet = Image.new("RGBA", (48 * 4, 48 * 4), (0, 0, 0, 0))
        rows = [("down", "idle", 4), ("side", "walk", 4), ("down", "interact", 3), ("down", "hurt", 2)]
        for r_idx, (d_dir, st, cnt) in enumerate(rows):
            for f in range(cnt):
                sheet.paste(draw_humanoid_frame(style, d_dir, st, f, cnt), (f * 48, r_idx * 48))
        sheet.save(os.path.join(OUT_CHAR, f"npc_{name}.png"))
        generate_portrait(name, style).save(os.path.join(OUT_PORT, f"portrait_{name}.png"))

    # Also Elian portrait
    generate_portrait("elian", {
        "skin": "#f0c8a8", "hair": "#5c3b28", "cloak": "#265c6b", "accent": "#f5c556"
    }).save(os.path.join(OUT_PORT, "portrait_elian.png"))

def generate_portrait(name, style):
    img = Image.new("RGBA", (64, 64), hex_rgb("#161c29"))
    d = ImageDraw.Draw(img)
    for y in range(64):
        c = shade_color(hex_rgb("#1b2538"), 0.8 + (64 - y) / 160.0)
        d.line([(0, y), (63, y)], fill=c)
    skin = hex_rgb(style["skin"])
    skin_d = shade_color(skin, 0.78)
    hair = hex_rgb(style["hair"])
    hair_d = shade_color(hair, 0.75)
    hair_l = shade_color(hair, 1.25)
    cloak = hex_rgb(style["cloak"])
    cloak_l = shade_color(cloak, 1.2)
    accent = hex_rgb(style["accent"])
    # Long back hair for Mira / Lyra
    if name in ("lyra", "mira"):
        d.polygon([(14, 22), (10, 56), (54, 56), (50, 22)], fill=hair_d)
    # Shoulders
    d.polygon([(8, 63), (18, 43), (46, 43), (56, 63)], fill=cloak)
    d.polygon([(14, 63), (20, 44), (32, 48), (28, 63)], fill=cloak_l)
    d.rectangle([28, 47, 36, 53], fill=accent)
    # Neck & Head
    d.rectangle([26, 37, 38, 47], fill=skin_d)
    d.ellipse([18, 13, 46, 42], fill=skin)
    # Beard for Bram / Garret
    if name == "bram":
        d.polygon([(20, 32), (32, 48), (44, 32), (40, 39), (24, 39)], fill=hair)
    elif name == "garret":
        d.rectangle([21, 33, 43, 41], fill=hair_d)
    # Hair front
    d.ellipse([16, 9, 48, 27], fill=hair)
    d.polygon([(16, 19), (24, 23), (32, 17), (40, 23), (48, 19), (46, 12), (18, 12)], fill=hair)
    d.arc([20, 11, 44, 21], 200, 340, fill=hair_l, width=2)
    # Hood for Bram / Soren
    if style.get("hood"):
        d.arc([12, 5, 52, 44], 155, 25, fill=cloak, width=5)
    # Eyes & shine
    d.rectangle([23, 25, 27, 29], fill=hex_rgb("#ffffff"))
    d.rectangle([37, 25, 41, 29], fill=hex_rgb("#ffffff"))
    eye_col = hex_rgb("#22384d") if name != "soren" else hex_rgb("#b84b3e")
    if name == "lyra":
        eye_col = hex_rgb("#3580b5")
    d.rectangle([24, 26, 27, 29], fill=eye_col)
    d.rectangle([38, 26, 41, 29], fill=eye_col)
    d.point((24, 26), fill=hex_rgb("#ffffff"))
    d.point((38, 26), fill=hex_rgb("#ffffff"))
    # Brows & mouth
    d.line([(22, 23), (28, 24)], fill=hair_d, width=2)
    d.line([(36, 24), (42, 23)], fill=hair_d, width=2)
    d.line([(29, 35), (35, 35)], fill=skin_d, width=2)
    d.rectangle([0, 0, 63, 63], outline=accent, width=2)
    return img

# ---------------------------------------------------------------------------
# Enemy & Boss Sprite Sheets
# ---------------------------------------------------------------------------
def draw_creature_frame(kind, state, frame, total, size=48):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy = size // 2, int(size * 0.56)
    t = frame / max(1, total)
    phase = t * math.pi * 2.0
    bob = int(round(math.sin(phase) * (2 if state != "attack" else 3)))

    if state == "death" and frame >= total - 1:
        for k in range(6):
            rx = cx + int(math.cos(k * 1.1) * (size * 0.16))
            ry = cy + int(size * 0.18) + (k % 3)
            d.ellipse([rx - 2, ry - 2, rx + 2, ry + 2], fill=rgba(140, 160, 190, 120))
        return img

    draw_shadow_ellipse(img, cx, int(size * 0.84), int(size * 0.28), int(size * 0.08), 115)

    palettes = {
        "briar_stalker": ("#291e33", "#4c325e", "#d64eff"),
        "tide_lurker": ("#1b3d4f", "#2d6d82", "#6ef2ff"),
        "hollow_shade": ("#24242b", "#454552", "#c8d6f0"),
        "ash_wraith": ("#33201e", "#693228", "#ff8e3c"),
        "stone_sentinel": ("#454b54", "#707a8a", "#66e3ff"),
        "boss_tide_serpent": ("#133a4d", "#24768f", "#73ffea"),
        "boss_name_thief": ("#26192e", "#523263", "#ff6ec7"),
        "boss_archivist": ("#384457", "#6d83a6", "#ffd966"),
        "boss_hollow_silence": ("#141124", "#3b2c66", "#a8e6ff"),
    }
    dark_h, mid_h, glow_h = palettes[kind]
    dark = hex_rgb(dark_h)
    mid = hex_rgb(mid_h)
    hi = shade_color(mid, 1.28)
    glow = hex_rgb(glow_h)

    scale = size / 48.0
    lunge = int(4 * scale) if state == "attack" and frame in (1, 2) else 0
    if state == "death":
        bob += int(frame * 3 * scale)

    # Distinct silhouettes per creature type
    if "serpent" in kind:
        for seg in range(4):
            sx = cx - int(10 * scale) + seg * int(6 * scale)
            sy = cy + int(math.sin(phase + seg) * 4 * scale) + bob
            r = int((11 - seg * 1.5) * scale)
            d.ellipse([sx - r, sy - r, sx + r, sy + r], fill=mid if seg % 2 == 0 else dark)
        hx, hy = cx + lunge, cy - int(12 * scale) + bob
        d.polygon([(hx - 10, hy), (hx, hy - 12), (hx + 12, hy - 2), (hx + 4, hy + 8)], fill=hi)
        d.rectangle([hx + 3, hy - 5, hx + 6, hy - 2], fill=glow)
    elif "sentinel" in kind or "archivist" in kind:
        bw = int(13 * scale)
        bh = int(14 * scale)
        d.rectangle([cx - bw, cy - bh + bob, cx + bw, cy + int(8 * scale) + bob], fill=mid)
        d.rectangle([cx - bw, cy - bh + bob, cx + bw, cy - bh + int(5 * scale) + bob], fill=hi)
        d.rectangle([cx - bw - int(5 * scale), cy - bh + 2 + bob, cx - bw + 2, cy + bob], fill=dark)
        d.rectangle([cx + bw - 2, cy - bh + 2 + bob, cx + bw + int(5 * scale), cy + bob], fill=dark)
        d.ellipse([cx - int(4 * scale), cy - int(5 * scale) + bob, cx + int(4 * scale), cy + int(3 * scale) + bob], fill=glow)
        d.rectangle([cx - int(6 * scale), cy - bh + int(6 * scale) + bob, cx + int(6 * scale), cy - bh + int(9 * scale) + bob], fill=glow)
    elif "hollow_silence" in kind:
        # Majestic cosmic shadow entity with tattered wing-cloak, halo crown, and safe-radius orbiting shards
        sway = int(math.sin(phase) * 3)
        # Wing tendrils
        d.polygon([(cx, cy - 30 + bob), (cx - 34, cy - 10 + bob + sway), (cx - 26, cy + 20 + bob), (cx - 10, cy + 8 + bob)], fill=dark)
        d.polygon([(cx, cy - 30 + bob), (cx + 34, cy - 10 + bob - sway), (cx + 26, cy + 20 + bob), (cx + 10, cy + 8 + bob)], fill=dark)
        # Tattered lower cloak
        d.polygon([
            (cx - 18, cy + 26 + bob), (cx - 12, cy - 20 + bob),
            (cx, cy - 32 + bob), (cx + 12, cy - 20 + bob),
            (cx + 18, cy + 26 + bob), (cx + 8, cy + 19 + bob),
            (cx, cy + 28 + bob), (cx - 8, cy + 19 + bob),
        ], fill=mid)
        # Halo arc behind head
        d.arc([cx - 18, cy - 42 + bob, cx + 18, cy - 8 + bob], 190, 350, fill=glow, width=2)
        # Mask & glowing eyes
        d.ellipse([cx - 9, cy - 28 + bob, cx + 9, cy - 10 + bob], fill=hi)
        d.rectangle([cx - 6, cy - 21 + bob, cx - 2, cy - 17 + bob], fill=glow)
        d.rectangle([cx + 2, cy - 21 + bob, cx + 6, cy - 17 + bob], fill=glow)
        # Core chest crystal
        d.polygon([(cx, cy - 4 + bob), (cx + 6, cy + 4 + bob), (cx, cy + 12 + bob), (cx - 6, cy + 4 + bob)], fill=glow)
        # Orbiting shards strictly inside 96x96 cell
        for orb in range(4):
            oa = phase + orb * math.pi / 2.0
            ox = cx + int(math.cos(oa) * 28)
            oy = cy - 4 + int(math.sin(oa) * 10)
            d.polygon([(ox, oy - 4), (ox + 3, oy), (ox, oy + 4), (ox - 3, oy)], fill=glow)
    elif "wraith" in kind or "shade" in kind or "name_thief" in kind:
        # Floating hooded specter with tattered cloak & glowing eyes
        w = int(11 * scale)
        d.polygon([
            (cx, cy - int(15 * scale) + bob),
            (cx + w + lunge // 2, cy + int(8 * scale) + bob),
            (cx + w // 2, cy + int(13 * scale) + bob),
            (cx, cy + int(9 * scale) + bob),
            (cx - w // 2, cy + int(13 * scale) + bob),
            (cx - w, cy + int(8 * scale) + bob),
        ], fill=mid)
        d.ellipse([cx - int(7 * scale), cy - int(16 * scale) + bob, cx + int(7 * scale), cy - int(4 * scale) + bob], fill=dark)
        d.rectangle([cx - int(4 * scale), cy - int(11 * scale) + bob, cx - int(1 * scale), cy - int(9 * scale) + bob], fill=glow)
        d.rectangle([cx + int(1 * scale), cy - int(11 * scale) + bob, cx + int(4 * scale), cy - int(9 * scale) + bob], fill=glow)
    else:
        # Briar stalker / Tide lurker quadruped beast
        bw = int(11 * scale)
        d.ellipse([cx - bw + lunge, cy - int(7 * scale) + bob, cx + bw + lunge, cy + int(6 * scale) + bob], fill=mid)
        d.ellipse([cx + int(3 * scale) + lunge, cy - int(11 * scale) + bob, cx + int(13 * scale) + lunge, cy + bob], fill=hi)
        # Spikes / fins
        d.polygon([(cx - 4 + lunge, cy - 6 + bob), (cx - 8 + lunge, cy - 15 + bob), (cx + 1 + lunge, cy - 8 + bob)], fill=dark)
        d.polygon([(cx - 10 + lunge, cy - 2 + bob), (cx - 15 + lunge, cy - 10 + bob), (cx - 5 + lunge, cy - 4 + bob)], fill=dark)
        # Legs
        leg_s = int(math.sin(phase) * 3) if state == "move" else 0
        d.rectangle([cx - 8 + leg_s, cy + 4 + bob, cx - 5 + leg_s, cy + 12 + bob], fill=dark)
        d.rectangle([cx + 4 - leg_s, cy + 4 + bob, cx + 7 - leg_s, cy + 12 + bob], fill=dark)
        # Eyes
        d.rectangle([cx + 8 + lunge, cy - 7 + bob, cx + 10 + lunge, cy - 5 + bob], fill=glow)

    if state == "attack" and frame == 2:
        # Attack burst ring/claw
        d.arc([cx - int(16 * scale), cy - int(16 * scale), cx + int(16 * scale), cy + int(16 * scale)],
              20, 160, fill=glow, width=max(2, int(2 * scale)))

    if state == "hurt":
        px = img.load()
        for y in range(size):
            for x in range(size):
                if px[x, y][3] > 128:
                    r, g, b, a = px[x, y]
                    px[x, y] = (min(255, r + 110), min(255, g + 80), min(255, b + 80), a)

    return apply_outline(img)

def generate_enemies_and_bosses():
    enemies = [
        ("briar_stalker", 48),
        ("tide_lurker", 48),
        ("hollow_shade", 48),
        ("ash_wraith", 48),
        ("stone_sentinel", 48),
        ("boss_tide_serpent", 64),
        ("boss_name_thief", 64),
        ("boss_archivist", 64),
        ("boss_hollow_silence", 96),
    ]
    rows = [("idle", 4), ("move", 6), ("attack", 4), ("hurt", 2), ("death", 4)]
    for kind, sz in enemies:
        sheet = Image.new("RGBA", (sz * 6, sz * len(rows)), (0, 0, 0, 0))
        for r_idx, (st, cnt) in enumerate(rows):
            for f in range(cnt):
                sheet.paste(draw_creature_frame(kind, st, f, cnt, sz), (f * sz, r_idx * sz))
        sheet.save(os.path.join(OUT_ENEMY, f"{kind}.png"))

# ---------------------------------------------------------------------------
# UI & Touch Controls & Item Icons
# ---------------------------------------------------------------------------
def generate_ui_assets():
    # Joystick ring 160x160
    ring = Image.new("RGBA", (160, 160), (0, 0, 0, 0))
    d = ImageDraw.Draw(ring)
    d.ellipse([6, 6, 154, 154], fill=rgba(18, 24, 38, 90), outline=rgba(180, 220, 240, 140), width=3)
    d.ellipse([26, 26, 134, 134], outline=rgba(180, 220, 240, 55), width=2)
    ring.save(os.path.join(OUT_UI, "joystick_base.png"))

    # Joystick knob 72x72
    knob = Image.new("RGBA", (72, 72), (0, 0, 0, 0))
    d = ImageDraw.Draw(knob)
    d.ellipse([4, 4, 68, 68], fill=rgba(110, 210, 240, 175), outline=rgba(230, 250, 255, 220), width=3)
    d.ellipse([18, 16, 40, 34], fill=rgba(255, 255, 255, 80))
    knob.save(os.path.join(OUT_UI, "joystick_knob.png"))

    # Action button icons (64x64)
    def make_btn(name, bg_rgba, fg_draw):
        btn = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
        bd = ImageDraw.Draw(btn)
        bd.ellipse([3, 3, 61, 61], fill=bg_rgba, outline=rgba(225, 240, 255, 190), width=2)
        fg_draw(bd)
        btn.save(os.path.join(OUT_UI, f"{name}.png"))

    # Attack Sword
    make_btn("btn_attack", rgba(160, 48, 62, 160), lambda bd: (
        bd.line([(18, 46), (46, 18)], fill=rgba(240, 250, 255), width=5),
        bd.line([(20, 36), (28, 44)], fill=rgba(255, 210, 110), width=4),
        bd.polygon([(42, 16), (49, 15), (48, 22)], fill=rgba(130, 240, 255))
    ))
    # Interact Hand / Lantern Spark
    make_btn("btn_interact", rgba(46, 128, 150, 165), lambda bd: (
        bd.polygon([(32, 14), (44, 32), (32, 50), (20, 32)], fill=rgba(255, 232, 145)),
        bd.polygon([(32, 21), (39, 32), (32, 43), (25, 32)], fill=rgba(255, 255, 240))
    ))
    # Dodge Dash
    make_btn("btn_dodge", rgba(58, 72, 125, 160), lambda bd: (
        bd.polygon([(16, 32), (38, 18), (38, 26), (50, 26), (50, 38), (38, 38), (38, 46)], fill=rgba(205, 240, 255))
    ))
    # Run Boot / Wing
    make_btn("btn_run", rgba(52, 102, 74, 155), lambda bd: (
        bd.polygon([(20, 42), (30, 20), (46, 20), (38, 30), (46, 30), (28, 46)], fill=rgba(180, 255, 195))
    ))

    # Item Icons (24x24)
    icons = {
        "icon_berry": ("#d63b52", "circle"),
        "icon_herb": ("#5be398", "leaf"),
        "icon_tonic": ("#54d2ff", "flask"),
        "icon_ore": ("#7ae6ff", "crystal"),
        "icon_shard": ("#b8f4ff", "crystal"),
        "icon_letter": ("#f0dfb4", "scroll"),
        "icon_locket": ("#f0c05a", "circle"),
        "icon_clapper": ("#b5c2d1", "bell"),
        "icon_sword": ("#9ceeff", "sword"),
    }
    for iname, (col_h, shape) in icons.items():
        ic = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        d = ImageDraw.Draw(ic)
        c = hex_rgb(col_h)
        cl = shade_color(c, 1.3)
        if shape == "circle":
            d.ellipse([5, 5, 19, 19], fill=c)
            d.ellipse([8, 8, 12, 12], fill=cl)
        elif shape == "leaf":
            d.polygon([(5, 18), (9, 7), (19, 5), (15, 15)], fill=c)
            d.line([(6, 17), (16, 8)], fill=cl, width=1)
        elif shape == "flask":
            d.rectangle([10, 4, 14, 9], fill=hex_rgb("#c7b8a3"))
            d.ellipse([6, 9, 18, 20], fill=c)
            d.ellipse([9, 11, 13, 14], fill=cl)
        elif shape == "crystal":
            d.polygon([(12, 3), (19, 12), (12, 21), (5, 12)], fill=c)
            d.polygon([(12, 3), (12, 21), (5, 12)], fill=cl)
        elif shape == "scroll":
            d.rectangle([5, 5, 19, 19], fill=c)
            d.line([(8, 9), (16, 9)], fill=hex_rgb("#6e5638"))
            d.line([(8, 13), (16, 13)], fill=hex_rgb("#6e5638"))
            d.line([(8, 16), (13, 16)], fill=hex_rgb("#6e5638"))
        elif shape == "bell":
            d.polygon([(7, 17), (9, 7), (15, 7), (17, 17)], fill=c)
            d.ellipse([10, 17, 14, 20], fill=hex_rgb("#f5d16c"))
        elif shape == "sword":
            d.line([(5, 19), (19, 5)], fill=c, width=3)
            d.line([(7, 13), (11, 17)], fill=hex_rgb("#f5c556"), width=2)
        apply_outline(ic).save(os.path.join(OUT_UI, f"{iname}.png"))

    # App Icon 192x192 for Android launcher
    app_icon = Image.new("RGBA", (192, 192), hex_rgb("#131c2e"))
    d = ImageDraw.Draw(app_icon)
    for y in range(192):
        col = shade_color(hex_rgb("#182842"), 0.7 + (192 - y) / 320.0)
        d.line([(0, y), (191, y)], fill=col)
    # Glowing Memory Lantern Emblem
    d.ellipse([40, 40, 152, 152], fill=rgba(64, 185, 225, 45))
    d.ellipse([58, 58, 134, 134], fill=rgba(255, 215, 110, 75))
    d.polygon([(96, 36), (124, 96), (96, 156), (68, 96)], fill=hex_rgb("#48c6e8"))
    d.polygon([(96, 36), (96, 156), (68, 96)], fill=hex_rgb("#a6f5ff"))
    d.ellipse([82, 82, 110, 110], fill=hex_rgb("#fff4bd"))
    app_icon.save("/home/antigravity/the_last_memory/assets/icon.png")

if __name__ == "__main__":
    generate_elian()
    generate_npcs()
    generate_enemies_and_bosses()
    generate_ui_assets()
    print("Generated all character, NPC, enemy, boss, portrait, and UI assets.")
