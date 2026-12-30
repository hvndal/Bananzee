#!/usr/bin/env python3
import json
import math
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PENCIL = (60, 60, 66, 220)


def ellipse(cx, cy, rx, ry, rotation=0.0, count=32):
    points = []
    cos_rotation = math.cos(rotation)
    sin_rotation = math.sin(rotation)
    for index in range(count):
        angle = 2 * math.pi * index / count
        x = rx * math.cos(angle)
        y = ry * math.sin(angle)
        points.append((
            cx + x * cos_rotation - y * sin_rotation,
            cy + x * sin_rotation + y * cos_rotation,
        ))
    return points


def make_path(points, closed=False, fill=False):
    return {"points": points, "closed": closed, "fill": fill}


def flower_petals():
    petals = []
    for degrees in range(-90, 270, 60):
        angle = math.radians(degrees)
        cx = 50 + 14 * math.cos(angle)
        cy = 30 + 14 * math.sin(angle)
        petals.append(make_path(
            ellipse(cx, cy, 6, 11, rotation=angle + math.pi / 2, count=24),
            closed=True,
        ))
    return petals


DESIGNS = {
    "mary": [
        make_path(ellipse(50, 24, 12, 13), closed=True),
        make_path([(38, 16), (32, 34), (35, 52)]),
        make_path([(62, 16), (68, 34), (65, 52)]),
        make_path([(50, 37), (50, 62)]),
        make_path([(32, 48), (50, 42), (68, 48)]),
        make_path([(50, 62), (38, 86)]),
        make_path([(50, 62), (62, 86)]),
        make_path(ellipse(45, 23, 1.6, 1.6, count=12), closed=True, fill=True),
        make_path(ellipse(55, 23, 1.6, 1.6, count=12), closed=True, fill=True),
        make_path([(45, 31), (50, 34), (55, 31)]),
    ],
    "wise_man": [
        make_path(ellipse(50, 30, 12, 13), closed=True),
        make_path([(36, 18), (40, 6), (47, 14), (50, 4), (53, 14), (60, 6), (64, 18)], closed=True),
        make_path([(50, 43), (50, 65)]),
        make_path([(32, 52), (50, 46), (68, 52)]),
        make_path([(50, 65), (38, 88)]),
        make_path([(50, 65), (62, 88)]),
        make_path(ellipse(45, 29, 1.6, 1.6, count=12), closed=True, fill=True),
        make_path(ellipse(55, 29, 1.6, 1.6, count=12), closed=True, fill=True),
        make_path([(45, 36), (50, 39), (55, 36)]),
    ],
    "cat": [
        make_path(ellipse(50, 36, 20, 17), closed=True),
        make_path([(32, 25), (30, 7), (44, 19)], closed=True),
        make_path([(68, 25), (70, 7), (56, 19)], closed=True),
        make_path(ellipse(50, 68, 16, 20), closed=True),
        make_path([(64, 72), (82, 68), (84, 52), (76, 46)]),
        make_path([(40, 84), (38, 94)]),
        make_path([(60, 84), (62, 94)]),
        make_path(ellipse(43, 34, 2, 3, count=16), closed=True, fill=True),
        make_path(ellipse(57, 34, 2, 3, count=16), closed=True, fill=True),
        make_path([(48, 43), (52, 43), (50, 47)], closed=True, fill=True),
        make_path([(30, 42), (12, 38)]),
        make_path([(30, 46), (12, 48)]),
        make_path([(70, 42), (88, 38)]),
        make_path([(70, 46), (88, 48)]),
    ],
    "mouse": [
        make_path(ellipse(45, 62, 22, 16), closed=True),
        make_path(ellipse(68, 48, 13, 12), closed=True),
        make_path(ellipse(62, 32, 7, 8), closed=True),
        make_path(ellipse(78, 32, 7, 8), closed=True),
        make_path([(23, 62), (10, 58), (8, 42), (16, 36)]),
        make_path([(42, 76), (40, 86)]),
        make_path([(56, 78), (58, 88)]),
        make_path(ellipse(72, 45, 1.6, 2, count=12), closed=True, fill=True),
        make_path(ellipse(82, 50, 2, 2, count=12), closed=True, fill=True),
        make_path([(80, 52), (96, 48)]),
        make_path([(80, 54), (96, 56)]),
    ],
    "flower": flower_petals() + [
        make_path(ellipse(50, 30, 6, 6, count=20), closed=True, fill=True),
        make_path([(50, 50), (48, 72), (50, 92)]),
        make_path([(48, 72), (34, 64), (30, 72), (48, 78)], closed=True),
        make_path([(49, 80), (64, 72), (70, 80), (52, 86)], closed=True),
    ],
    "crown": [
        make_path([(20, 70), (16, 28), (34, 44), (50, 16), (66, 44), (84, 28), (80, 70)], closed=True),
        make_path([(20, 70), (80, 70)]),
        make_path(ellipse(34, 56, 3, 3, count=16), closed=True, fill=True),
        make_path(ellipse(50, 50, 3, 3, count=16), closed=True, fill=True),
        make_path(ellipse(66, 56, 3, 3, count=16), closed=True, fill=True),
    ],
}

