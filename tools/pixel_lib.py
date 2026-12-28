"""
Procedural Cinematic Pixel Art Toolkit for THE LAST MEMORY.
Provides palette helpers, dithering, hue-shifted outlines, organic canopies,
masonry textures, water animation, and multi-state character/creature rendering.
"""
import math
import random
from PIL import Image, ImageDraw

def hex_rgb(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)

def rgba(r, g, b, a=255):
    return (max(0, min(255, int(r))), max(0, min(255, int(g))), max(0, min(255, int(b))), max(0, min(255, int(a))))

def lerp_color(c1, c2, t):
    t = max(0.0, min(1.0, t))
    return (
        int(c1[0] + (c2[0] - c1[0]) * t),
        int(c1[1] + (c2[1] - c1[1]) * t),
        int(c1[2] + (c2[2] - c1[2]) * t),
        int(c1[3] + (c2[3] - c1[3]) * t) if len(c1) > 3 and len(c2) > 3 else 255,
    )

def shade_color(c, factor, cool_shift=True):
    r, g, b = c[0], c[1], c[2]
    a = c[3] if len(c) > 3 else 255
    if factor < 1.0 and cool_shift:
        # Hue-shift darker tones slightly toward cool indigo/blue
        r = r * factor * 0.92
        g = g * factor * 0.96
        b = min(255, b * factor * 1.08 + 6 * (1.0 - factor))
    elif factor > 1.0 and cool_shift:
        # Hue-shift highlights slightly warm
        r = min(255, r * factor * 1.04 + 6 * (factor - 1.0))
        g = min(255, g * factor * 1.02 + 4 * (factor - 1.0))
        b = min(255, b * factor * 0.96)
    else:
        r, g, b = r * factor, g * factor, b * factor
    return rgba(r, g, b, a)

def hash2d(x, y, seed=0):
    n = int(x) * 374761393 + int(y) * 668265263 + int(seed) * 1442695041
    n = (n ^ (n >> 13)) * 1274126177
    return ((n ^ (n >> 16)) & 0x7FFFFFFF) / 2147483647.0

def value_noise(x, y, scale=8.0, seed=0):
    sx, sy = x / scale, y / scale
    ix, iy = int(math.floor(sx)), int(math.floor(sy))
    fx, fy = sx - ix, sy - iy
    ux = fx * fx * (3 - 2 * fx)
    uy = fy * fy * (3 - 2 * fy)
    a = hash2d(ix, iy, seed)
    b = hash2d(ix + 1, iy, seed)
    c = hash2d(ix, iy + 1, seed)
    d = hash2d(ix + 1, iy + 1, seed)
    return a + (b - a) * ux + (c - a) * uy + (a - b - c + d) * ux * uy

def fbm(x, y, scale=12.0, octaves=3, seed=0):
    val, amp, norm = 0.0, 1.0, 0.0
    s = scale
    for i in range(octaves):
        val += value_noise(x, y, s, seed + i * 97) * amp
        norm += amp
        amp *= 0.5
        s *= 0.5
    return val / norm

def apply_outline(img, outline_color=None):
    """Adds a crisp 1px dark hue-shifted outline around opaque pixels."""
    w, h = img.size
    src = img.load()
    out = img.copy()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] > 20:
                continue
            neighbors = []
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] > 128:
                    neighbors.append(src[nx, ny])
            if neighbors:
                if outline_color is not None:
                    dst[x, y] = outline_color
                else:
                    avg = (
                        sum(n[0] for n in neighbors) // len(neighbors),
                        sum(n[1] for n in neighbors) // len(neighbors),
                        sum(n[2] for n in neighbors) // len(neighbors),
                        255,
                    )
                    dst[x, y] = shade_color(avg, 0.34, True)
    return out

def draw_pixel_ellipse(draw, cx, cy, rx, ry, fill):
    draw.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=fill)

def draw_leaf_cluster(img, cx, cy, rx, ry, base_col, seed=1, highlight_dir=(-0.6, -0.7)):
    """Draws a richly shaded pixel-art foliage cluster with directional rim-light & dither."""
    px = img.load()
    w, h = img.size
    dark = shade_color(base_col, 0.52)
    mid_dark = shade_color(base_col, 0.76)
    mid = base_col
    hi = shade_color(base_col, 1.24)
    rim = shade_color(base_col, 1.48)
    for y in range(max(0, int(cy - ry - 2)), min(h, int(cy + ry + 3))):
        for x in range(max(0, int(cx - rx - 2)), min(w, int(cx + rx + 3))):
            nx = (x - cx) / max(1.0, rx)
            ny = (y - cy) / max(1.0, ry)
            n = fbm(x * 1.3, y * 1.3, 5.0, 2, seed)
            dist = nx * nx + ny * ny + (n - 0.5) * 0.42
            if dist <= 1.0:
                light = nx * highlight_dir[0] + ny * highlight_dir[1] + (n - 0.5) * 0.55
                bayer = ((x & 1) * 2 + (y & 1)) * 0.06 - 0.09
                l = light + bayer
                if l > 0.55:
                    col = rim
                elif l > 0.25:
                    col = hi
                elif l > -0.10:
                    col = mid
                elif l > -0.40:
                    col = mid_dark
                else:
                    col = dark
                px[x, y] = col

def draw_shadow_ellipse(img, cx, cy, rx, ry, alpha=110):
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=(12, 16, 28, alpha))
    img.alpha_composite(overlay)

def fill_pixel_rect(px, w, h, x0, y0, x1, y1, col):
    for y in range(max(0, int(y0)), min(h, int(y1))):
        for x in range(max(0, int(x0)), min(w, int(x1))):
            px[x, y] = col

def draw_shaded_blob(img, cx, cy, rx, ry, base_col, seed=0):
    draw_leaf_cluster(img, cx, cy, rx, ry, base_col, seed=seed)
