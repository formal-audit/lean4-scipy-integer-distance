"""Plot the exact line and the modular channel model for one query."""

navy, red, green = "#1A3048", "#B44120", "#007465"
print('<svg xmlns="http://www.w3.org/2000/svg" width="940" height="432" viewBox="0 0 940 432">')
print('<title>Distance from red channel 128 in a byte palette</title>')
print('<rect width="940" height="432" fill="white"/>')
print('<g font-family="DejaVu Sans">')


def label(x, y, text, size=16, align="start", color=navy, bold=False):
    weight = "bold" if bold else "normal"
    print(f'<text x="{x}" y="{y}" text-anchor="{align}" fill="{color}" '
          f'font-weight="{weight}" font-size="{size}">{text}</text>')


def line(ax, ay, bx, by, color="#D5DEEA", stroke=1):
    print(f'<line x1="{ax}" y1="{ay}" x2="{bx}" y2="{by}" stroke="{color}" stroke-width="{stroke}"/>')


label(18, 34, "A single increment can look like the largest possible gap", 23, bold=True)
label(18, 62, "The query has red channel 128. The green and blue channels match.")
for t in [0, 64, 128, 192, 255]:
    y, x = 350-t, 60+2*t
    label(48, y+6, str(t), align="end")
    label(x, 376, str(t), align="middle")
    line(60, y, 570, y)
    line(x, 95, x, 350)
line(60, 222, 316, 350, green, 5)
line(316, 350, 570, 223, green, 5)
line(60, 222, 316, 350, red, 2)
line(318, 95, 570, 221, red, 3)
for x, y in [(318, 95), (312, 348)]:
    print(f'<circle cx="{x}" cy="{y}" r="5" fill="{red}"/>')
label(334, 101, "255", 17, color=red, bold=True)
label(315, 412, "Palette red channel", 18, "middle", bold=True)
for i, (name, color) in enumerate([("Linear gap", green), ("Byte subtraction", red)]):
    y = 116+38*i
    line(620, y, 661, y, color, 4)
    label(674, y+6, name, 18, color=color, bold=True)
for j, name in enumerate(["Red", "Linear", "Byte"]):
    label(645+100*j, 242, name, 17, "middle", bold=True)
line(605, 256, 892, 256, navy)
for i, a in enumerate([126, 129]):
    for j, z in enumerate([a, abs(128-a), (128-a) % 256]):
        chosen = (i,j) in [(0,2),(1,1)]
        label(645+100*j, 290+40*i, str(z), 21, "middle", [navy,green,red][j], chosen)
label(750, 374, "Smallest gap in bold", 16, "middle")
print("</g></svg>")