FILE_NAMES = {
    "mary": "mary",
    "wise_man": "wise-man",
    "cat": "cat",
    "mouse": "mouse",
    "flower": "flower",
    "crown": "crown",
}


class Raster:
    def __init__(self, size):
        self.size = size
        self.data = bytearray(size * size * 4)

    def blend(self, x, y, color, alpha):
        if x < 0 or y < 0 or x >= self.size or y >= self.size or alpha <= 0:
            return
        index = (y * self.size + x) * 4
        source_alpha = color[3] / 255 * alpha
        destination_alpha = self.data[index + 3] / 255
        output_alpha = source_alpha + destination_alpha * (1 - source_alpha)
        if output_alpha <= 0:
            return
        for channel in range(3):
            source = color[channel] * source_alpha
            destination = self.data[index + channel] * destination_alpha * (1 - source_alpha)
            self.data[index + channel] = round((source + destination) / output_alpha)
        self.data[index + 3] = round(output_alpha * 255)

    def segment(self, first, second, width, color, alpha):
        radius = width / 2
        min_x = max(0, int(math.floor(min(first[0], second[0]) - radius - 1)))
        max_x = min(self.size - 1, int(math.ceil(max(first[0], second[0]) + radius + 1)))
        min_y = max(0, int(math.floor(min(first[1], second[1]) - radius - 1)))
        max_y = min(self.size - 1, int(math.ceil(max(first[1], second[1]) + radius + 1)))
        dx = second[0] - first[0]
        dy = second[1] - first[1]
        length_squared = dx * dx + dy * dy

        for y in range(min_y, max_y + 1):
            for x in range(min_x, max_x + 1):
                px = x + 0.5
                py = y + 0.5
                if length_squared == 0:
                    t = 0
                else:
                    t = ((px - first[0]) * dx + (py - first[1]) * dy) / length_squared
                    t = max(0, min(1, t))
                qx = first[0] + t * dx
                qy = first[1] + t * dy
                distance = math.hypot(px - qx, py - qy)
                coverage = max(0, min(1, radius - distance + 0.5))
                if coverage > 0:
                    self.blend(x, y, color, alpha * coverage)

    def fill_polygon(self, points, color, alpha):
        min_x = max(0, int(math.floor(min(point[0] for point in points))))
        max_x = min(self.size - 1, int(math.ceil(max(point[0] for point in points))))
        min_y = max(0, int(math.floor(min(point[1] for point in points))))
        max_y = min(self.size - 1, int(math.ceil(max(point[1] for point in points))))

        for y in range(min_y, max_y + 1):
            for x in range(min_x, max_x + 1):
                if point_in_polygon(x + 0.5, y + 0.5, points):
                    self.blend(x, y, color, alpha)


