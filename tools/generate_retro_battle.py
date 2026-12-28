"""Original Adventure-JRPG inspired picture backdrops: no external visual assets.
Each regional vista is a composed 416×104 pixel landscape. Original portable
PNG streams are packed into textual banks for the Godot runtime.
"""
from PIL import Image, ImageDraw, ImageColor
from random import Random
from pathlib import Path
import base64,io,json,math
ROOT=Path("assets/retro/world")
W,H=416,104
R={
'forest':('76b8d4','daf1b3','536b63','648e55','458a42','7cb643','704c3a','d5a951'),
'mirefen':('8ba9ba','c8dcd0','607c79','599072','426d64','779a61','7c6048','8dd6d7'),
'sahir':('dd9b69','f9deb0','bf885f','d0a764','c28e53','d6b674','a56a42','6caeaa'),
'kharholt':('8eafd2','d3e2dd','606e82','828c8e','596568','849477','64514e','edbb6b'),
'canopy':('8ec9bd','daf3bb','486d63','4d9b68','286c50','63a55b','6b553b','f0c450'),
'nivehold':('87b5d1','edfbf6','7796b4','a5c7d8','648ba5','d7e9e7','566b89','a6ecf0'),
'galecrest':('90bfd8','d4ece8','587d8c','75a9b8','527d85','86afb2','6e624c','f5d18b'),
'underdeep':('33344d','63647d','3c405e','625d83','454663','827ba0','4b435d','d4b1ff'),
'cinderfall':('855966','e1a171','604d5d','a06d62','74525c','99715d','4c434a','ffb567'),
'mournglen':('aaa6be','ded9d8','706e85','9294a0','767a87','979f97','655d76','e2c5e5'),
'black_march':('55516e','9f8eac','4a4863','726786','4f485f','736a82','3e384f','d3a9ef'),
'demon_citadel':('9f6377','ebaf8d','6b465d','996578','76465b','a1747d','4a344e','f5bd90'),
'aurel':('83bdd8','f0eed0','7f9d8c','b7c19a','6b9d67','a2bd77','876444','e8c574')
}
def rgb(c):return ImageColor.getrgb('#'+c) if isinstance(c,str) else c
def lerp(a,b,t):return tuple(round(x+(y-x)*t) for x,y in zip(rgb(a),rgb(b)))
def shade(a,t):return lerp(a,'ffffff' if t>0 else '000000',abs(t))
def line(d,p,c,w=1):d.line(p,fill=rgb(c),width=w)
def rect(d,p,c):d.rectangle(p,fill=rgb(c))
def ellipse(d,p,c):d.ellipse(p,fill=rgb(c))
def poly(d,p,c,e=None):
 d.polygon(p,fill=rgb(c))
 if e:d.line(p+[p[0]],fill=rgb(e),width=1)
