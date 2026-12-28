"""Pack the generated original tree atlas, pre-cropped and encoded as rows
of RGB555+alpha runs by the production ingest. Usage:
python tools/pack_lush_trees.py path/to/lush_tree_art.rgb15.rle
The shipped PNG textures are the final production assets, not external art.
"""
from PIL import Image, ImageEnhance
from pathlib import Path
import io,base64,json,sys
P=Path("assets/retro/world");data=Path(sys.argv[1]).read_bytes()
buf=bytearray()
for i in range(0,len(data),3):
    n,vhi,vlo=data[i:i+3];v=vhi*256+vlo
    if not n:raise RuntimeError("Zero run")
    if v&0x8000:
        pix=bytes((((v>>10)&31)*255//31,((v>>5)&31)*255//31,(v&31)*255//31,255))
    else:pix=b"\0\0\0\0"
    buf.extend(pix*n)
assert len(buf)==16*128*128*4
bank={};idx=0
def flush():
    global bank,idx
    if not bank:return
    (P/f"lush_tree_bank_{idx:02d}.json").write_text(json.dumps(bank,separators=(",",":"))+"\n")
    bank={};idx+=1
def add(k,img):
    # A modest saturation and luminance adjustment matches the vivid
    # handheld palette without destroying handcrafted branch/leaf detail.
    alpha=img.getchannel("A");rgb=ImageEnhance.Color(img.convert("RGB")).enhance(1.18)
    rgb=ImageEnhance.Brightness(rgb).enhance(1.09)
    rgb.putalpha(alpha);img=rgb
    b=io.BytesIO();img.save(b,format="PNG",optimize=True);encoded=base64.b64encode(b.getvalue()).decode()
    if sum(map(len,bank.values()))+len(encoded)>92000:flush()
    bank[k]=encoded
    return img
sheet=Image.new("RGB",(512,640),"#8bb872")
for i in range(16):
    chunk=bytes(buf[i*128*128*4:(i+1)*128*128*4])
    src=Image.frombytes("RGBA",(128,128),chunk);img=src
    key=f"tree_{('oak','willow','pine','canopy')[i//4]}_{i%4}"
    img=add(key,img);x=(i%4)*128;y=(i//4)*128;sheet.paste(img,(x,y),img)
    if i//4==2:
        # Snow variation reuses the actual generated branch silhouette. The
        # original snow-covered tree remains one option. Other variants get
        # cool cast shadows and white frost on lit foliage tips, not a filter
        # over trunks or transparent margins.
        q=src.copy()
        if i%4!=2:
            pixels=q.load()
            for yy in range(128):
                for xx in range(128):
                    r,g,b,a=pixels[xx,yy]
                    if a and g>r*1.04 and g>b*.95:
                        f=max(0.,min(1.,(g-60)/120))
                        snowy=(r+g+b)/3>112 and f>.38
                        if snowy:pixels[xx,yy]=(min(237,int(r*.43+128)),min(248,int(g*.42+146)),min(250,int(b*.53+156)),a)
                        else:pixels[xx,yy]=(int(r*.75),min(255,int(g*.91+10)),min(255,int(b*.95+18)),a)
        add(f"tree_snowpine_{i%4}",q)
flush()
for old in P.glob("lush_tree_bank_*.json"):
    if int(old.stem.split("_")[-1])>=idx:old.unlink()
sheet.resize((1024,1280),Image.Resampling.NEAREST).save("/tmp/verdant-lush-trees-preview.png")
print("Packed 20 detailed foliage sprites into",idx,"banks.")
