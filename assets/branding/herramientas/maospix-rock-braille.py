#!/usr/bin/env python3
"""Convert an image to colored Unicode Braille terminal art (Pillow required)."""
import argparse, sys
from PIL import Image

p = argparse.ArgumentParser()
p.add_argument('image')
p.add_argument('-o', '--output', default='maospix-rock.ansi')
p.add_argument('--width', type=int, default=48, help='terminal columns')
p.add_argument('--crop', type=int, nargs=4, metavar=('LEFT','TOP','RIGHT','BOTTOM'))
p.add_argument('--threshold', type=int, default=85)
p.add_argument('--colors', choices=['truecolor','16','none'], default='truecolor')
a = p.parse_args()
if a.width < 1: p.error('width must be positive')
im = Image.open(a.image).convert('RGBA')
if a.crop: im = im.crop(tuple(a.crop))
# Braille uses 2x4 dots; terminal cells are approximately twice as tall as wide.
rows = max(1, round(im.height / im.width * a.width / 2))
im = im.resize((a.width*2, rows*4), Image.Resampling.LANCZOS)
px = im.load()
dots = [(0,0,1),(0,1,2),(0,2,4),(1,0,8),(1,1,16),(1,2,32),(0,3,64),(1,3,128)]
palette = [(91,(255,65,75)),(95,(255,65,210)),(96,(45,230,255)),(97,(255,255,255)),(94,(90,100,255)),(31,(160,15,45)),(35,(140,30,150)),(36,(0,145,165)),(37,(175,175,175))]
reset='\x1b[0m'
lines=[]
for y in range(rows):
    line=[]; prev=None
    for x in range(a.width):
        mask=0; colors=[]
        for dx,dy,bit in dots:
            r,g,b,alpha=px[x*2+dx,y*4+dy]
            hi=max(r,g,b); lo=min(r,g,b)
            if alpha>=128 and hi>=a.threshold and (hi-lo>=35 or hi>=125):
                mask |= bit; colors.append((r,g,b))
        if not mask:
            line.append(' '); continue
        rgb=tuple(round(sum(c[i] for c in colors)/len(colors)) for i in range(3))
        if a.colors=='truecolor': code='38;2;{};{};{}'.format(*rgb)
        elif a.colors=='16': code=str(min(palette,key=lambda c:sum((c[1][i]-rgb[i])**2 for i in range(3)))[0])
        else: code=None
        if code is not None and code!=prev:
            line.append(f'\x1b[{code}m'); prev=code
        line.append(chr(0x2800+mask))
    lines.append(''.join(line).rstrip()+(reset if a.colors!='none' else ''))
with open(a.output,'w',encoding='utf-8',newline='\n') as f: f.write('\n'.join(lines)+'\n')
print(f'{a.output}: {a.width} columns x {rows} rows',file=sys.stderr)
