#!/usr/bin/env python3
"""Draws the brand images of Boring Remote: the app icon and the screenshot templates.

Palette: walnut #2A160C, amber #C8823A and warm orange #F2B950 (wood, brass, lamp glow).
The templates have a pure green screen area that compose_screenshots.py
replaces with the app screenshot, and a dark phone frame whose top edge is
PHONE_EDGE pixels (in template pixels) above the green area.

Usage: brand_assets.py   (writes into the repository)
"""
import math
import os

import numpy as np

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
DEEP, VIOLET, ORANGE = (0x2A, 0x16, 0x0C), (0xC8, 0x82, 0x3A), (0xF2, 0xB9, 0x50)  # walnut, amber, lamp
WHITE = (255, 255, 255)
GREEN = (0, 255, 0)


def lerp(a, b, t):
    t = max(0.0, min(1.0, t))
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(w, h, stops, angle=(1, 1)):
    """Linear gradient along (x*ax + y*ay); stops = [(pos, colour), ...]."""
    small = Image.new("RGB", (256, max(2, round(256 * h / w))))
    sw, sh = small.size
    px = small.load()
    ax, ay = angle
    span = ax * (sw - 1) + ay * (sh - 1)
    for y in range(sh):
        for x in range(sw):
            t = (ax * x + ay * y) / span
            for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
                if t <= p1:
                    px[x, y] = lerp(c0, c1, (t - p0) / (p1 - p0))
                    break
    return small.resize((w, h), Image.BICUBIC)


def soft(img, box, colour, alpha, blur, shape="ellipse"):
    mask = Image.new("L", img.size, 0)
    d = ImageDraw.Draw(mask)
    getattr(d, shape)(box, fill=alpha)
    mask = mask.filter(ImageFilter.GaussianBlur(blur))
    return Image.composite(Image.new("RGB", img.size, colour), img, mask)


