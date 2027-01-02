"""The Pianist: New Beginning / M2. Original deterministic production art.
A single 2px-grid drawing language, a common pigment palette, 32px tiles,
48x64 eight-direction actor rigs and 192px dialogue paintings.
No external images or assets are loaded. All sprites, props and maps are drawn afresh.
"""
from PIL import Image,ImageDraw
from pathlib import Path
import math,random
random.seed(270102)
ROOT=Path(__file__).parent
OUT=ROOT/'assets'
(OUT/'tiles').mkdir(parents=True,exist_ok=True)
(OUT/'props').mkdir(parents=True,exist_ok=True)
P={
 'ink':'#272831','ink2':'#343340','slate':'#525b70','night':'#343b52','shad':'#485064','smoke':'#6d7886',
 'blue':'#8aa5ba','cream':'#e9dfc9','ivory':'#fff0d4','sun':'#ffd593','amber':'#e6b365',
 'amber_d':'#b77d4e','brick':'#8d574e','brick_hi':'#bb7464','wood':'#a77450',
 'wood_d':'#6c4a3e','wood_hi':'#c89163','wood_glow':'#e0ab72','teal':'#315c59',
 'teal_d':'#1f4647','teal_hi':'#527976','sage':'#7b9073','sage_hi':'#a2b28a',
 'leaf':'#517654','leaf_d':'#32543d','leaf_hi':'#85a46b','rug':'#8f827b',
 'rug_hi':'#b5a29b','bed_blue':'#477794','bed_hi':'#8fb3c1','bed_sh':'#2f506e',
 'plaid':'#b7898a','plaid_d':'#63464f','skin':'#daa181','skin_hi':'#f1bc94',
 'skin_d':'#ae6f5c','skin_light':'#ffd0a3','hair':'#694236','hair_hi':'#af6542',
 'hair_d':'#3e2e31','curl':'#803e2c','curl_hi':'#c56d42',
 'coat':'#ead9bd','coat_hi':'#fff0d5','coat_d':'#b5a28d','fur_sh':'#987f70',
 'gold':'#eaba3d','shoe':'#423642','metal':'#8597a1','glass':'#b6cad2',
 'street':'#7b8186','street_sh':'#525e65','stone':'#b4a39a','stone_hi':'#d0b9a2',
 'rose':'#c87f78','purple':'#625064','flower':'#edc06a'}

def C(c):return P.get(c,c)
def R(d,xy,c,outline=None,w=1):d.rectangle(tuple(map(int,xy)),fill=C(c),outline=C(outline) if outline else None,width=w)
def E(d,xy,c,outline=None,w=1):d.ellipse(tuple(map(int,xy)),fill=C(c),outline=C(outline) if outline else None,width=w)
def L(d,pts,c,w=1):d.line([(int(x),int(y)) for x,y in pts],fill=C(c),width=w)
def poly(d,pts,c):d.polygon(pts,fill=C(c))
def glow(im,centre,rad,color,alpha=0.25):
 # deliberately low-frequency illumination, composited beneath sharp pixel detail
 pass

def tile(pattern):
 im=Image.new('RGBA',(32,32),(0,0,0,0));d=ImageDraw.Draw(im)
 if pattern=='wood':
  R(d,(0,0,31,31),'wood')
  for y in (0,15,31):L(d,[(0,y),(31,y)],'wood_d',1)
  for x,y in [(0,0),(31,16),(15,0)]: R(d,(x,y,x+1,y+1),'wood_hi')
  for x,y,n in [(3,6,12),(18,11,7),(9,20,10),(19,26,9)]:L(d,[(x,y),(x+n,y)],'wood_hi')
  for x,y in [(4,9),(24,21)]:R(d,(x,y,x+1,y+1),'wood_d')
 elif pattern=='paving':
  R(d,(0,0,31,31),'street')
  L(d,[(0,31),(31,31)],'street_sh',2);L(d,[(31,0),(31,31)],'street_sh',2)
  L(d,[(1,0),(1,29)],'metal',1);L(d,[(1,1),(29,1)],'stone_hi')
  for x,y in [(5,6),(15,17),(25,4),(22,26)]:R(d,(x,y,x+2,y+2),'stone')
  for x,y in [(8,10),(20,21)]: L(d,[(x,y),(x+6,y)],'metal')
 elif pattern=='bath':
  R(d,(0,0,31,31),'stone_hi');R(d,(1,1,29,29),'stone')
  R(d,(5,6,7,8),'cream');R(d,(17,22,18,24),'rug_hi')
 elif pattern=='rug':
  R(d,(0,0,31,31),'rug');R(d,(1,1,30,30),'rug_hi')
  for x in range(4,32,8):
   for y in range(4,32,8):R(d,(x,y,x+2,y+2),'rug')
 elif pattern=='balcony':
  R(d,(0,0,31,31),'wood_d');R(d,(0,0,31,2),'wood_hi')
  for y in (14,30):L(d,[(0,y),(31,y)],'ink2')
  for x in (4,21):L(d,[(x,5),(x+8,5)],'wood_hi')
 im.save(OUT/'tiles'/f'{pattern}.png')
 return im
TILES={t:tile(t) for t in ('wood','paving','bath','rug','balcony')}

def make_prop(name,w,h,paint):
 im=Image.new('RGBA',(w,h),(0,0,0,0));paint(im,ImageDraw.Draw(im));im.save(OUT/'props'/f'{name}.png');return im

