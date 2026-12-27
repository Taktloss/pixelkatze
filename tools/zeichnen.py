#!/usr/bin/env python3
"""Zeichnet alle Bilder der Pixel-Katze und die Vorschau fuer die README. Braucht nur Pillow."""
from pathlib import Path
from PIL import Image
BASIS=Path(__file__).resolve().parent.parent
BILDER=BASIS/'package/contents/images'
W,H=28,20
C={'g':(150,158,176),'d':(104,111,130),'w':(245,243,238),'p':(240,140,155),'e':(120,220,130),'k':(38,36,50),'c':(40,180,175),'z':(190,210,255),'y':(250,205,80),'r':(222,84,96),'R':(160,46,66),'h':(246,140,146)}
OUT=C['k']
class F:
    def __init__(s): s.a={}; s.o={}
    def px(s,c,*pts):
        for x,y in pts: s.a[(x,y)]=c
    def r(s,c,x0,y0,x1,y1,rund=False):
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                if rund and x in(x0,x1) and y in(y0,y1): continue
                s.a[(x,y)]=c
    def frei(s,c,*pts):
        for q in pts: s.o[q]=c
    def bild(s):
        im=Image.new('RGBA',(W,H))
        rand={(x+i,y+j) for x,y in s.a for i,j in((1,0),(-1,0),(0,1),(0,-1))}-set(s.a)
        for q in rand:
            if 0<=q[0]<W and 0<=q[1]<H: im.putpixel(q,OUT+(255,))
        for d in(s.a,s.o):
            for q,c in d.items():
                if 0<=q[0]<W and 0<=q[1]<H: im.putpixel(q,C[c]+(255,))
        return im
def kopf(f,x,y,auge='auf'):
    # Kopf 8x6, Blick nach rechts; Ohren oben
    f.r('g',x,y,x+7,y+5,True)
    f.px('g',(x,y-1),(x+1,y-1),(x,y-2),(x+5,y-1),(x+6,y-1),(x+6,y-2)); f.px('p',(x+1,y-1),(x+5,y-1))
    f.px('d',(x+3,y),(x+3,y+1))
    f.r('w',x+4,y+3,x+7,y+4); f.px('w',(x+5,y+5),(x+6,y+5)); f.px('p',(x+6,y+3))
    if auge=='auf': f.px('k',(x+3,y+2),(x+6,y+2)); f.px('e',(x+3,y+1+0),(x+6,y+1))
    else: f.px('k',(x+2,y+2),(x+3,y+2),(x+6,y+2),(x+7,y+2))
def laufen(i):
    f=F(); b=(0,1,0,1)[i]
    schwanz=[[(4,9),(3,8),(2,7),(2,6),(2,5),(3,4)],[(4,10),(3,9),(2,8),(1,7),(1,6),(2,5)]][i%2]
    f.px('g',*schwanz,*[(x+1,y) for x,y in schwanz]); f.px('d',schwanz[-1],(schwanz[-1][0]+1,schwanz[-1][1]))
    beine=[((6,-1),(9,1),(14,-1),(17,1)),((6,0),(9,0),(14,0),(17,0)),((6,1),(9,-1),(14,1),(17,-1)),((6,0),(9,0),(14,0),(17,0))][i]
    for n,(x,o) in enumerate(beine):
        c='d' if n in(1,2) else 'g'
        f.r(c,x,13,x+1,15); f.r(c,x+o,15,x+o+1,16); f.r('w',x+o,17,x+o+1,17)
    f.r('g',5,8+b,18,13+b,True); f.r('w',8,13+b,15,13+b)
    for x in(8,11,14): f.px('d',(x,8+b),(x,9+b),(x,10+b))
    kopf(f,16,4+b); f.r('c',16,10+b,18,10+b); f.px('y',(18,11+b)); return f
def koerper(f,schw=0):
    f.r('g',9,10,16,17,True); f.r('g',8,13,15,17,True)
    f.r('g',3,16,8,17); f.px('g',(3,15),(2,15)) if schw==0 else f.px('g',(3,15),(3,14),(4,14))
    f.px('d',(3,16),(9,12),(10,12),(9,14),(10,14)); f.r('w',14,11,16,14)
def sitzen(i):
    f=F(); koerper(f,1 if i==1 else 0); f.r('g',14,13,16,16); f.r('w',14,17,17,17); f.px('d',(15,16))
    kopf(f,12,4,'zu' if i==2 else 'auf'); f.r('c',13,10,17,10); f.px('y',(16,11)); return f
