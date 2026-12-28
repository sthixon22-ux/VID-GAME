"""Assemble detailed original generated RPG pixel sprites into runtime atlases.

Living source sheets are new independent AI-generated four-direction cutouts,
sliced to native 96px cells with transparent backgrounds. This script authors
species variants, pose deformation/collapse frames, and named equipment layers;
all generated art sources needed to reproduce the runtime assets are in the repo.
No downloaded franchise assets or model copies are used.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageEnhance, ImageOps
import numpy as np, json, math, colorsys, hashlib
ROOT=Path("assets/retro/actors")
SOURCE=Path("assets/retro/living_sources")
CELL=96; ARM=64; FRAMES=8
INDEX=json.loads((ROOT/"index.json").read_text())
EQUIP=json.loads(Path("data/equipment.json").read_text())
def rgba(im):return im.convert("RGBA")
def blank(n=CELL):return Image.new("RGBA",(n,n))
def sprite(sheet,row,di):
    return rgba(Image.open(SOURCE/(sheet+".png"))).crop((di*CELL,row*CELL,(di+1)*CELL,(row+1)*CELL))
def fit(im,w=None,h=None,bottom=90,dx=0):
    box=im.getbbox()
    if not box:return blank()
    cropped=im.crop(box)
    if w is None:w=cropped.width
    if h is None:h=cropped.height
    cropped=cropped.resize((max(1,int(w)),max(1,int(h))),Image.Resampling.NEAREST)
    dst=blank();dst.alpha_composite(cropped,(int((CELL-w)//2+dx),int(bottom-h)))
    return dst
def remove_bright_holes(im):
    # Certain generated cutouts contain nearly-white disconnected background
    # trapped inside wing loops. Clear only sizeable neutral-bright pockets
    # in non-white sprites; do not touch the wolf/griffin's white feathers.
    pix=np.array(im);rgb=pix[:,:,:3];bright=(rgb.min(2)>222)&((rgb.max(2)-rgb.min(2))<20)&(pix[:,:,3]>0)
    visited=np.zeros((CELL,CELL),bool)
    for y,x in zip(*np.where(bright)):
        if visited[y,x]:continue
        stack=[(int(y),int(x))];visited[y,x]=True;region=[]
        while stack:
            p,q=stack.pop();region.append((p,q))
            for u,v in ((p-1,q),(p+1,q),(p,q-1),(p,q+1)):
                if 0<=u<CELL and 0<=v<CELL and bright[u,v] and not visited[u,v]:visited[u,v]=True;stack.append((u,v))
        if len(region)>7:
            for p,q in region:pix[p,q,3]=0
    return Image.fromarray(pix)
def recolor(im,shift=0.,tint=None,strength=.0,sat=1.):
    if not shift and not tint and sat==1.:return im.copy()
    pix=np.array(im);rgb=pix[:,:,:3]/255.
    for y,x in zip(*np.where(pix[:,:,3]>0)):
        r,g,b=rgb[y,x];hh,ss,vv=colorsys.rgb_to_hsv(r,g,b)
        if shift:ss=min(1,ss*sat);hh=(hh+shift)%1
        if tint:
            t=tuple(int(tint[i:i+2],16)/255 for i in (0,2,4))
            th,ts,tv=colorsys.rgb_to_hsv(*t)
            # keep off-white highlights and dark contour; tint material cluster
            tt=strength*max(.25,min(1,ss*1.4+.15));base=colorsys.hsv_to_rgb(th,max(ss*.7,ts*.7),vv*max(.75,min(1.05,tv+.38)))
            rr,gg,bb=colorsys.hsv_to_rgb(hh,ss,vv)
            rgb[y,x]=[rr*(1-tt)+base[0]*tt,gg*(1-tt)+base[1]*tt,bb*(1-tt)+base[2]*tt]
        else:rgb[y,x]=colorsys.hsv_to_rgb(hh,ss,vv)
    pix[:,:,:3]=np.clip(np.rint(rgb*255/8)*8,0,255).astype(np.uint8)
    return Image.fromarray(pix)
# sheet / row / physique / pixel size (world scale) / material shift / tint / strength
# Exact named regions are distinct source silhouettes for chapter bosses; lesser
# relatives use altered material palettes, body proportions and accents.
SPEC={
"intro_wolf":("companion",0,"quadruped",.019,0,None,0),
"dire_wolf":("companion",0,"quadruped",.022,.012,"536d94",.68),
"spirit_fox":("companion",3,"quadruped",.020,0,None,0),
"warhorse":("special",0,"horse",.025,0,None,0),
"griffin":("companion",2,"winged",.027,0,None,0),
"dragon":("companion",1,"winged",.028,0,None,0),
"golem":("boss",0,"construct",.024,0,None,0),
"drake":("beasts",3,"winged",.024,0,None,0),
"Goblin":("creature",0,"biped",.021,0,None,0),
"Mossling":("creature",1,"plant",.019,0,None,0),
"VerdantWarden":("creature",2,"plant",.037,0,None,0),
"Bristleback":("creature",3,"quadruped",.023,0,None,0),
"MireLeech":("small",2,"worm",.019,0,None,0),
"BogWisp":("small",3,"spirit",.016,0,None,0),
"ReedStalker":("companion",0,"quadruped",.022,.11,"719e65",.79),
"DrownedSentinel":("guardians",0,"construct",.022,.06,"36777a",.56),
"ReliquaryKeeper":("guardians",0,"construct",.031,0,None,0),
"SandDrake":("beasts",3,"winged",.024,0,None,0),
"Scarab":("small",0,"insect",.018,0,None,0),
"GlassWisp":("small",3,"spirit",.017,.25,"57baca",.53),
"GlassSovereign":("boss",1,"winged",.033,0,None,0),
"CragHound":("companion",0,"quadruped",.023,.48,"88756c",.83),
"ForgeSentinel":("guardians",1,"construct",.024,.02,"926449",.14),
"StormRoc":("boss",3,"winged",.027,.02,"9cbbe1",.24),
"IronrootColossus":("guardians",1,"construct",.031,0,None,0),
"Thorncat":("beasts",1,"quadruped",.023,0,None,0),
"VenomIdol":("boss",0,"construct",.024,.115,"6b9d43",.75),
"CanopyWisp":("small",3,"spirit",.017,-.04,"68b552",.65),
"FangKeeper":("special",3,"winged",.031,0,None,0),
"Frostling":("small",3,"spirit",.016,.27,"c1f2ff",.60),
"RimeHound":("companion",0,"quadruped",.022,.07,"a9ddf4",.54),
"IceSentinel":("guardians",2,"construct",.024,.02,"9bd5e9",.25),
"FrostWarden":("guardians",2,"construct",.031,0,None,0),
"StormHarpy":("boss",3,"winged",.023,.09,"665eac",.55),
"TideCrawler":("small",1,"insect",.022,0,None,0),
"LightningWisp":("small",3,"spirit",.017,-.20,"ffe279",.68),
"StormWarden":("boss",3,"winged",.031,0,None,0),
"MemoryEcho":("boss",2,"spirit",.020,.04,"a4b6d8",.43),
"VaultSentinel":("boss",0,"construct",.024,.18,"838ca9",.76),
"GlyphWisp":("small",3,"spirit",.017,.52,"b6a0f3",.70),
"MemoryKeeper":("guardians",3,"construct",.032,0,None,0),
"AshFiend":("boss",2,"spirit",.020,.38,"da633b",.75),
"EmberHound":("beasts",2,"quadruped",.023,0,None,0),
"SlagConstruct":("guardians",1,"construct",.023,.99,"c2683d",.35),
"AshboundGeneral":("special",1,"construct",.032,0,None,0),
"OathEcho":("boss",2,"spirit",.021,.07,"c8b1e4",.39),
"MournHound":("companion",0,"quadruped",.023,.13,"9281ba",.85),
"VowSentinel":("guardians",2,"construct",.023,.24,"88799c",.66),
"OathboundSpecter":("boss",2,"spirit",.033,0,None,0),
"GateRaider":("boss",2,"spirit",.020,.03,"6c4e8c",.69),
"ObsidianHound":("beasts",2,"quadruped",.023,.75,"ad7cc5",.58),
"VoidWatcher":("small",3,"spirit",.022,.52,"8451ac",.75),
"GateChampion":("special",2,"construct",.033,0,None,0),
"TetherGuard":("small",3,"spirit",.019,.39,"f2a29e",.69),
"GateEngine":("guardians",1,"construct",.026,.70,"8a7cb1",.72),
"AshHerald":("boss",2,"spirit",.021,.33,"f3a65d",.48),
"SiegeSentinel":("boss",0,"construct",.025,.13,"b6a9a0",.70)
}
# Only the colossi whose actual actor wrappers already enlarge them use the
# smaller world pixel scale above; the standalone Warden/Specter are larger.
FALL={"intro_wolf":0,"dire_wolf":1,"spirit_fox":2,"warhorse":3,"griffin":4,"dragon":5,"golem":6,"drake":7}
assert set(INDEX["creatures"])==set(SPEC)
def normalize_views(id,spec):
    sheet,row,kind,*_=spec
    if not (SOURCE/(sheet+".png")).exists():
        if id=="warhorse":sheet,row="companion",0
        elif id=="FangKeeper":sheet,row="companion",1
        elif id=="AshboundGeneral":sheet,row="guardians",1
        elif id=="GateChampion":sheet,row="boss",0
    views=[sprite(sheet,row,n) for n in range(4)]
    # Real front/back should not be 40% taller than side views; keep plausible
    # body mass by limiting direction-dependent compression and width.
    if kind in ("quadruped","horse","worm","insect"):
        side_h=max(views[n].getbbox()[3]-views[n].getbbox()[1] for n in (1,3))
        adjusted=[]
        for n,im in enumerate(views):
            box=im.getbbox();w=box[2]-box[0];h=box[3]-box[1]
            if n in (0,2):
                target=min(h,int(side_h*1.15));factor=target/h
                adjusted.append(fit(im,int(w*factor),target))
            else:adjusted.append(im)
        views=adjusted
    if sheet in ("companion","boss","small","beasts") and not (sheet=="companion" and row in (0,2,3)):views=[remove_bright_holes(im) for im in views]
    return [recolor(im,spec[4],spec[5],spec[6]) for im in views]
def animated(im,kind,di,pose):
    # Draw locomotion in two opposed weight-transfer poses. Stance feet move
    # separately from the torso, wings breathe, spirits undulate, attacks
    # lean forward, and reactions recoil. Source raster is never rotated
    # into an upright "defeat" pose.
    if pose==0:return im
    pix=np.array(im);dst=np.zeros_like(pix);bbox=im.getbbox();minx,miny,maxx,maxy=bbox
    cy=(miny+maxy)/2;cx=(minx+maxx)/2;h=maxy-miny;w=maxx-minx
    side=di in (1,3);f=1 if di==1 else -1 if di==3 else 0
    if pose in (1,2):
        sign=1 if pose==1 else -1
        for y,x in zip(*np.where(pix[:,:,3]>0)):
            frac=(y-miny)/max(1,h);dx=dy=0
            if kind in ("winged","spirit"):
                outer=abs(x-cx)/max(1,w/2)
                dx=int(round((x-cx)*(.04*sign)*max(0,1-frac)))
                dy=-3 if pose==1 else 0
                if kind=="winged" and outer>.42:dy+=int(sign*outer*3*(1-frac))
                if kind=="spirit":dx+=round(sign*frac*2*math.sin(frac*math.pi*1.6))
            elif kind=="worm":dx=round(sign*math.sin(frac*3.5)*2);dy=-1 if pose==1 else 0
            else:
                # upper body bounce plus independent front/rear leg traction
                dy=-1 if pose==1 else 0
                if frac>.70:
                    limb_dir=sign*(1 if x>cx else -1)
                    weight=(frac-.70)/.30
                    if side:dx=round(limb_dir*3*weight)
                    else:dy+=round(limb_dir*2*weight)
            xx=x+dx;yy=y+dy
            if 0<=xx<CELL and 0<=yy<CELL:dst[yy,xx]=pix[y,x]
        return Image.fromarray(dst)
    if pose==7:
        # Idle respiration: preserve feet while the torso rises one pixel.
        target=fit(im,w,h+1,bottom=90)
        return target
    if pose==3:return fit(im,min(CELL-8,w+3),max(12,h-5),bottom=90,dx=-f*2)
    if pose==4:return fit(im,min(CELL-4,w+4),h,bottom=87 if kind in ("spirit","winged") else 90,dx=f*4)
    if pose==5:
        shifted=fit(im,w,h,bottom=90,dx=-f*3)
        p=np.array(shifted);mask=p[:,:,3]>0;p[mask,:3]=np.clip(p[mask,:3].astype(np.int16)+28,0,255).astype(np.uint8)
        return Image.fromarray(p)
    return im
def fall_pose(id,spec,views,di):
    if id in FALL:
        idx=FALL[id];im=sprite("defeat",idx//4,idx%4)
        if di in (2,3):im=ImageOps.mirror(im)
        return im
    kind=spec[2]
    side=views[1] if di in (0,1) else views[3]
    if kind in ("quadruped","winged","horse","worm","insect","spirit"):
        bb=side.getbbox();w=bb[2]-bb[0];h=bb[3]-bb[1]
        # Flatten the animal's natural side pose to the ground; never rotate
        # a horizontal animal vertically. Spirits leave a small dim remnant.
        if kind=="spirit":
            out=fit(side,min(60,w),max(9,int(h*.25)),bottom=90)
            return ImageEnhance.Brightness(out).enhance(.65)
        return fit(side,min(86,w+4),max(14,min(33,int(h*.43))),bottom=90)
    # Humanoids collapse horizontally with feet and head in the same low
    # floor plane, instead of pinwheeling upward or remaining posed.
    crop=side.crop(side.getbbox()).rotate(90 if di in (2,3) else -90,Image.Resampling.NEAREST,expand=True)
    return fit(crop,min(86,crop.width),min(29,max(12,int(crop.height*.42))),bottom=90)
def write_creatures():
    mapping={};proof=[]
    groups=[list(SPEC.items())[i:i+5] for i in range(0,len(SPEC),5)]
    for gi,group in enumerate(groups):
        name="living_creatures_"+str(gi);atlas=Image.new("RGBA",(CELL*FRAMES,CELL*4*len(group)))
        for row,(id,spec) in enumerate(group):
            views=normalize_views(id,spec);mapping[id]=[name,row,spec[3]]
            for di,im in enumerate(views):
                for pose in range(FRAMES):
                    result=fall_pose(id,spec,views,di) if pose==6 else animated(im,spec[2],di,pose)
                    atlas.paste(result,(pose*CELL,(row*4+di)*CELL))
            proof.append((id,views[0],views[1],fall_pose(id,spec,views,1)))
        # 8-bit indexed atlas with transparent palette. Pixel clusters stay
        # crisp under nearest-neighbor, even in the larger battle view.
        atlas.quantize(colors=256,method=Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE).save(ROOT/(name+".png"),optimize=True)
    INDEX["living_creatures"]=mapping
    # inspect the exact game-native front, side and collapse images together
    sheet=Image.new("RGB",(780,((len(proof)+1)//2)*114),"#25364a");d=ImageDraw.Draw(sheet)
    for j,(id,front,side,fall) in enumerate(proof):
        xx=(j%2)*390;yy=(j//2)*114
        for n,im in enumerate((front,side,fall)):sheet.paste(im,(xx+n*96,yy),im)
        d.text((xx+3,yy+98),id,fill="#f4ebca")
    sheet.save("/tmp/verdant-living-creature-lineup.png")
# Named armor silhouettes at the native humanoid sprite resolution. Distinct
# materials, shoulder widths, cloaks, heraldry and hems are determined by actual
# equipped item; upgrades in a family visibly change shape, not just the hue.
INK="#23283a"
def col(s):return tuple(int(s[i:i+2],16) for i in (0,2,4))
def ramp(s):
    r=col(s.lstrip("#"))
    return [tuple(max(0,min(255,int(c*m+a))) for c in r) for m,a in ((.28,12),(.52,12),(.80,0),(1.,0),(.74,73),(.48,137))]
def poly(d,p,fill,outline=INK):d.polygon(p,fill=fill,outline=outline)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def box(d,b,c):d.rectangle(b,fill=c)
def diamond(d,x,y,c,rx=3,ry=4):
    poly(d,[(x,y-ry),(x+rx,y),(x,y+ry),(x-rx,y)],c[3])
    poly(d,[(x,y-ry+1),(x+rx-1,y),(x,y),(x-rx+1,y)],c[4],None);d.point((x,y-ry+1),fill=c[5])
# style, base color, metallic trim color, unique motif, rank, cape code
ARMORS={
"Steel Cuirass":("plate","91aabe","d8d3ba","chevron",1,0),
"Leather Vest":("leather","95694b","e1b878","stitch",0,0),
"Verdant Robe":("robe","477e60","b4d36f","leaf",1,2),
"Traveler's Clothing":("cloth","b68c59","ede0ad","wrap",0,0),
"Reedcoat":("coat","527f8d","a9dfc8","reed",1,1),
"Sluicekeeper Robe":("robe","5f91a5","b9e2dc","wave",1,2),
"Sunveil Coat":("coat","cba36a","ffe1a0","sand",2,2),
"Forgeguard Coat":("plate","736e79","dea069","forge",2,1),
"Knight’s Harness":("plate","a0b3c9","e7c97c","chevron",2,1),
"Runewoven Robe":("robe","5383a9","afebf4","rune",2,2),
"Shadowstalker Leathers":("leather","5d537d","caa0f2","moon",2,1),
"Wildheart Mantle":("coat","517d51","d2cf87","leaf",2,2),
"Sunpriest Vestments":("robe","d6b56b","fff3b2","sun",2,2),
"Wayfarer’s Wraps":("cloth","a47d63","e7ddbe","wrap",1,1),
"Oathkeeper Plate":("plate","a0bbcf","edca77","oath",3,2),
"Aetherweave Robe":("robe","5379b4","b6ecff","aether",3,3),
"Nightwarden Leathers":("leather","41395e","d0a5f3","moon",3,3),
"Thornwarden Mantle":("coat","47764b","e6c07e","thorn",3,3),
"Daystar Vestments":("robe","c99b48","fff4ba","sunburst",3,3),
"Horizonwraps":("cloth","947a63","99d6e6","horizon",3,2),
"Greenward Mantle":("robe","639859","c8f071","leaf",2,3),
"Thornweft Leathers":("leather","526e42","c1bc67","thorn",1,1),
"Hearthwoven Coat":("coat","728fa6","e6e6d0","hearth",2,2),
"Stormcloak":("coat","42628d","b3e5ff","bolt",3,3),
"Witness Robe":("robe","8f75b4","f1e7a4","book",3,2),
"Cinderward Vest":("leather","9f5345","f3ad6b","flame",2,1),
"Oathwoven Vestments":("robe","9785b2","ede3a4","oath",3,3),
"Refuge Guard":("plate","879eaa","f3d4a1","shield",2,1),
"Obsidian Mantle":("coat","4d425f","d28a87","obsidian",3,3),
"Oathforged Plate":("plate","c5d6db","ffd77f","crown",4,3)
}
def armor_art(spec,di,fr):
    shape,base,accent,motif,rank,cape=spec
    im=blank(ARM);d=ImageDraw.Draw(im);c=ramp(base);a=ramp(accent)
    if fr==6:return im
    if fr==7:fr=0
    side=di in (1,3);back=di==2;f=1 if di==1 else -1 if di==3 else 0
    x=32+(0,0,0,-1,2,-2)[fr]*f-(f if side else 0);y=33+(0,-1,0,1,-2,1)[fr]
    w=7 if side else 10
    shoulder=rank+(2 if shape=="plate" else 1 if shape=="coat" else 0)
    # The drape is asymmetrical, articulated by stride, outside the plated
    # torso and ends above the ground so it never clips boots.
    if cape:
        ext=2+cape*2;drift=(fr==1)-(fr==2);sway=drift*2+f*(2 if fr==4 else 0)
        if back:
            pts=[(x-w-2,y),(x+w+2,y),(x+w+ext,y+20),(x+w+ext-3,y+25+sway),(x+1,y+22),(x-w-ext+4,y+25-sway),(x-w-ext,y+19)]
        else:
            q=-1 if f>=0 else 1
            pts=[(x+q*(w-1),y),(x+q*(w+2),y+1),(x+q*(w+ext),y+14),(x+q*(w+ext-1),y+24+sway),(x+q*(w-2),y+21),(x+q*(w-3),y+7)]
        poly(d,pts,c[1]);line(d,pts[1:-1],a[2],2)
        q=-1 if not side else -f
        line(d,[(x+q*w,y+3),(x+q*(w+ext-1),y+18),(x+q*(w+ext-2),y+23)],c[3],2)
        if rank>1:
            line(d,[(x+q*(w+2),y+17),(x+q*(w+ext-1),y+20)],a[4])
    # Tailored lower garment; coat and long robe are distinguishable by hem.
    if shape in ("robe","coat","cloth"):
        length=20 if shape=="robe" else 16 if shape=="coat" else 11
        if fr==7:length=min(length,16)
        poly(d,[(x-w+1,y+8),(x+w-1,y+8),(x+w+3,y+length+3),(x+2,y+length+5),(x-w-3,y+length+3)],c[1])
        poly(d,[(x-w+2,y+10),(x-2,y+11),(x-3,y+length+2),(x-w-1,y+length+1)],c[3],None)
        poly(d,[(x+2,y+11),(x+w-1,y+10),(x+w+1,y+length+1),(x+3,y+length+3)],c[2],None)
        line(d,[(x-w-1,y+length+1),(x+2,y+length+4),(x+w+1,y+length+1)],a[3],2)
        if shape=="coat":line(d,[(x,y+10),(x,y+length+4)],INK,2)
        for j in range(1,rank+1):
            q=x-w+2+j*3
            if q<x+w-1:line(d,[(q,y+length-3),(q+1,y+length)],a[4])
    # Shaped torso chest, bevels and fitted collar
    poly(d,[(x-w,y+3),(x-5,y),(x+5,y),(x+w,y+3),(x+w-1,y+11),(x+5,y+15),(x-5,y+15),(x-w+1,y+11)],c[1])
    poly(d,[(x-w+1,y+4),(x-4,y+1),(x+4,y+1),(x+w-1,y+4),(x+w-2,y+10),(x+4,y+14),(x-4,y+14),(x-w+2,y+10)],c[3],None)
    poly(d,[(x-w+2,y+4),(x-4,y+2),(x+3,y+2),(x+2,y+7),(x-w+3,y+10)],c[4],None)
    line(d,[(x-w+1,y+5),(x-5,y+2),(x+5,y+2),(x+w-1,y+5)],a[3],2)
    # Segment-specific arm silhouette: tiered pauldrons, leaf tips, wraps,
    # steel rivets and feathered mantle survive battle motion frames.
    for q in [-1,1]:
        sx=x+q*(w-2);sy=y+4
        tip=shoulder
        if motif in ("leaf","thorn"):tip+=2
        if motif in ("crown","oath","sunburst"):tip+=2
        if rank>0:
            pts=[(sx-q*3,sy-2),(sx+q*2,sy-4),(sx+q*(4+tip),sy-2),(sx+q*(4+tip),sy+4),(sx+q*3,sy+6),(sx-q*3,sy+3)]
            poly(d,pts,c[2]);line(d,pts[0:3],a[3],2)
            line(d,[(sx-q*2,sy),(sx+q*2,sy-2),(sx+q*(3+tip),sy)],c[4],2)
            if shape=="plate":
                for k in range(rank):
                    gy=sy+k+1;gx=sx+q*(k+1);d.point((gx,gy),fill=a[5]);d.point((gx+q,gy+1),fill=c[0])
            elif motif in ("leaf","thorn"):
                for k in range(2+rank//2):
                    gx=sx+q*(3+k*2);gy=sy+k
                    poly(d,[(gx-q*2,gy-1),(gx+q*2,gy-4),(gx+q*3,gy),(gx,gy+2)],a[2],None)
                    d.point((gx+q,gy-2),fill=a[4])
            elif motif in ("hearth","sand","horizon"):
                for k in range(4):d.point((sx+q*(k+1),sy-1+k%2),fill=a[5])
    # Central heraldry: exact motif is independent per item/theme, and rank
    # upgrades add their own decorative shape rather than reused gold squares.
    if not back:
        if shape=="plate":
            line(d,[(x-w+2,y+6),(x,y+10),(x+w-2,y+6)],c[0],2)
            line(d,[(x-w+3,y+5),(x,y+8),(x+w-3,y+5)],a[4])
        if motif in ("chevron","oath","crown"):
            line(d,[(x-5,y+7),(x,y+11),(x+5,y+7)],a[4],2)
            diamond(d,x,y+7,a,2+rank//2,3+rank//2)
            if motif=="crown":
                for q in [-1,0,1]:line(d,[(x+q*3,y+4),(x+q*3,y)],a[5],2)
        elif motif in ("sun","sunburst"):
            d.ellipse((x-3,y+4,x+3,y+10),fill=a[4],outline=a[0])
            for j in range(8):
                ang=j*math.pi/4;line(d,[(x+round(4*math.cos(ang)),y+7+round(4*math.sin(ang))),(x+round((5+rank//2)*math.cos(ang)),y+7+round((5+rank//2)*math.sin(ang)))],a[5])
        elif motif in ("leaf","thorn","reed"):
            poly(d,[(x-4,y+9),(x-2,y+4),(x+4,y+3),(x+3,y+8),(x-1,y+12)],a[3]);line(d,[(x-3,y+10),(x+2,y+5)],a[5])
            if motif=="thorn":line(d,[(x-6,y+5),(x-3,y+9),(x+1,y+12),(x+5,y+8)],a[0],2)
        elif motif in ("rune","aether"):
            line(d,[(x-4,y+4),(x-1,y+1),(x+3,y+4),(x+3,y+8),(x,y+12),(x-3,y+8),(x-3,y+5)],a[5])
            line(d,[(x,y+3),(x,y+9),(x+2,y+11)],a[3]);d.point((x-1,y+6),fill=a[5])
            if motif=="aether":
                for q in [-1,1]:diamond(d,x+q*6,y+7,a,2,3)
        elif motif=="moon":
            d.ellipse((x-4,y+3,x+4,y+11),fill=a[4],outline=a[0]);d.ellipse((x-1,y+2,x+5,y+8),fill=c[1]);d.point((x-3,y+7),fill=a[5])
        elif motif=="bolt":
            poly(d,[(x+1,y+2),(x-4,y+8),(x,y+8),(x-1,y+13),(x+5,y+6),(x+1,y+6)],a[5],a[0])
        elif motif in ("flame","forge"):
            poly(d,[(x,y+1),(x+4,y+6),(x+3,y+12),(x-3,y+12),(x-5,y+7),(x-2,y+5),(x-1,y+8)],a[3]);line(d,[(x,y+5),(x-1,y+10),(x+2,y+10)],a[5],2)
        elif motif=="book":
            poly(d,[(x-6,y+4),(x,y+6),(x+6,y+4),(x+6,y+11),(x,y+13),(x-6,y+11)],a[4]);line(d,[(x,y+6),(x,y+12)],a[0]);line(d,[(x-4,y+7),(x-2,y+8)],a[1])
        elif motif=="shield":poly(d,[(x-4,y+3),(x+4,y+3),(x+4,y+8),(x,y+12),(x-4,y+8)],a[3]);diamond(d,x,y+7,a,2,3)
        elif motif=="obsidian":
            diamond(d,x,y+7,a,4,5);line(d,[(x-5,y+4),(x-7,y+7),(x-2,y+9)],c[5]);line(d,[(x+5,y+4),(x+7,y+7),(x+2,y+9)],a[2])
        elif motif in ("wave","horizon"):
            for k in range(2):line(d,[(x-6,y+5+k*4),(x-3,y+4+k*4),(x,y+6+k*4),(x+3,y+4+k*4),(x+6,y+5+k*4)],a[4])
        elif motif in ("wrap","sand","stitch","hearth"):
            line(d,[(x-w+2,y+4),(x+w-2,y+9)],c[0],3);line(d,[(x-w+3,y+4),(x+w-3,y+9)],a[3],2)
            for q in range(-w+3,w-1,3):d.point((x+q,y+5+int((q+w)/4)),fill=a[5])
    else:
        diamond(d,x,y+8,a,2+rank//2,3+rank//2)
        if rank>1:
            line(d,[(x-4,y+5),(x,y+3),(x+4,y+5),(x,y+12),(x-4,y+5)],a[4])
    # Split metal belt buckle, studs and half-skirt insignia.
    box(d,(x-w+2,y+12,x+w-2,y+14),c[0]);box(d,(x-2,y+12,x+2,y+14),a[3]);d.point((x-1,y+12),fill=a[5])
    for k in range(-w+4,w-3,4):d.point((x+k,y+13),fill=a[2])
    return im
def write_armors():
    mapping={};keys=list(ARMORS);assert set(keys)=={k for k,v in EQUIP.items() if v.get("slot")=="Chest"}
    for gi in range(0,len(keys),7):
        group=keys[gi:gi+7];name="named_armor_"+str(gi//7);atlas=Image.new("RGBA",(ARM*FRAMES,ARM*4*len(group)))
        for row,k in enumerate(group):
            mapping[k]=[name,row]
            for di in range(4):
                for pose in range(FRAMES):atlas.paste(armor_art(ARMORS[k],di,pose),(pose*ARM,(row*4+di)*ARM))
        atlas.save(ROOT/(name+".png"),optimize=True)
    INDEX["named_armor"]=mapping
    proof=Image.new("RGB",(800,((len(keys)+7)//8)*100),"#26364c");d=ImageDraw.Draw(proof)
    body=Image.open(ROOT/"humanoids.png").convert("RGBA")
    for i,k in enumerate(keys):
        style=ARMORS[k][0];row=INDEX["humanoids"].get(style+"_male",0)
        im=body.crop((0,row*ARM*4,ARM,row*ARM*4+ARM));im.alpha_composite(armor_art(ARMORS[k],0,0))
        xx=(i%8)*100;yy=(i//8)*100
        im=im.resize((80,80),Image.Resampling.NEAREST);proof.paste(im,(xx+10,yy),im);d.text((xx+3,yy+80),k[:15],fill="#ffedc7")
    proof.resize((1600,proof.height*2),Image.Resampling.NEAREST).save("/tmp/verdant-living-armor-lineup.png")

if __name__=="__main__":
    write_creatures()
    write_armors()
    (ROOT/"index.json").write_text(json.dumps(INDEX,indent=2)+"\n")