def woodtable(im,d):
 E(d,(3,46,87,56),'#22242f65')
 R(d,(12,19,79,49),'wood_d','ink',2);R(d,(15,18,76,43),'wood_hi','wood_d',2)
 for x in (24,57):R(d,(x,43,x+6,53),'wood_d')
 for y in (24,34):L(d,[(19,y),(74,y)],'wood_glow')
 E(d,(38,24,49,37),'ink');E(d,(39,24,48,33),'cream');R(d,(43,21,45,24),'amber')
 E(d,(56,23,71,36),'teal_d');E(d,(58,22,69,32),'sage');L(d,[(63,26),(65,17)],'leaf_d',2)
 for x,y in [(60,19),(66,16),(68,22)]:E(d,(x-3,y-3,x+3,y+3),'leaf')

def plant(im,d):
 E(d,(6,53,43,61),'#27283177')
 poly(d,[(12,35),(40,35),(37,55),(16,55)],'wood_d')
 R(d,(13,36,39,39),'wood_hi');L(d,[(17,43),(35,43)],'amber_d')
 for a in range(0,360,35):
  ar=math.radians(a);x=26+math.cos(ar)*16;y=32+math.sin(ar)*14
  poly(d,[(26,38),(int(x-4),int(y-4)),(int(x+4),int(y-5))], 'leaf_d' if a%2 else 'leaf')
  L(d,[(26,38),(x,y-3)],'sage_hi')
 for a in range(10,360,65):
  ar=math.radians(a); x=26+math.cos(ar)*12;y=27+math.sin(ar)*11
  E(d,(x-3,y-4,x+3,y+3),'leaf_hi')

def lamp(im,d):
 R(d,(19,18,22,69),'ink2');R(d,(18,18,23,21),'metal')
 E(d,(9,8,33,28),'amber_d');E(d,(11,10,31,26),'sun');E(d,(15,12,27,23),'ivory')
 E(d,(13,61,29,67),'#27283166')

def bed(im,d):
 # same hard edged ink/pixel shadow language as all props
 E(d,(6,109,137,123),'#27283173');R(d,(4,4,138,116),'wood_d','ink',3)
 R(d,(9,9,133,109),'wood_hi');R(d,(12,10,129,20),'wood_d')
 R(d,(12,22,130,105),'bed_sh','ink2',2)
 R(d,(17,23,125,94),'cream');R(d,(17,51,125,97),'bed_blue')
 for x in (20,70):
  R(d,(x,24,x+36,44),'ivory','metal',2)
  for cx in range(x+4,x+34,8):
   R(d,(cx,28,cx+3,31),'bed_blue');R(d,(cx+3,32,cx+6,35),'bed_hi')
 for x in range(18,122,16):
  for y in range(54,94,12):
   poly(d,[(x+6,y),(x+12,y+5),(x+6,y+10),(x,y+5)],'bed_hi')
   R(d,(x+6,y+4,x+7,y+6),'ivory')
 L(d,[(17,97),(125,97)],'bed_sh',3);R(d,(10,108,130,115),'wood_d')

def couch(im,d):
 E(d,(4,79,157,94),'#24242f6b')
 R(d,(8,9,154,87),'teal_d','ink',3)
 R(d,(12,12,149,51),'teal_hi','ink2',2)
 for x in range(15,145,39):
  R(d,(x,16,x+34,46),'teal','teal_d',2)
  L(d,[(x+4,18),(x+30,18)],'teal_hi')
 R(d,(12,45,149,80),'teal','teal_d',3)
 for x in (52,92):L(d,[(x,49),(x,77)],'teal_d',2)
 R(d,(6,12,22,84),'teal_d','ink',2);R(d,(141,12,157,84),'teal_d','ink',2)
 for x in (11,142):R(d,(x,81,x+7,90),'wood_d')
 poly(d,[(95,27),(119,28),(125,46),(102,47)],'bed_sh');L(d,[(99,30),(120,45)],'bed_hi',2)

def piano(im,d):
 E(d,(6,106,82,117),'#24242f88')
 R(d,(8,4,80,103),'ink','metal',2)
 R(d,(12,9,76,56),'ink2');L(d,[(13,11),(75,11)],'smoke',2)
 R(d,(12,57,77,82),'shad')
 for x in range(15,76,5):R(d,(x,60,x+3,80),'ivory')
 for x in (18,29,40,52,63,73):R(d,(x,59,x+3,71),'ink')
 R(d,(11,83,78,101),'ink2');L(d,[(14,89),(75,89)],'metal',1)
 R(d,(15,100,24,108),'ink');R(d,(64,100,73,108),'ink')
 # keys and music sheets visible on top
 R(d,(33,28,58,52),'cream','ink2',1);L(d,[(45,30),(45,51)],'metal',1)
 for y in (34,39,44):
  L(d,[(36,y),(43,y)],'smoke');L(d,[(48,y),(55,y)],'smoke')

def cabinet(im,d):
 E(d,(2,42,153,59),'#24242f72')
 R(d,(5,7,152,45),'wood_d','ink',3);R(d,(8,8,149,34),'cream')
 for x in (9,55,104):R(d,(x,35,x+41,49),'wood_hi','wood_d',2)
 for x in (26,75,125):R(d,(x,39,x+3,41),'ink2')
 R(d,(17,16,43,31),'ink2');R(d,(20,17,40,29),'slate')
 for x in (23,31,38):R(d,(x,19,x+1,26),'metal')
 R(d,(61,12,92,32),'metal','ink2',2);R(d,(64,15,89,29),'smoke')
 E(d,(74,16,81,23),'cream');R(d,(113,16,139,29),'wood_d')
 for x in (118,129):R(d,(x,17,x+5,23),'amber_d')