def lecken(i):
    f=F(); koerper(f,i%2); f.r('g',13,13,14,16); f.r('w',13,17,15,17)
    k=(0,1,1)[i]; kopf(f,12,4+k,'zu'); f.r('c',13,10+k,16,10+k)
    py=(10,9,10)[i]; f.r('g',17,py+2,18,py+4); f.r('g',16,py+4,17,py+5); f.r('w',18,py,20,py+2,False)
    if i: f.px('p',(18,8+k),(19,8+k)) if i==1 else f.px('p',(18,9+k))
    return f
# links=True: Z seitenverkehrt, damit es nach dem Spiegeln der Katze richtig herum steht
def schlafen(i,links=False):
    f=F(); t=11+(i%2); f.r('g',5,t,19,17,True); f.r('g',6,t,18,17,True)
    for x in(8,11): f.px('d',(x,t),(x,t+1),(x,t+2))
    kopf(f,14,12,'zu'); f.r('g',4,16,12,17); f.px('d',(4,16),(4,17))
    zx,zy=((23,6),(24,2))[i]; f.frei('z',*[(zx+a,zy) for a in range(4)],(zx+(1 if links else 2),zy+1),(zx+(2 if links else 1),zy+2),*[(zx+a,zy+3) for a in range(4)]); return f
def strecken(i):
    f=F(); f.r('g',5,8+i,11,13,True); f.r('g',9,11,17,15,True); f.r('g',5,13,6,16); f.r('d',8,13,9,16); f.r('w',5,17,6,17); f.r('w',8,17,9,17)
    f.r('g',16,16,21,16); f.r('w',21,17,22,17); f.r('g',16,17,20,17); f.px('g',(4,8),(3,7),(3,6),(3,5),(4,7),(4,6),(4,5)); f.px('d',(8,8+i),(8,9+i))
    kopf(f,15,9,'zu'); return f
def steh(schwanz,kx,ky,zu,dx=0,b=0):
    f=F(); f.px('g',*schwanz,*[(x+1,y) for x,y in schwanz]); f.px('d',schwanz[-1],(schwanz[-1][0]+1,schwanz[-1][1]))
    for n,x in enumerate((6,9,14,17)): f.r('d' if n in(1,2) else 'g',x,13,x+1,16); f.r('w',x,17,x+1,17)
    f.r('g',5+dx,8+b,18,13,True); f.r('w',8,13,15,13)
    for x in(8,11,14): f.px('d',(x+dx,8+b),(x+dx,9+b),(x+dx,10+b))
    kopf(f,kx,ky,'zu' if zu else 'auf'); f.r('c',16,ky+6,18,ky+6); return f
hoch=[(5,8),(4,7),(4,6),(4,5),(4,4),(5,3)]; hoch2=[(5,8),(4,7),(4,6),(3,5),(3,4),(2,3)]
def streichen(i):
    # langsamer Schritt, Kopf angeschmiegt, Augen zu, Schwanz hoch mit wippender Spitze
    f=F(); b=(0,0,1,1)[i]; sp=[(4,3),(5,3),(4,3),(3,3)][i]
    s=[(4,8+b),(4,7),(4,6),(4,5),(4,4)]; f.px('g',*s,*[(x+1,y) for x,y in s]); f.px('d',sp,(sp[0]+1,sp[1]))
    for n,(x,o) in enumerate([((6,-1),(9,1),(14,-1),(17,1)),((6,0),(9,0),(14,0),(17,0)),((6,1),(9,-1),(14,1),(17,-1)),((6,0),(9,0),(14,0),(17,0))][i]):
        c='d' if n in(1,2) else 'g'; f.r(c,x,13,x+1,15); f.r(c,x+o,15,x+o+1,16); f.r('w',x+o,17,x+o+1,17)
    f.r('g',5,8+b,18,13,True); f.r('g',8,7+b,14,8+b,True); f.r('w',8,13,15,13)
    for x in(8,11,14): f.px('d',(x,7+b),(x,8+b),(x,9+b))
    kopf(f,17,6+b,'zu'); f.r('c',16,12,18,12); f.px('p',(19,10+b),(18,10+b)); return f