# ---- App icon: a wooden retro remote with a brass volume knob ----------------
S = 2048
def wood(w,h,dark=(0x3B,0x22,0x14),light=(0x8A,0x55,0x2E),freq=38,seed=7):
    r=np.random.default_rng(seed)
    y,x=np.mgrid[0:h,0:w]/float(max(w,h))
    n=np.zeros((h,w))
    for o in range(1,3):
        g=r.random((2*o+2,2*o+2))
        gi=np.array(Image.fromarray((g*255).astype('uint8')).resize((w,h),Image.BICUBIC))/255.
        n+=gi/o
    v=np.sin((y*freq+n*1.1)*math.pi*2)*0.5+0.5
    v=v**2.2
    fine=r.random((h//2,12)); fine=np.array(Image.fromarray((fine*255).astype('uint8')).resize((w,h),Image.BICUBIC))/255.
    v=np.clip(v*0.6+fine*0.4,0,1)
    a=np.array(dark)[None,None,:]*(1-v[...,None])+np.array(light)[None,None,:]*v[...,None]
    return Image.fromarray(a.astype('uint8'))
def mask(fn):
    m=Image.new("L",(S,S),0); fn(ImageDraw.Draw(m)); return m
def fill(img,m,c): return Image.composite(Image.new("RGB",img.size,c),img,m)
def shadow(img,m,off,blur,alpha,c=(20,10,5)):
    sm=Image.new("L",img.size,0); sm.paste(m,off); sm=sm.filter(ImageFilter.GaussianBlur(blur)).point(lambda v:int(v*alpha))
    return Image.composite(Image.new("RGB",img.size,c),img,sm)
def radial(img,cx,cy,r,inner,outer,hl=(-0.35,-0.35)):
    y,x=np.mgrid[0:S,0:S]
    d=np.sqrt((x-cx-hl[0]*r)**2+(y-cy-hl[1]*r)**2)/(r*1.6)
    d=np.clip(d,0,1)[...,None]
    a=np.array(inner)*(1-d)+np.array(outer)*d
    g=Image.fromarray(a.astype('uint8'))
    m=mask(lambda dr: dr.ellipse((cx-r,cy-r,cx+r,cy+r),fill=255))
    return Image.composite(g,img,m)
def knurl(img,cx,cy,r,c,n=48,w=10):
    m=mask(lambda d:[d.line((cx+r*0.86*math.cos(t),cy+r*0.86*math.sin(t),cx+r*math.cos(t),cy+r*math.sin(t)),fill=140,width=w) for t in [i*2*math.pi/n for i in range(n)]])
    return fill(img,m,c)
def knob(img,cx,cy,r,ang,brass=True):
    img=shadow(img,mask(lambda d:d.ellipse((cx-r,cy-r,cx+r,cy+r),fill=255)),(0,int(r*0.12)),r*0.12,0.6)
    if brass:
        img=radial(img,cx,cy,r,(0xF6,0xDC,0x8E),(0x8A,0x5E,0x1E))
        img=knurl(img,cx,cy,r,(0x6B,0x45,0x12))
        img=radial(img,cx,cy,r*0.72,(0xFF,0xEC,0xB0),(0xA8,0x78,0x2C))
    else:
        img=radial(img,cx,cy,r,(0x5A,0x3A,0x24),(0x1E,0x10,0x08))
        img=knurl(img,cx,cy,r,(0x14,0x0A,0x04))
        img=radial(img,cx,cy,r*0.72,(0xF4,0xE6,0xC8),(0xB8,0xA0,0x7A))
    a=math.radians(ang)
    m=mask(lambda d:d.line((cx+r*0.15*math.cos(a),cy+r*0.15*math.sin(a),cx+r*0.62*math.cos(a),cy+r*0.62*math.sin(a)),fill=255,width=int(r*0.11)))
    return fill(img,m,(0x3A,0x1E,0x0C) if brass else (0xC0,0x3A,0x22))

CREAM=(0xF1,0xE4,0xC6); CREAMD=(0xC9,0xB6,0x8E); RED=(0xC8,0x3A,0x22); INK=(0x2A,0x16,0x0C)
def bg(top,bot):
    y=np.mgrid[0:S,0:S][0]; t=(y/S)[...,None]
    return Image.fromarray((np.array(top)*(1-t)+np.array(bot)*t).astype('uint8'))
def button(img,box,c,shade,r=None,ell=False):
    x0,y0,x1,y1=box; r=r if r is not None else (y1-y0)//2
    f=(lambda d,b:d.ellipse(b,fill=255)) if ell else (lambda d,b:d.rounded_rectangle(b,radius=r,fill=255))
    img=fill(img,mask(lambda d:f(d,(x0,y0+14,x1,y1+14))),shade)
    return fill(img,mask(lambda d:f(d,box)),c)
def dpad(img,cx,cy,R):
    img=button(img,(cx-R,cy-R,cx+R,cy+R),CREAM,CREAMD,ell=True)
    for a in range(4):
        t=a*math.pi/2; px,py=cx+R*0.68*math.cos(t),cy+R*0.68*math.sin(t); s=R*0.14
        pts=[(px+s*math.cos(t),py+s*math.sin(t)),(px+s*math.cos(t+2.3),py+s*math.sin(t+2.3)),(px+s*math.cos(t-2.3),py+s*math.sin(t-2.3))]
        img=fill(img,mask(lambda d,pts=pts:d.polygon(pts,fill=255)),(0x8A,0x6A,0x3E))
    return button(img,(cx-R*0.38,cy-R*0.38,cx+R*0.38,cy+R*0.38),(0xD9,0xA4,0x4A),(0x8A,0x5E,0x1E),ell=True)
def wood_remote(img,box,rad):
    bm=mask(lambda d:d.rounded_rectangle(box,radius=rad,fill=255))
    img=shadow(img,bm,(0,60),55,0.6)
    img=Image.composite(wood(S,S,freq=9,seed=5).rotate(90),img,bm)
    img=fill(img,mask(lambda d:d.rounded_rectangle(box,radius=rad,outline=255,width=14)),(0xB8,0x7A,0x44))
    return img
def R1():
    img=bg((0xF4,0xBE,0x5C),(0xC0,0x62,0x28))
    box=(610,150,1438,1900); img=wood_remote(img,box,250)
    img=knob(img,1024,560,250,-50)
    img=button(img,(1290,250,1370,330),RED,(0x7A,0x1E,0x10),ell=True)
    img=dpad(img,1024,1140,230)
    for i,cx in enumerate((820,1024,1228)):
        for cy in (1530,1720):
            img=button(img,(cx-70,cy-55,cx+70,cy+55),CREAM,CREAMD,r=50)
    return img
def R2():
    img=bg((0x2E,0x4A,0x44),(0x14,0x22,0x20))
    box=(590,130,1458,1918)
    bm=mask(lambda d:d.rounded_rectangle(box,radius=200,fill=255))
    img=shadow(img,bm,(0,60),55,0.7,(0,0,0))
    img=fill(img,bm,CREAM)
    panel=(680,230,1368,900)
    pm=mask(lambda d:d.rounded_rectangle(panel,radius=120,fill=255))
    img=Image.composite(wood(S,S,freq=7,seed=9),img,pm)
    img=knob(img,1024,565,260,-130)
    # piano-key buttons
    for row,cy in enumerate((1020,1200,1380,1560,1740)):
        for i in range(3):
            x0=700+i*222
            c=RED if (row==0 and i==2) else ((0xD9,0xA4,0x4A) if row==2 and i==1 else (0x5A,0x3A,0x24))
            img=button(img,(x0,cy,x0+190,cy+120),c,(0x1E,0x10,0x08),r=28)
    return img
def R3():
    base=bg((0xE9,0x8A,0x3A),(0x8E,0x2E,0x1E))
    lay=Image.new("RGB",(S,S),(0,0,0))
    box=(640,120,1408,1930); rad=260
    bm=mask(lambda d:d.rounded_rectangle(box,radius=rad,fill=255))
    lay=Image.composite(wood(S,S,freq=9,seed=2).rotate(90),lay,bm)
    lay=fill(lay,mask(lambda d:d.rounded_rectangle(box,radius=rad,outline=255,width=14)),(0xB8,0x7A,0x44))
    # grille
    for yy in range(240,420,40):
        lay=fill(lay,mask(lambda d,yy=yy:d.rounded_rectangle((800,yy,1248,yy+16),radius=8,fill=255)),(0x1E,0x10,0x08))
    lay=knob(lay,1024,760,230,-20)
    # power toggle
    lay=fill(lay,mask(lambda d:d.rounded_rectangle((960,1080,1088,1300),radius=64,fill=255)),INK)
    lay=button(lay,(976,1096,1072,1192),RED,(0x7A,0x1E,0x10),ell=True)
    for cx in (830,1218):
        for cy in (1440,1650):
            lay=button(lay,(cx-80,cy-65,cx+80,cy+65),CREAM,CREAMD,r=60)
    ang=-18
    lr=lay.rotate(ang,resample=Image.BICUBIC,center=(1024,1024)); mr=bm.rotate(ang,resample=Image.BICUBIC,center=(1024,1024))
    base=shadow(base,mr,(40,60),55,0.6)
    return Image.composite(lr,base,mr)


ICONS = {"1": R1, "2": R2, "3": R3}
ICON_VARIANT = "1"


def icon(path):
    """Draws the chosen remote (ICON_VARIANT) and saves it 1024x1024 without alpha."""
    ICONS[ICON_VARIANT]().resize((1024, 1024), Image.LANCZOS).convert("RGB").save(path)


def template(path, size, screen, radius, bezel, island):
    W, H = size
    x0, y0, x1, y1 = screen
    img = gradient(W, H, [(0, DEEP), (0.55, VIOLET), (1, ORANGE)], angle=(0.6, 1))
    # Large soft highlights give depth without competing with the headline.
    img = soft(img, (-W * 0.4, H * 0.35, W * 0.6, H * 0.8), (0xFF, 0xD0, 0x80), 60, W * 0.12)
    img = soft(img, (W * 0.5, H * 0.6, W * 1.4, H * 1.1), ORANGE, 110, W * 0.12)
    # Phone: shadow, light rim, dark bezel, green screen, camera island.
    fx0, fy0, fx1, fy1 = x0 - bezel, y0 - bezel, x1 + bezel, y1 + bezel
    img = soft(img, (fx0 + 10, fy0 + 40, fx1 - 10, fy1 + 60), (20, 10, 4), 150, W * 0.03, "rectangle")
    d = ImageDraw.Draw(img)
    rim = max(3, bezel // 7)
    d.rounded_rectangle((fx0 - rim, fy0 - rim, fx1 + rim, fy1 + rim), radius=radius + bezel + rim, fill=(0xD9, 0xA4, 0x4A))
    d.rounded_rectangle((fx0, fy0, fx1, fy1), radius=radius + bezel, fill=(0x14, 0x10, 0x1C))
    d.rounded_rectangle((x0, y0, x1, y1), radius=radius, fill=GREEN)
    if island:
        iw, ih = island
        cx = (x0 + x1) / 2
        d.rounded_rectangle((cx - iw / 2, y0 + ih * 0.45, cx + iw / 2, y0 + ih * 1.45), radius=ih / 2, fill=(0, 0, 0))
    img.save(path)


def main():
    icon(os.path.join(ROOT, "TVRemote", "Assets.xcassets", "AppIcon.appiconset", "AppIcon.png"))
    shots = os.path.join(ROOT, "appstore", "screenshots")
    template(os.path.join(shots, "template.png"), (1320, 2868), (205, 640, 1115, 2560),
             radius=118, bezel=26, island=(250, 72))
    template(os.path.join(shots, "template-ipad13.png"), (2064, 2752), (412, 860, 1652, 2540),
             radius=46, bezel=40, island=None)
    print("icon and templates written")


if __name__ == "__main__":
    main()
