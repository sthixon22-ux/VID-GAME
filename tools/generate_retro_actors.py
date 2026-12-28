"""Original pixel-art actor atlas. Execute from repository root; Pillow only.
All sprites use 64px cells, 4 camera-relative headings, 8 animated poses, including mounted rider.
No third-party images, fonts or downloaded assets are used."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import json, math
OUT=Path("assets/retro/actors")
OUT.mkdir(parents=True,exist_ok=True)
S=64; FRAMES=8; DIRS=4
# Shared twilight ink, amber leather, clustered light/shadow ramps.
INK="#27233b"; BLACK="#221c2a"; GOLD="#f5c56d"; GOLD_D="#926046"
SKIN=["#87394f","#c76b61","#f3a57d","#ffd2a0"]
HAIR=["#49273a","#76422d","#ba7641","#f0ad65"]
CLOTH=["#273e5c","#395e88","#659fcc","#b5d9e2"]
TRIM=["#735236","#a7854c","#e8bd70","#fff0ad"]
LEGS=["#343064","#4a467b","#6b6797","#aaa1be"]
BOOTS=["#4b3140","#754c48","#ae7663","#daad89"]
HANDS=["#643754","#9b5e77","#ce9b9c","#f3c7b3"]
BLADE=["#49385d","#7169a0","#b4aad6","#ece5ff"]
SHIELD=["#37445a","#556e73","#7fada4","#d1e5c2"]
MARK=["#825d46","#b78940","#edcd75","#fff6c9"]
def blank(): return Image.new("RGBA",(S,S))
def ramp(mid):
    rgb=tuple(int(mid[i:i+2],16) for i in (1,3,5))
    def f(m,add=0):return tuple(max(0,min(255,int(x*m+add))) for x in rgb)
    return [f(.44,12),f(.76,5),rgb,f(.72,70)]
def poly(d,pts,fill,outline=None):d.polygon(pts,fill=fill,outline=outline)
def line(d,pts,c,w=1):d.line(pts,fill=c,width=w)
def box(d,b,c):d.rectangle(b,fill=c)
def ellipse(d,b,c,outline=None):d.ellipse(b,fill=c,outline=outline)
def px(d,x,y,c):d.point((x,y),fill=c)
def gem(d,x,y,col):
    poly(d,[(x,y-4),(x+4,y),(x,y+4),(x-4,y)],INK)
    poly(d,[(x,y-3),(x+3,y),(x,y+3),(x-3,y)],col[1])
    poly(d,[(x,y-3),(x+3,y),(x,y),(x-3,y)],col[2]);px(d,x-1,y-1,col[3])
def shadow(d,x=32,y=60,w=12):
    ellipse(d,(x-w,y-2,x+w,y+1),(30,26,44,120))
def hero(style,sex,di,fr):
    img=blank(); d=ImageDraw.Draw(img)
    side=di in (1,3); back=di==2
    f=1 if di==1 else -1 if di==3 else 0
    # pivot is constant at y60; idle, stride A/B, ready, strike, reaction, defeat
    if fr==7:
        im=hero(style,sex,di,0);d=ImageDraw.Draw(im)
        d.rectangle((17,50,46,63),fill=(0,0,0,0))
        for q in [-1,1]:
            sx=32+q*7;poly(d,[(sx-4,46),(sx+4,46),(sx+q*6,51),(sx+q*6,54),(sx-3,54)],INK)
            box(d,(sx-2,47,sx+2,51),LEGS[2]);box(d,(sx-3,51,sx+3,54),BOOTS[1])
        return im
    if fr==6:
        live=hero(style,sex,di,0)
        fallen=live.rotate(-90,Image.Resampling.NEAREST,expand=False)
        b=fallen.getbbox();fallen=fallen.crop(b);img.paste(fallen,(32-fallen.width//2,60-fallen.height),fallen);return img
    shift=(0,0,0,-1,2,-2,0)[fr]*f
    bob=(0,-1,0,1,-2,1,0)[fr]
    x=32+shift; y=23+bob
    if side:x-=f
    # legs with alternating stride. boots and trousers use separately recolorable ramps.
    stride=3 if fr==1 else -3 if fr==2 else 0
    for sx,step in [(-1,stride),(1,-stride)]:
        lx=x+sx*(3 if side else 5)
        leg_y=50+(step if side else step//2)
        poly(d,[(lx-3,43+bob),(lx+3,43+bob),(lx+3+f*step//2,leg_y+5),(lx-3+f*step//2,leg_y+5)],INK)
        box(d,(lx-2,45+bob,lx+2,leg_y+3),LEGS[1]);line(d,[(lx-2,45+bob),(lx-2,leg_y+2)],LEGS[2])
        lx+=f*step//2
        poly(d,[(lx-3,leg_y),(lx+3,leg_y),(lx+4+f,leg_y+6),(lx-4,leg_y+6)],INK)
        box(d,(lx-2,leg_y+1,lx+2,leg_y+4),BOOTS[1])
        line(d,[(lx-2,leg_y+1),(lx+2,leg_y+1)],BOOTS[2]);px(d,lx-2,leg_y+3,BOOTS[2])
    # tailored garment / cloak silhouette
    bw=7 if side else 10
    robe=style=="robe";coat=style=="coat"; plate=style=="plate"
    if robe or coat:
        poly(d,[(x-bw,37+bob),(x+bw,37+bob),(x+bw+2,54+bob),(x+1,56+bob),(x-bw-3,54+bob)],INK)
        poly(d,[(x-bw+1,39+bob),(x+bw-1,39+bob),(x+bw+1,52+bob),(x-1,54+bob),(x-bw-2,52+bob)],CLOTH[1])
        poly(d,[(x-bw+1,41+bob),(x-2,43+bob),(x-3,52+bob),(x-bw-1,51+bob)],CLOTH[2])
        line(d,[(x-bw-1,52+bob),(x-1,54+bob),(x+bw,52+bob)],TRIM[2],2)
        if coat:line(d,[(x,43+bob),(x,55+bob)],INK)
    poly(d,[(x-bw,36+bob),(x-4,32+bob),(x+4,32+bob),(x+bw,36+bob),(x+bw-1,45+bob),(x+4,49+bob),(x-4,49+bob),(x-bw+1,45+bob)],INK)
    poly(d,[(x-bw+1,37+bob),(x-4,34+bob),(x+4,34+bob),(x+bw-1,37+bob),(x+bw-2,45+bob),(x,47+bob),(x-bw+2,45+bob)],CLOTH[1])
    poly(d,[(x-bw+1,37+bob),(x-3,35+bob),(x+3,36+bob),(x+1,41+bob),(x-bw+3,43+bob)],CLOTH[2])
    if plate:
        poly(d,[(x-bw+2,37+bob),(x,39+bob),(x+bw-2,37+bob),(x+bw-3,43+bob),(x,46+bob),(x-bw+3,43+bob)],CLOTH[3])
        line(d,[(x-bw+3,40+bob),(x,43+bob),(x+bw-3,40+bob)],CLOTH[0],2)
        line(d,[(x-bw+3,37+bob),(x,39+bob),(x+bw-3,37+bob)],TRIM[2])
        gem(d,x,43+bob,MARK)
    elif not back:
        line(d,[(x-4,35+bob),(x,40+bob),(x+4,35+bob)],TRIM[2],2)
        if style=="leather":line(d,[(x-bw+3,37+bob),(x+bw-3,45+bob)],BOOTS[0],3);line(d,[(x-bw+3,37+bob),(x+bw-3,45+bob)],TRIM[1])
    else:line(d,[(x,35+bob),(x,45+bob)],CLOTH[0],2);box(d,(x-2,39+bob,x+2,42+bob),TRIM[2])
    # band and clasp
    box(d,(x-bw+2,44+bob,x+bw-2,46+bob),BOOTS[0]);box(d,(x-2,44+bob,x+2,46+bob),TRIM[2]);px(d,x,45+bob,TRIM[0])
    for sgn in [-1,1]:
        hx=x+sgn*(bw+2)
        hy=44+bob+(stride if side and sgn==1 else -stride//2)
        if fr in (3,4) and sgn==1: hx+=f*4;hy-=5 if fr==3 else 4
        if fr==4 and sgn==1 and not side:hx+=5;hy-=6
        poly(d,[(x+sgn*(bw-3),35+bob),(hx+sgn*2,36+bob),(hx+sgn*3,hy),(hx-sgn*2,hy+2),(x+sgn*(bw-4),39+bob)],INK)
        poly(d,[(x+sgn*(bw-3),36+bob),(hx+sgn,37+bob),(hx+sgn*2,hy-1),(hx-sgn,hy)],CLOTH[1])
        if plate:box(d,(hx-3,36+bob,hx+3,39+bob),TRIM[1]);line(d,[(hx-2,36+bob),(hx+2,36+bob)],TRIM[3])
        box(d,(hx-2,hy-2,hx+2,hy),HANDS[2]);box(d,(hx-2,hy,hx+2,hy+2),HANDS[1])
        px(d,hx-1,hy-1,HANDS[3])
    # big stylized head, face direction and tufted hair; no smooth anti-alias.
    if sex=="female":
        poly(d,[(x-8,y-6),(x-12,y+1),(x-12,y+12),(x-9,y+16),(x+9,y+16),(x+11,y+12),(x+11,y-4)],INK)
        poly(d,[(x-7,y-5),(x-11,y+2),(x-11,y+12),(x-8,y+15),(x+8,y+15),(x+10,y+11),(x+10,y-3)],HAIR[1])
    hx=x+f*3
    poly(d,[(hx-8,y-7),(hx+7,y-7),(hx+10,y-3),(hx+11,y+4),(hx+8,y+10),(hx+4,y+13),(hx-5,y+13),(hx-10,y+8),(hx-11,y+1)],INK)
    poly(d,[(hx-7,y-5),(hx+6,y-5),(hx+9,y-2),(hx+9,y+6),(hx+5,y+11),(hx-4,y+11),(hx-8,y+7),(hx-9,y+1)],SKIN[1])
    poly(d,[(hx-6,y-3),(hx+5,y-4),(hx+8,y+1),(hx+6,y+7),(hx+3,y+10),(hx-5,y+9),(hx-7,y+5)],SKIN[2])
    if back:
        poly(d,[(hx-9,y-4),(hx-7,y-7),(hx+6,y-7),(hx+10,y-3),(hx+9,y+7),(hx+4,y+11),(hx-4,y+12),(hx-9,y+6)],HAIR[1],INK)
        poly(d,[(hx-8,y-4),(hx-4,y-7),(hx+4,y-6),(hx+7,y-2),(hx+2,y+5),(hx-5,y+6),(hx-7,y+2)],HAIR[2])
        line(d,[(hx-6,y-2),(hx-3,y-5),(hx+3,y-5)],HAIR[3])
    else:
        # A deliberately asymmetric fringe.
        poly(d,[(hx-10,y+1),(hx-11,y-4),(hx-7,y-9),(hx-2,y-10),(hx+5,y-9),(hx+10,y-5),(hx+11,y+1),(hx+6,y-1),(hx+3,y-4),(hx-1,y+1),(hx-5,y-3),(hx-7,y+3)],HAIR[1],INK)
        poly(d,[(hx-9,y-4),(hx-6,y-8),(hx-1,y-9),(hx+5,y-7),(hx+7,y-5),(hx+2,y-6),(hx-1,y-2),(hx-5,y-5),(hx-7,y-1)],HAIR[2])
        line(d,[(hx-7,y-5),(hx-4,y-7),(hx,y-8)],HAIR[3])
        if side:
            ex=hx+f*5;box(d,(ex-1,y+4,ex+1,y+6),INK);px(d,ex,y+4,"#fff3d4")
            px(d,hx+f*8,y+7,SKIN[3]);line(d,[(hx+f*4,y+9),(hx+f*6,y+9)],SKIN[0])
        else:
            for e in [-4,4]:box(d,(hx+e-1,y+4,hx+e+1,y+6),INK);px(d,hx+e-1,y+4,"#fff3d4")
            line(d,[(hx-1,y+8),(hx+1,y+8)],SKIN[3]);line(d,[(hx-2,y+10),(hx+2,y+10)],SKIN[0])
    if fr==5:
        # impact star is visual feedback and appears only in reaction frame.
        poly(d,[(x+12,y-8),(x+14,y-4),(x+18,y-3),(x+14,y-1),(x+13,y+3),(x+10,y-1),(x+7,y-3),(x+11,y-4)],"#fff0a7",INK)
    return img
def helmet(kind,di,fr):
    im=blank();d=ImageDraw.Draw(im)
    if fr==6:return im
    if fr==7:fr=0
    f=1 if di==1 else -1 if di==3 else 0; x=32+(0,0,0,-1,2,-2,0)[fr]*f+(2*f if f else 0);y=23+(0,-1,0,1,-2,1,0)[fr]
    if kind=="hood":
        poly(d,[(x-12,y+9),(x-12,y-4),(x-8,y-10),(x,y-13),(x+8,y-9),(x+12,y-4),(x+12,y+9),(x+8,y+12),(x+6,y+1),(x+4,y-3),(x-4,y-3),(x-8,y+1),(x-8,y+11)],INK)
        poly(d,[(x-11,y+8),(x-11,y-3),(x-7,y-9),(x,y-12),(x+7,y-8),(x+11,y-3),(x+11,y+8),(x+8,y+10),(x+7,y-1),(x+4,y-4),(x-5,y-4),(x-9,y)],CLOTH[1])
        line(d,[(x-10,y-3),(x-6,y-9),(x,y-11),(x+6,y-7)],CLOTH[2],2)
        if di==2:poly(d,[(x-7,y-6),(x+6,y-5),(x+10,y+5),(x+5,y+10),(x-5,y+10),(x-10,y+5)],CLOTH[1])
    elif kind=="plate":
        poly(d,[(x-11,y+9),(x-11,y-5),(x-5,y-11),(x+5,y-11),(x+11,y-5),(x+11,y+9),(x+6,y+11),(x+4,y+2),(x-4,y+2),(x-6,y+11)],INK)
        poly(d,[(x-10,y-4),(x-5,y-10),(x+5,y-10),(x+10,y-4),(x+9,y),(x-9,y)],CLOTH[2]);line(d,[(x-8,y-4),(x-4,y-8),(x+4,y-8)],CLOTH[3],2);line(d,[(x,y-10),(x,y+2)],TRIM[2],2)
        box(d,(x-10,y+1,x-8,y+8),CLOTH[1]);box(d,(x+8,y+1,x+10,y+8),CLOTH[1])
        if di==2:box(d,(x-8,y,x+8,y+8),CLOTH[1])
    elif kind in ("aldren","vaelor","horns"):
        if kind in ("vaelor","horns"):
            for s in [-1,1]:
                poly(d,[(x+s*7,y-4),(x+s*14,y-11),(x+s*15,y-17),(x+s*10,y-15),(x+s*5,y-9)],INK)
                poly(d,[(x+s*8,y-5),(x+s*13,y-12),(x+s*14,y-15),(x+s*10,y-13)],"#d7a17b")
        if kind!="horns":
            poly(d,[(x-10,y-7),(x-12,y-14),(x-6,y-11),(x,y-16),(x+6,y-11),(x+12,y-14),(x+10,y-7)],INK)
            box(d,(x-9,y-10,x+9,y-7),TRIM[2]);line(d,[(x-9,y-10),(x-6,y-9),(x,y-14),(x+6,y-9),(x+9,y-10)],TRIM[3],2);gem(d,x,y-10,MARK)
    return im
def weapon_shape(d,family,x,y,dx,dy,col):
    # All hand positions are explicit pixel pivots, not arbitrary overlays.
    def p(u,v):return (x+int(dx*u-dy*v),y+int(dy*u+dx*v))
    def P(points,c,ol=None):poly(d,[p(*a) for a in points],c,ol)
    def L(points,c,w=1):line(d,[p(*a) for a in points],c,w)
    if family in ["sword","greatsword","dagger"]:
        n={"sword":17,"greatsword":23,"dagger":10}[family];w=3 if family=="greatsword" else 2
        L([(-4,0),(2,0)],INK,4);L([(-3,0),(2,0)],TRIM[1],2)
        P([(1,-w),(n-4,-w),(n,0),(n-4,w),(1,w)],col[2],INK)
        L([(3,-w+1),(n-4,-w+1),(n-1,0)],col[3]);L([(3,w-1),(n-4,w-1)],col[1])
        L([(1,-w-2),(1,w+2)],INK,3);L([(1,-w-2),(1,w+2)],TRIM[2])
    elif family in ["spear","staff","wand","scythe","axe","hammer","mace"]:
        n={"spear":22,"staff":18,"wand":10,"scythe":19,"axe":16,"hammer":16,"mace":14}[family]
        L([(-6,0),(n,0)],INK,4);L([(-5,0),(n,0)],TRIM[1],2);L([(-4,-1),(n-2,-1)],TRIM[2])
        if family=="spear":P([(n-4,-3),(n+4,0),(n-4,3)],col[2],INK);L([(n-3,0),(n+2,0)],col[3])
        elif family in ["wand","staff"]:
            P([(n-5,-3),(n+2,-2),(n+4,0),(n+2,3),(n-5,2)],col[2],INK);L([(n-3,-1),(n+2,-1)],col[3])
            L([(n-5,-2),(n-5,2)],TRIM[3],2)
            if family=="staff":P([(n-2,-4),(n+3,-5),(n+6,-1),(n+4,3),(n-1,4),(n+1,0)],col[1],INK);L([(n+1,-3),(n+4,-1)],col[3])
        elif family=="scythe":P([(n-1,0),(n+3,-2),(n+6,-6),(n+4,-12),(n-1,-15),(n+2,-9),(n+1,-5),(n-4,-2)],col[2],INK);L([(n+4,-6),(n+3,-10),(n+1,-12)],col[3])
        elif family=="axe":P([(n-4,-2),(n+2,-6),(n+4,-4),(n+4,5),(n+1,8),(n-4,4)],col[2],INK);L([(n+2,-4),(n+2,5)],col[3])
        else:
            P([(n-4,-5),(n+2,-5),(n+5,-2),(n+5,3),(n+2,5),(n-4,5)],col[1],INK);P([(n-3,-4),(n+2,-4),(n+3,-2),(n-3,1)],col[2]);L([(n-3,-4),(n+2,-4)],col[3])
            if family=="mace":
                for u,v in [(n-4,-6),(n+2,-6),(n-4,6),(n+2,6),(n+6,0)]:P([(u-1,v-1),(u+2,v),(u-1,v+1)],col[2],INK)
    elif family=="bow":
        L([(-8,0),(-6,-5),(-3,-7),(3,-7),(6,-5),(8,0)],INK,4);L([(-8,0),(-6,-5),(-3,-7),(3,-7),(6,-5),(8,0)],col[2],2);L([(-8,0),(8,0)],"#eadcb2")
        L([(-4,-6),(3,-6)],col[3]);L([(-2,-6),(2,-6)],TRIM[2],2)
    elif family=="claws":
        for v in [-3,0,3]:P([(-2,v),(3,v-1),(8,v-2),(4,v+1),(-2,v+1)],col[2],INK)
    elif family=="unarmed":
        box(d,(x-3,y-3,x+3,y+3),TRIM[1])
def weapon(family,di,fr):
    im=blank();d=ImageDraw.Draw(im)
    if fr in (6,7) or family=="unarmed":return im
    f=1 if di==1 else -1 if di==3 else 0
    side=di in (1,3);sgn=1 if di!=3 else -1
    x=32+(0,0,0,-1,2,-2,0)[fr]*f-(f if side else 0)
    bob=(0,-1,0,1,-2,1,0)[fr]
    # In profile the main hand is visible towards the camera; otherwise match body hand.
    # Weapons point outside silhouette: toward side/up on idle, forward on impact.
    hx=x+sgn*(9 if side else 12);hy=44+bob
    if fr==3:hy-=5;hx+=f*4
    if fr==4:hy-=4;hx+=f*4 if side else 5
    if family in ["staff","spear","scythe","greatsword","axe","hammer","mace"]:
        dx,dy=(0,-1) if fr!=4 else (sgn*.62,-.58)
    else:dx,dy=(sgn*.72,-.35) if fr==4 else (sgn*.45,-.9)
    if family=="bow":dx,dy=(0,-1);hx=x-sgn*(9 if side else 12)
    if family=="claws":dx,dy=(sgn,0)
    weapon_shape(d,family,hx,hy,dx,dy,BLADE)
    if family=="claws":weapon_shape(d,family,x-sgn*12,44+bob,-sgn,0,BLADE)
    return im
def shield(di,fr):
    im=blank();d=ImageDraw.Draw(im)
    if fr in (6,7):return im
    side=di in (1,3);f=1 if di==1 else -1 if di==3 else 0
    x=32+(0,0,0,-1,2,-2,0)[fr]*f-(f if side else 0)
    x-=(-1 if di==3 else 1)*(9 if side else 12);y=43+(0,-1,0,1,-2,1,0)[fr]
    poly(d,[(x-6,y-7),(x+6,y-7),(x+7,y),(x+5,y+6),(x,y+9),(x-5,y+6),(x-7,y)],INK)
    poly(d,[(x-5,y-6),(x+5,y-6),(x+6,y),(x+4,y+5),(x,y+8),(x-4,y+5),(x-6,y)],TRIM[2])
    poly(d,[(x-4,y-5),(x+4,y-5),(x+5,y),(x+3,y+4),(x,y+6),(x-3,y+4),(x-5,y)],SHIELD[1])
    poly(d,[(x-4,y-5),(x,y-5),(x,y+6),(x-3,y+3),(x-5,y)],SHIELD[2]);gem(d,x,y,SHIELD)
    return im
def accessory(di,fr):
    im=blank();d=ImageDraw.Draw(im)
    if fr==6:return im
    if fr==7:fr=0
    f=1 if di==1 else -1 if di==3 else 0;x=32+(0,0,0,-1,2,-2,0)[fr]*f-f;y=39+(0,-1,0,1,-2,1,0)[fr]
    line(d,[(x-4,y-3),(x,y+2),(x+4,y-3)],TRIM[2]);gem(d,x,y+2,MARK)
    return im
def critter(kind,colors,di,fr,boss=False,bonded=False):
    im=blank();d=ImageDraw.Draw(im);c=ramp(colors[0]);a=ramp(colors[1]);eye="#fff1a5";side=di in (1,3);f=1 if di==1 else -1 if di==3 else 0;back=di==2
    if fr==7:fr=0
    if fr==6:
        base=critter(kind,colors,di,0,boss,bonded);fall=base.rotate(90,Image.Resampling.NEAREST);b=fall.getbbox();fall=fall.crop(b);im.paste(fall,(32-fall.width//2,60-fall.height),fall);return im
    bob=(0,-2,0,2,-2,1,0)[fr]; x=32+f*(3 if fr==4 else -2 if fr==5 else 0); y=42+bob
    if kind in ("wolf","horse","cat","boar","fox","drake","griffin","dragon"):
        long=kind in ("horse","dragon","griffin")
        w=17 if side else 13 if kind in ("wolf","horse","fox","dragon","griffin","drake") else 11
        # Tail silhouette, crest, wings, hooves and paws differ strongly.
        if kind in ("griffin","dragon","drake"):
            for s in [-1,1]:
                q=x+s*(8 if side else 7);t=13 if long else 20
                if kind=="griffin":
                    poly(d,[(q,y-4),(q+s*8,y-20),(q+s*13,t),(q+s*17,y-15),(q+s*13,y-4),(q+s*17,y),(q+s*10,y+5)],INK)
                    poly(d,[(q,y-4),(q+s*8,y-18),(q+s*13,t+2),(q+s*15,y-15),(q+s*11,y-4),(q+s*14,y),(q+s*9,y+3)],a[2])
                    for j in range(3):line(d,[(q+s*(7+j*2),y-11+j*2),(q+s*(11+j),y-5+j*2)],a[0])
                else:
                    poly(d,[(q,y-3),(q+s*6,y-20),(q+s*19,t),(q+s*18,y-8),(q+s*13,y-13),(q+s*13,y+1),(q+s*8,y-4),(q+s*6,y+4)],INK)
                    poly(d,[(q+s,y-3),(q+s*7,y-19),(q+s*17,t+3),(q+s*16,y-11),(q+s*12,y-16),(q+s*12,y-1),(q+s*7,y-6)],a[1])
                    line(d,[(q+s*7,y-17),(q+s*14,y-11)],a[2],2)
        # tail
        if side:
            tail_x=x-f*(w-2)
            poly(d,[(tail_x,y-4),(tail_x-f*12,y-9),(tail_x-f*12,y-1),(tail_x-f*5,y+3),(tail_x,y+1)],INK)
            poly(d,[(tail_x,y-3),(tail_x-f*10,y-7),(tail_x-f*10,y-2),(tail_x-f*4,y+1)],c[1])
            if kind in ("fox","wolf"):line(d,[(tail_x-f*8,y-6),(tail_x-f*10,y-4)],a[3],2)
        elif back:
            poly(d,[(x-3,y+1),(x+4,y+3),(x+5,y+17),(x-1,y+14),(x-4,y+7)],INK);line(d,[(x,y+3),(x+2,y+13)],c[2],3)
        stride=2 if fr==1 else -2 if fr==2 else 0
        for k,(lx,ly) in enumerate([(x-w+5,y+3),(x+w-5,y+3),(x-w+7,y+6),(x+w-7,y+6)]):
            leg=8 if long else 5
            footx=lx+(stride if k%2 else -stride)
            poly(d,[(lx-3,ly),(lx+3,ly),(footx+3,min(59,ly+leg+3)),(footx-3,min(59,ly+leg+3))],INK)
            line(d,[(lx,ly+1),(footx,ly+leg)],c[1],3);box(d,(footx-2, min(56,ly+leg),footx+2,min(59,ly+leg+2)),a[0])
        # body ellipse with stepped shoulder and rump shape.
        ellipse(d,(x-w,y-10,x+w,y+11),INK)
        ellipse(d,(x-w+1,y-9,x+w-1,y+9),c[1])
        ellipse(d,(x-w+3,y-9,x+w-5,y+3),c[2])
        line(d,[(x-w+4,y-5),(x-w+7,y-8),(x+w-7,y-8)],c[3],2)
        if kind in ("dragon","drake"):
            for i in range(4):
                sx=x-w+5+i*6
                poly(d,[(sx-2,y-8),(sx,y-14),(sx+3,y-8)],INK);px(d,sx,y-11,a[2])
            for i in range(3):line(d,[(x-w+5+i*7,y+2),(x-w+9+i*7,y+4)],a[1])
        if kind=="cat":
            for i in range(3):line(d,[(x-w+6+i*8,y-8),(x-w+8+i*8,y+2)],a[0],2)
        if kind=="horse":
            line(d,[(x-w+2,y-6),(x-w+3,y+3)],a[0],5)
            if bonded:box(d,(x-6,y-8,x+6,y+2),INK);box(d,(x-5,y-7,x+5,y),a[2]);line(d,[(x-5,y-7),(x+5,y-7)],GOLD,2)
        hx=x+f*(w-3) if side else x
        hy=y-(12 if kind=="horse" else 8 if side else 3)
        hw=10 if kind in ("fox","wolf","dragon","griffin","horse") else 8
        if kind=="boar":hw=10
        if kind=="griffin":
            poly(d,[(hx-9,hy-1),(hx-11,hy-10),(hx-6,hy-7),(hx-4,hy-13),(hx+1,hy-8),(hx+7,hy-11),(hx+9,hy-3),(hx+10,hy+6)],INK)
        else:
            ear=9 if kind in ("fox","wolf","cat") else 7
            for s in [-1,1]:
                ex=hx+s*(hw-3)
                poly(d,[(ex-4,hy-3),(ex-3,hy-ear-4),(ex+4,hy-ear+1),(ex+4,hy-3)],INK)
                poly(d,[(ex-3,hy-4),(ex-2,hy-ear-2),(ex+3,hy-ear+2),(ex+2,hy-3)],c[2])
                line(d,[(ex-1,hy-ear+1),(ex+1,hy-5)],a[1])
        poly(d,[(hx-hw,hy-6),(hx-hw+4,hy-10),(hx+hw-4,hy-10),(hx+hw,hy-6),(hx+hw+1,hy+4),(hx+4,hy+9),(hx-4,hy+9),(hx-hw-1,hy+4)],INK)
        poly(d,[(hx-hw+1,hy-5),(hx-hw+4,hy-9),(hx+hw-4,hy-9),(hx+hw-1,hy-5),(hx+hw,hy+3),(hx+4,hy+8),(hx-4,hy+8),(hx-hw,hy+3)],c[1])
        poly(d,[(hx-hw+2,hy-5),(hx-hw+4,hy-8),(hx+2,hy-8),(hx+hw-2,hy-4),(hx+2,hy),(hx-hw+3,hy+2)],c[2])
        if not back:
            if kind=="griffin":
                beakx=hx+f*7;poly(d,[(beakx-4,hy+1),(beakx+4,hy),(beakx+f*6,hy+4),(beakx,hy+7),(beakx-3,hy+4)],INK);box(d,(beakx-3,hy+2,beakx+3,hy+4),GOLD)
            else:
                mx=hx+f*(8 if kind in ("dragon","drake","horse") else 5)
                mw=7 if kind in ("dragon","drake","horse") else 5
                my=hy+3 if kind=="horse" else hy+2
                poly(d,[(mx-mw,my),(mx+mw,my),(mx+mw,my+5),(mx+mw-3,my+7),(mx-mw+2,my+7),(mx-mw,my+4)],a[2],INK)
                box(d,(mx-2,my+1,mx+2,my+2),INK)
                if kind=="boar":
                    for s in [-1,1]:poly(d,[(mx+s*3,hy+6),(mx+s*7,hy+1),(mx+s*7,hy+5)],"#fff1c2",INK)
            for ex in ([hx+f*5] if side else [hx-4,hx+4]):
                box(d,(ex-1,hy-1,ex+1,hy+1),INK);px(d,ex,hy-1,eye)
        if bonded:
            line(d,[(hx-7,hy+8),(hx,hy+10),(hx+7,hy+8)],GOLD,2);gem(d,hx,hy+7,a)
            if kind=="fox":
                for q in [-1,1]:px(d,x+q*13,y+6,a[3])
    elif kind in ("goblin","plant","construct"):
        # Sturdy two-legged forms: construct plates, living tree roots, goblin leathers.
        w=15 if boss else 11
        bot=56; top=17 if boss else 26
        stride=2 if fr==1 else -2 if fr==2 else 0
        for s in [-1,1]:
            lx=x+s*7;ly=bot+(stride if s==1 else -stride)
            poly(d,[(lx-5,y+5),(lx+5,y+5),(lx+6,ly),(lx-6,ly),(lx-7,ly-3)],INK)
            box(d,(lx-4,y+7,lx+4,ly-1),c[1]);line(d,[(lx-4,y+8),(lx-4,ly-2)],c[2],2)
            ax=x+s*(w+4);ay=y-5+(3*s if fr==4 else 0)
            poly(d,[(x+s*(w-4),top+11),(ax+s*4,ay-4),(ax+s*4,ay+7),(ax-s*3,ay+9),(ax-s*6,ay),(x+s*(w-4),top+16)],INK)
            poly(d,[(x+s*(w-4),top+12),(ax+s*3,ay-3),(ax+s*3,ay+6),(ax-s*2,ay+7),(ax-s*5,ay)],c[1])
            line(d,[(ax-s*2,ay-1),(ax+s*2,ay-3)],c[3],2)
        poly(d,[(x-w,top+8),(x-8,top+3),(x+8,top+3),(x+w,top+8),(x+w,top+21),(x+8,bot-8),(x-8,bot-8),(x-w,top+21)],INK)
        poly(d,[(x-w+1,top+9),(x-7,top+4),(x+7,top+4),(x+w-1,top+9),(x+w-1,top+20),(x+7,bot-9),(x-7,bot-9),(x-w+1,top+20)],c[1])
        poly(d,[(x-w+2,top+9),(x-7,top+5),(x+5,top+5),(x+4,top+14),(x-w+2,top+17)],c[2])
        if kind=="construct":
            for z in [top+14,top+21]:
                line(d,[(x-w+3,z),(x,z+3),(x+w-3,z)],a[1],2)
            gem(d,x,top+19,a);hw=11
            if boss:
                for s in [-1,1]:poly(d,[(x+s*9,top+7),(x+s*15,top-4),(x+s*18,top+9)],a[2],INK)
        elif kind=="plant":
            for i in range(4):
                sx=x-12+i*7
                poly(d,[(sx-3,top+9),(sx-4,top-3),(sx,top-9-(i%2)*4),(sx+5,top-4),(sx+4,top+9)],INK)
                poly(d,[(sx-2,top+7),(sx-3,top-2),(sx,top-7-(i%2)*4),(sx+4,top-3),(sx+3,top+6)],a[2]);line(d,[(sx,top-5),(sx,top+4)],a[1])
                line(d,[(sx,top+20),(sx-1,bot-10)],c[0])
            hw=11
            if boss:gem(d,x,top+21,a)
        else:hw=11
        hx=x+f*4;hy=top+3
        poly(d,[(hx-hw,hy-7),(hx+hw,hy-7),(hx+hw+2,hy),(hx+hw,hy+8),(hx+5,hy+11),(hx-5,hy+11),(hx-hw,hy+8),(hx-hw-2,hy)],INK)
        poly(d,[(hx-hw+1,hy-6),(hx+hw-1,hy-6),(hx+hw+1,hy),(hx+hw-1,hy+7),(hx+4,hy+10),(hx-4,hy+10),(hx-hw+1,hy+7),(hx-hw-1,hy)],c[2])
        if kind=="goblin":
            for s in [-1,1]:poly(d,[(hx+s*8,hy-2),(hx+s*19,hy-8),(hx+s*15,hy+4),(hx+s*10,hy+6)],c[1],INK)
            line(d,[(hx-7,hy+9),(hx-3,hy+5),(hx+3,hy+5),(hx+7,hy+9)],c[0],2)
            weapon_shape(d,"mace",x+16,y+3,.5,-.86,a)
        if not back:
            for ex in ([hx+f*6] if side else [hx-5,hx+5]):
                poly(d,[(ex-3,hy-1),(ex+3,hy+1),(ex+2,hy+4),(ex-2,hy+3)],INK);box(d,(ex-1,hy+1,ex+1,hy+2),a[3])
        else:line(d,[(hx-6,hy),(hx+6,hy)],c[1],2)
        if bonded:gem(d,x,top+20,a);line(d,[(x-w+3,top+10),(x+w-3,top+10)],GOLD,2)
    elif kind in ("scarab","crab","leech"):
        if kind=="leech":
            points=[(x-f*i*5,y+min(10,i*2)) for i in range(5)] if side else [(x+(i%2)*3,y-i*5 if not back else y+i*3) for i in range(5)]
            for i,(u,v) in reversed(list(enumerate(points))):
                r=max(4,10-i);ellipse(d,(u-r,v-r,u+r,v+r),INK);ellipse(d,(u-r+1,v-r+1,u+r-1,v+r-1),c[1]);ellipse(d,(u-r+2,v-r+2,u+r-4,v+r-4),c[2])
            hx,hy=points[0];box(d,(hx-5,hy-3,hx-3,hy-1),eye);box(d,(hx+3,hy-3,hx+5,hy-1),eye)
        else:
            for s in [-1,1]:
                for i in range(3):
                    dy=i*7-8
                    line(d,[(x+s*9,y+dy),(x+s*19,y+dy-2),(x+s*24,y+dy+4)],INK,5)
                    line(d,[(x+s*9,y+dy),(x+s*18,y+dy-2),(x+s*23,y+dy+4)],c[1],3)
                cx=x+s*14;cy=y+11
                poly(d,[(cx-5,cy-6),(cx+5,cy-6),(cx+9,cy+1),(cx+5,cy+7),(cx+1,cy+2),(cx-3,cy+7),(cx-8,cy+1)],INK)
                poly(d,[(cx-4,cy-5),(cx+4,cy-5),(cx+7,cy+1),(cx+5,cy+5),(cx+1,cy),(cx-3,cy+5),(cx-6,cy+1)],a[2])
            ellipse(d,(x-15,y-17,x+15,y+12),INK);ellipse(d,(x-14,y-16,x+14,y+11),c[1])
            ellipse(d,(x-11,y-15,x+9,y+5),c[2]);line(d,[(x,y-15),(x,y+10)],INK,2)
            for z in [-7,1,9]:line(d,[(x-12,y+z),(x+12,y+z)],c[0]);line(d,[(x-10,y+z-1),(x-2,y+z-1)],c[3])
            if kind=="crab":gem(d,x,y-8,a)
            if not back:box(d,(x-7,y+6,x-4,y+9),eye);box(d,(x+4,y+6,x+7,y+9),eye)
    else:
        # Elemental creatures have distinct faceted, leafy, horned or wraith silhouettes.
        y=37+bob
        r=14 if boss else 10
        if kind=="wraith":
            poly(d,[(x-r,y-9),(x-r-2,y+7),(x-r-7,y+17),(x-6,y+13),(x,y+21),(x+5,y+13),(x+r+7,y+15),(x+r,y+4),(x+r,y-10),(x,y-r-7)],INK)
            poly(d,[(x-r+1,y-9),(x-r-1,y+6),(x-r-5,y+15),(x-6,y+11),(x,y+19),(x+5,y+11),(x+r+5,y+13),(x+r-1,y+3),(x+r-1,y-9),(x,y-r-6)],c[1])
        else:
            poly(d,[(x,y-r-8),(x+r,y-r),(x+r+3,y+4),(x+r-2,y+10),(x,y+r+5),(x-r+2,y+10),(x-r-3,y+4),(x-r,y-r)],INK)
            poly(d,[(x,y-r-7),(x+r-1,y-r+1),(x+r+2,y+4),(x+r-3,y+9),(x,y+r+4),(x-r+3,y+9),(x-r-2,y+4),(x-r+1,y-r+1)],c[1])
            poly(d,[(x,y-r-6),(x+r-3,y-r+2),(x,y-1),(x-r+2,y+3),(x-r+2,y-r+2)],c[2])
            line(d,[(x-r+2,y-r+2),(x,y-r-6),(x+3,y-r-3)],c[3],2)
        if kind=="seed":
            for s in [-1,1]:
                poly(d,[(x+s*3,y-12),(x+s*13,y-23),(x+s*17,y-16),(x+s*9,y-8)],INK)
                poly(d,[(x+s*4,y-12),(x+s*13,y-21),(x+s*15,y-16),(x+s*9,y-9)],a[2])
        elif kind=="fiend":
            for s in [-1,1]:poly(d,[(x+s*6,y-9),(x+s*16,y-24),(x+s*18,y-11),(x+s*13,y-6)],a[1],INK)
        elif kind in ("crystal","bolt"):
            for s in [-1,1]:
                if kind=="bolt":poly(d,[(x+s*(r+3),y-10),(x+s*25,y-17),(x+s*19,y-5),(x+s*25,y-5),(x+s*(r+2),y+11),(x+s*17,y)],a[2],INK)
                else:gem(d,x+s*(r+6),y+(4 if s==1 else -9),a)
        else:
            line(d,[(x-9,y-r-6),(x,y-r-8),(x+9,y-r-6)],a[3],2)
        if not back:
            hx=x+f*4
            poly(d,[(hx-8,y-5),(hx+8,y-5),(hx+7,y+5),(hx,y+8),(hx-7,y+5)],c[0],INK)
            for ex in ([hx+f*3] if side else [hx-4,hx+4]):box(d,(ex-1,y-1,ex+1,y+2),a[3]);px(d,ex,y-1,"#fff7d3")
            gem(d,hx,y+8,a)
        if boss:
            for i in range(5):gem(d,x+(i-2)*7,y-r-10+abs(i-2)*2,a)
    if fr==5:line(d,[(49,20),(53,15),(55,20),(59,21),(54,24),(51,29),(49,24),(44,23),(49,20)],"#fff5b2",2)
    return im


def decorated(id,kind,colors,di,fr,boss,bonded):
    im=critter(kind,colors,di,fr,boss,bonded)
    if fr==6:return im
    if fr==7:fr=0
    side=di in (1,3);f=1 if di==1 else -1 if di==3 else 0;back=di==2
    bob=(0,-2,0,2,-2,1,0)[fr];x=32+f*(3 if fr==4 else -2 if fr==5 else 0);y=42+bob
    c=ramp(colors[0]);a=ramp(colors[1]);d=ImageDraw.Draw(im)
    under=blank();u=ImageDraw.Draw(under)
    if id=="VerdantWarden":
        # Twisted branching golden-bark antlers, autumn leaf crown, living roots.
        for sign in [-1,1]:
            arm=[(x+sign*7,19+bob),(x+sign*14,12+bob),(x+sign*18,5+bob),(x+sign*17,1+bob)]
            line(u,arm,INK,5);line(u,arm,"#936f41",3);line(u,arm,"#ccb16c",1)
            for j in range(2):
                p=(x+sign*(14+j*3),11-j*4+bob)
                q=(p[0]+sign*8,p[1]-5)
                line(u,[p,q],INK,4);line(u,[p,q],"#a18751",2)
                poly(u,[(q[0]-3,q[1]),(q[0],max(1,q[1]-4)),(q[0]+3,q[1]-1),(q[0],q[1]+3)],a[2],INK)
            # rough roots at feet rather than identical construct boots
            for j in range(3):
                root=[(x+sign*7,51+bob),(x+sign*(10+j*3),56+j%2),(x+sign*(17+j*2),58-j)]
                line(d,root,INK,4);line(d,root,c[2],2);line(d,root[:2],c[3])
        for j in range(5):
            px(d,x-12+j*5,30+bob,"#b8d96b");px(d,x-11+j*5,31+bob,"#749a47")
    elif id=="ReliquaryKeeper":
        # Flooded guardian, massive mossy reliquary shield and tether chain.
        sx=x-17 if di!=3 else x+17;sy=40+bob
        poly(d,[(sx-9,sy-10),(sx+9,sy-10),(sx+11,sy),(sx+6,sy+10),(sx,sy+14),(sx-8,sy+7),(sx-10,sy)],INK)
        poly(d,[(sx-8,sy-9),(sx+8,sy-9),(sx+10,sy),(sx+5,sy+9),(sx,sy+12),(sx-7,sy+6),(sx-9,sy)],a[1])
        poly(d,[(sx-6,sy-7),(sx+6,sy-7),(sx+6,sy+5),(sx,sy+9),(sx-5,sy+3)],c[0]);gem(d,sx,sy+1,a)
        for q in range(5):
            xx=x+6+q*4;yy=42+int(math.sin(q*.7)*6)+bob
            ellipse(d,(xx-3,yy-3,xx+3,yy+3),INK);ellipse(d,(xx-2,yy-2,xx+2,yy+2),a[2]);px(d,xx,yy,a[0])
        for q in [-1,1]:
            poly(u,[(x+q*9,20+bob),(x+q*18,6+bob),(x+q*16,15+bob),(x+q*23,11+bob),(x+q*19,22+bob)],"#a8c6a6",INK)
    elif id=="GlassSovereign":
        # Prismatic faceted crown, flanks and articulated crystal membranes.
        for q in [-1,1]:
            for j in range(3):
                xx=x+q*(8+j*7);yy=18+j*3+bob
                poly(u,[(xx-4,yy+8),(xx,yy-7),(xx+4,yy+2),(xx+3,yy+10)],INK)
                poly(u,[(xx-3,yy+7),(xx,yy-5),(xx+3,yy+3),(xx+2,yy+9)],a[2]);line(u,[(xx,yy-4),(xx,yy+5)],"#fff4d9",2)
            for j in range(3):
                xx=x+q*(6+j*4);yy=31+j*3+bob
                gem(d,xx,yy,a)
    elif id=="IronrootColossus":
        # Bell-forged brute with oversized riveted anvil shoulders.
        for q in [-1,1]:
            xx=x+q*18;yy=27+bob
            poly(d,[(xx-10,yy-8),(xx+10,yy-8),(xx+8,yy-1),(xx+5,yy+6),(xx-5,yy+6),(xx-8,yy-1)],INK)
            poly(d,[(xx-9,yy-7),(xx+9,yy-7),(xx+7,yy-1),(xx+4,yy+5),(xx-4,yy+5),(xx-7,yy-1)],c[2])
            line(d,[(xx-8,yy-6),(xx+8,yy-6)],c[3],2)
            for ox in [-5,5]:ellipse(d,(xx+ox-2,yy-3,xx+ox+2,yy+1),a[0]);px(d,xx+ox-1,yy-2,a[3])
        for j in range(4):
            box(d,(x-5+j*3,42+bob,x-4+j*3,48+bob),a[2]);px(d,x-5+j*3,42+bob,a[3])
    elif id=="FangKeeper":
        # Temple serpent-dragon, crown cobra hood and gold fang harness.
        for q in [-1,1]:
            poly(u,[(x+q*6,28+bob),(x+q*21,13+bob),(x+q*27,20+bob),(x+q*22,37+bob),(x+q*10,42+bob)],INK)
            poly(u,[(x+q*7,28+bob),(x+q*21,14+bob),(x+q*26,20+bob),(x+q*21,36+bob),(x+q*10,40+bob)],c[2])
            line(u,[(x+q*12,28+bob),(x+q*22,17+bob)],a[3],2)
            for j in range(3):line(u,[(x+q*(17+j*2),22+j*4+bob),(x+q*(22+j),22+j*4+bob)],a[0],2)
        gem(d,x,20+bob,a)
        for q in [-1,1]:poly(d,[(x+q*4,35+bob),(x+q*7,43+bob),(x+q*8,35+bob)],"#fff0be",INK)
    elif id=="FrostWarden":
        # Glacier armor: asymmetric spear-shaped icicles and frozen crown.
        for q in [-1,1]:
            for j in range(3):
                xx=x+q*(12+j*5);yy=26+j*3+bob
                poly(d,[(xx-4,yy+4),(xx+q*2,yy-15+j*2),(xx+5,yy+1),(xx+2,yy+9)],INK)
                poly(d,[(xx-3,yy+3),(xx+q*2,yy-13+j*2),(xx+4,yy+1),(xx+1,yy+7)],a[2])
                line(d,[(xx+q*2,yy-11+j*2),(xx,yy+2)],"#f1ffff")
        for j in range(5):poly(u,[(x-11+j*5,14+bob),(x-8+j*5,1+abs(2-j)*3+bob),(x-6+j*5,14+bob)],a[3],INK)
    elif id=="StormWarden":
        # Lightning pinions and a regal storm crest.
        for q in [-1,1]:
            poly(u,[(x+q*5,31+bob),(x+q*19,2+bob),(x+q*27,3+bob),(x+q*21,18+bob),(x+q*29,17+bob),(x+q*15,40+bob)],INK)
            poly(u,[(x+q*6,30+bob),(x+q*20,3+bob),(x+q*26,4+bob),(x+q*20,19+bob),(x+q*27,18+bob),(x+q*15,38+bob)],a[2])
            line(u,[(x+q*20,5+bob),(x+q*17,16+bob),(x+q*20,18+bob),(x+q*12,29+bob)],a[3],2)
        gem(d,x,27+bob,a)
        for j in range(3):poly(d,[(x-7+j*7,27+bob),(x-4+j*7,21+bob),(x-1+j*7,27+bob)],a[2],INK)
    elif id=="MemoryKeeper":
        # Floating vellum codex and gold inscribed scribe's cowl.
        sy=44+bob
        poly(d,[(x-18,sy-7),(x-2,sy-9),(x,sy-5),(x+2,sy-9),(x+18,sy-7),(x+17,sy+6),(x+3,sy+8),(x,sy+6),(x-3,sy+8),(x-17,sy+6)],INK)
        poly(d,[(x-17,sy-6),(x-2,sy-8),(x,sy-4),(x,sy+6),(x-3,sy+7),(x-16,sy+5)],"#e8d3a7")
        poly(d,[(x+1,sy-4),(x+3,sy-8),(x+17,sy-6),(x+16,sy+5),(x+3,sy+7),(x+1,sy+5)],"#fff0c9")
        for j in range(3):
            line(d,[(x-12,sy-3+j*3),(x-4,sy-2+j*3)],"#9b765c")
            line(d,[(x+4,sy-2+j*3),(x+12,sy-3+j*3)],"#9b765c")
        for q in [-1,1]:gem(u,x+q*22,10+bob,a)
    elif id=="AshboundGeneral":
        # Maelor's torn war banner, burning crest, battleaxe.
        pole=x+23
        line(u,[(pole,3),(pole,58)],INK,5);line(u,[(pole,4),(pole,57)],"#bb9463",2)
        poly(u,[(pole,6),(pole-21,8),(pole-18,17),(pole-23,20),(pole-13,24),(pole-10,18),(pole-5,23),(pole,20)],INK)
        poly(u,[(pole-1,7),(pole-19,9),(pole-17,16),(pole-21,20),(pole-13,23),(pole-10,17),(pole-5,22),(pole-1,19)],"#a9484b")
        line(u,[(pole-16,10),(pole-10,14),(pole-4,10)],"#f2c76c",2)
        for j in range(5):
            xx=x-12+j*6
            poly(u,[(xx-3,18+bob),(xx-4,10+bob),(xx,2+abs(2-j)*3+bob),(xx+3,11+bob),(xx+3,18+bob)],"#f8a452",INK)
        weapon_shape(d,"axe",x-20,46+bob,.1,-.95,a)
    elif id=="OathboundSpecter":
        for q in [-1,1]:
            poly(u,[(x+q*6,18+bob),(x+q*20,27+bob),(x+q*27,47+bob),(x+q*14,43+bob),(x+q*23,58),(x+q*6,49+bob)],INK)
            poly(u,[(x+q*6,19+bob),(x+q*19,28+bob),(x+q*25,45+bob),(x+q*13,42+bob),(x+q*20,56),(x+q*6,48+bob)],c[1])
            line(u,[(x+q*8,22+bob),(x+q*17,31+bob),(x+q*21,43+bob)],c[2],2)
        for j in range(5):gem(d,x-14+j*7,12+abs(2-j)*2+bob,a)
    elif id=="GateChampion":
        # Jagged ward-gate armor and obsidian great blade.
        for q in [-1,1]:
            xx=x+q*17
            poly(d,[(xx-8,26+bob),(xx-7,11+bob),(xx-1,17+bob),(xx+3,8+bob),(xx+8,26+bob),(xx+5,35+bob),(xx-4,35+bob)],INK)
            poly(d,[(xx-7,26+bob),(xx-6,13+bob),(xx-1,19+bob),(xx+3,10+bob),(xx+7,26+bob),(xx+4,34+bob),(xx-3,34+bob)],c[2])
            line(d,[(xx-5,26+bob),(xx+4,27+bob)],a[2],2)
        weapon_shape(d,"greatsword",x+21,46+bob,.12,-.95,a)
    elif id in ["dire_wolf","intro_wolf","ReedStalker","CragHound","RimeHound","EmberHound","MournHound","ObsidianHound"]:
        hx=x+f*14 if side else x;hy=y-(8 if side else 3)
        # Layered chest ruff, tails and species-specific markings.
        for q in [-1,1]:
            poly(d,[(hx+q*7,hy+4),(hx+q*11,hy+3),(hx+q*9,hy+10),(hx+q*4,hy+13),(hx+q*2,hy+8)],c[3] if id=="intro_wolf" else a[1],INK)
            if id=="dire_wolf":line(d,[(hx+q*2,hy-7),(hx+q*5,hy-4),(hx+q*7,hy-4)],"#d8e8fc",2)
            if id=="RimeHound":poly(u,[(x+q*5,y-8),(x+q*11,y-21),(x+q*16,y-7)],a[3],INK)
            if id=="EmberHound":poly(u,[(x+q*5,y-8),(x+q*13,y-20),(x+q*12,y-9),(x+q*18,y-14),(x+q*17,y-5)],a[2],INK)
            if id=="ObsidianHound":poly(u,[(x+q*9,y-8),(x+q*11,y-16),(x+q*15,y-7)],"#e2a285",INK)
        if id=="dire_wolf":gem(d,hx,hy+8,a)
        if id=="ReedStalker":line(d,[(x-8,y-6),(x-1,y-8),(x+6,y-6)],a[2],2)
    elif id=="spirit_fox":
        # Three luminous fox tails with firefly accents, narrow mask.
        for j in range(3):
            q=(-1,1,-1)[j];xx=x+q*(12+j*5);yy=y-4-j*5
            poly(u,[(x+q*5,y+3),(xx,yy-4),(xx+q*7,yy-1),(xx+q*7,yy+8),(xx,yy+12),(x+q*7,y+7)],INK)
            poly(u,[(x+q*6,y+3),(xx,yy-3),(xx+q*6,yy),(xx+q*6,yy+7),(xx,yy+11),(x+q*8,y+6)],c[2]);line(u,[(xx+q*5,yy+1),(xx+q*5,yy+7)],a[3],3)
        hx=x+f*14 if side else x;hy=y-(8 if side else 3);gem(d,hx,hy-5,a)
    elif id=="griffin":
        # Golden breast feathers and long fan tail, distinct hooked beak.
        hy=y-(8 if side else 3);hx=x+f*14 if side else x
        for q in [-1,1]:
            for j in range(3):poly(d,[(hx+q*(4+j*2),hy+6+j),(hx+q*(9+j*2),hy+7+j),(hx+q*(5+j*2),hy+12+j)],a[2],INK)
            poly(u,[(x+q*8,y+5),(x+q*19,y+11),(x+q*22,y+5),(x+q*23,y+13),(x+q*10,y+12)],c[2],INK)
        poly(d,[(hx-4,hy+1),(hx+4,hy+1),(hx+4,hy+6),(hx+1,hy+10),(hx-2,hy+7)],GOLD,INK);px(d,hx-2,hy+2,"#fff0a0")
    elif id=="dragon":
        # Copperleaf's green leaf-shaped tail fan, articulated scales and horns.
        for q in [-1,1]:
            poly(u,[(x+q*8,y-3),(x+q*21,y-10),(x+q*26,y-7),(x+q*20,y+4),(x+q*10,y+5)],a[1],INK)
            line(u,[(x+q*11,y),(x+q*24,y-7)],a[3],2)
        hx=x+f*14 if side else x;hy=y-(8 if side else 3)
        for q in [-1,1]:poly(d,[(hx+q*4,hy-8),(hx+q*13,hy-17),(hx+q*10,hy-7)],a[3],INK)
        for j in range(3):gem(d,x-6+j*6,y+2,a)
    elif id=="warhorse":
        hx=x+f*14 if side else x;hy=y-12
        # High mane, leather bridle, bright red barding.
        poly(d,[(hx-7,hy-9),(hx-5,hy-16),(hx,hy-11),(hx+4,hy-14),(hx+8,hy-6),(hx+3,hy-3)],c[0],INK)
        line(d,[(hx-6,hy-8),(hx-3,hy-11),(hx,hy-8)],c[2],2)
        line(d,[(hx-7,hy+3),(hx,hy+7),(hx+7,hy+3)],GOLD,2)
        if side:poly(d,[(x-9,y-6),(x+5,y-6),(x+8,y+3),(x-8,y+7)],a[2],INK);line(d,[(x-8,y+5),(x+6,y+2)],GOLD,2)
    elif id=="golem":
        for q in [-1,1]:
            xx=x+q*15
            poly(d,[(xx-7,31+bob),(xx+6,29+bob),(xx+8,37+bob),(xx+5,46+bob),(xx-6,47+bob),(xx-9,40+bob)],c[2],INK)
            line(d,[(xx-5,34+bob),(xx+4,32+bob),(xx+5,36+bob)],c[3],2);gem(d,xx,39+bob,a)
        for j in range(3):px(d,x-4+j*4,24+bob,a[3])
    # A handful of authored material nicks, scales and stitch highlights across all
    # surfaces. Clustered pixels rather than procedural noise.
    if kind=="construct" and id not in ("IronrootColossus","MemoryKeeper","GateChampion","ReliquaryKeeper","golem"):
        for q in [-1,1]:
            xx=x+q*9;yy=38+bob
            line(d,[(xx-2,yy),(xx+2,yy),(xx+2,yy+3)],c[3])
            px(d,xx-1,yy+1,c[1])
    under.alpha_composite(im)
    return under

def atlas(name,entries):
    rows=len(entries)*DIRS;im=Image.new("RGBA",(S*FRAMES,S*rows))
    for k,(_,fn) in enumerate(entries):
        for di in range(DIRS):
            for fr in range(FRAMES):im.paste(fn(di,fr),(fr*S,(k*DIRS+di)*S))
    im.save(OUT/(name+".png"),optimize=True)
    return {key:k for k,(key,_) in enumerate(entries)}
hero_styles=["cloth","leather","plate","robe","coat"]
hmap=atlas("humanoids",[(st+"_"+sex,lambda di,fr,st=st,sex=sex:hero(st,sex,di,fr)) for st in hero_styles for sex in ["male","female"]])
wmap=atlas("weapons",[(family,lambda di,fr,family=family:weapon(family,di,fr)) for family in ["sword","greatsword","dagger","spear","staff","wand","scythe","axe","hammer","mace","bow","claws"]])
omap=atlas("ornaments",[(kind,lambda di,fr,kind=kind:helmet(kind,di,fr)) for kind in ["hood","plate","aldren","vaelor","horns"]]+[("shield",shield),("accessory",accessory)])
# identity, silhouette, main and accent ramp, boss, bonded
CREATURES=[
("intro_wolf","wolf","#b4bec6","#779cbd",False,False),("dire_wolf","wolf","#7187af","#a1ddf1",False,True),("spirit_fox","fox","#b983e8","#83efe7",False,True),("warhorse","horse","#b87949","#ba4a44",False,True),("griffin","griffin","#d9aa61","#f6edd4",False,True),("dragon","dragon","#b57343","#87d9ae",False,True),("golem","construct","#969a7e","#58cfa0",False,True),("drake","drake","#c3894e","#f0c865",False,False),
("Goblin","goblin","#82b358","#c38a4f",False,False),("Mossling","plant","#836248","#7ab652",False,False),("VerdantWarden","plant","#74593c","#acd866",True,False),("Bristleback","boar","#925c46","#e7bc86",False,False),("MireLeech","leech","#4b7990","#b6c26c",False,False),("BogWisp","seed","#3da28a","#a3f6b5",False,False),("ReedStalker","wolf","#597a50","#c9ba69",False,False),("DrownedSentinel","construct","#527c7c","#84c9c2",False,False),("ReliquaryKeeper","construct","#537a8c","#e5c374",True,False),
("SandDrake","drake","#c59047","#ebcb83",False,False),("Scarab","scarab","#399d86","#e1c477",False,False),("GlassWisp","crystal","#429dcb","#b5ecf3",False,False),("GlassSovereign","dragon","#a9b5d9","#e8dba1",True,False),("CragHound","wolf","#8f8172","#d3b588",False,False),("ForgeSentinel","construct","#857b75","#e48246",False,False),("StormRoc","griffin","#588db0","#f0d594",False,False),("IronrootColossus","construct","#677270","#ecc06b",True,False),
("Thorncat","cat","#a2aa50","#505f42",False,False),("VenomIdol","construct","#818b4e","#bcf46c",False,False),("CanopyWisp","seed","#4d9c66","#c9ed87",False,False),("FangKeeper","dragon","#4d9561","#c6e698",True,False),("Frostling","crystal","#69b6d8","#deffff",False,False),("RimeHound","wolf","#94adce","#d9effb",False,False),("IceSentinel","construct","#7598bf","#b8f0ff",False,False),("FrostWarden","construct","#91c2dc","#ebfaff",True,False),
("StormHarpy","griffin","#6975bb","#d2d9fc",False,False),("TideCrawler","crab","#437eaa","#8dd7e5",False,False),("LightningWisp","bolt","#c3a940","#fff0a0",False,False),("StormWarden","griffin","#535d9d","#f8de67",True,False),("MemoryEcho","wraith","#7c83ad","#e7d7ba",False,False),("VaultSentinel","construct","#7678a8","#c6b1df",False,False),("GlyphWisp","bolt","#946ac0","#d7bcff",False,False),("MemoryKeeper","construct","#9586b9","#efe5bd",True,False),
("AshFiend","fiend","#b45150","#ffc07b",False,False),("EmberHound","wolf","#934646","#f49b4c",False,False),("SlagConstruct","construct","#6f5554","#f8833c",False,False),("AshboundGeneral","construct","#914854","#ffe1a1",True,False),("OathEcho","wraith","#8780a9","#f0d8c6",False,False),("MournHound","wolf","#6d638e","#cbbcf2",False,False),("VowSentinel","construct","#777589","#bcaddb",False,False),("OathboundSpecter","wraith","#645e94","#dfbbf9",True,False),
("GateRaider","fiend","#5d537f","#d1a8e1",False,False),("ObsidianHound","wolf","#4c495d","#f6ac96",False,False),("VoidWatcher","construct","#545068","#ef91c9",False,False),("GateChampion","construct","#69526d","#f4cf7d",True,False),("TetherGuard","crystal","#815d83","#f29d99",False,False),("GateEngine","construct","#786051","#f3ab6e",False,False),("AshHerald","wraith","#85544c","#f6ba7c",False,False),("SiegeSentinel","construct","#a4a6a6","#ddc572",False,False)]
cmap={}
for group in range((len(CREATURES)+7)//8):
    batch=CREATURES[group*8:group*8+8];name=f"creatures_{group}"
    sub=atlas(name,[(id,lambda di,fr,id=id,kind=kind,c=(main,accent),b=bonded,bo=boss:decorated(id,kind,c,di,fr,bo,b)) for id,kind,main,accent,boss,bonded in batch])
    for id,v in sub.items():cmap[id]=[name,v]
# Equipment-only icon atlas used by retro item preview.
icons=Image.new("RGBA",(S*len(wmap),S));d=None
for f,i in wmap.items():
    im=blank();d=ImageDraw.Draw(im);weapon_shape(d,f,28,42,.55,-.84,BLADE);icons.paste(im,(i*S,0))
icons.save(OUT/"weapon_icons.png",optimize=True)
(OUT/"index.json").write_text(json.dumps(dict(humanoids=hmap,weapons=wmap,ornaments=omap,creatures=cmap),indent=2)+"\n")
# Actual artwork proof, no mock 3D render.
names=["cloth_male","leather_female","plate_male","robe_female","coat_male"]
sheet=Image.new("RGB",(544,152+((len(CREATURES)+7)//8)*90),"#223450");d=ImageDraw.Draw(sheet)
def thumbnail(atlasfile,idx,di=0,fr=0):
    i=Image.open(OUT/(atlasfile+".png"));return i.crop((fr*S,(idx*4+di)*S,(fr+1)*S,(idx*4+di+1)*S))
def put(im,x,y,caption):
    sheet.paste(im,(x,y),im);d.text((x,y+66),caption[:12],fill="#efe7cb")
for j,st in enumerate(names):
    im=thumbnail("humanoids",hmap[st]);im.alpha_composite(thumbnail("weapons",j if j<3 else 4));put(im,16+j*104,14,st)
for j,f in enumerate(wmap):
    icon=icons.crop((j*S,0,(j+1)*S,S)); icon=icon.resize((32,32),Image.Resampling.NEAREST);sheet.paste(icon,(16+j*42,105),icon)
for j,(key,*_) in enumerate(CREATURES):
    atlasfile,idx=cmap[key];put(thumbnail(atlasfile,idx,1 if j%2 else 0),5+(j%8)*68,152+(j//8)*90,key)
sheet.resize((1088,sheet.height*2),Image.Resampling.NEAREST).save("/tmp/verdant-retro-actors-sheet.png")

# Original dialogue portrait reuses the actual character sprite, not unrelated illustration.
mira=hero("leather","female",0,0)
replacements=dict(zip(CLOTH,ramp("#6c956e")))
for x in range(S):
    for y in range(S):
        pixel=mira.getpixel((x,y))
        key="#%02x%02x%02x"%pixel[:3]
        if pixel[3] and key in replacements:mira.putpixel((x,y),tuple(replacements[key])+(255,))
mira.crop((15,9,49,51)).save(OUT/"portrait_mira.png")

# Inventory and merchant prop icons: original small isolated silhouettes.
GEAR_TYPES=["Shield","Helmet","Gauntlets","Boots","Pants","Accessory","Chest","potion","ether","elixir","treat","escape_rope","waystone","camp_kit"]
gicons=Image.new("RGBA",(S*len(GEAR_TYPES),S))
for i,kind in enumerate(GEAR_TYPES):
    im=blank();d=ImageDraw.Draw(im);x=32;y=32
    if kind=="Shield":
        poly(d,[(x-12,y-13),(x+12,y-13),(x+13,y),(x+9,y+10),(x,y+17),(x-9,y+10),(x-13,y)],INK)
        poly(d,[(x-10,y-11),(x+10,y-11),(x+11,y),(x+8,y+9),(x,y+15),(x-8,y+9),(x-11,y)],TRIM[2])
        poly(d,[(x-8,y-9),(x+8,y-9),(x+9,y),(x+6,y+7),(x,y+12),(x-6,y+7),(x-9,y)],BLADE[1]);line(d,[(x-7,y-8),(x-7,y),(x,y+11)],BLADE[2],2);gem(d,x,y,BLADE)
    elif kind=="Helmet":
        poly(d,[(x-12,y+12),(x-12,y-6),(x-5,y-14),(x+5,y-14),(x+12,y-6),(x+12,y+12),(x+5,y+15),(x+3,y+2),(x-3,y+2),(x-5,y+15)],INK)
        poly(d,[(x-11,y-5),(x-5,y-13),(x+5,y-13),(x+11,y-5),(x+10,y),(x-10,y)],BLADE[2]);line(d,[(x-9,y-6),(x-4,y-11),(x+4,y-11)],BLADE[3],2)
        box(d,(x-11,y+1,x-6,y+11),BLADE[1]);box(d,(x+6,y+1,x+11,y+11),BLADE[1]);line(d,[(x,y-13),(x,y+1)],GOLD,2)
    elif kind=="Gauntlets":
        for q in [-1,1]:
            xx=x+q*8
            poly(d,[(xx-6,y-13),(xx+6,y-13),(xx+5,y-1),(xx+8,y+4),(xx+4,y+13),(xx-6,y+13),(xx-8,y+3)],INK)
            poly(d,[(xx-5,y-12),(xx+5,y-12),(xx+4,y-1),(xx+7,y+4),(xx+3,y+12),(xx-5,y+12),(xx-7,y+3)],BLADE[1]);line(d,[(xx-5,y-10),(xx+5,y-10)],BLADE[3],2)
            for j in range(3):line(d,[(xx-5+j*4,y+3),(xx-4+j*4,y+9)],BLADE[2],2)
    elif kind=="Boots":
        for q in [-1,1]:
            xx=x+q*8
            poly(d,[(xx-6,y-13),(xx+6,y-13),(xx+5,y+3),(xx+q*10,y+9),(xx+q*10,y+13),(xx-7,y+13),(xx-7,y+5)],INK)
            poly(d,[(xx-5,y-12),(xx+5,y-12),(xx+4,y+3),(xx+q*9,y+9),(xx+q*9,y+12),(xx-6,y+12),(xx-6,y+5)],BLADE[1]);line(d,[(xx-4,y-10),(xx+4,y-10)],BLADE[3],2)
    elif kind=="Pants":
        poly(d,[(x-14,y-15),(x+14,y-15),(x+12,y+15),(x+2,y+15),(x,y+1),(x-2,y+15),(x-12,y+15)],INK)
        poly(d,[(x-13,y-14),(x+13,y-14),(x+11,y+14),(x+3,y+14),(x,y-1),(x-3,y+14),(x-11,y+14)],BLADE[1]);line(d,[(x-12,y-10),(x+12,y-10)],TRIM[2],3);line(d,[(x-9,y-7),(x-9,y+11)],BLADE[2],2)
    elif kind=="Chest":
        poly(d,[(x-10,y-15),(x+10,y-15),(x+18,y-4),(x+12,y+4),(x+9,y+1),(x+10,y+15),(x-10,y+15),(x-9,y+1),(x-12,y+4),(x-18,y-4)],INK)
        poly(d,[(x-9,y-14),(x+9,y-14),(x+17,y-4),(x+12,y+2),(x+8,y),(x+9,y+14),(x-9,y+14),(x-8,y),(x-12,y+2),(x-17,y-4)],BLADE[1])
        line(d,[(x-8,y-11),(x,y-4),(x+8,y-11)],TRIM[2],2);gem(d,x,y+1,BLADE)
    elif kind in ("potion","ether","elixir"):
        poly(d,[(x-5,y-15),(x+5,y-15),(x+5,y-5),(x+11,y),(x+13,y+9),(x+7,y+16),(x-7,y+16),(x-13,y+9),(x-11,y),(x-5,y-5)],INK)
        poly(d,[(x-4,y-14),(x+4,y-14),(x+4,y-4),(x+10,y+1),(x+12,y+9),(x+6,y+15),(x-6,y+15),(x-12,y+9),(x-10,y+1),(x-4,y-4)],BLADE[3])
        poly(d,[(x-11,y+5),(x-5,y+3),(x+6,y+5),(x+11,y+3),(x+11,y+9),(x+5,y+14),(x-6,y+14),(x-11,y+9)],BLADE[2]);box(d,(x-6,y-17,x+6,y-11),TRIM[1]);line(d,[(x-5,y-16),(x+5,y-16)],TRIM[3],2);line(d,[(x-9,y+1),(x-10,y+8)],"#fff4df",2)
    elif kind=="treat":
        ellipse(d,(x-13,y-9,x+13,y+10),INK);ellipse(d,(x-12,y-8,x+12,y+9),BLADE[2]);line(d,[(x-9,y-5),(x+8,y-5)],TRIM[3],2)
        for j in range(4):box(d,(x-8+j*5,y-2+(j%2)*5,x-7+j*5,y-1+(j%2)*5),BLADE[0])
    elif kind=="escape_rope":
        for j in range(4):ellipse(d,(x-14,y-13+j*5,x+14,y+1+j*5),BLADE[1],INK);ellipse(d,(x-9,y-10+j*5,x+9,y-2+j*5),BLADE[0]);line(d,[(x-10,y-10+j*5),(x+9,y-10+j*5)],BLADE[3])
        line(d,[(x+11,y+7),(x+15,y+12),(x+11,y+17)],BLADE[2],4)
    elif kind=="waystone":gem(d,x,y,BLADE);poly(d,[(x-12,y+12),(x-9,y-6),(x,y-17),(x+9,y-6),(x+12,y+12),(x,y+16)],INK);poly(d,[(x-11,y+11),(x-8,y-5),(x,y-16),(x+8,y-5),(x+11,y+11),(x,y+15)],BLADE[1]);gem(d,x,y,BLADE)
    elif kind=="camp_kit":
        poly(d,[(x-15,y-8),(x-10,y-12),(x+10,y-12),(x+15,y-8),(x+15,y+12),(x-15,y+12)],INK);box(d,(x-14,y-7,x+14,y+11),BLADE[1]);line(d,[(x-12,y-9),(x+12,y-9)],BLADE[3],3);box(d,(x-3,y-9,x+3,y+12),TRIM[1]);box(d,(x-4,y-1,x+4,y+4),TRIM[2])
    else:
        ellipse(d,(x-10,y-9,x+10,y+12),INK);ellipse(d,(x-8,y-7,x+8,y+10),TRIM[2]);ellipse(d,(x-4,y-3,x+4,y+6),(0,0,0,0));gem(d,x,y-10,BLADE)
    gicons.paste(im,(i*S,0))
gicons.save(OUT/"gear_icons.png",optimize=True)
index=json.loads((OUT/"index.json").read_text());index["items"]={k:i for i,k in enumerate(GEAR_TYPES)};(OUT/"index.json").write_text(json.dumps(index,indent=2)+"\n")
# Ground-contact pixel oval; transparent outer pixels and soft two-level dither.
shadow_im=Image.new("RGBA",(32,16));d=ImageDraw.Draw(shadow_im)
ellipse(d,(2,4,29,13),(24,24,43,68));ellipse(d,(5,6,26,11),(24,24,43,100))
shadow_im.save(OUT/"actor_shadow.png",optimize=True)