def gesicht(f,y,blick=0,zu=False,x=7):
    f.r('g',x,y,x+13,y+9,True)
    for a,s in((x,1),(x+13,-1)):
        f.px('g',(a,y-1),(a+s,y-1),(a+2*s,y-1),(a+3*s,y-1),(a,y-2),(a+s,y-2),(a+2*s,y-2),(a,y-3),(a+s,y-3),(a,y-4)); f.px('p',(a+s,y-1),(a+s,y-2),(a+2*s,y-1))
    f.px('d',(x+6,y),(x+7,y),(x+6,y+1),(x+7,y+1),(x+4,y),(x+9,y),(x,y+5),(x+1,y+5),(x+12,y+5),(x+13,y+5))
    f.r('w',x+4,y+6,x+9,y+9); f.px('p',(x+6,y+6),(x+7,y+6)); f.px('k',(x+5,y+7),(x+8,y+7),(x+6,y+8),(x+7,y+8))
    for ex in(x+2,x+9):
        if zu: f.px('k',(ex,y+4),(ex+1,y+4),(ex+2,y+4))
        else: f.r('e',ex,y+3,ex+2,y+5); f.r('k',ex+1+blick,y+3,ex+1+blick,y+5)
def pfote(f,x,y,unten=19):
    f.r('g',x,y+3,x+3,unten); f.r('w',x,y,x+3,y+3,True); f.px('d',(x+1,y+3),(x+2,y+3))
def bild(kopfy=None,blick=0,zu=False,li=16,re=16,brust=False):
    f=F()
    if brust: f.r('g',9,kopfy+9,18,19); f.r('w',11,kopfy+11,16,19)
    if kopfy is not None: gesicht(f,kopfy,blick,zu)
    if brust: f.r('c',10,kopfy+10,17,kopfy+10); f.px('y',(13,kopfy+11),(14,kopfy+11))
    if li is not None: pfote(f,2,li)
    if re is not None: pfote(f,22,re)
    return f.bild()
def tatzen(i):
    f=sitzen(0); y=(10,15)[i]; f.r('g',17,12,19,13); f.r('g',19,min(y,12),20,max(y,13)); f.r('w',20,y,22,y+1); return f
# Kaetzchen: kleiner Koerper, grosser Kopf, gleiche Bildnummern wie die grosse Katze
def kkopf(f,x,y,zu=False):
    f.r('g',x,y,x+6,y+4,True); f.px('g',(x,y-1),(x+1,y-1),(x,y-2),(x+5,y-1),(x+6,y-1),(x+6,y-2)); f.px('p',(x+1,y-1),(x+5,y-1)); f.px('d',(x+3,y))
    f.r('w',x+3,y+3,x+6,y+3); f.px('w',(x+4,y+4),(x+5,y+4)); f.px('p',(x+5,y+3))
    if zu: f.px('k',(x+1,y+2),(x+2,y+2),(x+5,y+2),(x+6,y+2))
    else: f.px('k',(x+2,y+2),(x+5,y+2)); f.px('e',(x+2,y+1),(x+5,y+1))
def klaufen(i):
    f=F(); b=i%2; f.px('g',(7,11),(6,10),(6,9)); f.px('d',(6,8))
    for n,(x,o) in enumerate([((8,-1),(10,1),(13,-1),(15,1)),((8,0),(10,0),(13,0),(15,0)),((8,1),(10,-1),(13,1),(15,-1)),((8,0),(10,0),(13,0),(15,0))][i]):
        f.px('d' if n in(1,2) else 'g',(x,15),(x+o,16)); f.px('w',(x+o,17))
    f.r('g',7,11+b,15,14,True); f.px('d',(9,11+b),(9,12+b),(11,11+b),(11,12+b)); kkopf(f,13,7+b); return f
def ksitzen(i,zu=False):
    f=F(); f.r('g',9,11,14,17,True); f.px('g',(8,17),(7,17),(6,17 if i else 16)); f.px('d',(9,13),(10,13)); f.r('w',13,12,14,14); f.r('w',13,17,15,17); kkopf(f,11,6,zu); return f
def kputzen(i):
    f=ksitzen(0,True); f.px('g',(16,13),(16,14)); f.r('w',17,11-i,18,12-i); return f
def kschlafen(i,links=False):
    f=F(); f.r('g',7,13+i,16,17,True); f.px('d',(9,13+i),(9,14+i),(11,13+i),(11,14+i)); kkopf(f,12,13,True); f.r('g',6,17,11,17)
    zx,zy=((21,7),(22,3))[i]; f.frei('z',*[(zx+a,zy) for a in range(4)],(zx+(1 if links else 2),zy+1),(zx+(2 if links else 1),zy+2),*[(zx+a,zy+3) for a in range(4)]); return f
