"""Create final original full-body NPC directional PNG sprite sheets from
production-ingest RGB555 + alpha run data. Usage:
python tools/pack_narrative_art.py SHEET_INDEX /tmp/source.rle
The final packed production PNG bytes are committed; no external generation
API is needed at runtime. Each portrait is cropped from its own front view.
"""
from PIL import Image,ImageEnhance,ImageDraw
from pathlib import Path
import sys
idx=int(sys.argv[1]);data=Path(sys.argv[2]).read_bytes()
cols,rows=(4,4) if idx==7 else (6,3)
CELL=128;pixels=bytearray()
for i in range(0,len(data),3):
    count,hi,lo=data[i:i+3];v=hi*256+lo
    if not count:raise ValueError("Bad run")
    if v&0x8000:
        color=bytes((((v>>10)&31)*255//31,((v>>5)&31)*255//31,(v&31)*255//31,255))
    else:color=b"\0\0\0\0"
    pixels.extend(color*count)
assert len(pixels)==cols*rows*CELL*CELL*4,(len(pixels),cols*rows*CELL*CELL*4)
atlas=Image.new("RGBA",(cols*CELL,rows*CELL))
for i in range(cols*rows):
    im=Image.frombytes("RGBA",(CELL,CELL),bytes(pixels[i*CELL*CELL*4:(i+1)*CELL*CELL*4]))
    if idx==6:
        # This source had a light matte. Remove pale neutral fringe along
        # contours, while preserving actual cream fabric inside the sprite.
        old=im.copy();pix=im.load();src=old.load()
        for y in range(1,CELL-1):
            for x in range(1,CELL-1):
                r0,g0,b0,a=src[x,y]
                if not a:continue
                around=[src[x+dx,y+dy] for dx,dy in ((-1,0),(1,0),(0,-1),(0,1),(-1,-1),(1,1),(-1,1),(1,-1))]
                if not any(q[3]==0 for q in around):continue
                if min(r0,g0,b0)<158 or max(r0,g0,b0)-min(r0,g0,b0)>28:continue
                dark=[q for q in around if q[3] and min(q[:3])<138]
                if len(dark)>=2:pix[x,y]=min(dark,key=lambda q:sum(q[:3]))
                elif sum(q[3]>0 for q in around)<=2:pix[x,y]=(0,0,0,0)
    # Original artwork's detailed painted fabric seams remain; a restrained
    # saturation/tone lift matches Verdant Oath's vibrant outdoor palette.
    alpha=im.getchannel("A");rgb=ImageEnhance.Color(im.convert("RGB")).enhance(1.08)
    rgb=ImageEnhance.Brightness(rgb).enhance(1.05);rgb.putalpha(alpha)
    atlas.alpha_composite(rgb,((i%cols)*CELL,(i//cols)*CELL))
p=Path("assets/retro/npcs");p.mkdir(parents=True,exist_ok=True)
atlas.save(p/f"sheet_{idx}.png",optimize=True)
preview=Image.new("RGB",atlas.size,"#526b73");preview.paste(atlas,(0,0),atlas)
preview.resize((atlas.width*2,atlas.height*2),Image.Resampling.NEAREST).save(f"/tmp/verdant-npc-sheet-{idx}-preview.png")
print(f"Sheet {idx}: {cols} columns x {rows} rows, {atlas.width}×{atlas.height}, {(p/f'sheet_{idx}.png').stat().st_size} bytes.")