def shelf(im,d):
 E(d,(3,78,54,87),'#24242f55');R(d,(6,2,53,80),'wood_d','ink2',2)
 for y in (19,42,65):R(d,(10,y,49,y+4),'wood_hi')
 for y in (7,27,49):
  for x in (12,21,32,43):
   h=7+(x+y)%5;R(d,(x,y+h//3,x+5,y+h),'bed_sh' if x%2 else 'brick')
 R(d,(35,60,45,64),'gold')

PROPS={}
for name,w,h,fn in [
 ('sofa',166,96,couch),('bed',144,126,bed),('piano',88,119,piano),
 ('coffee_table',90,58,woodtable),('plant',52,66,plant),('lamp',44,76,lamp),
 ('kitchen',157,60,cabinet),('bookshelf',60,90,shelf)]:
 PROPS[name]=make_prop(name,w,h,fn)

def stamp(im,name,x,y):im.alpha_composite(PROPS[name],(int(x),int(y)))
def tilemap(im,pattern,xy,offset=(0,0)):
 x0,y0,x1,y1=xy
 for y in range(y0,y1,32):
  for x in range(x0,x1,32):im.alpha_composite(TILES[pattern],(x,y))

def flowers(d,x,y,seed=1):
 rng=random.Random(seed)
 for i in range(23):
  px=x+rng.randint(-22,22);py=y+rng.randint(-7,8)
  L(d,[(px,py+5),(px,py)],'leaf_d',2)
  E(d,(px-2,py-2,px+2,py+2),rng.choice(['flower','rose','ivory','purple']))

def brownstone(d,x,y,scale=1):
 # matching rectangular pixel language, perspective but not photorealistic
 w=round(100*scale);h=round(126*scale)
 R(d,(x,y,x+w,y+h),'brick','ink',3)
 for row in range(y+8,y+h-5,10):
  L(d,[(x+3,row),(x+w-3,row)],'wood_d')
  for bx in range(x+4+(row//10%2)*9,x+w-5,19):L(d,[(bx,row-9),(bx,row)],'brick_hi')
 for wy in range(y+16,y+h-18,34):
  for wx in range(x+13,x+w-11,28):
   R(d,(wx,wy,wx+18,wy+24),'ink2','wood_d',2)
   R(d,(wx+3,wy+3,wx+15,wy+20),'amber_d');R(d,(wx+4,wy+4,wx+14,wy+17),'sun')
   L(d,[(wx+10,wy+3),(wx+10,wy+20)],'wood_d',2)
   R(d,(wx-3,wy+23,wx+21,wy+26),'stone')

def foreground_canopy(d,x,y):
 # original stylized shrub pixel motifs, not a pasted image
 rng=random.Random(44+x+y)
 E(d,(x-23,y-13,x+58,y+34),'leaf_d')
 for i in range(22):
  xx=x+rng.randint(-20,53);yy=y+rng.randint(-12,33);sz=rng.choice([9,12,16,19])
  E(d,(xx,yy,xx+sz,yy+sz),rng.choice(['leaf','leaf_d','sage','leaf_hi']))
  if i%2==0:R(d,(xx+3,yy+3,xx+5,yy+5),'sage_hi')
 for i in range(8):
  xx=x+rng.randint(-8,50);yy=y+rng.randint(-7,18)
  R(d,(xx,yy,xx+3,yy+3),'amber')

def draw_apartment():
 im=Image.new('RGBA',(640,360),C('night'));d=ImageDraw.Draw(im)
 # Outside windows / New Islington facade: background only, no old images copied.
 for x in range(0,641,84):
  R(d,(x,0,x+80,84),'brick' if x%3 else 'wood_d')
  for y in range(5,70,26):
   for xx in range(x+10,x+75,25):
    R(d,(xx,y,xx+17,y+20),'ink2');R(d,(xx+3,y+2,xx+14,y+16),'amber_d')
    R(d,(xx+4,y+3,xx+13,y+15),'sun');L(d,[(xx+8,y+3),(xx+8,y+15)],'wood_d',2)
 # balcony at top (two distinct tile rows)
 for y in range(39,94,32):
  for x in range(50,594,32):im.alpha_composite(TILES['balcony'],(x,y))
 R(d,(47,35,595,40),'ink');R(d,(47,82,595,89),'ink2');R(d,(47,88,595,93),'metal')
 for x in range(58,595,23):R(d,(x,76,x+2,90),'shad')
 # planter: lacy shrub, two chairs, table and beanbag
 R(d,(82,40,120,59),'wood_d','ink2',2);E(d,(77,26,125,51),'leaf_d');foreground_canopy(d,91,28)
 R(d,(218,45,272,58),'wood_d','ink2',2);R(d,(219,41,271,46),'wood_hi');
 for cx in (224,260):R(d,(cx,58,cx+4,77),'wood_d')
 for cx in (285,315):
  R(d,(cx,46,cx+24,63),'wood_d','ink2',2);R(d,(cx+3,46,cx+20,61),'wood_hi')
  R(d,(cx+4,62,cx+7,77),'ink2');R(d,(cx+17,62,cx+20,77),'ink2')
 E(d,(478,45,549,78),'ink2');E(d,(482,41,546,72),'shad');E(d,(487,43,541,66),'rug')
 for x in range(70,591,52):
  R(d,(x,36,x+1,39),'amber');R(d,(x-1,39,x+2,44),'sun')
 # walls with consistent side walls and top crown
 R(d,(48,92,596,105),'ink');R(d,(52,93,592,100),'wood_d')
 R(d,(48,101,594,337),'wood_d');R(d,(51,103,592,331),'wood')
 tilemap(im,'wood',(64,108,576,332));d=ImageDraw.Draw(im)
 # wood variations and grain, intentional not a giant baked drawing
 for x in range(64,575,32):
  for y in range(108,328,32):
   if (x+y)//32%4==0:R(d,(x+4,y+6,x+21,y+7),'wood_hi')
 # slightly different warm illumination from the two main lamps
 # flat walls / room divisions, leave open traversal path
 R(d,(48,102,64,331),'ink2');R(d,(577,102,594,333),'ink2');
 L(d,[(64,107),(578,107)],'wood_glow',4)
 # room rug underneath sofa and coffee table
 R(d,(86,133,273,238),'rug','ink2',3)
 R(d,(93,140,266,231),'rug_hi','rug',2)
 for y in (146,223):L(d,[(101,y),(260,y)],'rug',3)
 for x in range(100,265,14):R(d,(x,144,x+4,148),'cream');R(d,(x,223,x+4,227),'cream')
 # bedroom rug
 R(d,(433,132,579,243),'rug','ink2',2);R(d,(438,137,574,239),'rug_hi')
 # kitchen runs along lower left
 stamp(im,'kitchen',65,257)
 stamp(im,'bookshelf',67,160)
 stamp(im,'sofa',100,132)
 stamp(im,'coffee_table',155,184)
 stamp(im,'piano',338,115)
 # piano bench in front, player can use
 R(d,(321,220,371,229),'ink2');R(d,(325,215,367,224),'shad','ink',2)
 for x in (330,360):R(d,(x,224,x+5,235),'ink')
 stamp(im,'bed',441,122)
 stamp(im,'plant',559,178);stamp(im,'plant',100,81)
 stamp(im,'lamp',222,93)
 # framed artwork and wall lights
 R(d,(269,108,308,138),'ink','amber_d',3);R(d,(275,114,301,132),'bed_sh')
 for cx,cy in [(283,121),(294,117),(288,128)]:R(d,(cx,cy,cx+3,cy+4),'amber')
 R(d,(547,104,574,123),'ink','wood_hi',2);R(d,(551,107,570,118),'sun')
 # dining table & chairs, feet as blocking objects
 for x,y in [(247,234),(303,235),(246,294),(302,294)]:
  R(d,(x,y,x+19,y+14),'ink2');R(d,(x+3,y+2,x+16,y+11),'rug')
 R(d,(239,247,324,293),'wood_d','ink',3);R(d,(245,250,318,286),'wood_hi')
 for y in (253,279):L(d,[(249,y),(315,y)],'wood_glow')
 E(d,(271,253,291,272),'ink2');E(d,(273,253,289,267),'sage')
 for a in range(0,360,45):
  tx=282+math.cos(math.radians(a))*9;ty=258+math.sin(math.radians(a))*6
  E(d,(tx-3,ty-4,tx+3,ty+2),'leaf_hi')
 R(d,(303,268,310,277),'ink2');E(d,(304,267,309,274),'cream')
 # bathroom with separately generated bath tiles and fittings, same perspective
 R(d,(434,242,594,333),'ink');R(d,(440,246,589,327),'stone_hi')
 tilemap(im,'bath',(448,250,576,318));d=ImageDraw.Draw(im)
 R(d,(439,244,589,251),'ink2');R(d,(439,317,589,333),'ink2');
 R(d,(443,252,472,297),'metal','ink2',3);R(d,(448,255,469,292),'cream');
 E(d,(452,264,464,278),'ivory');R(d,(459,255,464,260),'shad')
 R(d,(480,251,519,279),'ink2');R(d,(484,251,515,275),'ivory');E(d,(489,257,510,266),'smoke');
 R(d,(527,250,578,310),'metal','ink2',2);R(d,(531,253,575,304),'glass');
 R(d,(533,258,543,301),'blue');E(d,(556,256,567,266),'metal');
 # plants and kitchen accents in foreground but always on map layer, no invisible occluding patches
 for xx,yy in [(102,253),(207,266),(566,213)]:
  if yy!=213:
   E(d,(xx-9,yy-6,xx+8,yy+7),'leaf_d');E(d,(xx-6,yy-11,xx+6,yy+1),'leaf_hi')
 # dark perimeter and main doorway
 R(d,(44,332,597,346),'ink2');R(d,(300,330,350,354),'wood_d','ink',3)
 R(d,(304,332,346,352),'wood_hi');R(d,(308,337,341,345),'sage')
 for x in range(311,340,7):L(d,[(x,338),(x+3,342)],'wood_d')
 for x in range(55,581,64):R(d,(x,343,x+38,347),'shad')
 im.convert('RGB').save(OUT/'room.png')
 return im

def draw_courtyard():
 im=Image.new('RGBA',(640,360),C('night'));d=ImageDraw.Draw(im)
 # New Islington skyline all in the same constrained hand-drawn pixel visual language
 R(d,(0,0,639,94),'night');R(d,(0,0,639,48),'shad')
 for i in range(8):
  x=i*82+(i%3)*7-8;h=80+(i*7)%29
  brownstone(d,x,94-h,0.75)
 R(d,(0,91,639,105),'leaf_d')
 for x in range(-20,660,64):foreground_canopy(d,x,88)
 # fence, a real piece of geometry, behind characters
 R(d,(32,109,608,119),'ink2');R(d,(32,116,608,120),'metal')
 for x in range(39,604,22):R(d,(x,117,x+3,174),'shad')
 R(d,(32,168,608,173),'ink2');R(d,(36,171,603,175),'metal')
 tilemap(im,'paving',(32,174,608,338));d=ImageDraw.Draw(im)
 # track edge at top of platform, NOT a walkable foreground patch
 R(d,(32,171,607,181),'stone_hi');L(d,[(32,178),(607,178)],'street_sh',3)
 R(d,(32,306,608,315),'street_sh');L(d,[(32,309),(608,309)],'stone_hi',2)
 # tram seen at the same shallow top-down projection as props, not photo-side view
 R(d,(431,99,608,184),'ink','metal',3);R(d,(438,104,607,164),'sun')
 R(d,(455,110,610,132),'blue');R(d,(445,132,607,159),'amber')
 for x in range(471,593,39):
  R(d,(x,110,x+33,130),'ink2');R(d,(x+3,112,x+30,128),'bed_sh')
  L(d,[(x+16,112),(x+16,128)],'metal',2)
 R(d,(440,144,607,155),'amber_d');R(d,(440,162,606,183),'metal')
 R(d,(447,169,462,180),'sun')
 for x in (471,518,564):R(d,(x,182,x+29,189),'ink2')
 # tram stop shelter at left center, with glass and individual bench tiles
 R(d,(104,115,314,129),'ink2');R(d,(108,110,312,124),'metal')
 R(d,(112,115,308,120),'cream')
 for x in (119,294):R(d,(x,123,x+5,224),'ink2')
 R(d,(122,131,294,211),'glass');R(d,(126,134,289,208),'smoke')
 for x in range(132,182,14):
  for y in range(148,205,15):E(d,(x,y,x+7,y+7),'gold')
 L(d,[(122,212),(294,212)],'ink2',3)
 R(d,(142,193,271,202),'wood_hi','ink2',2)
 R(d,(147,182,265,194),'wood_d','ink2',2)
 for x in (155,203,247):R(d,(x,201,x+5,218),'ink2')
 # ticket machine, blue signal with printed amber indicator
 R(d,(326,150,365,218),'ink','metal',2)
 R(d,(330,154,361,186),'bed_sh');R(d,(334,158,358,176),'shad')
 R(d,(336,178,355,182),'amber');R(d,(333,189,357,204),'metal')
 for x in (336,344,352):R(d,(x,195,x+4,198),'ivory')
 # sign post and lamp
 R(d,(58,134,83,205),'ink2');R(d,(65,130,103,151),'gold')
 R(d,(67,133,100,148),'amber_d');R(d,(70,138,94,141),'ivory')
 for x in (64,80):R(d,(x,151,x+3,207),'metal')
 R(d,(372,91,377,211),'ink');E(d,(362,82,387,109),'metal');E(d,(368,84,382,98),'sun')
 # below street flowers remain behind characters; no solid raised foreground patches
 for xx,yy in [(59,319),(89,324),(545,319),(580,317),(402,331)]:flowers(d,xx,yy,seed=xx)
 R(d,(31,324,609,334),'ink2');R(d,(31,329,609,335),'metal')
 # gate to apartment at bottom center same shape as bedroom room exit
 R(d,(289,330,353,358),'wood_d','ink',3);R(d,(296,333,348,355),'wood_hi')
 for x in range(300,342,8):L(d,[(x,338),(x+3,343)],'wood_d')
 im.convert('RGB').save(OUT/'courtyard.png')
 return im

ROOM=draw_apartment();COURT=draw_courtyard()

# COMMON RIG: both characters conform to 48x64 frames, 6-frame 8-direction
# S, SE, E, NE, N, NW, W, SW. Same head/footbox, posture, lighting, no glued-on masks.
FRAME_W,FRAME_H,STRIDE_FRAMES=48,64,6

def actor(kind,direction,frame=0,mode='walk'):
 belen=(kind=='belen');front=direction in (0,1,7);rear=direction in (3,4,5)
 right=direction in (1,2,3);left=direction in (5,6,7)
 side=direction in (2,6)
 s=[0,3,5,0,-3,-5][frame] if mode=='walk' else 0
 bob=[0,-1,0,1,0,-1][frame] if mode=='walk' else 0
 swing=[0,2,3,0,-2,-3][frame] if mode=='walk' else 0
 im=Image.new('RGBA',(FRAME_W,FRAME_H),(0,0,0,0));d=ImageDraw.Draw(im)
 # contact shadow stays anchored to feet
 E(d,(9,58,39,63),'#1c243088')
 # hair bulk, drawn behind upper torso, not a helmet shared with the pianist
 if belen:
  E(d,(5,2+bob,43,48+bob),'hair_d');E(d,(8,3+bob,40,47+bob),'curl')
  for x,y in [(7,9),(6,20),(6,34),(11,43),(36,9),(40,22),(38,39),(31,44),(15,2),(28,1)]:
   E(d,(x,y+bob,x+7,y+9+bob),'curl')
   if (x+y)%3: E(d,(x+2,y+2+bob,x+5,y+5+bob),'curl_hi')
 else:
  E(d,(7,3+bob,41,38+bob),'hair_d')
  for i,(x,y) in enumerate([(7,7),(9,2),(17,0),(26,1),(34,5),(37,12),(7,17),(13,22),(33,21),(19,5),(26,14)]):
   E(d,(x,y+bob,x+8,y+8+bob),'hair' if i%2 else 'hair_d')
   R(d,(x+2,y+1+bob,x+5,y+3+bob),'hair_hi')
 # geometric rig common for both, legs alternate by 5px in the SIX-frame cycle
 if side:
  # side directions: one foot extends horizontally on each alternating half, visible two legs
  f=(1 if right else -1)
  for depth,dx in [(0,-s),(1,s)]:
   ax=23+f*dx+(depth*3)
   R(d,(ax-4,44+bob,ax+3,56+bob),'shoe' if not belen else 'coat_d','ink2',2)
   R(d,(ax-6+f*int(s/2),55+bob,ax+4+f*int(s/2),60+bob),'shoe' if not belen else 'coat','ink2',1)
 else:
  for i,(bx,st) in enumerate([(13,s),(28,-s)]):
   x=bx+st//2
   if belen:
    R(d,(x-1,45+bob,x+7,56+bob),'coat','coat_d',1)
    R(d,(x-2,56+bob+max(0,st//3),x+8,61+bob+max(0,st//3)),'coat_hi','ink2',1)
    for sy in (49,54):L(d,[(x+1,sy+bob),(x+6,sy+bob+1)],'fur_sh')
   else:
    R(d,(x,44+bob,x+8,57+bob),'ink2','ink',1)
    R(d,(x-1,56+bob+max(0,st//3),x+9,62+bob+max(0,st//3)),'shoe','ink',1)
 # torso: outfit adapted to same pelvis and foot rigs
 if belen:
  # short pink checked skirt, visible below light coat; yellow measuring tape
  poly(d,[(15,37+bob),(33,37+bob),(36,49+bob),(12,49+bob)],'plaid_d')
  R(d,(14,42+bob,34,46+bob),'plaid')
  for px in (16,24,32):L(d,[(px,40+bob),(px,48+bob)],'plaid_d',2)
  for py in (42,47):L(d,[(15,py+bob),(34,py+bob)],'skin_d')
  poly(d,[(10,24+bob),(38,24+bob),(40,43+bob),(9,43+bob)],'coat_d')
  R(d,(12,25+bob,36,41+bob),'coat','fur_sh',1)
  R(d,(19,26+bob,29,39+bob),'cream')
  L(d,[(19,29+bob),(24,35+bob),(29,29+bob)],'rose',2)
  # puffy sleeves deliberately share upper-arm pivot with male character
  R(d,(6-swing//2,25+bob,14-swing//2,42+bob),'coat_d','ink',1)
  R(d,(7-swing//2,26+bob,14-swing//2,41+bob),'coat')
  R(d,(35+swing//2,25+bob,42+swing//2,42+bob),'coat_d','ink',1)
  R(d,(35+swing//2,26+bob,41+swing//2,41+bob),'coat')
  E(d,(9-swing//2,22+bob,16-swing//2,30+bob),'coat_hi')
  E(d,(33+swing//2,22+bob,41+swing//2,30+bob),'coat_hi')
  # warm face and yellow tape always two continuous, distinctive strips
  R(d,(17,30+bob,19,45+bob),'gold');R(d,(31,30+bob,33,45+bob),'gold')
  for y in (35,39,43):
   R(d,(18,y+bob,18,y+1+bob),'wood_d');R(d,(32,y+bob,32,y+1+bob),'wood_d')
  R(d,(9-swing//2,42+bob,13-swing//2,46+bob),'skin')
  R(d,(36+swing//2,42+bob,40+swing//2,46+bob),'skin')
 else:
  poly(d,[(11,25+bob),(37,25+bob),(40,46+bob),(8,46+bob)],'ink')
  R(d,(12,26+bob,36,43+bob),'ink2');R(d,(14,28+bob,34,41+bob),'shad')
  R(d,(8-swing//2,27+bob,14-swing//2,44+bob),'ink2','ink',1)
  R(d,(34+swing//2,27+bob,40+swing//2,44+bob),'ink2','ink',1)
  R(d,(9-swing//2,43+bob,14-swing//2,47+bob),'skin')
  R(d,(34+swing//2,43+bob,39+swing//2,47+bob),'skin')
  # open-neck charcoal shirt, subtle folded collar and waist line
  poly(d,[(19,27+bob),(24,33+bob),(28,27+bob)],'skin_d')
  L(d,[(16,28+bob),(22,34+bob)],'smoke',2);L(d,[(32,28+bob),(26,34+bob)],'smoke',2)
  R(d,(16,44+bob,33,45+bob),'wood_d');R(d,(24,44+bob,27,46+bob),'gold')
 # head volume, same proportions; long curls persist around Belén face
 if not rear or direction==4:
  if rear:
   E(d,(9,7+bob,39,34+bob),'hair_d' if not belen else 'curl')
   for xx,yy in [(12,13),(22,11),(31,17),(16,25)]:E(d,(xx,yy+bob,xx+9,yy+7+bob),'hair' if not belen else 'curl_hi')
  else:
   face_x=12 if side else (10 if left else 11)
   face_w=24 if side else 28
   E(d,(face_x-1,10+bob,face_x+face_w+1,35+bob),'skin_d','ink2',1)
   E(d,(face_x,10+bob,face_x+face_w,32+bob),'skin_hi')
   # cheeks shade, rounded and consistent
   E(d,(face_x+1,25+bob,face_x+8,31+bob),'skin')
   E(d,(face_x+face_w-8,25+bob,face_x+face_w-1,31+bob),'skin')
   if belen:
    R(d,(face_x-2,9+bob,face_x+7,16+bob),'curl')
    E(d,(face_x+face_w-4,8+bob,face_x+face_w+3,18+bob),'curl')
    R(d,(face_x+7,6+bob,face_x+20,10+bob),'curl')
   else:
    R(d,(face_x-1,9+bob,face_x+5,16+bob),'hair')
    R(d,(face_x+7,7+bob,face_x+face_w,11+bob),'hair')
   if side:
    ix=face_x+face_w-8 if right else face_x+6
    R(d,(ix-3,19+bob,ix+4,20+bob),'hair_d')
    R(d,(ix,21+bob,ix+2,25+bob),'ink')
   else:
    shift=2 if right else (-2 if left else 0)
    for xx in (face_x+7+shift,face_x+18+shift):
     R(d,(xx-4,18+bob,xx+4,20+bob),'hair_d')
     R(d,(xx-1,22+bob,xx+3,26+bob),'ivory')
     R(d,(xx+1,22+bob,xx+3,26+bob),'ink')
   # smile/determined mouth and center nose
   R(d,(face_x+face_w//2-1,25+bob,face_x+face_w//2,27+bob),'skin_d')
   L(d,[(face_x+10,30+bob),(face_x+17,30+bob)],'skin_d',1)
   if belen:
    for ix,iy in [(face_x+4,25),(face_x+8,28),(face_x+face_w-7,28)]:
     R(d,(ix,iy+bob,ix+1,iy+bob),'rose')
    R(d,(face_x+4,29+bob,face_x+5,30+bob),'hair_d')
 else:
  E(d,(9,8+bob,39,34+bob),'hair_d' if not belen else 'curl')
 if belen:
  # final long hair locks over the jacket, different side geometry per direction
  for x,y in [(7,30),(38,31),(10,37),(34,39)]:
   E(d,(x-3,y+bob,x+4,y+11+bob),'curl')
   L(d,[(x,y+2+bob),(x+2,y+8+bob)],'curl_hi',1)
  # light fur above coat, in front of hair but not face
  for x,y in [(9,25),(12,28),(37,27),(34,29)]:
   R(d,(x,y+bob,x+5,y+2+bob),'coat_hi')
 return im


def sit_sprite(kind):
 # The shared seated rig reuses character geometry and redraws knees and boots
 im=actor(kind,0,0,'idle');d=ImageDraw.Draw(im)
 d.rectangle((7,43,41,63),fill=(0,0,0,0))
 if kind=='belen':
  R(d,(8,42,39,51),'coat_d','ink',1)
  R(d,(12,43,34,52),'plaid')
  for x in (17,25,32):L(d,[(x,44),(x,51)],'plaid_d',2)
  R(d,(13,52,24,59),'coat_hi','ink2');R(d,(27,52,39,59),'coat_hi','ink2')
  R(d,(10,55,25,62),'coat','ink2');R(d,(27,55,43,62),'coat','ink2')
 else:
  R(d,(10,42,36,52),'ink2','ink',1)
  R(d,(9,50,24,57),'shad','ink',1);R(d,(25,50,42,57),'shad','ink',1)
  R(d,(9,55,26,62),'shoe','ink');R(d,(25,55,43,62),'shoe','ink')
 return im

def atlas(kind):
 sheet=Image.new('RGBA',(FRAME_W*STRIDE_FRAMES,FRAME_H*8),(0,0,0,0))
 for direction in range(8):
  for fr in range(STRIDE_FRAMES):
   sheet.alpha_composite(actor(kind,direction,fr),(fr*FRAME_W,direction*FRAME_H))
 sheet.save(OUT/f'{kind}_walk.png')
 idle_sheet=Image.new('RGBA',(FRAME_W,FRAME_H*8),(0,0,0,0))
 for direction in range(8): idle_sheet.alpha_composite(actor(kind,direction,0,'idle'),(0,direction*FRAME_H))
 idle_sheet.save(OUT/f'{kind}_idle.png')
 sit_sprite(kind).save(OUT/f'{kind}_sit.png')

atlas('pianist');atlas('belen')

# Matching portrait construction at 96 art pixels, nearest-upscaled to 192.
# Facial features intentionally derive from in-world character shapes and palette.
def portrait(kind,expression):
 belen=(kind=='belen');im=Image.new('RGBA',(96,96),C('night'));d=ImageDraw.Draw(im)
 R(d,(1,1,94,94),'shad','amber_d',2)
 R(d,(5,5,90,90),'purple' if belen else 'night')
 for x in range(9,88,9):
  L(d,[(x,7),(x-8,88)],'shad' if x%2 else 'purple')
 # shoulders, canonical coat/shirt shape
 E(d,(4,66,92,122),'ink')
 E(d,(9,71,87,123),'coat_d' if belen else 'ink2')
 R(d,(37,68,59,93),'skin_d');R(d,(39,67,57,90),'skin')
 if belen:
  E(d,(10,14,87,92),'hair_d')
  E(d,(15,13,85,87),'curl')
  for i,(x,y) in enumerate([(10,25),(14,17),(24,10),(38,7),(51,9),(65,11),(75,17),(79,29),(9,44),(11,59),(12,72),(18,84),(76,69),(81,49),(67,82)]):
   E(d,(x,y,x+13,y+15),'curl' if i%3 else 'hair_d')
   E(d,(x+3,y+1,x+10,y+7),'curl_hi' if i%2 else 'hair_hi')
 else:
  E(d,(17,16,79,67),'hair_d')
  for i,(x,y) in enumerate([(17,24),(20,18),(28,12),(39,10),(50,11),(61,15),(69,21),(72,32),(18,37),(29,17),(56,21)]):
   E(d,(x,y,x+12,y+13),'hair_d' if i%3==0 else 'hair')
   L(d,[(x+4,y+4),(x+8,y+3)],'hair_hi',2)
 # face with jaw curve (same character eye-spacing and overall head to torso ratio)
 E(d,(24,23,74,79),'skin_d','ink2',1)
 E(d,(27,25,71,75),'skin_hi')
 E(d,(27,35,70,71),'skin')
 E(d,(32,30,68,73),'skin_hi')
 # gentle face contour
 R(d,(31,64,36,69),'skin_d');R(d,(64,63,68,69),'skin_d')
 # hairline and forehead curls are identity specific
 if belen:
  for x,y in [(23,23),(30,17),(40,13),(51,15),(62,20),(68,27)]:
   E(d,(x,y,x+12,y+10),'curl')
   L(d,[(x+2,y+4),(x+8,y+2)],'curl_hi',2)
  for x,y in [(16,47),(19,59),(74,46),(76,62),(15,74)]:
   E(d,(x,y,x+10,y+15),'curl');L(d,[(x+3,y+4),(x+6,y+9)],'curl_hi',2)
 else:
  for x,y in [(24,22),(35,18),(47,18),(61,24),(23,33)]:
   E(d,(x,y,x+11,y+9),'hair');L(d,[(x+3,y+3),(x+8,y+3)],'hair_hi')
 # eyebrows, eyes with coherent palette
 emotion=expression
 if emotion=='angry':
  L(d,[(33,43),(44,46)],'hair_d',3);L(d,[(56,46),(68,42)],'hair_d',3)
 elif emotion=='surprised':
  L(d,[(32,40),(44,39)],'hair_d',2);L(d,[(57,39),(69,40)],'hair_d',2)
 else:
  L(d,[(32,43),(44,42)],'hair_d',3);L(d,[(57,42),(69,43)],'hair_d',3)
 if emotion in ('happy','laughing'):
  for x in (38,61):
   L(d,[(x-5,52),(x,49),(x+5,52)],'hair_d',2)
 else:
  for x in (38,61):
   E(d,(x-6,47,x+7,56),'ivory')
   E(d,(x-2,47,x+4,56),'ink2')
   R(d,(x,48,x+2,50),'ivory')
   L(d,[(x-6,49),(x+6,49)],'hair_d',1)
 # rounded nose, cheek flush, skin pores / freckles
 L(d,[(49,53),(48,60),(51,61)],'skin_d')
 for x,y in [(30,59),(35,62),(64,61),(68,58)]:
  E(d,(x,y,x+4,y+2),'rose')
 if belen:
  for x,y in [(31,55),(34,57),(40,59),(62,59),(66,56),(67,60),(45,60)]:R(d,(x,y,x+1,y+1),'skin_d')
  R(d,(31,66,32,67),'hair_d')
 # mouths
 if emotion=='surprised':
  E(d,(45,66,56,78),'skin_d');E(d,(47,68,54,76),'ink')
 elif emotion in ('happy','laughing'):
  L(d,[(42,68),(47,72),(55,72),(59,67)],'skin_d',2)
  if emotion=='laughing':R(d,(46,70,56,73),'ivory')
 elif emotion=='angry':L(d,[(43,72),(48,68),(57,68)],'skin_d',2)
 else:L(d,[(44,71),(57,71)],'skin_d',2)
 # over-the-shoulder outfit references rebuilt from palette, not pasted
 if belen:
  E(d,(5,79,37,106),'fur_sh');E(d,(8,77,40,105),'coat_hi')
  E(d,(60,77,94,110),'fur_sh');E(d,(60,79,90,109),'coat_hi')
  R(d,(36,80,40,95),'gold');R(d,(60,80,63,95),'gold')
  for py in (82,87,92):R(d,(38,py,39,py+1),'wood_d');R(d,(61,py,62,py+1),'wood_d')
  R(d,(40,81,59,95),'cream')
  for x in (42,50,56):L(d,[(x,83),(x+2,89)],'rose')
  if emotion=='smoking':
   L(d,[(56,72),(72,64)],'ivory',3);R(d,(72,62,75,64),'amber_d');
   for x,y in [(77,57),(79,50),(76,43)]:R(d,(x,y,x+2,y+2),'glass')
 else:
  poly(d,[(35,77),(47,91),(26,94)],'ink2');poly(d,[(64,77),(53,92),(76,94)],'ink2')
  L(d,[(34,78),(43,91)],'smoke',2);L(d,[(66,78),(57,91)],'smoke',2)
 # small canvas border consistent across every expression
 d.rectangle((0,0,95,95),outline=C('amber_d'),width=1)
 up=im.resize((192,192),Image.Resampling.NEAREST)
 up.save(OUT/f'{kind}_{expression}.png')
 return up

for k in ('pianist','belen'):
 for exp in ('neutral','happy','thoughtful','surprised','angry'):
  portrait(k,exp)
portrait('belen','smoking')

# simple native icon generated at the SAME pixel size/colors
icon=Image.new('RGB',(192,192),C('ink'));d=ImageDraw.Draw(icon)
R(d,(12,12,179,179),'shad','amber',6);R(d,(26,27,166,164),'ink2')
for i in range(6):
  R(d,(36+i*19,61,49+i*19,143),'ivory','metal',2)
for i in (0,1,3,4):R(d,(46+i*19,61,52+i*19,104),'ink')
E(d,(73,26,118,55),'amber')
icon.save(OUT/'icon.png')
print('M2:',len(list(OUT.glob('*.png'))),'world/characters/portraits +',len(PROPS),'modular props and',len(TILES),'tile primitives.')
