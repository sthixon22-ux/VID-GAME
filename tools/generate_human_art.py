"""Original full-body human artwork atlas assembly.

Sources are separately generated original 32-bit pixel-painted cutouts
(full bodies, all named outfits, real equipment), not the previous
low-resolution procedural humanoid polygons. This script cleans cell
alpha, normalizes anatomy, tags customizable skin/hair, computes actual
equipment anchors, and packs compact game-ready atlas PNGs.
"""
import json, math, hashlib, colorsys
from pathlib import Path
import numpy as np
from scipy.ndimage import label
from PIL import Image, ImageOps, ImageEnhance
SRC=Path("assets/retro/human_sources");OUT=Path("assets/retro/humans")
OUT.mkdir(parents=True,exist_ok=True)
N=128;BOTTOM=120;HEIGHT=110
DATA=json.loads(Path("data/equipment.json").read_text())
HAIR=[(1,17,201+i) for i in range(8)]
SKIN=[(2,19,211+i) for i in range(8)]
CLOTH=[(3,21,221+i) for i in range(8)]
NAMES=[
["Traveler's Clothing","Leather Vest","Steel Cuirass","Verdant Robe"],
["Reedcoat","Sluicekeeper Robe","Sunveil Coat","Forgeguard Coat"],
["Knight’s Harness","Runewoven Robe","Shadowstalker Leathers","Wildheart Mantle"],
["Sunpriest Vestments","Wayfarer’s Wraps","Oathkeeper Plate","Aetherweave Robe"],
["Nightwarden Leathers","Thornwarden Mantle","Daystar Vestments","Horizonwraps"],
["Greenward Mantle","Thornweft Leathers","Hearthwoven Coat","Stormcloak"],
["Witness Robe","Cinderward Vest","Oathwoven Vestments","Refuge Guard"],
["Obsidian Mantle","Oathforged Plate","Default|Male","Default|Female"]]
assert {v for l in NAMES for v in l if not v.startswith("Default")}=={k for k,v in DATA.items() if v["slot"]=="Chest"}
def blank(n=N):return Image.new("RGBA",(n,n))
def pull(key,i):
    a=Image.open(SRC/(key+".png")).convert("RGBA")
    im=a.crop((i%4*N,i//4*N,(i%4+1)*N,(i//4+1)*N))
    pix=np.array(im);mask=pix[:,:,3]>127;labels,num=label(mask)
    sizes=np.bincount(labels.ravel());sizes[0]=0
    if sizes.max():
        # Keep small independently visible pieces (bow strings, paired boots);
        # omit wispy colored matte speckles left after source alpha cutout.
        mask &= sizes[labels]>=max(3,int(sizes.max()*.0010))
        pix[:,:,3]=np.where(mask,255,0)
    return Image.fromarray(pix)
def crop(im):return im.crop(im.getbbox())
def resize(im,w,h):
    im=im.resize((max(1,int(w)),max(1,int(h))),Image.Resampling.LANCZOS)
    p=np.array(im);p[:,:,3]=np.where(p[:,:,3]>126,255,0)
    return Image.fromarray(p)
def normalized(im):
    im=crop(im);w=round(im.width*HEIGHT/im.height)
    dst=blank();dst.alpha_composite(resize(im,w,HEIGHT),((N-w)//2,BOTTOM-HEIGHT));return dst
def rect_to_list(box):return [int(box[0]),int(box[1]),int(box[2]-box[0]),int(box[3]-box[1])]
def find_bounds(mask):
    yy,xx=np.where(mask)
    if not len(xx):return (0,0,0,0)
    return int(xx.min()),int(yy.min()),int(xx.max()+1),int(yy.max()+1)
def anatomy(im,di):
    p=np.array(im);rgb=p[:,:,:3].astype(np.int16);a=p[:,:,3]>0;r,g,b=rgb.transpose(2,0,1);yy,xx=np.indices(a.shape)
    x0,y0,x1,y1=im.getbbox();h=y1-y0
    hair=(b>r*1.15)&(b>g*1.05)&(b>45)
    skin=(r>g*1.075)&(r>b*1.20)&(g>r*.52)&(b>r*.30)&(r>112)
    # Top hair rows establish the true width; the previous cap extending
    # down to the shoulder line could mistake a gold pauldron for a head.
    # Find the hair/head silhouette before the neck flares toward shoulders.
    upper=(yy>=y0)&(yy<y0+round(h*.135))
    uh=a&upper
    ux0,uy0,ux1,uy1=find_bounds(uh)
    hc=(ux0+ux1)/2
    hw=max(13,min(25,ux1-ux0+2))
    max_head_end=y0+round(h*.185)
    for py in range(y0+round(h*.14),min(y1,max_head_end+3)):
        xs=np.where(a[py])[0]
        if len(xs)>0 and xs[-1]-xs[0]+1>hw*1.28:
            max_head_end=min(max_head_end,py-1);break
    cap=(yy>=y0)&(yy<max_head_end)&(abs(xx-hc)<=hw*.55)
    hm=a&cap&(hair|skin)
    if hm.sum()<16:hm=a&cap
    hx0,hy0,hx1,hy1=find_bounds(hm)
    # Fit closely around the actual hair/face, preserving proportionate
    # headgear rather than painting over the shoulders.
    hh=max(16,min(23,max_head_end-y0+1))
    head=[round(hc-hw/2),max(1,y0-1),hw,hh]
    hand_region=a&skin&(yy>=y0+round(h*.43))&(yy<=y0+round(h*.65))
    labels,num=label(hand_region)
    candidates=[]
    for i in range(1,num+1):
        ys,xs=np.where(labels==i)
        if len(xs)>=2:
            candidates.append((float(xs.mean()),float(ys.mean()),len(xs)))
    target_y=y0+h*.55
    # Skin clusters near each projected wrist give the true equipment grip,
    # rather than a fixed right edge of the cell (caped armor is asymmetric).
    wrists=[]
    for sign in (-1,1):
        target_x=hc+sign*(hw*.78 if di in (0,2) else hw*.35)
        scored=[(abs(x-target_x)*.7+abs(y-target_y)*1.1-min(n,12)*.18+(10 if (x-hc)*sign<0 and di in (0,2) else 0),x,y,n) for x,y,n in candidates]
        if scored and min(scored)[0]<25:
            _,x,y,_=min(scored)
        else:
            y=target_y;row=a[int(y)]& (np.abs(xx[0]-target_x)<hw*.8)
            xs=np.where(row)[0]
            x=float(xs[np.argmin(abs(xs-target_x))]) if len(xs) else target_x
        wrists.append([round(x),round(y)])
    if di in (1,3) and abs(wrists[0][0]-wrists[1][0])+abs(wrists[0][1]-wrists[1][1])<4:
        # Profile's far wrist is behind the torso; retain visible near wrist
        # at the true hand and a modest offset for a hidden secondary piece.
        wrists[0 if di==1 else 1]=[wrists[1 if di==1 else 0][0]-(5 if di==1 else -5),wrists[1 if di==1 else 0][1]+1]
    # Use the five actual contact rows, excluding a wide hanging cape hem.
    # Detect each separated sole and fit the two leg/boot pieces individually.
    contact=np.where(np.sum(a[y1-5:y1],axis=0)>=2)[0]
    if not len(contact):contact=np.where(np.sum(a[y1-8:y1],axis=0)>0)[0]
    parts=[]
    if len(contact):
        runs=np.split(contact,np.where(np.diff(contact)>2)[0]+1)
        for run in runs:
            if len(run)<2:continue
            xlo,xhi=int(run[0]),int(run[-1]+1);w=xhi-xlo
            if w>18:
                mid=(xlo+xhi)//2
                parts.extend([[xlo,y1-12,mid-xlo,12],[mid,y1-12,xhi-mid,12]])
            else:parts.append([xlo,y1-12,w,12])
    if not parts:parts=[[round(hc-6),y1-12,12,12]]
    parts=sorted(parts,key=lambda p:p[0])[:2]
    fx0=min(p[0] for p in parts);fx1=max(p[0]+p[2] for p in parts)
    feet=[fx0,y1-12,fx1-fx0,12]
    greaves=[max(0,fx0-2),max(0,y1-33),min(N,fx1+2)-max(0,fx0-2),21]
    return {"head":head,"hands":wrists,"feet":feet,"foot_parts":parts,"greaves":greaves,"head_center":round(hc)}
def swap_female(im,meta,female,fmeta):
    bx,by,bw,bh=meta["head"];fx,fy,fw,fh=fmeta["head"]
    dst=im.copy();head=female.crop((fx,fy,fx+fw,fy+fh))
    # Hair/face and torso are the same pixel-painted visual language and
    # native resolution; preserve fitted armor shoulders at the neck.
    w=round(bw*1.08);h=bh+1
    dst.paste((0,0,0,0),(bx,by,bx+bw,by+bh-1))
    dst.alpha_composite(resize(head,w,h),(round(bx+(bw-w)/2),by))
    return dst
def tone_level(values,maxval=255):
    return np.clip(np.rint(values*7/maxval).astype(int),0,7)
def tag(im,meta,default=False):
    p=np.array(im);rgb=p[:,:,:3].astype(np.int16);r,g,b=rgb.transpose(2,0,1);a=p[:,:,3]>0;yy,xx=np.indices(a.shape)
    hx,hy,hw,hh=meta["head"]
    head=(xx>=hx-1)&(xx<hx+hw+1)&(yy>=hy-1)&(yy<hy+hh+1)
    hair=a&head&(b>r*1.12)&(b>g*1.035)&(b>34)
    skin_mask=a&(r>g*1.07)&(r>b*1.20)&(g>r*.52)&(b>r*.26)&(r>91)
    skin=skin_mask&head
    for x,y in meta["hands"]:skin |= skin_mask&((xx-x)**2+(yy-y)**2<39)
    hlev=tone_level((r*.25+g*.35+b*.40)*1.55)
    slev=tone_level(r*.47+g*.34+b*.19)
    for i in range(8):
        p[hair&(hlev==i),:3]=HAIR[i]
        p[skin&(slev==i),:3]=SKIN[i]
    if default:
        cloth=a&(~head)&(~skin)&(yy<75)&(yy>hy+hh-2)&(b>=r*.96)&(b>g*.98)
        lev=tone_level((r*.35+g*.35+b*.30)*2.0)
        for i in range(8):p[cloth&(lev==i),:3]=CLOTH[i]
    return Image.fromarray(p)
def write_bodies(index):
    allraw={}
    for group,names in enumerate(NAMES):
        for row,name in enumerate(names):
            allraw[name]=[normalized(pull("human"+str(group),row*4+di)) for di in range(4)]
    fems=allraw["Default|Female"];fmeta=[anatomy(i,d) for d,i in enumerate(fems)]
    keys={};proof=Image.new("RGBA",(N*8,N*4),"#23354b")
    for i,name in enumerate([k for l in NAMES for k in l if not k.startswith("Default")]):
        proof.alpha_composite(allraw[name][0],((i%8)*N,(i//8)*N))
    proof.convert("RGB").resize((N*8*2,N*4*2),Image.Resampling.NEAREST).save("/tmp/full_human_armor_lineup.png")
    entries=[]
    for name,views in allraw.items():
        if name.startswith("Default"):
            entries.append((name,views))
        else:
            for sex in ("Male","Female"):
                if sex=="Male":newviews=views
                else:newviews=[swap_female(v,anatomy(v,di),fems[di],fmeta[di]) for di,v in enumerate(views)]
                entries.append((name+"|"+sex,newviews))
    for group in range(0,len(entries),8):
        batch=entries[group:group+8];asset="body_bank_"+str(group//8);atlas=Image.new("RGBA",(N*4,N*len(batch)))
        for row,(key,views) in enumerate(batch):
            metadata=[]
            for di,v in enumerate(views):
                meta=anatomy(v,di);metadata.append(meta);atlas.paste(tag(v,meta,key.startswith("Default")),(di*N,row*N))
            keys[key]=[asset,row,metadata]
        atlas.save(OUT/(asset+".png"),optimize=True)
    index["bodies"]=keys
    index["hair_tags"]=["%02x%02x%02x"%v for v in HAIR];index["skin_tags"]=["%02x%02x%02x"%v for v in SKIN];index["cloth_tags"]=["%02x%02x%02x"%v for v in CLOTH]
BASE={"sword":0,"axe":1,"spear":2,"dagger":3,"bow":4,"staff":5,"mace":6,"wand":7,"claws":8,"scythe":9,"greatsword":10,"hammer":11}
SPECIAL={"Dragonbone Greatsword":(1,12),"Wyrmspine Greatblade":(1,13),"Oathforged Greatsword":(1,14),"Sunsteel Sword":(1,15),"Moonleaf Saber":(2,0),"Flamebrand":(2,1),"Nightfang Daggers":(2,2),"Ravager Axe":(2,3),"Stormcaller Spear":(2,4),"Moonstring Bow":(2,5),"Dawnwatch Mace":(2,6),"Runekeeper Staff":(2,7),"Starseeker Wand":(2,8),"Tigersteel Claws":(2,9),"Soulhook Scythe":(2,10),"Thunderhead Hammer":(2,11),"Dawnforged Saber":(2,12),"Obsidian Edge":(2,13),"Oathforged Axe":(2,14),"Oathforged Staff":(2,15)}
FORGED={"sword":(2,12),"axe":(2,3),"spear":(2,4),"dagger":(2,2),"bow":(2,5),"staff":(2,7),"mace":(2,6),"wand":(2,8),"claws":(2,9),"scythe":(2,10),"greatsword":(1,12),"hammer":(2,11)}
FAMILY_LEN={"sword":54,"greatsword":76,"dagger":36,"axe":60,"spear":82,"staff":76,"bow":65,"mace":53,"wand":34,"claws":34,"scythe":76,"hammer":60}
GRIP={"sword":.17,"greatsword":.17,"dagger":.21,"axe":.36,"spear":.39,"staff":.38,"bow":.46,"mace":.31,"wand":.19,"claws":.29,"scythe":.42,"hammer":.34}
def weapon_source(name,data):
    fam=data["weapon_type"]
    special= name in SPECIAL
    key,row=SPECIAL.get(name,FORGED[fam] if data.get("theme") or data.get("rarity") in ("Crafted","Masterwork") else (1,BASE[fam]))
    im=crop(pull("weapon_sheet"+str(key),row))
    if not special:
        # Preserve actual authored metal/material structure and derive a
        # restrained regional/forge hue variant. Exact named original
        # specimens, notably Dragonbone, remain unmodified.
        color=data.get("color","b4c6d6")
        if name.startswith("Sahir"):color="d4ad73"
        elif name.startswith(("Reed","Marsh","Ferryman","Willow")):color="79a99c"
        elif name.startswith("Kharholt"):color="99a6af"
        rgb=tuple(int(color[i:i+2],16)/255 for i in (0,2,4));th,ts,tv=colorsys.rgb_to_hsv(*rgb)
        pix=np.array(im);sig=int(hashlib.sha256(name.encode()).hexdigest()[:6],16)
        factor=.13+.06*(sig%3)
        for y,x in zip(*np.where(pix[:,:,3]>0)):
            r,g,b=pix[y,x,:3]/255.;hh,ss,vv=colorsys.rgb_to_hsv(r,g,b)
            if vv>.17 and (ss<.38 or data.get("theme")):
                target=colorsys.hsv_to_rgb(th,max(ss*.7,ts*.75),vv)
                pix[y,x,:3]=[int((v*(1-factor)+t*factor)*255) for v,t in zip((r,g,b),target)]
        im=Image.fromarray(pix)
    return im
def grip_weapon(im,fam,variant):
    arr=np.array(im);yy,xx=np.where(arr[:,:,3]>0);pts=np.column_stack([xx,yy]).astype(float)
    center=pts.mean(0);vals,vecs=np.linalg.eigh(np.cov(pts.T));v=vecs[:,1]
    if v[0]<0:v=-v
    # canonical diagonal source tip is up-right. Use positive axis there.
    if v[1]>0:v=np.array([abs(v[0]),-abs(v[1])])
    tv=(pts-center)@v;lo,hi=tv.min(),tv.max();t=lo+(hi-lo)*GRIP[fam]
    band=pts[abs(tv-t)<max(2.,(hi-lo)*.055)]
    pivot=band.mean(0) if len(band) else center+v*t
    if fam=="bow" and len(band):
        # Bow's curved wooden riser is at the left of its center section.
        pivot=band[np.argmin(band[:,0])]
    length=FAMILY_LEN[fam];scale=length/max(1,hi-lo)
    ww=max(1,round(im.width*scale));hh=max(1,round(im.height*scale));res=resize(im,ww,hh)
    pivot=pivot*scale
    canvas=Image.new("RGBA",(256,256));canvas.alpha_composite(res,(round(128-pivot[0]),round(128-pivot[1])))
    theta=math.degrees(math.atan2(-v[1],v[0]))
    desired= [65,77,43][variant] if fam not in ("bow","claws") else ([82,85,62][variant] if fam=="bow" else [35,42,16][variant])
    # Rotate about anatomical grip; never simply place a vertical weapon
    # rectangle over the face. Real hilt location remains fixed.
    canvas=canvas.rotate(desired-theta,resample=Image.Resampling.NEAREST,center=(128,128))
    return canvas.crop((64,64,192,192))
def write_weapons(index):
    entries=[(k,v) for k,v in DATA.items() if v["slot"]=="Weapon"]
    weapons={};icons={}
    for group in range(0,len(entries),10):
        batch=entries[group:group+10];asset="weapon_bank_"+str(group//10);atlas=Image.new("RGBA",(N*4,N*len(batch)))
        for row,(name,data) in enumerate(batch):
            im=weapon_source(name,data);fam=data["weapon_type"]
            for variant in range(3):atlas.paste(grip_weapon(im,fam,variant),(variant*N,row*N))
            w,h=im.size;scale=min(104/w,104/h);icon=resize(im,round(w*scale),round(h*scale));atlas.paste(icon,(3*N+(N-icon.width)//2,row*N+(N-icon.height)//2))
            weapons[name]=[asset,row]
        atlas.save(OUT/(asset+".png"),optimize=True)
    index["weapons"]=weapons
def write_wearables(index):
    # Full directional genuine equipment pieces. Keep paired gear where
    # useful, and isolate each glove half at runtime so it follows each hand.
    bank=Image.new("RGBA",(N*4,N*9));m={}
    for i,name in enumerate(["Steel Helm","Ranger Hood","Steel Greaves","Steel Sabatons"]):
        m[name]=["wearable_bank",i]
        for di in range(4):bank.paste(pull("gear_sheet1",i*4+di),(di*N,i*N))
    for i,name in enumerate(["Steel Gauntlets","Leather Gloves"]):
        row=4+i;m[name]=["wearable_bank",row]
        for di in range(4):bank.paste(pull("gear_sheet2",i*4+di),(di*N,row*N))
    for i,name in enumerate(["Oak Shield","Dawn Kite Shield","Grove Shield","Sentinel Shield"]):
        m[name]=["wearable_bank",6,i];bank.paste(pull("gear_sheet2",8+i),(i*N,6*N))
    for i,name in enumerate(["Oathforged Shield","Sunstone Pendant","Moonleaf Charm","Royal Crown"]):
        m[name]=["wearable_bank",7,i];bank.paste(pull("gear_sheet2",12+i),(i*N,7*N))
    # Leather leg/boot variants reuse real dark clothing materials from
    # generated unarmored hero, not block geometry.
    for di in range(4):
        base=normalized(pull("human7",8+di));meta=anatomy(base,di)
        x,y,w,h=meta["greaves"];leg=base.crop((x,y,x+w,y+h))
        leg=ImageEnhance.Color(leg).enhance(.75);bank.paste(leg,(di*N+(N-leg.width)//2,8*N+(N-leg.height)//2))
    m["Ranger Trousers"]=["wearable_bank",8]
    # Actual boot source, separated to let it replace the foot only.
    bank2=Image.new("RGBA",(N*4,N))
    for di in range(4):
        base=normalized(pull("human7",8+di));x,y,w,h=anatomy(base,di)["feet"];piece=base.crop((x,y,x+w,y+h));bank2.paste(piece,(di*N+(N-piece.width)//2,(N-piece.height)//2))
    bank2.save(OUT/"boot_bank.png",optimize=True);m["Trail Boots"]=["boot_bank",0]
    bank.save(OUT/"wearable_bank.png",optimize=True);index["wearables"]=m
if __name__=="__main__":
    idx={"cell":N}
    write_bodies(idx);write_weapons(idx);write_wearables(idx)
    (OUT/"index.json").write_text(json.dumps(idx,indent=2)+"\n")
