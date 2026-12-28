"""Display where exact binary products land relative to successive floats."""

from fractions import Fraction

INK = "#123343"
SEA = "#00716f"
HOT = "#b74519"
GRAY = "#415765"


def text(x, y, content, color=INK, size=18, anchor="middle", weight=400):
    print(
        f'<text x="{x}" y="{y}" fill="{color}" font-weight="{weight}" '
        f'font-size="{size}" text-anchor="{anchor}">{content}</text>'
    )


def draw():
    n, d = 180, 2**53
    train, test = Fraction(0.35), Fraction(0.65)
    assert train + test == 1
    delta = int((63 - train * n) * d)
    assert delta == (test * n - 117) * d == 36
    print(
        '<svg xmlns="http://www.w3.org/2000/svg" width="1050" height="370" '
        'viewBox="0 0 1050 370" font-family="Liberation Sans, Arial, sans-serif">'
        "<title>Equal exact distances, different rounded distances</title>"
        '<rect width="1050" height="370" fill="#ffffff"/>'
    )
    text(
        32,
        33,
        "Distance from the integer boundary",
        size=24,
        anchor="start",
        weight=700,
    )
    text(1018, 33, "Units of 2⁻⁵³ rows", GRAY, 19, "end")
    xpos = 229
    scale = 4.5
    for y, name, rule, z, start, sign, count in [
        (117, "Training", "floor", train, 63, "below", 62),
        (260, "Test", "ceiling", test, 117, "above", 117),
    ]:
        gap = 1 << (int(z * n * d).bit_length() - 53)
        end = xpos + gap * scale
        mid = (xpos + end) / 2
        pt = xpos + delta * scale
        hit = xpos if 2 * delta < gap else end
        text(32, y, name, size=22, anchor="start", weight=700)
        text(32, y + 26, f"{sign} {start}", GRAY, 18, "start")
        text(
            910, y, f"{rule} → {count}", HOT if name == "Test" else INK, 21, weight=700
        )
        print(
            f'<rect x="{xpos}" y="{y - 15}" width="{mid - xpos}" height="30" fill="#d9f0ee"/>'
        )
        print(f'<path d="M {xpos},{y} H {end}" stroke="#8097a3" stroke-width="2"/>')
        print(
            f'<path d="M {mid},{y - 16} v32" stroke="{GRAY}" stroke-dasharray="3 3"/>'
        )
        text(mid, y + 39, f"tie at {gap // 2}", GRAY, 17)
        for x, label in [(xpos, 0), (end, gap)]:
            print(f'<circle cx="{x}" cy="{y}" r="5" fill="{INK}"/>')
            text(x, y + 39, label)
        print(f'<path d="M {pt},{y} H {hit}" stroke="{HOT}" stroke-width="3"/>')
        print(
            f'<circle cx="{hit}" cy="{y}" r="10" stroke="{HOT}" stroke-width="3" fill="none"/>'
        )
        print(f'<circle cx="{pt}" cy="{y}" r="6" fill="{HOT}"/>')
        text(pt, y - 27, f"exact {delta}", HOT, weight=700)
    text(
        32,
        349,
        "Shading marks the distances that round to the integer. The ring marks the rounded product.",
        SEA,
        18,
        "start",
    )
    print("</svg>")


if __name__ == "__main__":
    draw()
