#!/usr/bin/env python3
"""
Pure-Python generator for NetbookOS Plymouth boot splash PNG assets (RGBA):
  - bg.png     (1024x600 dark slate + emerald aurora)
  - logo.png   (360x110 crisp Mint emblem + NETBOOK OS pixel-clean wordmark)
  - bar_bg.png (280x8 rounded dark track)
  - bar_fg.png (90x8 glowing mint pill)
"""
import math
import os
import struct
import sys
import zlib


def write_rgba_png(path, w, h, rgba):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    raw = bytearray()
    stride = w * 4
    for y in range(h):
        raw.append(0)
        start = y * stride
        raw.extend(rgba[start:start + stride])

    def chunk(tag, data):
        return (
            struct.pack("!I", len(data))
            + tag
            + data
            + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    ihdr = struct.pack("!IIBBBBB", w, h, 8, 6, 0, 0, 0)
    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(bytes(raw), level=6))
        + chunk(b"IEND", b"")
    )
    with open(path, "wb") as f:
        f.write(png)


def clamp(v):
    return 0 if v < 0 else (255 if v > 255 else int(v))


def gen_bg(path, w=1024, h=600):
    buf = bytearray(w * h * 4)
    idx = 0
    for y in range(h):
        ny = y / (h - 1)
        for x in range(w):
            nx = x / (w - 1)
            r = 10 + 8 * nx
            g = 16 + 18 * nx + 8 * (1 - ny)
            b = 24 + 16 * (1 - ny)
            dx, dy = (nx - 0.5) * 1.4, (ny - 0.45) * 1.6
            glow = math.exp(-(dx * dx + dy * dy) * 3.8)
            r += 18 * glow; g += 82 * glow; b += 58 * glow
            buf[idx] = clamp(r); buf[idx + 1] = clamp(g); buf[idx + 2] = clamp(b); buf[idx + 3] = 255
            idx += 4
    write_rgba_png(path, w, h, buf)


# Compact 5x7 bitmap font for crisp "NETBOOK OS" wordmark
FONT = {
    "N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "K": ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
    " ": ["00000", "00000", "00000", "00000", "00000", "00000", "00000"],
}


def gen_logo(path, w=360, h=110):
    buf = bytearray(w * h * 4)

    def put_px(px, py, r, g, b, a):
        if 0 <= px < w and 0 <= py < h:
            i = (py * w + px) * 4
            buf[i] = r; buf[i + 1] = g; buf[i + 2] = b; buf[i + 3] = a

    # Draw sleek glowing Mint ring emblem at top-center
    cx, cy = w // 2, 32
    for y in range(64):
        for x in range(cx - 32, cx + 32):
            d = math.hypot(x - cx, y - cy)
            if 18 <= d <= 24:
                put_px(x, y, 53, 185, 125, 255)
            elif d < 18:
                # Inner leaf/diamond accent
                if abs(x - cx) + abs(y - cy) <= 10:
                    put_px(x, y, 110, 231, 183, 255)
                else:
                    put_px(x, y, 16, 36, 32, 220)
            elif 24 < d <= 30:
                alpha = clamp(120 * (1 - (d - 24) / 6.0))
                put_px(x, y, 53, 185, 125, alpha)

    # Render crisp "NETBOOK OS" below emblem
    text = "NETBOOK OS"
    scale = 4
    char_w = 6 * scale
    total_w = len(text) * char_w - scale
    start_x = (w - total_w) // 2
    start_y = 74
    for idx_c, ch in enumerate(text):
        glyph = FONT[ch]
        is_os = idx_c >= 8
        color = (53, 185, 125) if is_os else (226, 238, 234)
        for gy, row in enumerate(glyph):
            for gx, bit in enumerate(row):
                if bit == "1":
                    for sy in range(scale):
                        for sx in range(scale):
                            put_px(start_x + idx_c * char_w + gx * scale + sx, start_y + gy * scale + sy, color[0], color[1], color[2], 255)

    write_rgba_png(path, w, h, buf)


def gen_pill(path, w, h, r, g, b, a=255):
    buf = bytearray(w * h * 4)
    rad = h / 2.0
    idx = 0
    for y in range(h):
        for x in range(w):
            # Rounded capsule alpha
            cx = rad if x < rad else (w - rad if x > w - rad else x)
            d = math.hypot(x - cx, y - rad + 0.5)
            alpha = a if d <= rad else 0
            buf[idx] = r; buf[idx + 1] = g; buf[idx + 2] = b; buf[idx + 3] = alpha
            idx += 4
    write_rgba_png(path, w, h, buf)


if __name__ == "__main__":
    out_dir = sys.argv[1] if len(sys.argv) > 1 else "."
    gen_bg(os.path.join(out_dir, "bg.png"))
    gen_logo(os.path.join(out_dir, "logo.png"))
    gen_pill(os.path.join(out_dir, "bar_bg.png"), 280, 6, 36, 52, 58, 220)
    gen_pill(os.path.join(out_dir, "bar_fg.png"), 92, 6, 53, 185, 125, 255)
    print("Plymouth assets generated OK in", out_dir)