def diamond(d,x,y,r,c):poly(d,[(x-r,y),(x,y-r),(x+r,y),(x,y+r)],c)
def cloud(d,x,y,w,c):
 poly(d,[(x,y+7),(x+4,y+3),(x+w//5,y+3),(x+w//4,y),(x+w//2,y),(x+int(w*.61),y+4),(x+int(w*.85),y+4),(x+w,y+9),(x+w-3,y+11),(x+3,y+11)],c)
 line(d,[(x+3,y+9),(x+w-6,y+9)],shade(c,-.09))
def pine(d,x,y,h,dark,light,snow=False):
 w=int(h*.34);rect(d,(x-1,y-h//4,x+2,y),shade(dark,-.18))
 for j in range(4):
  y0=y-h+j*h//5;ww=w*(j+1)//4+1
  poly(d,[(x,y0),(x-ww,y0+h//2),(x,y0+h//2-2),(x+ww,y0+h//2)],dark)
  line(d,[(x,y0+2),(x-ww+2,y0+h//2-2)],light,2)
  if snow:line(d,[(x-ww+3,y0+h//2-2),(x-1,y0+3),(x+ww-2,y0+h//2-1)],'d8e9e5',2)
def broad_tree(d,x,y,h,dark,mid,light):
 w=max(5,h//3);rect(d,(x-2,y-h//2,x+2,y),shade(dark,-.20))
 for dx,dy,rr in [(-w//2,-h*2//3,w//2),(w//2,-h*2//3,w//2),(0,-h*4//5,w),(0,-h//2,w)]:
  xx=x+dx;yy=y+dy;rr=max(rr,3)
  poly(d,[(xx-rr,yy),(xx-rr+2,yy-rr//2),(xx-rr//2,yy-rr),(xx+rr//2,yy-rr),(xx+rr,yy-rr//2),(xx+rr,yy+rr//2),(xx+rr//2,yy+rr),(xx-rr//2,yy+rr),(xx-rr,yy+rr//2)],mid,dark)
  poly(d,[(xx-rr+2,yy-1),(xx-rr//2,yy-rr+2),(xx+rr//2,yy-rr+1),(xx+rr-2,yy-rr//2),(xx,yy-rr//4)],light)
def palm(d,x,y,h,a,b):
 top=y-h
 line(d,[(x,y),(x-2,y-h//2),(x+2,top)],'986641',4);line(d,[(x-1,y-2),(x-3,y-h//2),(x+1,top)],'d0a66c')
 for y1 in range(top+4,y,5):line(d,[(x-2,y1),(x+1,y1)],'725139')
 for direction in [-1,1]:
  poly(d,[(x+2,top),(x+direction*9,top-6),(x+direction*20,top-3),(x+direction*26,top+5),(x+direction*15,top+2),(x+direction*23,top+13),(x+direction*8,top+7)],a)
  line(d,[(x+2,top),(x+direction*9,top-4),(x+direction*19,top-2)],b,2)
def ridge(d,rng,y,h,c,rough=1.0):
 p=[]
 for x in range(-5,W+13,8):
  height=round((math.sin(x*.024+.8)*.4+math.sin(x*.063)*.23+rng.uniform(-.25,.25))*h*rough)
  p.append((x,y+height))
 poly(d,p+[(W,H),(0,H)],c)
def mountains(d,rng,y,h,c,highlight,snow=False):
 for i in range(9):
  x=i*54-8+rng.randrange(-9,9); peak=y-h-rng.randrange(-8,13);w=rng.randrange(38,65)
  pts=[(x-w,y),(x-15,peak+20),(x,peak),(x+12,peak+13),(x+28,peak+20),(x+w,y)]
  poly(d,pts,c)
  poly(d,[(x,peak),(x+12,peak+13),(x+28,peak+20),(x+w,y),(x+9,y-8)],shade(c,-.21))
  line(d,[(x-w+6,y-3),(x-13,peak+21),(x,peak+1)],highlight,2)
  if snow:
   poly(d,[(x-15,peak+20),(x,peak),(x+12,peak+13),(x+28,peak+20),(x+13,peak+22),(x+5,peak+14),(x-1,peak+23),(x-8,peak+16)],'ecf2e4')
def tower(d,x,y,w,h,wall,roof,gold,spire=False):
 e=shade(wall,-.36);rect(d,(x,y-h,x+w,y),wall);rect(d,(x,y-h,x+2,y),shade(wall,.18));rect(d,(x+w-3,y-h,x+w,y),e)
 for yy in range(y-h+6,y,7):
  line(d,[(x+3,yy),(x+w-4,yy)],shade(wall,-.19))
  for xx in range(x+6+(yy%2)*5,x+w-3,10):line(d,[(xx,yy),(xx,yy+5)],shade(wall,-.15))
 winw=max(3,w//5)
 for yy in range(y-h+10,y-5,15):
  rect(d,(x+w//2-winw,yy,x+w//2+winw,yy+6),e);rect(d,(x+w//2-winw+2,yy+1,x+w//2+winw-1,yy+4),gold)
 rh=max(8,w//2)
 if spire:
  poly(d,[(x-4,y-h),(x+w//2,y-h-rh-5),(x+w+4,y-h)],roof,e)
  line(d,[(x-3,y-h),(x+w//2,y-h-rh-4)],shade(roof,.25),2)
 else:
  rect(d,(x-3,y-h-3,x+w+3,y-h+2),roof)
  for xx in range(x-2,x+w+2,8):rect(d,(xx,y-h-9,xx+4,y-h-2),wall)
def crystal(d,x,y,h,c):
 w=h//3
 poly(d,[(x-w,y-4),(x-w,y-h//2),(x,y-h),(x+w,y-h//2),(x+w,y-4),(x,y)],shade(c,-.22),shade(c,-.5))
 poly(d,[(x,y-h),(x,y-2),(x-w+1,y-5),(x-w+1,y-h//2)],shade(c,.15))
 line(d,[(x-1,y-h+3),(x-w+3,y-h//2),(x-w+3,y-6)],shade(c,.5),2)
def outdoor(region):
 sky,light,far,mid,near,ground,trim,accent=R[region];rng=Random(405+list(R).index(region))
 im=Image.new('RGB',(W,H),rgb(sky));d=ImageDraw.Draw(im)
 for y in range(0,67,4):rect(d,(0,y,W,y+3),lerp(sky,light,y/67*.88))
 night=region in ['underdeep','black_march','demon_citadel','mournglen']
 sun='eacda2' if not night else 'f0d9e8'
 ellipse(d,(286,9,310,33),sun)
 if night:
  for i in range(27):
   x=rng.randrange(W);y=rng.randrange(4,45)
   d.point((x,y),fill=rgb(shade(light,.35)))
  for x,y in [(48,16),(92,26),(182,13),(355,15)]:diamond(d,x,y,2,shade(light,.40))
 else:
  for x,y,w in [(15,16,62),(130,22,49),(232,9,43),(343,28,61)]:cloud(d,x,y,w,shade(light,.30))
 # Distant land silhouette and a separate mid-distance layer for every region.
 if region in ['kharholt','nivehold','cinderfall','black_march']:
  mountains(d,rng,77,45,far,shade(far,.18),region=='nivehold')
  mountains(d,rng,87,25,mid,shade(mid,.21),region=='nivehold')
 else:
  ridge(d,rng,50,23,far);ridge(d,rng,67,18,mid)
 if region in ('forest','canopy','mirefen'):
  for x in range(-5,W+8,12):
   h=rng.randrange(12,27);y=rng.randrange(70,80)
   broad_tree(d,x,y,h,shade(mid,-.18),mid,shade(mid,.13))
  ridge(d,rng,81,12,near)
  for x in range(-4,W+12,21):
   h=rng.randrange(25,41);y=rng.randrange(83,94)
   broad_tree(d,x,y,h,shade(near,-.27),near,shade(near,.18))
   if region=='canopy' and x%3==0:line(d,[(x+3,y-h+7),(x+9,y-6),(x+15,y-11)],'b4a85a',2)
   if region=='mirefen':
    for off in [-5,5]:line(d,[(x+off,y-h+8),(x+off-1,y-3)],shade(mid,.18),2)
  if region=='mirefen':
   poly(d,[(0,91),(50,81),(113,81),(157,90),(208,84),(271,83),(324,90),(416,79),(416,99),(0,99)],'467f91')
   for x in range(5,416,27):line(d,[(x,89+(x%5)),(x+12,89+(x%5))],'82bbc3')
   for x in range(4,416,14):
    line(d,[(x,99),(x+2,90)],'b6bb77',2)
 elif region=='sahir':
  for offset in [0,1,2]:ridge(d,rng,73+offset*7,13,lerp(mid,ground,offset*.33),.6)
  for x in [46,83,327,369]:palm(d,x,84,36 if x%2 else 44,'4b8558','94bf6f')
  for x,h in [(151,25),(175,35),(238,31),(260,22)]:tower(d,x,81,16,h,'d6a36f','bc8a57','f1da91')
  poly(d,[(176,50),(191,33),(223,33),(240,50)],'b47749','80563e');rect(d,(189,50,224,75),'ad8156');rect(d,(202,54,212,75),'705147')
 elif region in ('kharholt','nivehold'):
  for x in range(-9,W,14):
   pine(d,x,rng.randrange(83,92),rng.randrange(20,38),shade(near,-.25),shade(near,.19),region=='nivehold')
  if region=='kharholt':
   for x in (76,322):tower(d,x-15,91,30,41,'859498','65636c','f5bd6c')
   line(d,[(89,34),(95,20),(102,18)],'d3c5ad',4)
  else:
   for x,h in [(49,21),(81,24),(318,24),(353,38)]:crystal(d,x,91,h,'a9dce8')
 elif region=='galecrest':
  rect(d,(0,58,W,92),'4f99b2')
  for j in range(9):
   y=60+j*4
   for x in range(-20,W,44):line(d,[(x+(j%2)*21,y),(x+(j%2)*21+18,y)],'8ac6cb')
  poly(d,[(0,84),(91,79),(186,85),(252,78),(326,85),(416,78),(416,104),(0,104)],near)
  for x in (58,355):tower(d,x,82,14,42,'d8c49b','59768e','ffe39b',True)
  for x,y in [(133,68),(253,64)]:
   poly(d,[(x-12,y),(x+12,y),(x+8,y+6),(x-9,y+6)],trim)
   line(d,[(x,y),(x,y-19)],trim,2);poly(d,[(x+1,y-18),(x+1,y-2),(x+13,y-3)],'f0e5c6')
 elif region=='underdeep':
  ridge(d,rng,72,18,near)
  for x,h in [(20,40),(49,27),(86,45),(149,24),(269,30),(337,42),(380,35),(403,48)]:crystal(d,x,86,h,accent)
  for x in [118,296]:tower(d,x,85,19,40,'817a99','625b91','d8c7f0')
 elif region=='cinderfall':
  # Two volcanoes with glowing rivers; forge town silhouettes at either edge.
  for x in (104,318):
   poly(d,[(x-81,85),(x-14,30),(x+10,30),(x+83,85)],near)
   poly(d,[(x-10,31),(x-2,35),(x-12,55),(x+7,63),(x-3,85),(x+8,85),(x+17,65),(x-4,54),(x+8,32)],'df774b')
   line(d,[(x-5,35),(x-8,49),(x+10,63),(x+2,82)],'ffb95f',3)
   cloud(d,x-28,16,60,shade(far,-.08))
  for x in (18,373):tower(d,x,89,20,37,'8d6c64','815157','f6ad58')
 elif region in ('mournglen','black_march'):
  for x in range(0,W,20):
   if region=='black_march':crystal(d,x,92,rng.randint(14,36),shade(mid,.1))
   else:
    h=rng.randint(12,25);poly(d,[(x-3,88),(x-3,88-h),(x+2,88-h-5),(x+7,88-h),(x+7,88)],shade(near,-.1))
    diamond(d,x+2,83-h,2,accent)
  for x in (68,211,350):
   tower(d,x,88,13,47,near,mid,accent,True)
 elif region in ('demon_citadel','aurel'):
  bright=region=='aurel';wall='c5b38b' if bright else '8e6070';roof='688ca3' if bright else '693850'
  # A full skyline rather than duplicated columns, towers framing an original keep.
  rect(d,(0,68,W,87),shade(wall,-.2))
  for x,w,h in [(6,27,38),(48,26,27),(87,40,42),(144,22,31),(176,64,48),(250,22,31),(293,40,42),(347,26,27),(385,26,38)]:
   tower(d,x,85,w,h,wall,roof,accent,True)
  if bright:
   for x in (43,126,286,367):broad_tree(d,x,92,21,shade(near,-.2),near,shade(near,.2))
  else:
   for x in (37,120,292,379):diamond(d,x,89,8,shade(accent,-.13))
 # Ground rises toward the stage, with pixel clusters softening the join.
 p=[(0,91),(34,93),(72,90),(110,92),(161,90),(214,94),(273,91),(319,93),(368,89),(416,91),(416,H),(0,H)]
 poly(d,p,ground)
 for i in range(85):
  x=rng.randrange(W);y=rng.randrange(94,H);c=shade(ground,rng.choice([-.10,.12,.19]))
  line(d,[(x,y),(x+2,y-1)],c)
 return im

def dungeon(region):
 sky,light,far,mid,near,ground,trim,accent=R[region];rng=Random(808+list(R).index(region))
 wall=lerp(near,trim,.35);edge=shade(wall,-.43);warm=shade(wall,.3)
 im=Image.new('RGB',(W,H),rgb(edge));d=ImageDraw.Draw(im)
 for row in range(10):
  y=row*9
  for col in range(-1,27):
   x=col*17-(8 if row%2 else 0);c=shade(wall,rng.choice([-.19,-.09,.02,.09,.13]))
   poly(d,[(x+1,y),(x+15,y),(x+16,y+1),(x+16,y+6),(x+15,y+8),(x+1,y+8),(x,y+7),(x,y+1)],c)
   line(d,[(x+2,y),(x+14,y)],shade(c,.2));line(d,[(x+1,y+8),(x+15,y+8)],shade(c,-.23))
 # Broad recessed central passage with masonry arch.
 # Individual stepped voussoirs use the nearest same stone palette as floor.
 def arch(cx,w,h,y):
  r=w//2;left=cx-r;right=cx+r;spring=y-h+r
  poly(d,[(left,y),(left,spring),(cx-r+4,spring-r//2),(cx-r//2,spring-r+3),(cx,spring-r),(cx+r//2,spring-r+3),(cx+r-4,spring-r//2),(right,spring),(right,y)],shade(edge,-.28))
  for dx in (-1,1):
   rect(d,(cx+dx*r-4,spring,cx+dx*r+4,y),warm);line(d,[(cx+dx*r-3,spring),(cx+dx*r-3,y)],shade(warm,.3))
   for yy in range(spring+5,y,8):line(d,[(cx+dx*r-4,yy),(cx+dx*r+4,yy)],edge)
  for j in range(13):
   a=j*math.pi/12
   x=cx+round(math.cos(a)*r);yy=spring-round(math.sin(a)*r)
   diamond(d,x,yy,6,warm);line(d,[(x-3,yy-1),(x,yy-4)],shade(warm,.35))
 if region in ("forest","canopy"):
  # Sanctuary rooms are carved around the remains of giant roots; the
  # straight lintel and two side bays are choked with branching growth.
  arch(208,92,73,95)
  for cx in (67,349):
   poly(d,[(cx-31,95),(cx-33,69),(cx-19,40),(cx+1,24),(cx+20,39),(cx+31,72),(cx+26,95)],shade(edge,-.22))
   for xoff in (-25,-9,24):
    x=cx+xoff
    line(d,[(x,0),(x-4,26),(x+7,49),(x+3,73),(x-6,96)],shade(trim,-.10),8)
    line(d,[(x+1,0),(x-2,25),(x+9,48),(x+6,69)],shade(trim,.31),2)
    line(d,[(x+6,49),(x+21,39),(x+24,22)],trim,4)
    for yy in (23,38,51,72):
     poly(d,[(x,yy),(x+10,yy-6),(x+14,yy-3),(x+9,yy+2)],shade(mid,.26))
 elif region=="mirefen":
  arch(208,80,67,94)
  for cx in (72,344):
   arch(cx,45,52,91)
   poly(d,[(cx-40,81),(cx-22,78),(cx,82),(cx+20,78),(cx+39,82),(cx+39,94),(cx-40,94)],'4a8491')
   for x in range(cx-38,cx+32,13):line(d,[(x,84),(x+9,84)],'9ac8c2')
 elif region=="nivehold":
  # Ice cavern rather than masonry arches: serrated natural opening,
  # massive translucent columns and reflected facets.
  poly(d,[(155,95),(148,72),(159,38),(177,22),(194,27),(209,9),(226,28),(241,21),(257,43),(263,72),(258,95)],shade(edge,-.34))
  line(d,[(155,94),(149,72),(160,37),(178,23),(194,30),(209,10),(225,29),(241,22),(256,43),(263,72),(257,94)],'b5dbe7',4)
  for cx in (70,345):
   for x,h in [(cx-22,49),(cx,76),(cx+18,39)]:crystal(d,x,95,h,'a8d3e4')
 elif region=="underdeep":
  # Vault archive, recessed bookcases and glowing glyph panels.
  arch(208,56,64,94)
  for cx in (66,350):
   rect(d,(cx-43,22,cx+43,94),shade(trim,-.22));rect(d,(cx-38,27,cx+38,90),shade(edge,-.25))
   for yy in (36,54,72,90):
    rect(d,(cx-36,yy,cx+36,yy+3),warm)
    for j,x in enumerate(range(cx-33,cx+31,7)):
     h=8+(j%3)*3
     rect(d,(x,yy-h,x+4,yy-1),[mid,accent,ground,shade(accent,-.25)][(j+yy)%4])
     line(d,[(x+1,yy-h+1),(x+3,yy-h+1)],shade(accent,.3))
   for x in range(cx-24,cx+25,16):diamond(d,x,15,4,accent)
 elif region in ("kharholt","cinderfall"):
  # Industrial underground halls retain a tall functional central forge
  # with visible pipework and magma/lamp channels, not generic doorways.
  poly(d,[(147,95),(147,51),(158,35),(258,35),(269,51),(269,95)],shade(trim,-.23),edge)
  poly(d,[(167,95),(167,64),(178,53),(238,53),(249,64),(249,95)],shade(edge,-.28))
  for x in range(171,246,9):
   h=(x%5)*4+11
   poly(d,[(x-3,92),(x-3,90-h//2),(x,90-h),(x+4,87-h//3),(x+4,92)],'dd7142')
   poly(d,[(x,91),(x-1,90-h//2),(x+2,91)],'ffd47e')
  for cx in (72,344):
   rect(d,(cx-38,20,cx+38,94),shade(trim,.09));rect(d,(cx-34,24,cx+34,89),edge)
   for x in (cx-22,cx,cx+22):
    rect(d,(x-5,24,x+5,89),warm);line(d,[(x-3,25),(x-3,89)],shade(warm,.22),2)
    for yy in (38,65):rect(d,(x-7,yy,x+7,yy+3),shade(edge,.26))
   if region=="cinderfall":
    rect(d,(cx-33,82,cx+33,88),'b65b39');line(d,[(cx-33,83),(cx+33,83)],'f6b969',2)
 elif region in ("aurel","demon_citadel"):
  # Palace/citadel throne vestibule, one huge monumental door and
  # symmetrical fluted pillars with banners, not three repeated arches.
  arch(208,100,91,95)
  for cx in (52,92,324,364):
   rect(d,(cx-10,10,cx+10,95),warm)
   for xx in (cx-6,cx,cx+6):line(d,[(xx,13),(xx,91)],shade(wall,-.16),2)
   rect(d,(cx-14,6,cx+14,14),shade(warm,.16));rect(d,(cx-14,91,cx+14,96),warm)
  for cx in (72,344):
   poly(d,[(cx-13,20),(cx+13,20),(cx+13,65),(cx,78),(cx-13,65)],mid,edge)
   diamond(d,cx,47,8,accent);diamond(d,cx,47,4,shade(accent,.3))
 elif region=="galecrest":
  arch(208,80,73,95)
  for cx in (72,344):
   rect(d,(cx-33,24,cx+33,73),warm)
   rect(d,(cx-29,28,cx+29,69),'4789a1')
   for yy in (39,49,59):
    line(d,[(cx-28,yy),(cx-13,yy),(cx-9,yy-1),(cx+14,yy),(cx+27,yy)],'89c2ca')
   line(d,[(cx,27),(cx,70)],edge,3);line(d,[(cx-30,50),(cx+30,50)],edge,3)
 elif region=="black_march":
  arch(208,66,63,95)
  for cx in (72,344):
   poly(d,[(cx-31,95),(cx-32,57),(cx,24),(cx+32,57),(cx+31,95)],edge)
   for x,h in [(cx-24,42),(cx,57),(cx+24,34)]:crystal(d,x,95,h,accent)
 elif region=="mournglen":
  arch(208,69,65,95)
  for cx in (72,344):
   rect(d,(cx-37,38,cx+37,92),shade(edge,-.11))
   for j in range(3):
    x=cx+(j-1)*22
    rect(d,(x-7,57,x+7,90),warm);diamond(d,x,54,7,accent)
    line(d,[(x-4,70),(x+4,70)],shade(wall,-.3))
 else:
  arch(208,86,73,95);arch(76,60,51,92);arch(340,60,51,92)
 # A central regional seal, masonry lintel and rich relief detail.
 diamond(d,208,29,9,shade(accent,-.13));diamond(d,208,29,5,shade(accent,.26))
 for x in (126,290):
  rect(d,(x-9,30,x+9,93),warm);rect(d,(x-8,32,x-4,90),shade(warm,.28));rect(d,(x+5,32,x+9,90),shade(wall,-.18))
  rect(d,(x-13,28,x+13,35),warm);rect(d,(x-13,88,x+13,96),warm)
  for yy in range(39,88,11):line(d,[(x-8,yy),(x+8,yy)],shade(wall,-.19))
  if region in ['forest','canopy','mirefen']:
   line(d,[(x-17,93),(x-13,65),(x-3,52),(x-20,23)],'5b915e',3)
   for yy in range(36,91,8):poly(d,[(x-14,yy),(x-5,yy-3),(x-8,yy+2)],'7fb16d')
  else:
   diamond(d,x,50,5,accent)
 # Hand-painted thematic decoration independent of foreground movement.
 if region in ('forest','canopy','mirefen'):
  for x in (12,41,374,402):
   line(d,[(x,0),(x+6,29),(x-4,48),(x+2,75),(x-5,99)],shade(trim,-.12),6)
   for j in range(4):poly(d,[(x+1,17+j*17),(x+9,12+j*17),(x+11,19+j*17),(x+5,23+j*17)],shade(mid,.18))
 elif region in ('nivehold','underdeep','black_march'):
  for x,h in [(17,27),(37,14),(373,20),(402,38)]:crystal(d,x,95,h,accent)
  if region=='nivehold':
   for x in range(4,W,13):poly(d,[(x,0),(x+5,0),(x+2,12+(x%7))],shade(accent,.30))
 elif region in ('cinderfall','kharholt'):
  for x in (21,395):
   rect(d,(x-9,57,x+9,91),shade(trim,-.2));rect(d,(x-7,60,x+7,78),'52373f')
   poly(d,[(x-6,77),(x-4,65),(x,57),(x+3,65),(x+6,77)],'f0a65b')
   poly(d,[(x-3,77),(x,65),(x+3,77)],'ffe09d')
 elif region in ('demon_citadel','aurel','mournglen','sahir','galecrest'):
  for x in (22,394):
   poly(d,[(x-12,32),(x+12,32),(x+12,68),(x,75),(x-12,68)],shade(mid,.13),edge)
   line(d,[(x-12,32),(x+12,32)],accent,2);diamond(d,x,50,7,accent)
 for x in (50,366,163,253):
  rect(d,(x-4,51,x+4,68),edge)
  poly(d,[(x-3,62),(x-4,54),(x,47),(x+3,53),(x+4,61)],accent)
  rect(d,(x-1,56,x+1,61),shade(accent,.45))
 # Ground margin matches actual nearest-neighbour dungeon tile floor.
 rect(d,(0,95,W,H),shade(wall,-.11));line(d,[(0,95),(416,95)],warm,2)
 for x in range(0,W,18):line(d,[(x,97),(x-3,H)],shade(wall,-.26))
 return im
bank={};idx=0
def flush():
 global bank,idx
 if not bank:return
 (ROOT/f'battle_bank_{idx:02d}.json').write_text(json.dumps(bank,separators=(',',':')))
 bank={};idx+=1
for region in R:
 for variant,im in [('wilds',outdoor(region)),('dungeon',dungeon(region))]:
  out=io.BytesIO();im.save(out,format='PNG',optimize=True)
  item=base64.b64encode(out.getvalue()).decode('ascii')
  if sum(len(v) for v in bank.values())+len(item)>96000:flush()
  bank['battle_'+region+'_'+variant]=item
flush()
for p in ROOT.glob('battle_bank_*.json'):
 if int(p.stem.split('_')[-1])>=idx:p.unlink()
print(f'Packed 26 authored panoramas into {idx} portable banks')
if __name__=='__main__':
 sheet=Image.new('RGB',(W*2,H*4),'#304050')
 for i,area in enumerate(('forest','sahir','nivehold','aurel')):
  sheet.paste(outdoor(area),(0,H*i));sheet.paste(dungeon(area),(W,H*i))
 sheet.resize((W*3,H*6),Image.Resampling.NEAREST).save('/tmp/verdant-retro-battle-preview.png')
