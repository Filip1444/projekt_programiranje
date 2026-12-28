from PIL import Image, ImageDraw
W,H=300,96
im=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(im)
def r(x,y,w,h,c): d.rectangle([x,y,x+w-1,y+h-1],fill=c)
O='#10191d'; A='#36494f'; B='#4d646c'; C='#6f8a92'; L='#a9c0c4'; P='#ff4f7d'; T='#55dcc8'
# hull with cut corners, roof plate on top
d.polygon([(0,0),(299,0),(299,60),(272,88),(34,88),(0,62)],fill=O)
d.polygon([(3,10),(296,10),(296,58),(270,85),(36,85),(3,60)],fill=A)
r(0,0,W,10,O); r(2,2,W-4,6,C); r(2,2,W-4,2,L)
for x in range(20,290,40): r(x,4,2,4,A)
r(3,12,293,3,B); r(3,56,293,3,O); r(3,59,290,2,B)
# container doors
for x in range(52,232,46):
    r(x,20,40,32,O); r(x+2,22,36,28,B); r(x+2,22,36,2,C)
    for y in range(28,48,5): r(x+6,y,28,2,A)
    r(x+32,33,4,8,P if x==98 else A)
# cab, at the front
r(244,18,46,30,O); r(247,21,40,18,'#142c33'); r(249,23,24,3,T); r(249,28,14,2,'#2f7f7c'); r(288,30,8,10,P)
r(8,20,34,30,O); r(10,22,30,26,'#2a3a40')
for y in range(25,46,6): r(13,y,24,3,O)
# hazard skirt
for x in range(44,262,16): d.polygon([(x,64),(x+8,64),(x+2,72),(x-6,72)],fill='#c9963a')
r(38,74,232,2,O)
# lifters
for x in (38,230):
    r(x,80,36,14,O); r(x+3,82,30,8,B); r(x+3,82,30,2,C); r(x+7,90,22,4,T)
im.save('NECESSARY/c1/assets/districts/skybridge/carrier.png')

# --- What holds it up ---------------------------------------------------------
# Eight frames of a real burner: blue where it leaves the nozzle, white and gold in the middle with
# the bright knots a fast jet has, and at the end torn tongues that come off and go out. It loops:
# the noise it is torn by scrolls down exactly once.
import math, random
JW, JH, N = 56, 128, 8
rng = random.Random(11); GX, GY = 12, 16; grid = [[rng.random() for _ in range(GX + 1)] for _ in range(GY)]; fine = [[rng.random() for _ in range(2 * GX + 1)] for _ in range(2 * GY)]
def noise(g, x, y):
    h = len(g); i, j = int(x), int(math.floor(y)); u, v = x - i, y - math.floor(y); u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v); a, b = g[j % h], g[(j + 1) % h]
    return (a[i] * (1 - u) + a[i + 1] * u) * (1 - v) + (b[i] * (1 - u) + b[i + 1] * u) * v
FIRE = ((.86, (255, 255, 255, 255)), (.70, (255, 246, 190, 255)), (.55, (255, 212, 94, 255)), (.41, (255, 158, 44, 255)), (.29, (244, 98, 24, 250)), (.19, (190, 48, 22, 225)), (.11, (104, 26, 30, 170)), (.055, (52, 30, 44, 110)))
COLD = ((.80, (255, 255, 255, 255)), (.55, (206, 244, 255, 255)), (.36, (112, 200, 255, 245)), (.20, (48, 118, 226, 210)), (.08, (30, 62, 150, 130)))
strip = Image.new('RGBA', (JW * N, JH)); px = strip.load()
for f in range(N):
    t = f / N; surge = 1 + .07 * math.sin(2 * math.pi * t) + .05 * math.sin(4 * math.pi * t + 1)
    for y in range(JH):
        d = y / JH / surge
        if d >= 1: continue
        mid = JW / 2 + (3.4 * math.sin(2 * math.pi * (y / 52 - 2 * t)) + 1.7 * math.sin(2 * math.pi * (y / 23 - 3 * t) + 1)) * d
        half = (10 + 5.5 * math.sin(min(1, d * 2.6) * math.pi * .62)) * (1 - d ** 2.1)
        knot = .30 * max(0, math.cos(2 * math.pi * (y / 21 - .30))) * max(0, 1 - d * 2.3)
        for x in range(JW):
            u = abs(x + .5 - mid) / max(half, 1)
            if u > 1.5: continue
            n = noise(grid, x / JW * GX, (y / JH - t) * GY) * .62 + noise(fine, x / JW * 2 * GX, (y / JH - t) * 2 * GY) * .38
            heat = (1.12 - u ** 1.7) * (1.02 - d * .80) + knot * max(0, 1 - u * 1.6) - (1 - n) * (.12 + 1.15 * d) + .10
            for level, c in (COLD if y < 10 + 5 * n - u * 3 else FIRE):
                if heat > level: px[f * JW + x, y] = c; break
strip.save('NECESSARY/c1/assets/districts/skybridge/burner.png')
