"""Deterministic, original, nearest-neighbour 16/32-bit scenery artwork.
No sourced game imagery or models. Run from the project root (Pillow).
The small canvases deliberately use individual integer pixels as brush marks.
"""
from PIL import Image, ImageDraw, ImageColor
from pathlib import Path
from random import Random
from math import sin, cos, pi
ROOT = Path('assets/retro/world')
ROOT.mkdir(parents=True, exist_ok=True)

def rgb(c): return ImageColor.getrgb(c if c.startswith('#') else '#'+c) if isinstance(c,str) else tuple(c)
def shade(c, amount): return tuple(max(0,min(255,round(v + ((255-v)*amount if amount>0 else v*amount)))) for v in rgb(c))
def mix(a,b,p): return tuple(round(x*(1-p)+y*p) for x,y in zip(rgb(a),rgb(b)))
def canvas(w,h): return Image.new('RGBA',(w,h),(0,0,0,0))
def save(im,name): im.save(ROOT/(name+'.png'),optimize=True)
def poly(d,p,c,edge=None):
    d.polygon([(int(x),int(y)) for x,y in p],fill=rgb(c))
    if edge: d.line(p+[p[0]],fill=rgb(edge),width=1)
def rect(d,p,c): d.rectangle(p,fill=rgb(c))
def line(d,p,c,w=1): d.line(p,fill=rgb(c),width=w)
def oval(d,p,c): d.ellipse(p,fill=rgb(c))
def diamond(d,x,y,r,c,edge=None): poly(d,[(x,y-r),(x+r,y),(x,y+r),(x-r,y)],c,edge)

GRASS={
 'forest':'70b83d','mirefen':'76a254','sahir':'d9bb70','kharholt':'94a383','canopy':'4d9a53','nivehold':'c9dfe8',
 'galecrest':'79a5a2','underdeep':'72749a','cinderfall':'966b58','mournglen':'8b9390',
 'black_march':'66647e','demon_citadel':'895f70','aurel':'a4bc76'
}
THEMES={
 'forest':('eed1a0','6a422d','ba503e','7dbe62','tudor'),
 'mirefen':('d9bf82','5f4934','739044','7adce0','reed'),
 'sahir':('f6cd86','a25f38','db8f45','269f9c','dome'),
 'kharholt':('adb4a8','494954','835e62','ffb151','alpine'),
 'canopy':('dfbe75','614c31','3f9961','e1c14e','leaf'),
 'nivehold':('dce9df','506c91','3e75ae','a2e8ef','snow'),
 'galecrest':('e9d8b6','366177','3678a0','c9d474','harbor'),
 'underdeep':('a6acc2','504e75','57519a','c7a8ff','vault'),
 'cinderfall':('ac8370','514550','bb6845','ffbb61','forge'),
 'mournglen':('cbc1cc','68617b','9471a4','e3beda','memorial'),
 'black_march':('8d889e','413b56','6d587f','c3a8ed','ward'),
 'demon_citadel':('b78988','56374b','8f4359','f5af89','citadel'),
 'aurel':('f0ddac','8c6842','658fa7','f3ca52','royal')
}

