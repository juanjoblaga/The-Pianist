"""Original hand-authored procedural pixels. No previous Pianist source or artwork is loaded."""
from PIL import Image, ImageDraw
from pathlib import Path
import random, math
random.seed(12305)
ROOT=Path(__file__).parent
OUT=ROOT/'assets'
OUT.mkdir(exist_ok=True)
P=dict(ink='#292733',dark='#343747',slate='#50556a',steel='#768397',blue='#a8b7cb',cream='#e5dcc3',ivory='#f6e5c4',gold='#e6b96b',goldshadow='#ba854a',wood='#a16f52',wood_hi='#c28f65',wood_d='#734d4b',sage='#78866b',sage_hi='#9caa85',green='#4e665c',green_dark='#394b47',pale='#fff1d2',rose='#cb8c85',skin='#d7a07f',skin_hi='#f0bd95',skin_shadow='#ae745e',hair='#5e3a34',hair_hi='#a26647',hair_shadow='#392c32',boots='#383340',jacket='#e5d4ba',jacket_mid='#bea68c',jacket_shade='#917969',dress='#c79d9b')
def col(k):return P.get(k,k)
def R(d,xy,color,outline=None,w=1):
 d.rectangle(tuple(map(int,xy)),fill=col(color),outline=col(outline) if outline else None,width=w)
def E(d,xy,color,outline=None):
 d.ellipse(tuple(map(int,xy)),fill=col(color),outline=col(outline) if outline else None)
def L(d,pts,color,w=1):d.line(pts,fill=col(color),width=w)
def poly(d,pts,c):d.polygon(pts,fill=col(c))

