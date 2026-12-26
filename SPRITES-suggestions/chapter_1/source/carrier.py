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
im.save('rooftop-pursuit/chapter_1/assets/districts/skybridge/carrier.png')

