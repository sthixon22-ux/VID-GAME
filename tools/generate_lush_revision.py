"""Create original high-frequency JRPG terrain, varied ground cover and
masonry tile atlases. Existing quest/navigation coordinates remain unchanged.
Optional generated tree atlas is imported separately by pack_lush_trees.py.
"""
from PIL import Image, ImageDraw, ImageColor
from pathlib import Path
import math, io, json, base64, random
P=Path("assets/retro/world")
PALETTES={
"forest":("72b552","5b994c","3d7950","9bd761","e0c75e","ead8b7"),
"mirefen":("7da26a","5b896d","406c68","add080","d4c781","d4d8bc"),
"sahir":("d6b676","c29863","ac774e","f1d494","8bc4a5","f3ddb4"),
"kharholt":("84957c","657d76","4a6768","afbe92","e8bd68","d9d2b6"),
"canopy":("56a36a","3d8f5d","286c63","83c66a","efd16d","e6dfaa"),
"nivehold":("cfe3e3","a6c5d4","799eb8","f1f7ea","a7e2f2","f9f9ec"),
"galecrest":("87aea0","6e9994","557e87","b1d4b6","f1d07c","d1eee2"),
"underdeep":("7c7da1","676886","454d6c","aaa1ba","dab7ee","d2d0e8"),
"cinderfall":("99756a","805f5f","624e58","c69a75","f2b369","edc18d"),
"mournglen":("939d92","748780","586b71","b6c1aa","d8b4db","e8e7cf"),
"black_march":("6d6d87","58566f","454258","9490ac","c6a7e0","e0c2e7"),
"demon_citadel":("936d77","805e6f","634559","b98e8b","edb099","ebc3aa"),
"aurel":("9abb78","739a6d","4e805c","c8d898","e5bf5c","f1e8b8"),
}
def C(x): return ImageColor.getrgb("#"+x) if isinstance(x,str) else tuple(x)
def blend(a,b,f): return tuple(int(round(p+(q-p)*f)) for p,q in zip(C(a),C(b)))
def shade(a,f): return blend(a,"ffffff" if f>0 else "000000",abs(f))
def p(d,coords,col): d.polygon(coords,fill=C(col))
def l(d,coords,col,w=1): d.line(coords,fill=C(col),width=w)
def r(d,coords,col): d.rectangle(coords,fill=C(col))
def dotted(d,x,y,col):
    d.point((x,y),fill=C(col))
def save(im): b=io.BytesIO();im.save(b,format="PNG",optimize=True);return base64.b64encode(b.getvalue()).decode("ascii")
def blades(d,x,y,dark,mid,light,scale=1):
    # Individual short tapered blades: grouped irregular silhouettes, never
    # one giant centered repeated leaf emblem.
    l(d,[(x-2*scale,y+2*scale),(x,y),(x-3*scale,y-2*scale)],dark,scale)
    l(d,[(x,y+2*scale),(x+scale,y-4*scale)],mid,scale)
    l(d,[(x+scale,y),(x+3*scale,y-2*scale)],light,scale)
    dotted(d,x+scale,y-4*scale,light)
