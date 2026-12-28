"""Pack original generated fantasy battle panorama art after adaptive
median-cut downsampling. Each .palette source consists of 768 RGB palette
bytes plus 416*104 indices per image. Six source sheets define 26 unique
regional wild/dungeon panoramic paintings. Run from project root, optionally
--preview-wild for the first three sheets during development.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import base64,io,json,sys
P=Path("assets/retro/world");W,H=416,104
names=[
("battle1","wilds",("forest","mirefen","sahir","nivehold")),
("battle2","wilds",("kharholt","canopy","galecrest","underdeep")),
("battle3","wilds",("cinderfall","mournglen","black_march","demon_citadel","aurel")),
("dungeon1","dungeon",("forest","mirefen","nivehold","cinderfall")),
("dungeon2","dungeon",("sahir","kharholt","canopy","galecrest")),
("dungeon3","dungeon",("underdeep","mournglen","black_march","demon_citadel","aurel"))]
sources=Path(sys.argv[1] if len(sys.argv)>1 else "/tmp")
count=13 if "--preview-wild" in sys.argv else 26
sheet=Image.new("RGB",(W*2,(count+1)//2*(H+20)),"#202d33");d=ImageDraw.Draw(sheet)
bank={};idx=0;counter=0
def flush():
    global bank,idx
    if not bank:return
    (P/f"lush_battle_bank_{idx:02d}.json").write_text(json.dumps(bank,separators=(",",":"))+"\n")
    bank={};idx+=1
for file,variant,regions in names:
    if count==13 and variant=="dungeon":break
    data=(sources/("lush_"+file+".palette")).read_bytes()
    size=768+W*H
    assert len(data)==size*len(regions),(file,len(data))
    for i,region in enumerate(regions):
        start=i*size;pal=data[start:start+768]
        img=Image.frombytes("P",(W,H),data[start+768:start+size]);img.putpalette(pal)
        x=counter%2*W;y=counter//2*(H+20);sheet.paste(img.convert("RGB"),(x,y+20));d.text((x+6,y+4),region+" / "+variant,fill="#e7d6b4")
        counter+=1
        if count==13:continue
        b=io.BytesIO();img.save(b,format="PNG",optimize=True)
        encoded=base64.b64encode(b.getvalue()).decode("ascii")
        if sum(map(len,bank.values()))+len(encoded)>112000:flush()
        bank["battle_"+region+"_"+variant]=encoded
if count==26:
    flush()
    for old in P.glob("lush_battle_bank_*.json"):
        if int(old.stem.split("_")[-1])>=idx:old.unlink()
sheet.save("/tmp/verdant-lush-panorama-preview.png")
print(f"{counter} original battle panoramas, {idx} asset banks.")
