#!/usr/bin/env python3
"""
Pure-Python generator for NetbookOS high-craft PNG artwork (1024x600 wallpapers + 640x480 boot splash):
  1. netbookos-wallpaper.png (Emerald Aurora — default)
  2. netbookos-sunset.png    (Indigo & Coral Twilight Mountains)
  3. netbookos-horizon.png   (Midnight Teal Geometric Horizon)
  4. netbookos-hills.png     (Misty Emerald Mint Hills)
  5. netbookos-boot.png      (640x480 ISOLINUX vesamenu.c32 & GRUB 2 splash)
"""
import math
import os
import struct
import sys
import zlib


def write_png(path, width, height, rgb_bytes):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    raw = bytearray()
    stride = width * 3
    for y in range(height):
        raw.append(0)
        start = y * stride
        raw.extend(rgb_bytes[start:start + stride])

    def chunk(tag, data):
        return (
            struct.pack("!I", len(data))
            + tag
            + data
            + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    ihdr = struct.pack("!IIBBBBB", width, height, 8, 2, 0, 0, 0)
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


def gen_aurora(path, w=1024, h=600):
    buf = bytearray(w * h * 3)
    idx = 0
    for y in range(h):
        ny = y / (h - 1)
        for x in range(w):
            nx = x / (w - 1)
            r = 14 + 10 * nx + 4 * (1 - ny)
            g = 22 + 24 * nx + 10 * (1 - ny)
            b = 32 + 22 * (1 - ny) + 12 * nx

            dx1, dy1 = (nx - 0.72) * 1.45, (ny - 0.30) * 1.65
            g1 = math.exp(-(dx1 * dx1 + dy1 * dy1) * 3.2)
            r += 26 * g1; g += 118 * g1; b += 82 * g1

            dx2, dy2 = (nx - 0.18) * 1.4, (ny - 0.82) * 1.6
            g2 = math.exp(-(dx2 * dx2 + dy2 * dy2) * 3.6)
            r += 12 * g2; g += 58 * g2; b += 74 * g2

            w1 = 0.62 + 0.09 * math.sin(nx * 5.2 + 0.6) + 0.03 * math.cos(nx * 11.0)
            w2 = 0.72 + 0.08 * math.sin(nx * 4.1 + 2.1) + 0.025 * math.sin(nx * 9.5)
            d1, d2 = abs(ny - w1), abs(ny - w2)
            rib1, rib2 = math.exp(-(d1 * d1) * 260.0), math.exp(-(d2 * d2) * 200.0)
            if ny > w1:
                r *= 0.86; g *= 0.90; b *= 0.92
            if ny > w2:
                r *= 0.88; g *= 0.90; b *= 0.94

            r += 24 * rib1 + 14 * rib2
            g += 92 * rib1 + 52 * rib2
            b += 68 * rib1 + 56 * rib2

            vx, vy = nx - 0.5, ny - 0.5
            vig = 1.0 - 0.28 * (vx * vx + vy * vy) * 2.0
            buf[idx] = clamp(r * vig); buf[idx + 1] = clamp(g * vig); buf[idx + 2] = clamp(b * vig)
            idx += 3
    write_png(path, w, h, buf)


def gen_sunset(path, w=1024, h=600):
    buf = bytearray(w * h * 3)
    idx = 0
    for y in range(h):
        ny = y / (h - 1)
        for x in range(w):
            nx = x / (w - 1)
            # Deep indigo sky -> warm coral horizon
            r = 22 + 120 * (ny ** 1.6)
            g = 18 + 56 * (ny ** 1.8)
            b = 48 + 42 * (1 - ny) + 25 * math.sin(nx * 3.14)

            # Soft glowing sun disk near horizon
            dx, dy = (nx - 0.68) * 1.7, (ny - 0.52)
            sun = math.exp(-(dx * dx + dy * dy) * 22.0)
            r += 140 * sun; g += 95 * sun; b += 45 * sun

            # Layered mountain silhouettes
            m1 = 0.56 + 0.07 * math.sin(nx * 6.5 + 0.5) + 0.03 * math.cos(nx * 15.0)
            m2 = 0.67 + 0.06 * math.sin(nx * 4.8 + 2.2) + 0.025 * math.sin(nx * 12.0)
            m3 = 0.78 + 0.05 * math.cos(nx * 3.8 + 1.0) + 0.02 * math.sin(nx * 9.0)
            if ny > m3:
                r, g, b = 15, 14, 24
            elif ny > m2:
                r, g, b = 26, 22, 38
            elif ny > m1:
                r, g, b = 42, 30, 52

            buf[idx] = clamp(r); buf[idx + 1] = clamp(g); buf[idx + 2] = clamp(b)
            idx += 3
    write_png(path, w, h, buf)


def gen_hills(path, w=1024, h=600):
    buf = bytearray(w * h * 3)
    idx = 0
    for y in range(h):
        ny = y / (h - 1)
        for x in range(w):
            nx = x / (w - 1)
            # Soft misty emerald sky
            r = 18 + 28 * (1 - ny)
            g = 38 + 56 * (1 - ny)
            b = 42 + 44 * (1 - ny)

            h1 = 0.48 + 0.06 * math.sin(nx * 4.0 + 0.3)
            h2 = 0.60 + 0.07 * math.sin(nx * 3.2 + 2.0)
            h3 = 0.72 + 0.06 * math.sin(nx * 5.0 + 4.1)
            h4 = 0.84 + 0.04 * math.sin(nx * 2.8 + 1.2)
            if ny > h4:
                r, g, b = 10, 24, 22
            elif ny > h3:
                r, g, b = 16, 40, 34
            elif ny > h2:
                r, g, b = 24, 62, 50
            elif ny > h1:
                r, g, b = 34, 86, 68

            buf[idx] = clamp(r); buf[idx + 1] = clamp(g); buf[idx + 2] = clamp(b)
            idx += 3
    write_png(path, w, h, buf)


def gen_horizon(path, w=1024, h=600):
    buf = bytearray(w * h * 3)
    idx = 0
    for y in range(h):
        ny = y / (h - 1)
        for x in range(w):
            nx = x / (w - 1)
            r = 10 + 14 * (1 - abs(ny - 0.56))
            g = 14 + 26 * (1 - abs(ny - 0.56))
            b = 28 + 38 * (1 - abs(ny - 0.56))

            # Subtle horizon glow
            hg = math.exp(-((ny - 0.56) ** 2) * 120.0)
            r += 24 * hg; g += 115 * hg; b += 95 * hg

            # Crisp perspective grid below horizon
            if ny > 0.56:
                depth = (ny - 0.56) + 0.015
                gx = abs(((nx - 0.5) / depth) % 1.0)
                gy = abs((0.12 / depth) % 1.0)
                line = 1.0 if (gx < 0.035 or gx > 0.965 or gy < 0.06 or gy > 0.94) else 0.0
                fade = min(1.0, (ny - 0.56) * 4.0) * 0.45
                r += 30 * line * fade
                g += 170 * line * fade
                b += 130 * line * fade

            buf[idx] = clamp(r); buf[idx + 1] = clamp(g); buf[idx + 2] = clamp(b)
            idx += 3
    write_png(path, w, h, buf)


def gen_boot_splash(path, w=640, h=480):
    buf = bytearray(w * h * 3)
    idx = 0
    for y in range(h):
        ny = y / (h - 1)
        for x in range(w):
            nx = x / (w - 1)
            # Clean full-bleed dark slate -> deep teal gradient (no brittle box)
            r = 12 + 8 * nx + 4 * (1 - ny)
            g = 19 + 20 * nx + 10 * (1 - ny)
            b = 28 + 18 * (1 - ny) + 10 * nx

            # Soft emerald aurora glow in upper-right
            dx, dy = (nx - 0.72) * 1.4, (ny - 0.25) * 1.6
            glow = math.exp(-(dx * dx + dy * dy) * 3.0)
            r += 22 * glow; g += 96 * glow; b += 68 * glow

            # Subtle lower wave shading
            wave = 0.72 + 0.06 * math.sin(nx * 4.8 + 0.5)
            if ny > wave:
                r *= 0.82; g *= 0.86; b *= 0.90

            # Crisp 3px mint accent bar at very top and bottom
            if y < 3 or y >= h - 3:
                r, g, b = 53, 185, 125

            buf[idx] = clamp(r); buf[idx + 1] = clamp(g); buf[idx + 2] = clamp(b)
            idx += 3
    write_png(path, w, h, buf)


if __name__ == "__main__":
    out_dir = sys.argv[1] if len(sys.argv) > 1 else "."
    gen_aurora(os.path.join(out_dir, "netbookos-wallpaper.png"))
    gen_sunset(os.path.join(out_dir, "netbookos-sunset.png"))
    gen_hills(os.path.join(out_dir, "netbookos-hills.png"))
    gen_horizon(os.path.join(out_dir, "netbookos-horizon.png"))
    gen_boot_splash(os.path.join(out_dir, "netbookos-boot.png"))
    print("All 4 wallpapers + boot splash generated OK in", out_dir)