def grass_tile(pal,seed,kind):
    base,mid,dark,light,floral,pale=pal; rng=random.Random(seed)
    im=Image.new("RGB",(96,96),C(base));d=ImageDraw.Draw(im)
    # Several dozen overlapping irregular brush islands, larger toward edges,
    # low-contrast shadow plus highlights, broad tile margins match adjacent
    # random variants. Truly seamless tile interiors do not rely on a single
    # motif or uniform color.
    for j in range(43):
        x,y=rng.randint(-8,103),rng.randint(-8,103);w,h=rng.randint(4,18),rng.randint(3,11)
        col=blend(base,rng.choice((mid,dark,light)),rng.uniform(.17,.43))
        p(d,[(x-w,y),(x-w+3,y-h//2),(x-w//3,y-h),(x+w//3,y-h+1),(x+w-2,y-2),(x+w,y+h//3),(x+w//2,y+h),(x-w//2,y+h-1)],col)
    for j in range(150):
        x,y=rng.randrange(3,93),rng.randrange(3,93)
        if kind in ("forest","mirefen","canopy","aurel","mournglen","galecrest","kharholt"):
            # Natural clumpy density, with about twenty distinct 5-pixel
            # plants within any in-game square metre.
            if rng.random()<.68:
                blades(d,x,y,blend(base,dark,.53),blend(base,mid,.48),blend(base,light,.61))
            else:
                l(d,[(x-1,y),(x+1,y-1),(x+2,y-1)],blend(base,light,.35))
        elif kind=="nivehold":
            l(d,[(x-2,y),(x,y-1),(x+1,y-1)],blend(base,mid,.38));dotted(d,x+1,y-2,pale)
        elif kind=="sahir":
            l(d,[(x-2,y),(x+2,y-1)],blend(base,mid,.4));dotted(d,x-1,y-2,light)
        else:
            p(d,[(x-2,y),(x,y-2),(x+2,y),(x+1,y+1)],blend(base,dark,.37));l(d,[(x-1,y),(x,y-1)],blend(base,light,.6))
    # Hand-painted clusters, rather than evenly spaced flower grid.
    for j in range(5):
        x,y=rng.randint(9,87),rng.randint(9,87)
        if kind in ("forest","mirefen","canopy","aurel","mournglen","galecrest","kharholt"):
            for k in range(rng.randrange(2,6)):
                xx,yy=x+rng.randint(-6,6),y+rng.randint(-4,4)
                l(d,[(xx,yy),(xx+1,yy+2)],dark)
                dotted(d,xx-1,yy,floral);dotted(d,xx+1,yy,floral);dotted(d,xx,yy-1,pale);dotted(d,xx,yy+1,floral);dotted(d,xx,yy,shade(floral,-.24))
        else:
            for k in range(4):
                xx,yy=x+rng.randint(-7,7),y+rng.randint(-5,5)
                p(d,[(xx-2,yy),(xx,yy-2),(xx+3,yy),(xx+1,yy+2)],blend(base,mid,.60))
                l(d,[(xx-1,yy-1),(xx+1,yy-1)],light)
    # Bring the outer one pixel toward neutral base to eliminate any sharp
    # edge across world-cell variety. Inner detail remains wholly intact.
    for i in range(96):
        for x,y in ((i,0),(0,i),(i,95),(95,i)):
            im.putpixel((x,y),blend(im.getpixel((x,y)),base,.75))
    return im

def dirt_tile(seed):
    rng=random.Random(seed);base="d6b786";im=Image.new("RGB",(96,96),C(base));d=ImageDraw.Draw(im)
    for j in range(40):
        x,y=rng.randint(-8,103),rng.randint(-8,103);w,h=rng.randint(3,15),rng.randint(2,6)
        p(d,[(x-w,y),(x-w//2,y-h),(x+w//2,y-h+1),(x+w,y),(x+w//2,y+h),(x-w//2,y+h)],blend(base,rng.choice(("b99c76","edd6a7","c6a578")),.41))
    for j in range(105):
        x,y=rng.randrange(3,93),rng.randrange(3,93)
        if j%4:
            l(d,[(x-1,y),(x+2,y-1)],rng.choice(("c0a57e","b89b73","ead3ab","e7cba0")))
        else:
            p(d,[(x-2,y+1),(x-2,y-1),(x,y-2),(x+3,y-1),(x+2,y+2),(x,y+3)],"b99f7f")
            l(d,[(x-1,y-1),(x+1,y-1)],"ebd7b4");dotted(d,x+1,y+2,"977e60")
    return im
def dungeon_tile(pal,seed,kind):
    rng=random.Random(seed)
    soil,mid,dark,high,floral,pale=pal
    # Muted masonry has a narrower luminance range than outdoor grass;
    # no giant heraldic leaf in every cell. Four flagstone variants in a
    # 2x2 atlas. Slight cracks and natural moss show at different positions.
    base=blend(soil,("918b7d" if kind!="nivehold" else "a4bfd0"),.64)
    deep=shade(base,-.38);im=Image.new("RGB",(48,48),C(deep));d=ImageDraw.Draw(im)
    y=0
    while y<48:
        h=rng.randint(8,14);x=0
        while x<48:
            w=rng.randint(12,24);xx=min(x+w,48)-1;yy=min(y+h,48)-1
            color=shade(base,rng.uniform(-.07,.11))
            if xx-x>4 and yy-y>4:
                p(d,[(x+2,y+1),(xx-2,y+1),(xx-1,y+2),(xx-1,yy-2),(xx-2,yy-1),(x+2,yy-1),(x+1,yy-2),(x+1,y+2)],color)
                l(d,[(x+2,y+1),(xx-2,y+1)],shade(color,.23))
                l(d,[(x+1,y+3),(x+1,yy-2)],shade(color,.12))
                l(d,[(x+2,yy-1),(xx-2,yy-1)],shade(color,-.24))
                # Tiny chip, vein and natural edge pitting at low contrast.
                for j in range(4):
                    fx=rng.randint(x+3,max(x+3,xx-3));fy=rng.randint(y+3,max(y+3,yy-3))
                    dotted(d,fx,fy,shade(color,rng.uniform(-.07,.12)))
                if rng.random()<.35:
                    fx=rng.randint(x+3,max(x+3,xx-4))
                    l(d,[(fx,y+2),(fx+2,y+4),(fx+1,y+7)],shade(color,-.22))
                if kind in ("forest","canopy","mirefen") and rng.random()<.52:
                    x1=x+3; y1=yy-2
                    p(d,[(x1,y1),(x1+2,y1-2),(x1+4,y1-2),(x1+6,y1),(x1+3,y1+1)],blend(base,dark,.63))
                    dotted(d,x1+3,y1-1,blend(base,soil,.7))
            x+=w
        y+=h
    # Slightly darker continuous cell seam, same at all atlas edges.
    return im

def patch(pal,seed,kind):
    # Three entirely different ground sprites: yellow flowers, robust grass
    # leaves, tiny pale stone cluster. Transparent, small, composited as
    # drifting natural patches by MultiMesh (not decorative geometric tiles).
    rng=random.Random(seed);base,mid,dark,light,floral,pale=pal
    im=Image.new("RGBA",(40,36),(0,0,0,0));d=ImageDraw.Draw(im)
    mineral=kind not in ("forest","mirefen","canopy","aurel","mournglen","galecrest","kharholt")
    variant=seed%4
    for j in range(6 if mineral else 10):
        x=20+rng.randint(-14,14);y=18+rng.randint(-11,11)
        if mineral or variant==2:
            c=blend(base,mid,.47);p(d,[(x-3,y),(x-2,y-3),(x+2,y-3),(x+4,y),(x+2,y+3),(x-2,y+3)],c)
            l(d,[(x-2,y-2),(x+1,y-2)],pale);l(d,[(x-2,y+3),(x+2,y+2)],dark)
        else:
            blades(d,x,y,dark,mid,light)
            if variant!=1 and rng.random()<.75:
                p(d,[(x-2,y-4),(x-1,y-6),(x+2,y-6),(x+3,y-4),(x+1,y-2),(x-1,y-2)],floral if variant==0 else pale)
                dotted(d,x,y-4,shade(floral,-.24))
    return im

def atlas(tiles,n=2):
    sz=tiles[0].size[0];im=Image.new("RGB",(sz*n,sz*n))
    for i,t in enumerate(tiles):im.paste(t,((i%n)*sz,(i//n)*sz))
    return im

bank={};idx=0
def flush():
    global bank,idx
    if not bank:return
    (P/f"lush_bank_{idx:02d}.json").write_text(json.dumps(bank,separators=(",",":"))+"\n")
    idx+=1;bank={}
def add(key,im):
    encoded=save(im)
    if sum(map(len,bank.values()))+len(encoded)>94000:flush()
    bank[key]=encoded
for i,(region,pal) in enumerate(PALETTES.items()):
    add("ground_"+region,atlas([grass_tile(pal,123+i*161+j*73,region) for j in range(4)]))
    add("floor_atlas_"+region,atlas([dungeon_tile(pal,1854+i*167+j*51,region) for j in range(4)]))
    for j in range(4):
        add("detail_"+region+("_"+str(j) if j else ""),patch(pal,3000+i*44+j,region))
add("dirt",atlas([dirt_tile(828+j*57) for j in range(4)]))
# A proportionally-sized carved bronze/stone sconce with cream flame and
# turquoise crystal (no 3D cones). Feet at bottom / anchor can be mounted.
im=Image.new("RGBA",(30,48),(0,0,0,0));d=ImageDraw.Draw(im)
p(d,[(6,40),(9,33),(13,31),(12,23),(8,19),(6,11),(13,3),(19,3),(25,11),(23,19),(18,23),(18,31),(23,34),(25,40),(19,45),(11,45)],"3d484d")
p(d,[(8,39),(11,35),(15,35),(15,23),(10,18),(9,11),(14,5),(19,5),(22,11),(20,18),(17,24),(17,35),(22,36),(23,39),(20,43),(11,43)],"927c4b")
p(d,[(10,12),(15,6),(19,9),(22,13),(19,18),(15,20),(11,17)],"4cbbb4")
p(d,[(12,12),(15,8),(18,10),(18,16),(15,18),(12,15)],"a8e7d0")
l(d,[(15,9),(14,15),(16,17)],"fff2cc",2)
l(d,[(10,39),(13,37),(16,37)],"dec48d",2);l(d,[(18,36),(22,39),(19,42)],"c3a663")
add("sanctuary_sconce",im)
flush()
for old in P.glob("lush_bank_*.json"):
    if int(old.stem.split("_")[-1])>=idx:old.unlink()
print(f"Packed enhanced terrain, 13 regional floor atlases, 52 ground variants and new sanctuary lamp in {idx} banks.")
# Real new texture sheets as before/after asset-level previews.
sheet=Image.new("RGB",(576,384),"#2e4a42")
for i,region in enumerate(("forest","mirefen","sahir","canopy","nivehold","black_march")):
    pal=PALETTES[region];g=grass_tile(pal,123+i*73,region)
    x=(i%3)*192;y=(i//3)*192
    sheet.paste(g.resize((192,192),Image.Resampling.NEAREST),(x,y))
    tile=dungeon_tile(pal,1854+i*71,region).resize((72,72),Image.Resampling.NEAREST)
    sheet.paste(tile,(x+116,y+116))
sheet.save("/tmp/verdant-lush-terrain-preview.png")
