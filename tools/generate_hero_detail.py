"""Original directional customizable chibi heads and named equipment details.
The source artwork is an original generated cutout, recolored via explicit
hair and skin masks so the player's chosen skin/hair remain fully editable.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import json, math, hashlib
ROOT=Path("assets/retro/actors")
SRC=Path("assets/retro/living_sources")
INDEX=json.loads((ROOT/"index.json").read_text())
EQUIP=json.loads(Path("data/equipment.json").read_text())
H=96;S=64;FRAMES=8; INK="#212537"
HAIR=["24126f","35208a","4b33ab","6553c8","8270df","aaa0f1"]
SKIN=["96522b","b47443","d99965","efb980","ffd29d","ffe5bc"]
def blank(n=S):return Image.new("RGBA",(n,n))
def rgb(s):return tuple(int(s[i:i+2],16) for i in (0,2,4))
def ramp(s):
    r=rgb(s.lstrip("#"))
    return [tuple(max(0,min(255,int(c*m+a))) for c in r) for m,a in ((.28,8),(.55,7),(.8,0),(1.,0),(.74,74),(.48,138))]
def poly(d,p,c,o=INK):d.polygon(p,fill=c,outline=o)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def diamond(d,x,y,r,c):
    poly(d,[(x,y-r),(x+r,y),(x,y+r),(x-r,y)],c[2]);line(d,[(x-r+1,y),(x,y-r+1),(x+r-1,y)],c[4])
def head_atlas():
    source=Image.open(SRC/"heads.png").convert("RGBA")
    atlas=Image.new("RGBA",(H*FRAMES,H*8))
    for sex in range(2):
        for di in range(4):
            raw=source.crop((di*H,sex*H,(di+1)*H,(sex+1)*H));raw=raw.crop(raw.getbbox())
            # 96px logical canvas: roughly 38px head preserves 2.5-head chibi
            # proportions while actual source pixel clusters remain visible.
            factor=min(38/raw.width,39/raw.height);w=max(1,round(raw.width*factor));h=max(1,round(raw.height*factor))
            im=raw.resize((w,h),Image.Resampling.LANCZOS)
            pixels=im.load()
            for y in range(im.height):
                for x in range(im.width):
                    r,g,b,a=pixels[x,y]
                    if a<128:pixels[x,y]=(0,0,0,0);continue
                    # Deliberate key colors in authored palette separate blue
                    # hair and warm skin while retaining eyes and outlines.
                    if b>r*1.20 and b>g*1.06 and max(r,g,b)>38:
                        level=min(5,max(0,int((b+g+r*.50)/105)))
                        pixels[x,y]=(*rgb(HAIR[level]),255)
                    elif r>g*1.09 and r>b*1.13 and r>120 and g>r*.53:
                        level=min(5,max(0,int((r+g+b)/130)-1))
                        pixels[x,y]=(*rgb(SKIN[level]),255)
                    else:pixels[x,y]=(round(r/8)*8 if r<252 else 255,round(g/8)*8 if g<252 else 255,round(b/8)*8 if b<252 else 255,255)
            for pose in range(FRAMES):
                if pose==6:continue # original fallen humanoid remains horizontal
                fr=0 if pose==7 else pose;f=1 if di==1 else -1 if di==3 else 0
                hx=32+(0,0,0,-1,2,-2)[fr]*f+2*f
                bob=(0,-1,0,1,-2,1)[fr]
                cx=round(hx*1.5);bottom=round((35.0+bob)*1.5)
                atlas.paste(im,(pose*H+cx-w//2,(sex*4+di)*H+bottom-h))
    atlas.save(ROOT/"detailed_heads.png",optimize=True)
    INDEX["detailed_heads"]={"male":0,"female":1}
def weapon_art(name,entry,di,fr,icon=False):
    im=blank();d=ImageDraw.Draw(im)
    if fr in (6,7) and not icon:return im
    fam=entry.get("weapon_type","");rarity=entry.get("rarity","Common")
    rank={"Common":0,"Rare":1,"Regional":1,"Crafted":2,"Masterwork":3}.get(rarity,0)
    theme=entry.get("theme","")
    # Region and forge material styles give weapon lines visible progression
    # even when the original data intentionally shares a stat-palette.
    region=next((p for p in ("Reed","Marsh","Ferryman","Willow","Sahir","Kharholt") if name.startswith(p)),"")
    theme_color={"sun":"e9b65c","nature":"77a975","bone":"d6c097","storm":"84d1f4","fire":"e47b46","moon":"b7b6e8","shadow":"a186d3","rune":"92a6da","star":"d1acf3","steel":"86a4b9","tiger":"d9aa62"}.get(theme,{"Reed":"6ba9b1","Marsh":"689590","Ferryman":"8db3af","Willow":"78a769","Sahir":"d4af69","Kharholt":"9f9eab"}.get(region,entry.get("color","c7d4db")))
    c=ramp(theme_color);gold=ramp("bb8f50");wood=ramp("986747")
    if icon:
        x=25;y=45;dx=.72;dy=-.69
    else:
        f=1 if di==1 else -1 if di==3 else 0;side=di in (1,3);sgn=1 if di!=3 else -1
        x=32+(0,0,0,-1,2,-2)[fr]*f-(f if side else 0)
        bob=(0,-1,0,1,-2,1)[fr];x+=sgn*(9 if side else 12);y=44+bob
        if fr==3:y-=5;x+=f*4
        if fr==4:y-=4;x+=f*4 if side else 5
        if fam in ("staff","spear","scythe","greatsword","axe","hammer","mace"):dx,dy=(0,-1) if fr!=4 else (sgn*.59,-.57)
        else:dx,dy=(sgn*.68,-.40) if fr==4 else (sgn*.45,-.9)
        if fam=="bow":dx,dy=(0,-1);x-=(sgn*(18 if side else 24))
        if fam=="claws":dx,dy=(sgn,0)
    signature=int(hashlib.sha256(name.encode()).hexdigest()[:4],16)
    def P(u,v):return (x+round(dx*u-dy*v),y+round(dy*u+dx*v))
    def shape(ps,k,ol=INK):poly(d,[P(*p) for p in ps],k,ol)
    def mark(ps,k,w=1):line(d,[P(*p) for p in ps],k,w)
    def shaft(n):
        mark([(-5,0),(n,0)],INK,4 if rank<2 else 5);mark([(-4,0),(n-1,0)],wood[3],2)
        mark([(-4,-1),(n-2,-1)],gold[2])
        for q in range(-3,n-2,4):mark([(q,0),(q+1,1)],wood[1])
        if rank>0:mark([(-5,0),(-3,0)],gold[4],2)
    if fam in ("sword","greatsword","dagger"):
        n={"sword":17,"greatsword":23,"dagger":11}[fam]+rank
        w={"sword":2,"greatsword":3,"dagger":2}[fam]+(1 if rank>1 else 0)
        shaft(3)
        # Different pointed, curved, wave-edged and bone-serrated blade forms.
        if theme in ("bone","tiger") or "Drake" in name:
            contour=[(1,-w),(n//3,-w-1),(n//3+2,-w),(n//2,-w-1),(n//2+2,-w),(n-5,-w),(n,0),(n-5,w),(n//2,w+1),(1,w)]
        elif "Saber" in name or theme in ("moon","nature"):
            contour=[(1,-w),(n-5,-w),(n,-2),(n-3,2),(n-8,w+1),(1,w)]
        elif theme in ("fire","storm"):
            contour=[(1,-w),(n//2,-w-1),(n//2+3,-w),(n-4,-w-1),(n,-1),(n-3,w),(n//2,w+1),(1,w)]
        else:contour=[(1,-w),(n-5,-w),(n,0),(n-5,w),(1,w)]
        shape(contour,c[3]);mark([(3,-w+1),(n-5,-w+1),(n-1,0)],c[5]);mark([(3,w-1),(n-6,w-1)],c[1])
        if rank:mark([(4,0),(n-5,0)],c[4])
        for j in range(rank):
            q=5+j*4;mark([(q,-1),(q+1,1),(q+2,-1)],gold[4] if theme in ("sun","bone") else c[5])
        g=3+rank
        mark([(1,-w-g),(1,w+g)],INK,3);mark([(1,-w-g+1),(1,w+g-1)],gold[3],2)
        if rank>1:
            shape([(-2,-w-g),(1,-w-g-2),(3,-w-g),(1,-w+1)],c[4]);shape([(-2,w+g),(1,w+g+2),(3,w+g),(1,w-1)],c[4])
    elif fam in ("spear","staff","wand","scythe","axe","hammer","mace"):
        n={"spear":23,"staff":20,"wand":12,"scythe":19,"axe":15,"hammer":15,"mace":14}[fam]+rank
        shaft(n)
        if fam=="spear":
            shape([(n-6,-3-rank),(n+4,0),(n-6,3+rank),(n-3,0)],c[3]);mark([(n-4,0),(n+2,0)],c[5])
            if rank>1:shape([(n-8,-3),(n-4,-5),(n-3,0),(n-8,5),(n-6,0)],gold[3])
        elif fam in ("staff","wand"):
            if theme=="nature":shape([(n-3,0),(n+1,-6),(n+6,-4),(n+3,0),(n+6,4),(n+1,6)],c[3])
            elif theme in ("sun","star"):shape([(n,0),(n-2,-5),(n+1,-3),(n+3,-7),(n+4,-3),(n+8,0),(n+4,3),(n+3,7),(n+1,3),(n-2,5)],gold[4])
            elif theme in ("moon","shadow"):shape([(n-2,0),(n+1,-6),(n+6,-4),(n+5,1),(n+2,5),(n+4,0),(n+1,-3)],c[4])
            else:shape([(n-5,-2),(n+1,-4),(n+5,0),(n+1,4),(n-5,2)],c[3])
            shape([(n,-2),(n+3,0),(n,2),(n-2,0)],c[5]);mark([(n-5,-3),(n-5,3)],gold[4],2)
        elif fam=="scythe":
            reach=12+rank*2;shape([(n-2,0),(n+4,-4),(n+5,-reach),(n+1,-reach-4),(n+3,-reach+4),(n-1,-6),(n-4,-1)],c[3])
            mark([(n+4,-5),(n+4,-reach),(n+1,-reach-3)],c[5])
            if rank>1:mark([(n-4,-1),(n-2,-6),(n+4,-8)],gold[4],2)
        elif fam=="axe":
            shape([(n-5,-2),(n+2,-6-rank),(n+5,-4),(n+5,6+rank),(n+1,8+rank),(n-5,3)],c[3]);mark([(n+3,-4),(n+3,6+rank)],c[5])
            if rank>1:shape([(n-4,-2),(n-7,-7),(n-9,-6),(n-9,3),(n-5,6)],c[2])
        else:
            z=4+rank;shape([(n-4,-z),(n+2,-z),(n+5,-2),(n+5,2),(n+2,z),(n-4,z)],c[2]);shape([(n-3,-z+1),(n+2,-z+1),(n+3,-2),(n-3,1)],c[4],None);mark([(n-3,-z+1),(n+2,-z+1)],c[5])
            if fam=="mace" or rank>1:
                for u,v in [(n-3,-z-1),(n+2,-z-1),(n-3,z+1),(n+2,z+1),(n+6,0)]:shape([(u-1,v-1),(u+2,v),(u-1,v+1)],c[4])
    elif fam=="bow":
        k=9+rank;ps=[(-k,0),(-k+2,-4),(-k+5,-7),(k-5,-7),(k-2,-4),(k,0)]
        mark(ps,INK,4);mark(ps,c[3],2);mark([(-k,0),(k,0)],"#f1e0bd")
        mark([(-4,-7),(4,-7)],gold[4],2)
        if rank>1:
            shape([(-k+2,-4),(-k-2,-5),(-k,1),(-k+4,0)],c[4]);shape([(k-2,-4),(k+2,-5),(k,1),(k-4,0)],c[4])
    elif fam=="claws":
        for v in [-3,0,3]:shape([(-3,v),(3,v-1),(8+rank*2,v-3),(4,v+1),(-3,v+1)],c[3]);mark([(2,v-1),(7+rank,v-2)],c[5])
    return im
def weapon_atlases():
    keys=[k for k,v in EQUIP.items() if v.get("slot")=="Weapon"]
    named={};icons=Image.new("RGBA",(S*10,S*math.ceil(len(keys)/10)));icon_map={}
    for gi in range(0,len(keys),10):
        group=keys[gi:gi+10];asset="named_weapon_"+str(gi//10)
        atlas=Image.new("RGBA",(S*FRAMES,S*4*len(group)))
        for row,name in enumerate(group):
            entry=EQUIP[name];named[name]=[asset,row]
            for di in range(4):
                for pose in range(FRAMES):atlas.paste(weapon_art(name,entry,di,pose),(pose*S,(row*4+di)*S))
            i=gi+row;icons.paste(weapon_art(name,entry,0,0,True),(i%10*S,i//10*S));icon_map[name]=i
        atlas.save(ROOT/(asset+".png"),optimize=True)
    icons.save(ROOT/"named_weapon_icons.png",optimize=True)
    INDEX["named_weapons"]=named;INDEX["named_weapon_icons"]=icon_map
def wearable_art(name,entry,di,fr):
    im=blank();d=ImageDraw.Draw(im)
    if fr in (6,7):return im
    slot=entry["slot"];style=entry.get("style","");c=ramp(entry["color"]);a=ramp("d9b66d")
    f=1 if di==1 else -1 if di==3 else 0;side=di in (1,3)
    x=32+(0,0,0,-1,2,-2)[fr]*f-f;y=(0,-1,0,1,-2,1)[fr]
    bw=7 if side else 10
    if slot=="Shield":
        sx=x-(-1 if di==3 else 1)*(9 if side else 12);sy=43+y
        if style=="round":
            d.ellipse((sx-7,sy-7,sx+7,sy+7),fill=c[2],outline=INK);d.ellipse((sx-6,sy-6,sx+6,sy+6),outline=a[3],width=2);line(d,[(sx-3,sy-5),(sx-3,sy+5)],c[4]);diamond(d,sx,sy,3,c)
        else:
            ext=10 if "Oathforged" in name else 8
            poly(d,[(sx-7,sy-6),(sx,sy-ext),(sx+7,sy-6),(sx+7,sy+3),(sx,sy+ext+3),(sx-7,sy+3)],a[3]);poly(d,[(sx-5,sy-5),(sx,sy-ext+2),(sx+5,sy-5),(sx+5,sy+2),(sx,sy+ext+1),(sx-5,sy+2)],c[3])
            if style=="leaf":line(d,[(sx,sy-6),(sx,sy+7)],a[4],2);line(d,[(sx-4,sy-2),(sx,sy+1),(sx+4,sy-2)],a[4])
            else:diamond(d,sx,sy,3 if ext==8 else 5,a)
    elif slot=="Gauntlets":
        for q in [-1,1]:
            hx=x+q*(bw+2);hy=44+y
            if fr in (3,4) and q==1:hx+=f*4;hy-=5 if fr==3 else 4
            if fr==4 and q==1 and not side:hx+=5;hy-=6
            poly(d,[(hx-3,hy-6),(hx+3,hy-6),(hx+3,hy+3),(hx-3,hy+3)],c[2])
            line(d,[(hx-2,hy-5),(hx+2,hy-5)],c[4],2)
            if style=="plate":
                for j in range(2):line(d,[(hx-2,hy-2+j*2),(hx+2,hy-2+j*2)],c[4])
            else:d.point((hx-2,hy+1),fill=a[4]);d.point((hx+2,hy+1),fill=a[4])
    elif slot in ("Pants","Boots"):
        stride=3 if fr==1 else -3 if fr==2 else 0
        for q,step in [(-1,stride),(1,-stride)]:
            lx=x+q*(3 if side else 5);ly=50+(step if side else step//2);lx+=f*step//2
            if slot=="Pants":
                poly(d,[(lx-3,46+y),(lx+3,46+y),(lx+3,ly+2),(lx-3,ly+2)],c[2])
                line(d,[(lx-2,47+y),(lx-2,ly+1)],c[4]);d.point((lx+1,ly),fill=a[3])
            else:
                poly(d,[(lx-4,ly-1),(lx+3,ly-1),(lx+4+f,ly+6),(lx-4,ly+6)],c[2])
                line(d,[(lx-3,ly),(lx+2,ly)],c[4],2)
                for j in range(1,4):d.point((lx-2+j,ly+3),fill=a[3] if style=="plate" else c[4])
    elif slot=="Accessory" and not (di==2):
        sy=39+y;signature=int(hashlib.sha256(name.encode()).hexdigest()[:4],16)
        line(d,[(x-4,sy-3),(x,sy+2),(x+4,sy-3)],a[3])
        if style=="leaf" or signature%4==1:poly(d,[(x,sy+1),(x+3,sy+2),(x+2,sy+5),(x-2,sy+7),(x-2,sy+3)],c[3])
        elif signature%4==2:d.ellipse((x-2,sy+2,x+2,sy+6),fill=c[3],outline=INK);d.point((x-1,sy+3),fill=c[5])
        elif signature%4==3:box= [x-2,sy+2,x+2,sy+6];d.rectangle(box,fill=c[3],outline=INK);d.point((x,sy+3),fill=c[5])
        else:diamond(d,x,sy+4,3,c)
    return im
def wearable_atlases():
    keys=[k for k,v in EQUIP.items() if v.get("slot") in ("Shield","Gauntlets","Pants","Boots","Accessory")]
    named={}
    for gi in range(0,len(keys),10):
        group=keys[gi:gi+10];asset="named_wearable_"+str(gi//10)
        atlas=Image.new("RGBA",(S*FRAMES,S*4*len(group)))
        for row,name in enumerate(group):
            named[name]=[asset,row]
            for di in range(4):
                for pose in range(FRAMES):atlas.paste(wearable_art(name,EQUIP[name],di,pose),(pose*S,(row*4+di)*S))
        atlas.save(ROOT/(asset+".png"),optimize=True)
    INDEX["named_wearables"]=named

if __name__=="__main__":
    head_atlas();weapon_atlases();wearable_atlases()
    (ROOT/"index.json").write_text(json.dumps(INDEX,indent=2)+"\n")