# 24x32 original, deliberately chunky and matching across actors. Direction order S SE E NE N NW W SW.
# Each walk frame uses truly alternating left/right steps; all frames align at feet y=30.
def character(kind,direction,frame,action='walk'):
 im=Image.new('RGBA',(24,32));d=ImageDraw.Draw(im)
 female=kind=='belen'; moving=action=='walk'; move_phase=(0,1,0,-1)[frame] if moving else 0
 stride=((0,-2,0,2)[frame] if moving else 0)
 side=direction in (2,6); back=direction in (4,3,5); semi=direction in (1,3,5,7)
 # stable 1px shadow under both characters, not baked scenery
 E(d,(5,29,19,31),'#242c32'+'88')
 # boots and legs alternate in position and bend; left vs right swap
 if direction in (2,6):
  L(d,[(11,23),(11+stride,28)],'ink',4)
  R(d,(10+stride,27,15+stride,30),'boots')
  L(d,[(14,22),(14-stride//2,29)],'wood_d',3)
  R(d,(12-stride//2,28,17-stride//2,30),'boots')
 else:
  R(d,(6+stride,23,11+stride,28),'ink')
  R(d,(13-stride,23,18-stride,28),'ink')
  R(d,(5+stride,27,11+stride,30),'boots')
  R(d,(12-stride,27,19-stride,30),'boots')
 # arms behind coat and shirt
 sw=(1,-1,0,1)[frame] if moving else 0
 skin='skin';face='skin_hi'
 if female:
  # coat body and puffy sleeve render in same proportions as male (frame 24x32)
  R(d,(3,15+move_phase,20,25+move_phase),'jacket_shade',outline='ink')
  R(d,(4,16+move_phase,19,24+move_phase),'jacket')
  R(d,(4,17+move_phase,7,23+move_phase),'jacket_mid')
  R(d,(16,17+move_phase,19,23+move_phase),'jacket_mid')
  R(d,(8,17+move_phase,15,23+move_phase),'dress')
  # tiny checks
  for x in (9,12,15):
   R(d,(x,23+move_phase,x+1,24+move_phase),'wood_d')
  # defining yellow tailor tape, continuous along jacket
  R(d,(7,16+move_phase,7,23+move_phase),'gold')
  R(d,(16,16+move_phase,16,23+move_phase),'gold')
  R(d,(2+sw,20+move_phase,4+sw,25+move_phase),'jacket_mid')
  R(d,(19-sw,20+move_phase,21-sw,25+move_phase),'jacket_mid')
  R(d,(2+sw,24+move_phase,4+sw,26+move_phase),'skin')
  R(d,(19-sw,24+move_phase,21-sw,26+move_phase),'skin')
 else:
  R(d,(3,16+move_phase,20,25+move_phase),'ink')
  R(d,(4,17+move_phase,19,24+move_phase),'dark')
  # open neck black collared shirt, contrast with exposed neck
  poly(d,[(9,16+move_phase),(12,20+move_phase),(15,16+move_phase)],'skin_shadow')
  L(d,[(7,17+move_phase),(10,20+move_phase)],'steel')
  L(d,[(16,17+move_phase),(13,20+move_phase)],'steel')
  R(d,(2+sw,18+move_phase,4+sw,24+move_phase),'dark')
  R(d,(19-sw,18+move_phase,21-sw,24+move_phase),'dark')
  R(d,(2+sw,24+move_phase,4+sw,26+move_phase),'skin')
  R(d,(19-sw,24+move_phase,21-sw,26+move_phase),'skin')
 # curl silhouette covers back and sides with different view
 if female:
  E(d,(3,2+move_phase,19,20+move_phase),'hair_shadow')
  E(d,(2,6+move_phase,9,20+move_phase),'hair')
  E(d,(14,6+move_phase,21,21+move_phase),'hair')
  for x,y in [(3,6),(6,3),(10,1),(14,2),(18,5),(2,11),(20,13),(4,16),(19,18)]:
   R(d,(x,y+move_phase,x+3,y+3+move_phase),'hair')
  for x,y in [(6,4),(12,3),(16,7),(4,12),(18,15)]:
   R(d,(x,y+move_phase,x+2,y+2+move_phase),'hair_hi')
 else:
  E(d,(3,3+move_phase,20,16+move_phase),'hair_shadow')
  for x,y in [(3,5),(5,3),(8,2),(12,2),(16,3),(19,6),(2,9),(20,10),(5,12),(17,13)]:
   R(d,(x,y+move_phase,x+3,y+3+move_phase),'hair')
  for x,y in [(5,4),(9,2),(14,5),(18,9),(7,10)]:
   R(d,(x,y+move_phase,x+2,y+2+move_phase),'hair_hi')
 # front face is smaller in profile, but all characters share same head bounds
 if not back:
  if side:
   x0,x1=(8,18) if direction==2 else (5,15)
  elif semi:
   x0,x1=(6,17) if direction in (1,3) else (5,17)
  else:x0,x1=5,18
  R(d,(x0,8+move_phase,x1,17+move_phase),'skin_shadow')
  R(d,(x0+1,8+move_phase,x1,16+move_phase),'skin_hi')
  if female:
   R(d,(x0-1,8+move_phase,x0+2,11+move_phase),'hair')
   R(d,(x1-2,7+move_phase,x1+1,10+move_phase),'hair')
  else:
   R(d,(x0-1,7+move_phase,x0+3,10+move_phase),'hair')
   R(d,(x1-3,7+move_phase,x1+1,10+move_phase),'hair')
  if side:
   ex=(x1-3 if direction==2 else x0+3)
   R(d,(ex,11+move_phase,ex+1,13+move_phase),'ink')
  else:
   if direction in (1,3):exs=[9,15]
   elif direction in (5,7):exs=[7,13]
   else:exs=[8,15]
   for ex in exs:R(d,(ex,11+move_phase,ex+1,13+move_phase),'ink')
  if female:
   R(d,(x0+2,14+move_phase,x0+2,14+move_phase),'rose')
  R(d,(x0+5,16+move_phase,x0+7,16+move_phase),'skin_shadow')
 else:
  # back no face: pixellated curls below nape
  R(d,(5,8+move_phase,19,17+move_phase),'hair')
  for x,y in [(5,10),(11,12),(16,11),(8,15)]:R(d,(x,y+move_phase,x+2,y+3+move_phase),'hair_hi')
 return im

def seated(kind):
 im=character(kind,0,0,'idle');d=ImageDraw.Draw(im)
 # Remove feet from original then create seated bent knees/shortened lower legs
 d.rectangle((2,21,22,31),fill=(0,0,0,0))
 if kind=='belen':
  R(d,(4,20,19,25),'jacket',outline='ink')
  R(d,(7,24,16,27),'dress')
 else:R(d,(5,20,19,25),'dark',outline='ink')
 R(d,(5,25,11,28),'boots');R(d,(13,25,19,28),'boots')
 # raised hand - same geometry/skin palette both chars
 R(d,(19,17,21,21),'skin')
 if kind=='belen':
  R(d,(21,17,22,18),'ivory')
 return im

def put_atlas(kind):
 atlas=Image.new('RGBA',(24*4,32*8));
 for direction in range(8):
  for frame in range(4):atlas.alpha_composite(character(kind,direction,frame), (frame*24,direction*32))
 atlas.save(OUT/(kind+'_walk.png'))
 seated(kind).save(OUT/(kind+'_sit.png'))
 character(kind,0,0,'idle').save(OUT/(kind+'_idle.png'))

for k in ('pianist','belen'):put_atlas(k)

# Pixel-portrait painted at identical palette density and proportional features for both chars.
def portrait(kind,expression='neutral'):
 female=kind=='belen'
 im=Image.new('RGBA',(96,96),col('dark'));d=ImageDraw.Draw(im)
 R(d,(4,4,91,91),'slate');R(d,(8,8,87,87),'#4a4b60')
 for x in (14,20,26,70,76,82): L(d,[(x,10),(x,85)],'#53566a')
 # clothing shoulders
 E(d,(2,72,93,125),'ink')
 E(d,(7,77,89,116),'jacket' if female else 'dark')
 R(d,(38,71,59,93),'skin_shadow');R(d,(40,69,57,90),'skin')
 if female:
  E(d,(23,17,75,82),'hair_shadow');E(d,(18,24,38,77),'hair');E(d,(64,22,81,80),'hair')
  for x,y in [(24,25),(29,18),(43,14),(56,15),(67,20),(71,31),(23,43),(26,60),(70,56),(19,48)]:
   R(d,(x,y,x+8,y+7),'hair')
  for x,y in [(27,25),(46,17),(58,24),(21,42),(69,49)]:R(d,(x,y,x+4,y+3),'hair_hi')
 else:
  E(d,(23,20,75,63),'hair_shadow')
  for x,y in [(21,26),(26,20),(35,15),(45,16),(55,18),(65,21),(71,28),(22,39),(66,38)]:
   R(d,(x,y,x+9,y+8),'hair')
  for x,y in [(26,25),(39,18),(54,22),(65,30)]:R(d,(x,y,x+5,y+4),'hair_hi')
 # face shape 42px wide, 50px high, same geometry both
 E(d,(29,26,68,77),'skin_shadow');E(d,(30,27,67,74),'skin_hi')
 # forehead curls, hair remains consistent
 R(d,(26,23,36,33),'hair');R(d,(51,20,67,31),'hair');R(d,(36,19,53,28),'hair')
 R(d,(34,38,42,39),'hair_shadow');R(d,(55,38,63,39),'hair_shadow')
 if expression=='happy':
  R(d,(35,44,41,46),'ink');R(d,(56,44,62,46),'ink')
  L(d,[(42,62),(47,65),(53,65),(57,61)],'skin_shadow',2)
 elif expression=='surprised':
  R(d,(35,43,41,49),'ink');R(d,(56,43,62,49),'ink')
  E(d,(46,59,54,67),'skin_shadow');E(d,(47,59,53,65),'ink')
 else:
  for ex in (37,57):
   R(d,(ex,44,ex+4,50),'ivory');R(d,(ex+1,45,ex+3,50),'ink')
  L(d,[(44,63),(55,63)],'skin_shadow',2)
  if expression=='thoughtful':L(d,[(36,40),(42,39)],'hair_shadow');L(d,[(55,39),(61,40)],'hair_shadow')
 # cheek and nose structure, matched tones
 R(d,(32,58,35,59),'rose');R(d,(62,58,64,59),'rose');R(d,(49,54,50,59),'skin_shadow')
 if female:
  R(d,(17,82,27,92),'jacket_mid');R(d,(69,82,79,92),'jacket_mid')
  R(d,(30,84,35,93),'gold');R(d,(61,84,66,93),'gold')
  R(d,(39,83,56,94),'dress')
 else:
  L(d,[(28,78),(42,93)],'steel',2);L(d,[(66,78),(54,93)],'steel',2)
 # top border matches UI theme
 d.rectangle((0,0,95,95),outline=col('goldshadow'),width=1)
 return im
for kind in ('pianist','belen'):
 for exp in ['neutral','happy','thoughtful','surprised']:
  portrait(kind,exp).save(OUT/f'{kind}_{exp}.png')

# Static environment: the same 16x16 tile cadence, line work, and palette for BOTH locations
W,H=320,180

def base_floor(kind):
 im=Image.new('RGB',(W,H),col('wood_d' if kind=='room' else 'green_dark'));d=ImageDraw.Draw(im)
 if kind=='room':
  R(d,(0,0,319,38),'dark');R(d,(0,39,319,55),'slate')
  for x in range(8,312,16):
   R(d,(x,12,x+14,29),'steel')
   R(d,(x+1,13,x+13,26),'slate')
   if x%32==8:R(d,(x+4,15,x+5,17),'gold')
  R(d,(0,54,319,60),'wood_d')
  R(d,(0,60,319,162),'wood')
  for y in range(64,163,16):
   for x in range(16,310,16):
    n=((x//16)*7+(y//16)*11)%5
    b=('wood','wood_hi','#b5805e','#b78562','#ab7759')[n]
    R(d,(x,y,x+15,y+15),b)
    L(d,[(x,y+15),(x+15,y+15)],'wood_d')
    L(d,[(x+15,y),(x+15,y+14)],'#8b614e')
    if n==0:L(d,[(x+3,y+4),(x+7,y+4)],'wood_hi')
  for x in (0,308):R(d,(x,38,x+11,161),'dark')
  R(d,(0,163,319,179),'dark')
  for x in range(0,320,16):R(d,(x,163,x+14,170),'slate')
  R(d,(143,159,177,179),'wood_d');R(d,(149,159,171,179),'slate')
  R(d,(152,167,168,173),'goldshadow')
  # floor rug
  R(d,(31,65,112,117),'green_dark');R(d,(35,69,108,113),'sage');
  for y in range(71,112,9): L(d,[(39,y),(103,y)],'green')
  # original sofa: same pixel/block language as world
  R(d,(40,68,102,92),'ink');R(d,(43,70,99,89),'steel')
  for x in (47,65,83):R(d,(x,73,x+13,86),'sage')
  R(d,(40,91,102,103),'ink');R(d,(43,92,99,100),'sage_hi')
  R(d,(39,69,46,99),'green_dark');R(d,(97,69,104,99),'green_dark')
  # piano background placed upper right
  R(d,(227,64,277,100),'ink');R(d,(230,66,274,96),'dark')
  R(d,(232,71,271,75),'steel')
  for x in range(233,272,4):R(d,(x,76,x+2,84),'ivory')
  for x in (237,245,253,261,269):R(d,(x,76,x+1,80),'ink')
  R(d,(234,88,269,95),'hair_shadow')
  # low table
  R(d,(130,91,178,112),'ink');R(d,(133,93,175,108),'wood_d');R(d,(136,95,172,105),'wood_hi')
  R(d,(149,99,158,103),'cream');R(d,(152,97,157,99),'gold')
  # wall plant and lamp
  R(d,(293,91,305,108),'wood_d');E(d,(290,79,307,98),'green');
  for x,y in [(291,81),(302,80),(296,73),(300,87),(291,90)]: R(d,(x,y,x+3,y+9),'sage_hi')
  R(d,(290,39,307,51),'goldshadow');R(d,(293,40,304,47),'gold')
  # small directional cues
  return im
 # courtyard: exactly the same 16px tiles + same shadow and lighting rules
 R(d,(0,0,319,36),'slate')
 for x in range(0,320,16):
  R(d,(x,0,x+14,36),'#63798a' if (x//16)%2 else 'steel')
  R(d,(x+2,5,x+11,19),'blue')
  R(d,(x+4,7,x+9,17),'slate')
 R(d,(0,36,319,42),'ink')
 R(d,(0,43,319,159),'#78866b')
 for y in range(45,161,16):
  for x in range(0,320,16):
   n=((x//16)*5+(y//16)*7)%4
   R(d,(x,y,x+15,y+15),['#89988c','#86978a','#829184','#89988f'][n])
   L(d,[(x,y+15),(x+15,y+15)],'#687a76')
   L(d,[(x+15,y),(x+15,y+14)],'#72857a')
   if n==1:R(d,(x+3,y+4,x+4,y+5),'blue')
 R(d,(0,161,319,179),'dark')
 for x in range(0,320,16): R(d,(x,162,x+13,170),'slate')
 R(d,(143,158,177,179),'green_dark');R(d,(150,159,170,174),'sage')
 # tree/planter geometry from same pixel primitives
 for x in (16,291):
  R(d,(x,39,x+10,89),'wood_d');R(d,(x+2,37,x+8,78),'hair')
  for ox,oy in [(-9,33),(3,21),(11,32),(-3,41)]:
   E(d,(x+ox,oy,x+ox+23,oy+20),'green_dark');E(d,(x+ox+2,oy+1,x+ox+20,oy+17),'green')
   R(d,(x+ox+5,oy+4,x+ox+8,oy+6),'sage_hi')
  R(d,(x-6,87,x+15,95),'wood_d');R(d,(x-4,85,x+13,91),'sage')
 # bench at 125..176 world position
 R(d,(113,69,188,76),'ink');R(d,(116,72,185,76),'wood_hi')
 R(d,(120,77,180,89),'ink');R(d,(122,79,178,84),'wood_hi')
 for x in (126,171): R(d,(x,88,x+5,100),'ink')
 # flower patches
 for xx,yy in [(44,127),(77,111),(238,99),(271,136)]:
  for dx,dy in [(0,0),(7,-4),(-4,-3),(5,6)]:
   R(d,(xx+dx,yy+dy,xx+dx+3,yy+dy+4),'green_dark')
   R(d,(xx+dx+1,yy+dy,xx+dx+1,yy+dy+1),'gold')
 # doorway scenic arch top center
 R(d,(142,23,178,51),'ink');R(d,(146,27,174,51),'wood_d')
 R(d,(150,32,170,51),'goldshadow');R(d,(153,34,168,51),'ivory')
 return im
for kind in ('room','courtyard'):
 base_floor(kind).save(OUT/(kind+'.png'))

# App icon is new and generated from same palette motifs
icon=Image.new('RGB',(192,192),col('dark'));d=ImageDraw.Draw(icon)
R(d,(17,17,174,174),'slate',outline='gold',w=7)
for i in range(5):
 R(d,(40+i*22,62,57+i*22,133),'ivory')
for i in (0,1,2):R(d,(56+i*33,63,69+i*33,108),'ink')
E(d,(93,34,127,68),'gold')
icon.save(OUT/'icon.png')
print('Generated',len(list(OUT.iterdir())),'brand-new original image assets.')
