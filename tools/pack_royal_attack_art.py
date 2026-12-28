"""Create royal source direction sheet + wider full weapon-ready attack cells.
Input: compressed 12 128px body cells and 4 192px isolated attack cells.
The wider action atlas retains almost the same height as the body sprites.
"""
from PIL import Image,ImageEnhance,ImageDraw
from pathlib import Path
import sys
def cells(data,size,count):
    raw=Path(data).read_bytes();buf=bytearray()
    for i in range(0,len(raw),3):
        n,hi,lo=raw[i:i+3];v=hi*256+lo
        if not n:raise ValueError("bad run")
        pix=bytes((((v>>10)&31)*255//31,((v>>5)&31)*255//31,(v&31)*255//31,255)) if v&0x8000 else b"\0\0\0\0"
        buf.extend(pix*n)
    assert len(buf)==count*size*size*4,(len(buf),count*size*size*4)
    return [Image.frombytes("RGBA",(size,size),bytes(buf[i*size*size*4:(i+1)*size*size*4])) for i in range(count)]
def brighten(im):
    alpha=im.getchannel('A');rgb=ImageEnhance.Color(im.convert("RGB")).enhance(1.08);rgb=ImageEnhance.Brightness(rgb).enhance(1.05);rgb.putalpha(alpha);return rgb
bodies=[brighten(x) for x in cells(sys.argv[1],128,12)]
raw_actions=[brighten(x) for x in cells(sys.argv[2],192,4)]
body_atlas=Image.new("RGBA",(512,512));attack_atlas=Image.new("RGBA",(768,128))
for i,im in enumerate(bodies):body_atlas.alpha_composite(im,((i%4)*128,(i//4)*128))
for i,im in enumerate(raw_actions):
    box=im.getbbox();im=im.crop(box)
    # Full silhouette with ample width for the sword/spear/staff. Maintain
    # height at 112–118 px where possible, not a shrunken square action.
    ratio=min(182/im.width,118/im.height)
    im=im.resize((round(im.width*ratio),round(im.height*ratio)),Image.Resampling.LANCZOS)
    # Binary alpha keeps pixel edges crisp with the runtime alpha scissor.
    im.putalpha(im.getchannel("A").point(lambda v:255 if v>=128 else 0))
    action=Image.new("RGBA",(192,128))
    action.alpha_composite(im,((192-im.width)//2,122-im.height))
    attack_atlas.alpha_composite(action,(i*192,0))
    # Keep a square reference action in the source direction sheet for
    # preview/inspection; runtime uses the actual wider separate asset.
    sm=im.copy();sm.thumbnail((118,118),Image.Resampling.LANCZOS)
    sm.putalpha(sm.getchannel("A").point(lambda v:255 if v>=128 else 0))
    body_atlas.alpha_composite(sm,(i*128+(128-sm.width)//2,384+122-sm.height))
p=Path('assets/retro/npcs');p.mkdir(parents=True,exist_ok=True)
body_atlas.save(p/'sheet_7.png',optimize=True)
attack_atlas.save(p/'royal_attacks.png',optimize=True)
preview=Image.new('RGB',(768,512),'#526b73')
preview.paste(body_atlas.crop((0,0,512,384)),(128,0),body_atlas.crop((0,0,512,384)))
preview.paste(attack_atlas,(0,384),attack_atlas)
preview.resize((1536,1024),Image.Resampling.NEAREST).save('/tmp/verdant-royal-combat-preview.png')
print('Royal directional bodies and uncut wide attack sprites:',(p/'sheet_7.png').stat().st_size,(p/'royal_attacks.png').stat().st_size)