# Region-specific grass/snow/sand/ash crystals: tile motifs are little painted clusters,
# not random per-pixel noise. Wrapped brush marks keep seams invisible.
for region,base in GRASS.items():
    im=Image.new('RGB',(96,96),rgb(base)); d=ImageDraw.Draw(im)
    rng=Random(1234 + list(GRASS).index(region)*67)
    mineral=region in ('sahir','nivehold','underdeep','cinderfall','black_march','demon_citadel')
    for k in range(18):
        x=rng.randrange(96);y=rng.randrange(96);w=rng.randint(6,19);h=rng.randint(3,12)
        c=shade(base,rng.choice([-.035,-.06,.035,.06]))
        for ox in (-96,0,96):
            for oy in (-96,0,96):
                poly(d,[(x+ox-w//2,y+oy),(x+ox-w//3,y+oy-h//2),(x+ox+w//4,y+oy-h//2),(x+ox+w//2,y+oy),(x+ox+w//3,y+oy+h//2),(x+ox-w//3,y+oy+h//2)],c)
    for k in range(44 if not mineral else 31):
        x=rng.randrange(3,92);y=rng.randrange(3,92)
        dark=shade(base,-.28 if not mineral else -.19);light=shade(base,.32)
        if mineral:
            if region=='sahir':line(d,[(x-2,y),(x+1,y-1),(x+3,y-1)],shade(base,-.14));line(d,[(x-1,y+1),(x+2,y+1)],light)
            elif region=='nivehold':
                line(d,[(x-2,y+1),(x,y+1),(x+2,y)],shade(base,-.10));d.point((x,y-1),fill=rgb('f5f7ef'))
            else:
                poly(d,[(x-2,y),(x,y-2),(x+2,y-1),(x+2,y+1),(x,y+2)],dark)
                line(d,[(x-1,y-1),(x,y-2),(x+1,y-1)],light)
                if k%9==0:d.point((x,y),fill=rgb(THEMES[region][3]))
        else:
            if k%3==0:
                line(d,[(x-2,y-1),(x,y+1),(x,y-3)],dark)
                line(d,[(x,y+1),(x+2,y-1)],dark)
                d.point((x,y-3),fill=light)
            else:
                line(d,[(x-1,y),(x+1,y-1),(x+2,y-1)],dark)
                line(d,[(x,y-2),(x+1,y-2)],light)
    save(im,'ground_'+region)
# Path, timber, cobble, plaster, fabric, metal and shingles, grayscale but with
# warm/cool detailing; runtime tints are selected per location.
rng=Random(83)
im=Image.new('RGB',(96,96),rgb('e9dab0')); d=ImageDraw.Draw(im)
for k in range(75):
    x=rng.randrange(3,92);y=rng.randrange(3,92)
    if k%4==0:
        poly(d,[(x-2,y),(x-1,y-2),(x+2,y-2),(x+3,y),(x+1,y+1)],'c8b284')
        d.line([(x-1,y-2),(x+1,y-2)],fill=rgb('fbedd0'))
    else:
        line(d,[(x-1,y),(x+1,y)],rng.choice(['d4bf91','f7e7c5','ddc797']))
save(im,'dirt')
# Stone uses two staggered sizes, inset corners and mortar.
im=Image.new('RGB',(64,64),rgb('7d7771'));d=ImageDraw.Draw(im)
for row in range(8):
    y=row*8
    for col in range(-1,6):
        x=col*14-(7 if row%2 else 0)
        c=rng.choice(['bfb9aa','cdc7b9','b4b3ab','d5c9b7','b6afa0'])
        poly(d,[(x+1,y+1),(x+12,y+1),(x+13,y+2),(x+13,y+5),(x+12,y+6),(x+1,y+6),(x,y+5),(x,y+2)],c)
        line(d,[(x+2,y+1),(x+12,y+1)],shade(c,.42));line(d,[(x+1,y+6),(x+12,y+6)],shade(c,-.28))
        if row%2==col%2:line(d,[(x+3,y+3),(x+6,y+3)],shade(c,-.10))
save(im,'stone')
# Orthogonal path paving with tidy chipped 10×10 cobbles.
im=Image.new('RGB',(64,64),rgb('807b72'));d=ImageDraw.Draw(im)
for row in range(8):
    for col in range(8):
        x=col*8;y=row*8;c=rng.choice(['bdb5a1','d7cbb4','d0c4ae','b9baaf','dde0cc'])
        poly(d,[(x+1,y),(x+6,y),(x+7,y+1),(x+7,y+6),(x+6,y+7),(x+1,y+7),(x,y+6),(x,y+1)],c)
        line(d,[(x+1,y),(x+5,y)],shade(c,.4));line(d,[(x+1,y+7),(x+6,y+7)],shade(c,-.25));d.point((x+5,y+4),fill=shade(c,-.11))
save(im,'paving')
im=Image.new('RGB',(64,64),rgb('8d785d'));d=ImageDraw.Draw(im)
for row in range(8):
    y=row*8;c=rng.choice(['bca988','dec7a0','c9b58e','c1a67f'])
    rect(d,(0,y+1,63,y+6),c);line(d,[(0,y+1),(63,y+1)],shade(c,.28));line(d,[(0,y+6),(63,y+6)],shade(c,-.22))
    x=(row*21+25)%64;line(d,[(x,y+1),(x,y+6)],shade(c,-.35))
    for k in range(3):
        x=rng.randrange(3,55);line(d,[(x,y+3+k%2),(x+rng.randrange(4,12),y+3+k%2)],shade(c,-.13))
save(im,'wood')
im=Image.new('RGB',(64,64),rgb('96877f'));d=ImageDraw.Draw(im)
for row in range(8):
    for col in range(-1,9):
        x=col*8-(4 if row%2 else 0);y=row*8;c=rng.choice(['c3b4a7','ab9c91','cdbcb0','b9a8a3'])
        poly(d,[(x+1,y),(x+6,y),(x+7,y+1),(x+7,y+5),(x+6,y+6),(x+1,y+6),(x,y+5),(x,y+1)],c)
        line(d,[(x+1,y),(x+6,y)],shade(c,.30));line(d,[(x+1,y+6),(x+6,y+6)],shade(c,-.30))
save(im,'tile')
im=Image.new('RGB',(64,64),rgb('f1e6ce'));d=ImageDraw.Draw(im)
for k in range(55):
    x=rng.randrange(64);y=rng.randrange(64);line(d,[(x,y),(x+1,y)],rng.choice(['e1d3b8','f8f0db','d9caad']))
save(im,'plaster')
im=Image.new('RGB',(64,64),rgb('c6bba9'));d=ImageDraw.Draw(im)
for y in range(64):
    for x in range(0,64,2):d.point((x+(y%2),y),fill=rgb('dacfbf'))
for y in range(4,64,16):
    for x in range(4,64,16):diamond(d,x,y,2,'ada18d')
save(im,'fabric')
im=Image.new('RGB',(64,64),rgb('adada9'));d=ImageDraw.Draw(im)
for y in range(0,64,16):
    rect(d,(0,y,63,y+14),'c2c5bf');line(d,[(0,y),(63,y)],'e8e7dd');line(d,[(0,y+14),(63,y+14)],'747a7a')
    for x in range(4,64,16):rect(d,(x,y+2,x+2,y+3),'737877');d.point((x+1,y+2),fill=rgb('f2eddb'))
save(im,'metal')

# Individually drawn regional dungeon emblems on a shared masonry structure.
for region,(wall,trim,roof,accent,model) in THEMES.items():
    im=Image.new('RGB',(48,48),rgb(shade(wall,-.63)));d=ImageDraw.Draw(im)
    base=shade(wall,-.24);c=shade(accent,-.20)
    rect(d,(2,2,45,45),base);rect(d,(3,3,44,4),shade(base,.26));rect(d,(3,43,44,44),shade(base,-.25))
    line(d,[(3,5),(3,43)],shade(base,.17));line(d,[(44,5),(44,43)],shade(base,-.25))
    rect(d,(7,7,40,40),shade(base,-.09))
    d.rectangle((9,9,38,38),outline=rgb(shade(base,.13)),width=1)
    d.rectangle((10,10,37,37),outline=rgb(shade(base,-.20)),width=1)
    idx=list(THEMES).index(region)
    for x,y in [(8,8),(39,8),(8,39),(39,39)]:diamond(d,x,y,2,c)
    if model in ('tudor','leaf','reed'):
        for q in range(4):
            a=q*pi/2; x=24+round(cos(a)*8);y=24+round(sin(a)*8)
            poly(d,[(24,24),(x+3,y-3),(x+5,y),(x,y+5),(x-3,y+3)],shade(c,.02),shade(base,-.35))
        diamond(d,24,24,5,c)
    elif model in ('vault','ward','dome','memorial'):
        diamond(d,24,24,13,shade(base,-.12),c);diamond(d,24,24,8,shade(base,.07),c);diamond(d,24,24,3,accent)
    elif model in ('forge','alpine'):
        d.rectangle((17,17,31,31),outline=rgb(c),width=2);line(d,[(17,24),(31,24)],c,2);line(d,[(24,17),(24,31)],c,2);diamond(d,24,24,3,accent)
    elif model=='snow':
        for q in range(6):
            a=q*pi/3;line(d,[(24,24),(24+round(cos(a)*12),24+round(sin(a)*12))],c,2)
        diamond(d,24,24,3,accent)
    else:
        d.ellipse((14,14,33,33),outline=rgb(c),width=2)
        for q in range(8):
            a=q*pi/4;diamond(d,24+round(cos(a)*12),24+round(sin(a)*12),2,c)
        diamond(d,24,24,5,accent)
    save(im,'dungeon_'+region)

def window(d,x,y,trim,accent,style,seed=0):
    # Small blue leaded glass with contrasting shutters, shutters never hide the pane.
    rect(d,(x-8,y-1,x+8,y+16),shade(trim,-.35))
    rect(d,(x-7,y,x+7,y+15),trim)
    rect(d,(x-5,y+1,x+5,y+13),'318fb3')
    poly(d,[(x-5,y+1),(x+5,y+1),(x+5,y+4),(x-1,y+10),(x-5,y+10)],'84d8e8')
    line(d,[(x,y+1),(x,y+13)],'e7cd91');line(d,[(x-5,y+7),(x+5,y+7)],'e7cd91')
    if style in ('tudor','reed','alpine','harbor','snow','leaf'):
        for s in [-1,1]:
            x1=x+s*10;rect(d,(x1-2,y,x1+2,y+14),shade(accent,-.14));line(d,[(x1-2,y),(x1+1,y)],shade(accent,.40))
            for k in range(3):line(d,[(x1-1,y+3+k*4),(x1+1,y+3+k*4)],shade(accent,-.27))
        rect(d,(x-8,y+13,x+8,y+16),shade(trim,-.15))
        line(d,[(x-8,y+13),(x+8,y+13)],shade(trim,.25))
        for k in range(6):
            xx=x-6+k*2;rect(d,(xx,y+10-rng.randint(0,2),xx+1,y+13),'4b9a4b')
            color=['f2d95c','e76872','ffbed1','f5da7f','e9edf1','da7568'][(k+seed)%6]
            rect(d,(xx-1,y+9,xx+1,y+10),color)
    else:
        line(d,[(x-5,y-1),(x,y-4),(x+5,y-1)],shade(accent,.30),2)

def icon(d,serv,x,y,gold):
    dark=shade(gold,-.48);bright=shade(gold,.5)
    if serv=='weapons':
        line(d,[(x-4,y+4),(x+5,y-5)],'e9f4f8',3);line(d,[(x-4,y+1),(x-1,y+4)],gold,2);line(d,[(x-5,y+5),(x-3,y+3)],dark,2)
    elif serv=='armor':
        poly(d,[(x-5,y-4),(x,y-6),(x+5,y-4),(x+5,y+1),(x,y+6),(x-5,y+1)],gold,dark)
        line(d,[(x,y-4),(x,y+4)],bright)
    elif serv=='items':
        rect(d,(x-2,y-5,x+2,y-2),bright);poly(d,[(x-2,y-2),(x-5,y+1),(x-5,y+4),(x-3,y+6),(x+3,y+6),(x+5,y+4),(x+5,y+1),(x+2,y-2)],'55cbb9',dark)
        rect(d,(x-3,y+1,x-2,y+3),'c1f5da')
    elif serv=='inn':
        # Bed sign.
        line(d,[(x-5,y-4),(x-5,y+5)],gold,2);line(d,[(x+5,y),(x+5,y+5)],gold,2)
        rect(d,(x-4,y,x+4,y+3),'ead9b2');rect(d,(x-3,y-2,x,y),'fff2cd')
    else:diamond(d,x,y,5,gold,dark)

def house(region,service,variant=0):
    wall,trim,roof,accent,style=THEMES[region]
    if region=='forest':
        roof=['bb4a3b','446fa9','48865c','a56a44','745b9f','c48d3e'][variant%6]
        accent=['489558','63a25c','94be4c','48965a','82bf84','4c9467'][variant%6]
    elif service=='inn': roof=shade(roof,.12)
    elif service=='armor':roof=shade(roof,-.13)
    edge=shade(trim,-.45);im=canvas(112,112);d=ImageDraw.Draw(im)
    # Stepped stone base and a shallow projecting front step.
    poly(d,[(11,77),(100,77),(103,100),(97,104),(15,104),(8,100)],shade(trim,-.20),edge)
    rect(d,(13,88,98,100),shade(wall,-.25))
    for y in (89,95):
        for x in range(13-(5 if y==95 else 0),100,11):
            rect(d,(max(x,13),y,min(x+9,98),y+4),shade(wall,-.14 if (x+y)%3 else -.25))
            line(d,[(max(x,13),y),(min(x+8,98),y)],shade(wall,.12))
    # Wall sits under broad roof, open dark door and windows read at game scale.
    rect(d,(13,59,98,91),edge);rect(d,(15,61,96,90),wall)
    if style in ('tudor','reed','alpine','harbor','snow','leaf'):
        for x in [15,39,70,94]:rect(d,(x,62,x+2,90),trim)
        line(d,[(15,89),(38,89)],shade(trim,-.15),2);line(d,[(73,89),(95,89)],shade(trim,-.15),2)
        line(d,[(15,65),(37,89)],shade(trim,.1),2);line(d,[(95,65),(74,89)],shade(trim,.1),2)
    else:
        for y in (63,70,77,84):
            line(d,[(15,y),(95,y)],shade(wall,-.20))
            for x in range(15+(7 if y%2 else 0),96,14):line(d,[(x,y),(x,y+5)],shade(wall,-.12))
    door=shade(trim,-.48)
    if style in ('dome','vault','royal','citadel','ward','memorial'):
        poly(d,[(43,92),(43,73),(47,67),(56,64),(65,67),(69,73),(69,92)],trim,edge)
        poly(d,[(47,92),(47,74),(50,70),(56,67),(62,70),(65,74),(65,92)],door)
    else:
        rect(d,(43,68,69,92),trim);line(d,[(43,68),(69,68)],shade(trim,.38),2);rect(d,(47,72,65,92),door)
        for xx in (48,55,62):line(d,[(xx,74),(xx,91)],shade(trim,-.18))
        line(d,[(64,74),(64,90)],shade(trim,.12))
    rect(d,(62,83,64,85),'edc271')
    poly(d,[(41,92),(71,92),(76,103),(36,103)],shade(wall,-.20),edge)
    for yy in (94,99):line(d,[(40,yy),(72,yy)],shade(wall,.27),2)
    window(d,28,71,trim,accent,style,variant);window(d,84,71,trim,accent,style,variant+2)
    # Roof front slope drawn at actual top-down angle. The clipped tile rows are
    # handmade, individually shaded, with clear ridge and overhang.
    if style in ('dome',):
        pts=[(7,62),(10,45),(16,34),(28,23),(41,17),(56,14),(72,17),(85,24),(96,35),(102,47),(105,62)]
        poly(d,pts,shade(roof,-.18),edge)
        for yy in range(23,61,6):
            half=int(49*(1-((yy-61)/49)**2)**.5)
            xx=56-half
            line(d,[(xx+3,yy),(112-xx-3,yy)],shade(roof,.22),2)
            line(d,[(xx+5,yy+2),(112-xx-5,yy+2)],shade(roof,-.25))
        for q in [-1,1]:
            line(d,[(56+q*8,20),(56+q*21,30),(56+q*29,46),(56+q*32,60)],shade(roof,.29),2)
        line(d,[(56,15),(56,61)],shade(roof,.40),2);diamond(d,56,13,5,accent,edge)
    elif style=='leaf':
        poly(d,[(3,63),(15,47),(28,30),(56,12),(84,30),(98,47),(109,63),(95,68),(17,68)],roof,edge)
        for sy in (25,35,45,55):
            width=int((sy-12)*1.05)
            line(d,[(56,sy-4),(56-width,sy+8)],shade(roof,.34),2)
            line(d,[(56,sy-4),(56+width,sy+8)],shade(roof,-.25),2)
        line(d,[(56,15),(56,64)],accent,2)
        for x in range(13,100,10):diamond(d,x,63,3,shade(roof,.24))
    else:
        if style in ('ward','citadel','vault','memorial'):
            p=[(7,63),(16,40),(30,23),(56,12),(82,23),(96,40),(105,63)]
        else:
            p=[(7,63),(17,20),(93,20),(105,63)]
        mask=Image.new('L',im.size,0);md=ImageDraw.Draw(mask);md.polygon(p,fill=255)
        tiles=canvas(*im.size);td=ImageDraw.Draw(tiles)
        rect(td,(0,0,111,111),shade(roof,-.32))
        rr=Random(999+variant+len(service))
        for row in range(7):
            yy=20+row*7
            for col in range(-1,12):
                xx=col*11-(5 if row%2 else 0)
                c=shade(roof,rr.choice([-.03,.03,.09,.13,.17]))
                poly(td,[(xx+1,yy),(xx+9,yy),(xx+10,yy+1),(xx+10,yy+5),(xx+9,yy+6),(xx+1,yy+6),(xx,yy+5),(xx,yy+1)],c)
                line(td,[(xx+2,yy),(xx+9,yy)],shade(c,.30));line(td,[(xx+1,yy+6),(xx+9,yy+6)],shade(c,-.21))
        im.paste(tiles,(0,0),mask);d=ImageDraw.Draw(im);d.line(p+[p[0]],fill=rgb(edge),width=2)
        line(d,[(18,20),(92,20)] if style not in ('ward','citadel','vault','memorial') else [(30,23),(56,12),(82,23)],shade(roof,.38),2)
        if style=='snow':
            poly(d,[(18,20),(93,20),(96,38),(88,38),(84,32),(75,39),(65,35),(55,42),(42,33),(30,38),(22,33),(14,39)],'e2f1f0')
            line(d,[(21,21),(90,21)],'ffffff',2)
        if style in ('tudor','alpine','snow','harbor','forge'):
            poly(d,[(76,13),(88,13),(89,35),(76,35)],trim,edge)
            for yy in (20,27,33):line(d,[(77,yy),(88,yy)],shade(trim,-.3))
            rect(d,(73,10,91,15),shade(wall,-.2));rect(d,(76,9,88,11),edge)
        if style in ('royal','alpine','tudor','harbor'):
            # Animated-JRPG style projecting gable, with a circular colored emblem.
            poly(d,[(39,63),(56,43),(73,63)],shade(wall,.19),edge)
            line(d,[(39,63),(56,43),(73,63)],trim,2)
            oval(d,(52,51,60,59),accent);diamond(d,56,55,3,shade(accent,.45))
    rect(d,(6,62,106,67),shade(trim,-.25));line(d,[(7,62),(105,62)],shade(roof,.33),2)
    if style in ('harbor','mirefen','dome') and service in ('items','inn'):
        poly(d,[(40,67),(72,67),(77,75),(35,75)],accent,edge)
        for x in range(39,73,8):poly(d,[(x,68),(x+3,68),(x+4,74),(x,74)],'f6e9cc')
    if service:
        poly(d,[(76,62),(94,62),(95,73),(85,77),(75,73)],shade(trim,-.22),'6f4a31')
        line(d,[(77,63),(93,63)],'f2d27c');icon(d,service,85,69,'f2cc66')
    return im
for region in THEMES:
    for idx,service in enumerate(('','weapons','armor','items','inn')):
        for variant in range(6) if region=='forest' else range(1):
            save(house(region,service,variant),'house_'+region+'_'+(service or 'home')+'_'+str(variant))

def tree(species,variant):
    rng=Random(2000+variant+sum(ord(c) for c in species));im=canvas(88,104);d=ImageDraw.Draw(im)
    bark='956744';dark='543b2d';high='c2955f'
    poly(d,[(39,72),(48,71),(52,95),(63,99),(62,101),(47,99),(44,103),(39,99),(26,102),(27,98),(36,94)],bark,dark)
    line(d,[(41,75),(40,92),(34,98)],high,2);line(d,[(49,78),(48,92),(54,97)],dark,2)
    line(d,[(42,72),(30,48),(16,39)],dark,6);line(d,[(45,70),(58,51),(69,45)],dark,5)
    colors={
      'oak':('164c37','256e38','419543','6ab84c','a3d866'),
      'willow':('245647','3e7e58','55a467','7dba79','b6d486'),
      'pine':('183f3f','28574e','357763','52987a','91ba95'),
      'canopy':('1d5446','206f55','3a9e61','69c772','b1de78')
    }[species]
    if species=='pine':
        for i in range(5):
            yy=9+i*15;w=10+i*6
            p=[(44,yy-7),(44+w,yy+19),(44+w-4,yy+22),(44,yy+18),(44-w+4,yy+22),(44-w,yy+19)]
            poly(d,p,colors[1],colors[0]);poly(d,p[:2]+[(44,yy+14),(44-w,yy+19),(44,yy-7)],colors[2])
            line(d,[(44-w+5,yy+16),(44,yy-4)],colors[3],2)
            if i%2==0:line(d,[(44-w+7,yy+19),(44-w+13,yy+18)],colors[4])
        return im
    # Eight distinct, overlapping lobes with hand-placed pixel leaf clusters,
    # deep shadows around lower canopy and warm top-left highlights.
    lobes=[(15,52,13),(29,63,19),(57,64,21),(73,49,13),(60,23,19),(32,19,18),(44,38,26),(17,32,13)]
    if species=='willow':lobes=[(22,49,15),(35,60,18),(58,59,18),(73,44,13),(59,21,19),(33,20,18),(44,36,24),(16,32,12)]
    for i,(x,y,r) in enumerate(lobes):
        y+=rng.randrange(-2,3);x+=rng.randrange(-2,3)
        points=[(x-r,y),(x-r+3,y-r//2),(x-r//2,y-r+2),(x+2,y-r),(x+r//2,y-r+3),(x+r-2,y-r//2),(x+r,y+3),(x+r-3,y+r//2),(x+r//2,y+r-2),(x,y+r),(x-r//2,y+r-3),(x-r+2,y+r//2)]
        poly(d,points,colors[1],colors[0])
        rr=r-3
        poly(d,[(x-rr,y-2),(x-rr+4,y-rr//2),(x-rr//2,y-rr),(x+1,y-rr-1),(x+rr//2,y-rr+2),(x+rr-3,y-rr//2),(x+rr,y),(x+rr//2,y+rr//2),(x,y+rr//2+1),(x-rr//2,y+rr//2)],colors[2])
        poly(d,[(x-rr+3,y-6),(x-rr//2,y-rr+2),(x,y-rr),(x+rr//2,y-rr+3),(x+rr//3,y-rr//2),(x-rr//2,y-rr//3)],colors[3])
        for j in range(15):
            a=rng.randrange(-rr+3,rr-2);b=rng.randrange(-rr+3,rr-2)
            if a*a+b*b>rr*rr*.68:continue
            c=rng.choice(colors[1:4] if b>0 else colors[2:])
            xx=x+a;yy=y+b
            line(d,[(xx-1,yy+1),(xx,yy),(xx+2,yy)],c)
            if j%5==0:d.point((xx+1,yy-1),fill=rgb(colors[4]))
    if species=='willow':
        for x in (14,21,67,73,27,63):
            y=rng.randint(37,48);end=rng.randint(70,84)
            line(d,[(x,y),(x-1,y+10),(x+1,end)],colors[1],3)
            for yy in range(y,end,4):line(d,[(x-2,yy-1),(x+1,yy)],colors[3])
    return im
for typ in ('oak','willow','pine','canopy'):
    for n in range(4):save(tree(typ,n),'tree_'+typ+'_'+str(n))

def rock(kind,variant):
    pal={
      'limestone':('898d7b','b3b79c','d7d4b4'),'wetland':('647c6d','89a589','b5c8a9'),'sandstone':('af7549','d7a66b','f3cb8c'),
      'basalt':('5c636c','85929a','acb4b7'),'rootstone':('5a7a56','83a65e','bdd584'),'glacier':('5186ac','80b9d3','d2edf1'),
      'seacliff':('617e89','94b5bc','c7d5cc'),'archive':('5b597d','8b88ad','c3bdea'),'volcanic':('604a50','93695b','df9768'),
      'marble':('777387','a9a4b4','d5d0d4'),'obsidian':('44415d','70678e','a395ca'),'porphyry':('75475b','ae717a','d6a097')
    }[kind];rng=Random(variant+510);im=canvas(68,70);d=ImageDraw.Draw(im)
    dark=shade(pal[0],-.30);a,b,c=pal
    points=[(7,61),(2,49),(10,31),(21,17),(35,8+rng.randrange(5)),(51,15),(60,32),(66,48),(58,62),(43,68),(20,66)]
    poly(d,points,a,dark)
    poly(d,[(4,48),(11,32),(22,18),(35,10),(40,24),(27,38),(12,50)],b,dark)
    poly(d,[(35,10),(51,16),(60,33),(44,30),(40,24)],c,dark)
    poly(d,[(27,38),(40,24),(44,30),(51,49),(43,64),(23,61)],b,dark)
    poly(d,[(12,50),(27,38),(23,61),(16,63),(7,57)],shade(a,.07),dark)
    line(d,[(13,33),(23,21),(34,13)],c,2);line(d,[(28,42),(40,30),(45,37)],shade(c,.10),2)
    if kind in ('sandstone','porphyry','marble'):
        line(d,[(7,45),(15,42),(27,44),(39,38),(51,38),(59,41)],shade(c,-.12),2)
        line(d,[(11,51),(23,52),(36,47),(45,51),(62,48)],shade(a,-.14),2)
    elif kind in ('glacier','obsidian','archive','volcanic'):
        cc={'glacier':'c9f4fb','obsidian':'d1a3ef','archive':'e4cfff','volcanic':'ffb86a'}[kind]
        for j in range(3):
            x=19+18*j;y=31+((j+variant)%2)*9
            poly(d,[(x-3,y+10),(x-5,y),(x,y-8),(x+5,y),(x+3,y+10)],shade(cc,-.25),dark)
            line(d,[(x,y-7),(x-2,y+7)],cc,2)
    else:
        for j in range(8):
            x=rng.randrange(16,52);y=rng.randrange(32,62)
            line(d,[(x-2,y),(x,y-1),(x+2,y)],shade(b,-.14))
    return im
for typ in ('limestone','wetland','sandstone','basalt','rootstone','glacier','seacliff','archive','volcanic','marble','obsidian','porphyry'):
    for n in range(3):save(rock(typ,n),'rock_'+typ+'_'+str(n))

# Ground decorations drawn like tiles, not polygonal triangles.
for region,base in GRASS.items():
    im=canvas(24,24);d=ImageDraw.Draw(im);a=shade(base,-.30);b=shade(base,.3)
    if region in ('nivehold','sahir','underdeep','cinderfall','black_march','demon_citadel'):
        col=THEMES[region][3]
        for (x,y,w,h) in ((7,16,4,5),(14,14,5,7),(19,18,3,3)):
            poly(d,[(x-w,y),(x-1,y-h),(x+w,y-1),(x+w-1,y+2)],shade(col,-.22),a)
            line(d,[(x-1,y-h),(x+1,y-2)],shade(col,.30))
    else:
        for x,y in ((5,16),(10,20),(13,15),(18,18)):
            line(d,[(x-2,y-1),(x,y+2),(x+1,y-4)],a,2);line(d,[(x,y+1),(x+2,y-1)],b)
            line(d,[(x,y-3),(x,y-5)],shade(base,.4))
        for j,(x,y) in enumerate(((6,8),(11,12),(19,9))):
            c=['e6dc6e','f192b0','fbf1dc'][j];line(d,[(x,y+2),(x,y+6)],a)
            poly(d,[(x-2,y),(x-1,y-2),(x+1,y-2),(x+2,y),(x+1,y+2),(x-1,y+2)],c);d.point((x,y),fill=rgb('c58a49'))
    save(im,'detail_'+region)

# Circular mosaics are ground sprites: sunburst, compass, leaf, etc., on a
# truly traversable plaza. Same art language as the wall tiles and signs.
for region,(wall,trim,roof,accent,style) in THEMES.items():
    im=canvas(112,112);d=ImageDraw.Draw(im)
    oval(d,(1,1,110,110),shade(trim,-.15));oval(d,(3,3,108,108),shade(wall,.1));oval(d,(8,8,103,103),shade(trim,-.1));oval(d,(10,10,101,101),roof)
    oval(d,(14,14,97,97),shade(roof,-.17));oval(d,(30,30,81,81),shade(wall,-.08))
    for j in range(12):
        a=j*2*pi/12
        poly(d,[(56+int(cos(a)*47),56+int(sin(a)*47)),(56+int(cos(a+.13)*34),56+int(sin(a+.13)*34)),(56+int(cos(a)*24),56+int(sin(a)*24)),(56+int(cos(a-.13)*34),56+int(sin(a-.13)*34))],accent)
    oval(d,(32,32,79,79),shade(trim,-.12));oval(d,(35,35,76,76),wall);diamond(d,56,56,19,accent,trim);diamond(d,56,56,11,roof,trim)
    for j in range(12):
        a=j*2*pi/12;diamond(d,56+round(cos(a)*52),56+round(sin(a)*52),1,shade(wall,.32))
    save(im,'plaza_'+region)

# Focal monuments. Strong silhouettes with inset bevels and colorful small-scale ornaments.
for region,(wall,trim,roof,accent,style) in THEMES.items():
    im=canvas(100,110);d=ImageDraw.Draw(im);edge=shade(trim,-.40);stone=shade(wall,-.2)
    poly(d,[(12,88),(25,79),(75,79),(88,88),(86,99),(75,106),(25,106),(14,99)],trim,edge)
    poly(d,[(16,88),(28,82),(72,82),(84,88),(73,95),(27,95)],wall,edge)
    line(d,[(17,88),(28,82),(72,82)],shade(wall,.4),2);line(d,[(26,100),(74,100)],shade(wall,-.1),2)
    if region in ('forest','sahir','mirefen','aurel'):
        # Fountain basin, luminous blue water and central heraldic stone.
        oval(d,(18,76,81,97),stone);oval(d,(23,79,76,94),'3293ba');oval(d,(26,80,73,91),'65d2de')
        line(d,[(29,85),(40,85),(45,83)],'d8fcf0');line(d,[(53,88),(67,88)],'bbf4ef')
        poly(d,[(36,72),(64,72),(69,83),(31,83)],wall,edge)
        rect(d,(40,43,60,77),stone);rect(d,(43,44,48,75),shade(wall,.35));rect(d,(56,44,60,75),shade(wall,-.27))
        poly(d,[(33,43),(67,43),(65,49),(35,49)],wall,edge)
        if region=='sahir':
            oval(d,(29,30,71,46),accent);oval(d,(33,33,67,42),shade(accent,.45))
            line(d,[(39,42),(35,59),(32,76)],'92ebef',2);line(d,[(61,42),(66,59),(69,76)],'b0f3ee',2)
            diamond(d,50,24,8,'edc965',edge)
        else:
            # Original star-bearing winged waykeeper; no reused game character.
            poly(d,[(49,15),(39,21),(39,34),(29,24),(22,33),(30,49),(40,48),(38,69),(63,69),(60,48),(70,48),(78,33),(70,24),(60,34),(60,21)],shade(wall,.12),edge)
            poly(d,[(48,33),(40,51),(36,68),(65,68),(60,49),(52,33)],roof,edge)
            line(d,[(47,39),(44,65)],shade(roof,.5),4);line(d,[(52,38),(56,65)],shade(roof,.2),3)
            oval(d,(44,18,56,31),'f3deae');line(d,[(45,19),(55,19)],'fff4d2',2)
            diamond(d,50,12,9,'e7b947','88552d');diamond(d,50,12,5,'fff0a8');line(d,[(50,2),(50,21)],'fff0a8')
            for s in [-1,1]:
                line(d,[(50+s*14,41),(50+s*19,52),(50+s*23,76)],'9de4f0',2)
    elif region=='canopy':
        t=tree('canopy',0).resize((74,88),Image.Resampling.NEAREST);im.alpha_composite(t,(13,2));d=ImageDraw.Draw(im)
        for x,y in ((27,82),(36,88),(58,86),(72,81)):diamond(d,x,y,4,accent,trim)
    elif region in ('nivehold','underdeep'):
        for x,y,r in [(24,49,12),(73,51,13),(50,19,18)]:
            poly(d,[(x-r,y+22),(x-r,y+3),(x,y-r),(x+r,y+3),(x+r,y+22),(x,y+28)],shade(accent,-.24),edge)
            poly(d,[(x,y-r),(x,y+26),(x-r,y+20),(x-r,y+4)],shade(accent,.28))
            line(d,[(x-3,y-r+5),(x-9,y+4),(x-9,y+15)],shade(accent,.60),2)
    elif region in ('kharholt','cinderfall'):
        poly(d,[(22,81),(27,41),(39,29),(42,11),(60,11),(62,30),(73,41),(78,81)],stone,edge)
        for y in range(36,81,9):
            line(d,[(28,y),(73,y)],shade(trim,.10));line(d,[(29,y+2),(72,y+2)],shade(wall,.05))
        poly(d,[(32,82),(32,60),(38,53),(61,53),(69,60),(69,82)],edge)
        for x,y,h in [(39,80,12),(48,80,23),(57,80,16)]:
            poly(d,[(x-5,y),(x-4,y-h//2),(x,y-h),(x+3,y-h//3),(x+5,y)],'dd593b')
            poly(d,[(x-2,y),(x,y-h//2),(x+2,y)],'ffd66d')
        rect(d,(39,10,63,15),wall);line(d,[(40,10),(61,10)],shade(wall,.4),2)
    elif region=='galecrest':
        poly(d,[(29,86),(37,32),(64,32),(71,86)],wall,edge);line(d,[(38,34),(32,84)],shade(wall,.35),3)
        for y in (43,57,71):line(d,[(36,y),(65,y)],trim,4)
        rect(d,(30,19,71,34),trim);rect(d,(34,21,67,31),'ffc968')
        for x in (39,49,59):line(d,[(x,21),(x,31)],edge,2)
        poly(d,[(25,20),(50,4),(76,20)],roof,edge);line(d,[(27,20),(50,5),(73,20)],shade(roof,.35),2)
    else:
        for s in [-1,1]:
            x=50+s*22
            rect(d,(x-8,28,x+8,84),stone);rect(d,(x-8,27,x-5,84),shade(wall,.25));rect(d,(x+5,27,x+8,84),edge)
            for y in range(36,83,8):line(d,[(x-5,y),(x+4,y)],shade(trim,.15))
            diamond(d,x,47,5,accent,trim)
        poly(d,[(20,30),(34,14),(50,6),(67,14),(80,30),(65,36),(50,20),(35,36)],wall,edge)
        diamond(d,50,15,8,accent,trim);diamond(d,50,15,4,shade(accent,.4))
        if region=='mournglen':
            for x in (40,50,60):diamond(d,x,72-(x==50)*12,6,accent,trim)
    save(im,'monument_'+region)

# Campfire, lantern and market booth: distinctive functional props.
im=canvas(40,48);d=ImageDraw.Draw(im)
oval(d,(3,27,36,43),'4e5149');oval(d,(6,29,33,41),'72796c')
for k in range(8):
    a=k*pi/4;x=20+round(cos(a)*15);y=35+round(sin(a)*6)
    poly(d,[(x-4,y),(x-2,y-3),(x+3,y-3),(x+4,y),(x+2,y+3),(x-3,y+2)],'b9b5a1','696b60')
line(d,[(10,35),(29,29)],'5d3d2b',4);line(d,[(11,29),(29,36)],'916037',4)
poly(d,[(11,32),(9,23),(14,17),(14,8),(20,16),(26,4),(28,16),(33,23),(31,33),(25,38),(17,38)],'de5535','8a3b31')
poly(d,[(15,32),(15,24),(20,17),(23,23),(27,14),(30,27),(26,35),(19,36)],'f8ad3d')
poly(d,[(20,33),(18,28),(23,22),(27,29),(24,35)],'fff0a2')
save(im,'campfire')
im=canvas(24,62);d=ImageDraw.Draw(im)
rect(d,(9,24,14,58),'6c513f');line(d,[(10,27),(10,55)],'ba9362');rect(d,(6,56,17,60),'665944')
poly(d,[(3,16),(12,7),(21,16),(18,21),(6,21)],'ae9051','514532');rect(d,(5,19,19,33),'423e37');rect(d,(7,20,17,31),'f5d57c');rect(d,(9,21,11,29),'fff4c7')
line(d,[(12,19),(12,33)],'78623f');line(d,[(5,32),(19,32)],'7a6342',2);save(im,'lantern')
for k,color in enumerate(('438bad','b54e58','5e9c70')):
    im=canvas(92,82);d=ImageDraw.Draw(im)
    for x in (13,76):rect(d,(x,22,x+4,78),'725039');line(d,[(x+1,23),(x+1,76)],'ba9164')
    rect(d,(9,54,82,76),'956840');line(d,[(10,54),(81,54)],'dbb783',2)
    for x in range(11,82,9):line(d,[(x,59),(x,76)],'69452f')
    for x,c in ((18,'b29368'),(32,'df675e'),(46,'a1d162'),(60,'e9c869'),(73,'51a4c2')):
        rect(d,(x-5,41,x+5,53),'765438');oval(d,(x-5,38,x+5,48),c);line(d,[(x-3,40),(x+1,39)],shade(c,.38))
    poly(d,[(11,7),(81,7),(91,37),(1,37)],color,'474442');line(d,[(12,8),(80,8)],shade(color,.45),2)
    for x in range(12,83,12):poly(d,[(x,8),(x+5,8),(x+9,37),(x+2,37)],'f1e6cc')
    rect(d,(1,36,91,43),shade(color,-.28));line(d,[(2,37),(90,37)],shade(color,.20))
    save(im,'market_'+str(k))
print('Wrote',len(list(ROOT.glob('*.png'))),'original PNG tiles and sprites.')

# More small functional props with carefully outlined, distinct silhouettes.
im=canvas(32,24);d=ImageDraw.Draw(im)
poly(d,[(2,10),(7,5),(24,5),(29,10),(30,21),(2,21)],'71462c','50362b')
poly(d,[(2,10),(7,5),(24,5),(29,10),(27,13),(4,13)],'bb8852','4c3227')
poly(d,[(4,15),(28,15),(28,21),(4,21)],'9b6538')
for x in (5,24):
    rect(d,(x,8,x+3,21),'d6a950');line(d,[(x,8),(x,20)],'f8df94');line(d,[(x+3,9),(x+3,21)],'9e7437')
for x in (11,18):line(d,[(x,15),(x,20)],'754b31')
line(d,[(4,13),(28,13)],'f1c46f',2);rect(d,(13,13,19,18),'d89b47');rect(d,(15,14,17,17),'735032');d.point((16,14),fill=rgb('ffdf9c'));save(im,'chest')
im=canvas(30,30);d=ImageDraw.Draw(im)
poly(d,[(2,6),(20,2),(28,8),(28,25),(22,29),(2,25)],'ac8453','573f2a')
poly(d,[(2,6),(20,2),(28,8),(10,12)],'d4b57d','6c5034')
poly(d,[(3,8),(11,11),(11,27),(3,24)],'9b7448','694d33')
poly(d,[(12,12),(27,9),(27,24),(12,28)],'ba9058','694d33')
for i in range(3):line(d,[(14,15+i*4),(25,12+i*4)],'8b663f')
line(d,[(13,13),(25,24)],'ebc98f',2);line(d,[(25,11),(13,25)],'9b7247',2);save(im,'crate')
for kind,color in [('blue','6bc9d9'),('green','a4d99a'),('red','ed8166'),('gold','f1d372'),('violet','bf96ef')]:
    im=canvas(36,46);d=ImageDraw.Draw(im)
    for x,y,r in [(9,24,6),(26,22,5),(18,10,9)]:
        poly(d,[(x-r,y+17),(x-r,y),(x,y-r),(x+r,y),(x+r,y+17),(x,y+21)],shade(color,-.2),'435364')
        poly(d,[(x,y-r),(x,y+19),(x-r+1,y+15),(x-r+1,y)],shade(color,.24))
        line(d,[(x-1,y-r+3),(x-r+3,y),(x-r+3,y+12)],shade(color,.55),2)
    save(im,'crystal_'+kind)
im=canvas(24,32);d=ImageDraw.Draw(im)
for x,y,ss in [(7,15,-1),(16,15,1),(12,8,0)]:
    line(d,[(12,29),(x,y+3),(x,y)],'31784e',2)
    poly(d,[(x,y+7),(x+ss*5-2,y+4),(x+ss*5,y+1),(x+1,y+3)],'72ba62','285a47')
    poly(d,[(x-4,y),(x-3,y-3),(x,y-4),(x+3,y-3),(x+4,y),(x+2,y+2),(x-2,y+2)],'c98be5','6d508b')
    rect(d,(x-1,y-1,x+1,y),'fae8a0')
save(im,'moonleaf')
im=canvas(30,46);d=ImageDraw.Draw(im)
poly(d,[(3,37),(7,33),(22,33),(27,37),(25,44),(4,44)],'777e77','444f4b')
poly(d,[(7,36),(7,12),(10,7),(21,7),(24,12),(23,36)],'8f9b93','465550')
rect(d,(9,14,11,33),'bcc5ab')
for y in (17,23,29):line(d,[(13,y),(15,y-2),(17,y),(20,y)],'416d6d',2)
diamond(d,15,8,7,'72dbdf','3f6770');diamond(d,15,8,4,'cff8e9')
save(im,'survey')
# Alpha-tested shadow pixels are tinted by the underlying tile palette.
im=canvas(64,32);d=ImageDraw.Draw(im)
oval(d,(2,2,61,29),'6b7355');oval(d,(5,4,58,27),'4e5f45')
# Sparse stepped dither softens only the outermost pixels; no alpha-blended halo.
for y in range(im.height):
    for x in range(im.width):
        r,g,b,a=im.getpixel((x,y))
        if a and ((x+y)%2==0 or (r,g,b)==rgb('6b7355')):im.putpixel((x,y),(31,47,40,72 if (r,g,b)==rgb('6b7355') else 108))
        elif a:im.putpixel((x,y),(31,47,40,132))
save(im,'shadow')
# Lush bed with a range of readable clusters for town margins and gardens.
for n in range(3):
    im=canvas(48,32);d=ImageDraw.Draw(im);rng=Random(438+n)
    for k in range(10):
        x=rng.randrange(4,44);y=rng.randrange(5,25)
        line(d,[(x-3,y+1),(x-1,y+3),(x,y-4)],'398344',2);line(d,[(x,y+3),(x+3,y-1)],'63a848',2)
        if k%2==0:poly(d,[(x-2,y-3),(x-1,y-5),(x+2,y-5),(x+3,y-3),(x+2,y-1),(x-1,y-1)],['f9d969','ef8c9f','fff4d8'][n])
        else:poly(d,[(x-2,y),(x-1,y-2),(x+1,y-2),(x+2,y),(x+1,y+2),(x-1,y+2)],['fff1cb','a6c8f3','f2a8bc'][n])
        d.point((x,y-2 if k%2==0 else y),fill=rgb('b67f3d'))
    save(im,'flowerbed_'+str(n))
im=canvas(28,36);d=ImageDraw.Draw(im)
for idx,(x,h) in enumerate(((5,23),(11,29),(17,20),(22,25))):
    line(d,[(14,33),(x+1,34-h//2),(x,34-h)],'477568',2)
    line(d,[(x-1,34-h),(x-1,37-h)],'dcebd0',2)
    line(d,[(x,34-h-3),(x,34-h-1)],'f0f1d7',2)
    poly(d,[(x+1,34-h//2),(x+5,29-h//2),(x+3,36-h//2)],'9ebfa2','537957')
save(im,'silverreed')
# Chestnut and gold dungeon plinth/puzzle seal, centered glowing rune.
im=canvas(48,52);d=ImageDraw.Draw(im)
poly(d,[(5,38),(12,31),(36,31),(43,38),(42,47),(6,47)],'686d64','424941')
poly(d,[(6,38),(12,32),(36,32),(42,38),(35,43),(13,43)],'a5b39a','4e6457')
poly(d,[(14,33),(14,12),(24,3),(34,12),(34,33)],'7c988a','405b53')
poly(d,[(18,30),(18,13),(24,7),(30,13),(30,30)],'4f887f','3c625d')
diamond(d,24,21,8,'c5ebbc','355a4b');diamond(d,24,21,4,'f0f6b8')
save(im,'rootseal')
print('Props included:',len(list(ROOT.glob('*.png'))))

# Source is kept as this small brush program. Pack individual PNG byte streams
# into portable textual banks (Godot decodes only the textures actually shown),
# avoiding hundreds of imported resource files. --loose retains PNGs for painting.
import base64,json,sys
bank={};index=0
def flush():
    global bank,index
    if not bank:return
    (ROOT/f'bank_{index:02d}.json').write_text(json.dumps(bank,separators=(',',':')),encoding='utf-8')
    bank={};index+=1
for p in sorted(ROOT.glob('*.png')):
    encoded=base64.b64encode(p.read_bytes()).decode('ascii')
    if sum(len(v) for v in bank.values())+len(encoded)>92000:flush()
    bank[p.stem]=encoded
flush()
for old in ROOT.glob('bank_*.json'):
    if int(old.stem.split('_')[-1])>=index:old.unlink()
if '--loose' not in sys.argv:
    for p in ROOT.glob('*.png'):p.unlink()
print(f'Packed {index} banks of original assets.')