def point_in_polygon(x, y, points):
    inside = False
    previous = len(points) - 1
    for current in range(len(points)):
        xi, yi = points[current]
        xj, yj = points[previous]
        if (yi > y) != (yj > y):
            crossing_x = (xj - xi) * (y - yi) / (yj - yi) + xi
            if x < crossing_x:
                inside = not inside
        previous = current
    return inside


def render(design, size):
    canvas = Raster(size)
    scale = size / 100

    for item in design:
        for pass_index in range(2):
            points = []
            for index, (x, y) in enumerate(item["points"]):
                if pass_index == 0:
                    jitter_x = 0
                    jitter_y = 0
                else:
                    jitter_x = 0.55 * math.sin(index * 12.9898 + x * 78.233)
                    jitter_y = 0.55 * math.cos(index * 78.233 + y * 12.9898)
                points.append(((x + jitter_x) * scale, (y + jitter_y) * scale))

            width = max(1.0, 2.2 * scale) * (1 if pass_index == 0 else 0.65)
            alpha = 0.95 if pass_index == 0 else 0.35

            if item["fill"] and pass_index == 0 and item["closed"]:
                canvas.fill_polygon(points, PENCIL, 0.95)

            for first, second in zip(points, points[1:]):
                canvas.segment(first, second, width, PENCIL, alpha)
            if item["closed"] and len(points) > 1:
                canvas.segment(points[-1], points[0], width, PENCIL, alpha)

    return canvas


def save_png(canvas, path):
    size = canvas.size
    raw = bytearray()
    row_size = size * 4
    for y in range(size):
        raw.append(0)
        raw.extend(canvas.data[y * row_size:(y + 1) * row_size])

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)

    header = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b"")
    path.write_bytes(png)


def format_number(value):
    return f"{value:.2f}".rstrip("0").rstrip(".")


def path_data(points, closed):
    commands = [f"M {format_number(points[0][0])} {format_number(points[0][1])}"]
    commands.extend(f"L {format_number(x)} {format_number(y)}" for x, y in points[1:])
    if closed:
        commands.append("Z")
    return " ".join(commands)


def write_svg(name, design):
    lines = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="256" height="256">',
    ]
    for opacity, width, transform in [(1, 2.4, ""), (0.35, 1.4, ' transform="translate(0.6 -0.4)"')]:
        lines.append(
            f'  <g fill="none" stroke="#3c3c42" stroke-width="{width}" '
            f'stroke-linecap="round" stroke-linejoin="round" opacity="{opacity}"{transform}>'
        )
        for item in design:
            fill = "#3c3c42" if item["fill"] else "none"
            lines.append(f'    <path d="{path_data(item["points"], item["closed"])}" fill="{fill}"/>')
        lines.append("  </g>")
    lines.append("</svg>")
    path = ROOT / "art" / "stamps" / f"{FILE_NAMES[name]}.svg"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n")


def write_assets():
    asset_root = ROOT / "Bananzee" / "Assets.xcassets"
    asset_root.mkdir(parents=True, exist_ok=True)
    (asset_root / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n")

    for name, design in DESIGNS.items():
        imageset = asset_root / f"stamp_{name}.imageset"
        imageset.mkdir(parents=True, exist_ok=True)
        images = []
        for scale, size in [(1, 64), (2, 128), (3, 192)]:
            filename = f"stamp_{name}_{scale}x.png"
            save_png(render(design, size), imageset / filename)
            images.append({"filename": filename, "idiom": "universal", "scale": f"{scale}x"})
        contents = {"images": images, "info": {"author": "xcode", "version": 1}}
        (imageset / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def main():
    for name, design in DESIGNS.items():
        write_svg(name, design)
    write_assets()
    print(f"Generated {len(DESIGNS)} SVG stamps and {len(DESIGNS) * 3} PNG assets")


if __name__ == "__main__":
    main()