def ktatzen(i):
    f=ksitzen(1); y=(10,15)[i]; f.px('g',(15,13),(16,13),(17,(11,14)[i]),(17,13)); f.r('w',17,y,19,y+1); return f
def kaetzchen():
    s=[ksitzen(0),ksitzen(1),ksitzen(0,True)]
    fr=[klaufen(i) for i in range(4)]+s+[kputzen(0),kputzen(1),kputzen(0)]+[kschlafen(0),kschlafen(1),s[2],s[0]]+[s[0]]*10+[ktatzen(0),ktatzen(1)]+[kschlafen(0,True),kschlafen(1,True)]
    return [f.bild() for f in fr]
def wolle():
    f=F()
    for y in range(9):
        for x in range(9):
            if (x-4)**2+(y-4)**2<=20: f.px('r',(x+1,y+1))
    f.px('R',(3,2),(4,3),(5,4),(6,5),(7,6),(2,4),(3,5),(4,6),(5,7),(6,2),(7,3)); f.px('h',(5,2),(3,3),(6,4),(4,5)); im=f.bild().crop((0,0,11,11)); return im
def alle_bilder():
    fr=[laufen(i) for i in range(4)]+[sitzen(i) for i in range(3)]+[lecken(i) for i in range(3)]+[schlafen(i) for i in range(2)]+[strecken(i) for i in range(2)]
    fr+=[steh(hoch,18,8,False),steh(hoch2,18,9,False),steh(hoch,18,5,True),steh(hoch2,19,6,True),steh(hoch,17,6,True,0,1),steh(hoch2,16,5,True,0,1)]+[streichen(i) for i in range(4)]+[tatzen(0),tatzen(1)]+[schlafen(0,True),schlafen(1,True)]
    B=[bild(re=None),bild(),bild(17),bild(12),bild(10,1),bild(10,-1),bild(10,0,True),bild(9,1,re=10),bild(5,0,li=14,re=14,brust=True),bild(6,-1,li=9,re=15,brust=True)]
    return [f.bild() for f in fr],B

def streifen(bilder,oben,unten,datei):
    s=Image.new('RGBA',(W*len(bilder),H))
    for i,b in enumerate(bilder): s.paste(b,(i*W,0))
    s=s.crop((0,oben,s.width,unten)); s.resize((s.width*8,s.height*8),0).save(BILDER/datei)
FELL={'grau':((150,158,176),(104,111,130),(38,36,50)),'orange':((232,156,84),(190,108,48),(58,34,28)),'schwarz':((74,74,90),(50,50,64),(128,130,152)),'creme':((240,222,194),(204,172,136),(70,54,48))}
for name,(hell,streif,rand) in reversed(FELL.items()):
    C['g'],C['d'],OUT=hell,streif,rand
    K,B=alle_bilder()
    streifen(K,1,19,f'katze-{name}.png'); streifen(B,0,20,f'gucken-{name}.png')
    KL=kaetzchen(); streifen(KL,1,19,f'kaetzchen-{name}.png')
W0=wolle(); W0.resize((88,88),0).save(BILDER/'wolle.png')

# Vorschau: laufen, sitzen, lecken, schnueffeln, streichen, schlafen, gucken
def szene(b): z=Image.new('RGBA',(W+8,H+4),(45,50,60,255)); z.paste(b,(4,2),b); return z.resize((z.width*6,z.height*6),0).convert('P',palette=Image.ADAPTIVE)
folge=[0,1,2,3]*3+[4,5,6,4]+[7,8,9,8]*2+[0,1,2,3]*2+[14,15]*3+[20,21,22,23]*3+[10,11]*4+[12,13,13]
v=[szene(K[i]) for i in folge]+[szene(B[i]) for i in (0,1,2,3,4,4,5,5,6,7,4,7,8,9,8,3,2,1,0)]
def familie(a,b,wx):
    s=Image.new('RGBA',(W+8,H+4),(45,50,60,255)); s.paste(a,(-4,2),a); s.paste(b,(12,2),b); s.paste(W0,(wx,11),W0); return s.resize((s.width*6,s.height*6),0).convert('P',palette=Image.ADAPTIVE)
v+=[familie(K[a],KL[b],x) for a,b,x in ((4,4,26),(4,24,26),(4,25,27),(5,24,26),(5,25,27),(6,4,26),(4,5,26),(4,6,26))]
v[0].save(BASIS/'docs/vorschau.gif',save_all=True,append_images=v[1:],duration=200,loop=0)
