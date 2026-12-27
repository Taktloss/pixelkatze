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
    def __init__(s,w=None): s.a={}; s.o={}; s.w=w or W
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
        im=Image.new('RGBA',(s.w,H))
        rand={(x+i,y+j) for x,y in s.a for i,j in((1,0),(-1,0),(0,1),(0,-1))}-set(s.a)
        for q in rand:
            if 0<=q[0]<s.w and 0<=q[1]<H: im.putpixel(q,OUT+(255,))
        for d in(s.a,s.o):
            for q,c in d.items():
                if 0<=q[0]<s.w and 0<=q[1]<H: im.putpixel(q,C[c]+(255,))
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
# Klettern: 28 breit, 26 hoch. Unterkante des Bildes ist der Boden oder, hinter der Leiste, ihre Oberkante.
KH=26; U=29
def kfertig(f,sink=0,pfoten=()):
    """Schiebt die Katze um sink nach unten hinter die Kante; Pfoten bleiben auf der Kante liegen."""
    im=Image.new('RGBA',(W,U+2)); teile=[({(x,y+sink):c for (x,y),c in f.a.items()})] if f else []
    pf=F()
    for x,y in pfoten: pf.r('g',x,y+3,x+3,U+4); pf.r('w',x,y,x+3,y+2,True); pf.px('w',(x,y+2),(x+3,y+2)); pf.px('d',(x+1,y+3),(x+2,y+3))
    if pfoten: teile.append(pf.a)
    for a in teile:
        for q in {(x+i,y+j) for x,y in a for i,j in((1,0),(-1,0),(0,1),(0,-1))}-set(a):
            if 0<=q[0]<W and 0<=q[1]<U+2: im.putpixel(q,OUT+(255,))
        for q,c in a.items():
            if 0<=q[0]<W and 0<=q[1]<U+2: im.putpixel(q,C[c]+(255,))
    return im.crop((0,U+1-KH+(1 if not sink and not pfoten else 0),W,U+1+(1 if not sink and not pfoten else 0)))
def kopf_vorn(f,y,blick=0,zu=False):
    f.r('g',9,y,18,y+6,True)
    for a,v in((9,1),(18,-1)): f.px('g',(a,y),(a,y-1),(a+v,y-1),(a+2*v,y-1),(a,y-2),(a+v,y-2),(a,y-3)); f.px('p',(a+v,y-1))
    f.px('d',(13,y),(14,y),(13,y+1),(14,y+1),(9,y+4),(18,y+4)); f.r('w',12,y+4,15,y+6); f.px('p',(13,y+4),(14,y+4)); f.px('k',(13,y+5),(14,y+5))
    if zu: f.px('k',(10,y+3),(11,y+3),(16,y+3),(17,y+3))
    else:
        f.r('e',10,y+2,11,y+3); f.r('e',16,y+2,17,y+3); l=10 if blick<0 else 11; r=17 if blick>0 else 16; f.r('k',l,y+2,l,y+3); f.r('k',r,y+2,r,y+3)
def kopf_hinten(f,y):
    f.r('g',9,y,18,y+6,True)
    for a,v in((9,1),(18,-1)): f.px('g',(a,y),(a,y-1),(a+v,y-1),(a+2*v,y-1),(a,y-2),(a+v,y-2),(a,y-3))
    f.px('d',(13,y),(14,y),(13,y+1),(14,y+1),(11,y),(16,y),(11,y+1),(16,y+1),(13,y+2),(14,y+2))
def vorn(blick=0,zu=False,tief=0):
    f=F(); y=15+tief
    f.px('g',(19,28),(20,28),(21,28),(22,27),(22,26)); f.px('d',(22,25),(22,26))
    f.r('g',9-(tief>0),y+7,18+(tief>0),29,True); f.r('g',8,26,19,28); f.px('d',(8,26),(19,26),(9,24),(18,24))
    f.r('w',12,y+7,15,26); f.r('g',10,27,12,28); f.r('g',15,27,17,28); f.r('w',10,29,12,29); f.r('w',15,29,17,29); f.px('d',(13,28),(14,28),(13,27),(14,27))
    kopf_vorn(f,y,blick,zu); f.r('c',10,y+7,17,y+7); f.px('y',(13,y+8),(14,y+8)); return f
def ruecken(i=0,tief=0):
    f=F(); y=15+tief; f.r('g',9-(tief>0),y+7,18+(tief>0),29,True); f.r('g',8,25,19,29,True)
    for yy in(y+9,y+11): f.r('d',12,yy,15,yy)
    kopf_hinten(f,y); f.r('c',10,y+7,17,y+7)
    f.px('g',(14,28),(15,28),*([(19,29),(20,29),(21,28),(22,27)] if i==0 else [(19,29),(20,28),(21,27),(21,26)])); f.px('d',(22,26) if i==0 else (21,25)); return f
def hangeln(i):
    # von hinten: Vorderpfoten greifen nach oben, Hinterpfoten schieben nach
    f=F(); y=13; l,r=((0,3),(3,0))[i]
    f.r('g',10,y+6,17,26,True); f.r('g',9,21,18,26,True)
    for yy in(y+9,y+11,y+13): f.r('d',12,yy,15,yy)
    f.r('g',7,y-5+l,8,y+8); f.r('w',7,y-7+l,8,y-5+l); f.r('g',19,y-5+r,20,y+8); f.r('w',19,y-7+r,20,y-5+r); f.px('g',(9,y+7),(9,y+8),(18,y+7),(18,y+8))
    f.r('g',9,26,11,27-l//2); f.r('w',9,28-l//2,11,29-l//2); f.r('g',16,26,18,27-r//2); f.r('w',16,28-r//2,18,29-r//2)
    kopf_hinten(f,y); f.r('c',10,y+7,17,y+7)
    f.px('g',(14,25),(14,26),(14,27),(13+2*i,28)); f.px('d',(13+2*i,29)); return f
def popo(i=0):
    # Kopf ist schon hinter der Leiste: Hinterteil und Schwanz
    f=F(); f.r('g',9,21,18,29,True); f.r('g',8,23,19,28,True)
    f.r('d',12,24,15,24); f.r('d',12,26,15,26); f.r('w',9,29,11,29); f.r('w',16,29,18,29)
    s=[(13,20),(13,19),(13,18),(13,17),(12+3*i,16),(12+3*i,15),(12+3*i,14)]; f.px('g',*s,*[(x+1,y) for x,y in s]); f.px('d',(12+3*i,13),(13+3*i,13),(12+3*i,14),(13+3*i,14)); return f
def kopfueber(i):
    # klettert vorne hinunter, Vorderpfoten voran
    f=F(); l,r=((0,2),(2,0))[i]
    s=[(13,8),(13,7),(13,6),(12+2*i,5)]; f.px('g',*s,*[(x+1,y) for x,y in s]); f.px('d',(12+2*i,5),(13+2*i,5))
    f.r('g',9,9,18,18,True); f.r('g',8,10,19,14,True); f.r('w',8,14,10,15); f.r('w',17,14,19,15); f.r('d',12,10,15,10); f.r('d',12,12,15,12)
    f.r('g',9,22,11,27-l); f.r('w',9,27-l,11,29-l); f.r('g',16,22,18,27-r); f.r('w',16,27-r,18,29-r)
    k=F(); kopf_vorn(k,18); f.px('o',*[(x+i,y+j) for x,y in k.a for i,j in((1,0),(-1,0),(0,-1)) if (x+i,y+j) not in k.a and y<20]); f.a.update(k.a); return f
L,R=(4,27),(20,27)
def klettern():
    """0-1 Ruecken, 2 geduckt, 3-4 hinauf, 5-6 Hinterteil, 7-10 verschwindet, 11 leer, 12-13 Pfoten, 14-19 Kopf, 20 winkt, 21-22 kommt hoch, 23-24 sitzt vorn, 25 geduckt, 26-27 hinunter"""
    v=vorn()
    return ([kfertig(ruecken(0)),kfertig(ruecken(1)),kfertig(ruecken(0,4)),kfertig(hangeln(0)),kfertig(hangeln(1)),kfertig(popo(0)),kfertig(popo(1))]
        +[kfertig(popo(i%2),s) for i,s in enumerate((4,8,12,15))]+[kfertig(None,99)]
        +[kfertig(None,1,(L,)),kfertig(None,1,(L,R)),kfertig(v,14,(L,R)),kfertig(v,11,(L,R)),kfertig(v,8,(L,R)),kfertig(vorn(-1),8,(L,R)),kfertig(vorn(1),8,(L,R)),kfertig(vorn(0,True),8,(L,R)),kfertig(vorn(1),7,(L,(20,20))),kfertig(v,5,(L,R)),kfertig(v,2,(L,R))]
        +[kfertig(v),kfertig(vorn(0,True)),kfertig(vorn(0,False,4)),kfertig(kopfueber(0)),kfertig(kopfueber(1))])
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
    fr=[klaufen(i) for i in range(4)]+s+[kputzen(0),kputzen(1),kputzen(0)]+[kschlafen(0),kschlafen(1),s[2],s[0]]+[s[0]]*2+[ksitzen(0,True),ksitzen(1,True)]+[s[0]]*6+[ktatzen(0),ktatzen(1)]+[kschlafen(0,True),kschlafen(1,True)]
    return [f.bild() for f in fr]
# Hunde: gleiche Bildnummern wie die Katze, eigene Bildbreite
def zett(f,zx,zy,links): f.frei('z',*[(zx+a,zy) for a in range(4)],(zx+(1 if links else 2),zy+1),(zx+(2 if links else 1),zy+2),*[(zx+a,zy+3) for a in range(4)])
# Dackel: lang, niedrig, lange Schnauze, Schlappohr
def dkopf(f,x,y,zu=False):
    f.r('g',x,y,x+5,y+4,True); f.px('g',(x+5,y+4),(x,y+4)); f.r('w',x+4,y+3,x+9,y+4); f.r('g',x+4,y+2,x+8,y+2)
    f.px('k',(x+9,y+2),(x+9,y+3)); f.r('d',x-1,y+1,x+1,y+5); f.px('d',(x,y+6),(x+1,y+6))
    f.px('k',(x+4,y+1)) if not zu else f.px('k',(x+3,y+1),(x+4,y+1))
    if not zu: f.px('w',(x+4,y))
def dbeine(f,b,vs):
    for n,(x,o) in enumerate(vs): f.r('d' if n in(1,2) else 'g',x,14,x+1,16); f.r('w',x+o,17,x+o+1,17)
def dlaufen(i):
    f=F(36); b=i%2; f.px('g',(5,10),(4,9),(3,8),(2,7+b)); f.px('g',(6,10),(5,9),(4,8))
    dbeine(f,b,[((8,-1),(11,1),(20,-1),(22,1)),((8,0),(11,0),(20,0),(22,0)),((8,1),(11,-1),(20,1),(22,-1)),((8,0),(11,0),(20,0),(22,0))][i])
    f.r('g',6,10,23,14,True); f.r('d',8,10,20,10); f.r('g',21,8+b,25,12); dkopf(f,24,5+b); f.r('c',21,10+b,23,10+b); f.px('c',(24,11+b)); return f
def dsitzen(i,zu=False,wedel=False):
    f=F(36); f.r('g',10,11,19,17,True); f.r('g',14,9,20,16,True); f.r('g',16,8,20,10)
    f.px('d',*[(x,11+(x<12)) for x in range(10,14)],(13,10),(12,14),(12,15))
    if wedel: f.px('g',(9,15),(8,14),(7,13),(7,12),(8,15))
    else: f.px('g',(9,17),(8,17),(7,17),(6,16 if i else 17),(9,16))
    f.r('g',18,14,19,16); f.r('w',18,17,20,17); f.r('w',13,17,15,17); f.r('w',19,11,20,13); dkopf(f,17,3,zu); f.r('c',16,9,20,9); f.px('y',(19,10)); return f
def dkratzen(i):
    # Hinterpfote kratzt hinter dem Ohr
    f=dsitzen(0,True); y=(9,7,8)[i]; f.px('g',(12,11),(13,11),(13,10),(14,y+1),(14,10)); f.r('w',14,y,15,y); return f
def dschlafen(i,links=False):
    f=F(36); t=12+i; f.px('g',(5,16),(4,17),(3,17),(5,17)); f.r('g',6,t,24,17,True); f.r('d',9,t,20,t); f.r('g',6,17,20,17); f.r('w',19,17,24,17); dkopf(f,22,12,True); zett(f,(29,30)[i],(6,2)[i],links); return f
def dstrecken(i):
    f=F(36); f.px('g',(5,8),(4,7),(3,6),(3,5-i),(4,6)); f.r('g',6,9+i,12,13,True); f.r('g',11,11+i//2,18,15,True); f.r('g',16,13,23,16,True); f.r('g',7,13,8,16); f.r('d',10,13,11,16); f.r('w',7,17,8,17); f.r('w',10,17,11,17)
    f.r('g',21,17,25,17); f.r('w',26,17,28,17); f.r('d',7,9+i,11,9+i); dkopf(f,22,9,True); return f

# Golden-Retriever-Welpe: rundlich, grosser Kopf, flauschiger Schwanz
def wkopf(f,x,y,zu=False,zunge=False):
    f.r('g',x,y,x+8,y+6,True); f.r('w',x+5,y+3,x+10,y+5,True); f.r('w',x+5,y+4,x+9,y+6); f.px('w',(x+5,y+3),(x+3,y+1),(x+7,y+1),(x+4,y))
    f.px('k',(x+9,y+3),(x+10,y+3)); f.r('d',x-1,y+1,x+1,y+6,True); f.px('d',(x,y),(x+1,y),(x+1,y+1))
    f.px('k',(x+4,y+3),(x+5,y+3)) if zu else f.px('k',(x+5,y+2),(x+5,y+3))
    if zunge: f.px('p',(x+8,y+7),(x+8,y+6))
def wschwanz(f,pts):
    f.px('g',*pts,*[(x+1,y) for x,y in pts]); f.px('w',*[(x,y+1) for x,y in pts[1:-1]])
def wlaufen(i):
    f=F(30); b=i%2; wschwanz(f,[(5,10),(4,9),(3,8),(2,7-b)])
    for n,(x,o) in enumerate([((7,-1),(10,1),(15,-1),(17,1)),((7,0),(10,0),(15,0),(17,0)),((7,1),(10,-1),(15,1),(17,-1)),((7,0),(10,0),(15,0),(17,0))][i]):
        f.r('d' if n in(1,2) else 'g',x,14,x+1,15); f.r('d' if n in(1,2) else 'g',x+o,16,x+o+1,16); f.r('w',x+o,17,x+o+1,17)
    f.r('g',6,9+b,18,14,True); f.r('w',8,14,15,14); f.px('d',(8,10+b),(9,11+b),(12,10+b),(13,11+b)); wkopf(f,16,4+b); f.r('c',16,11+b,19,11+b); f.px('y',(19,12+b)); return f
def wsitzen(i,zu=False,wedel=False,zunge=False):
    f=F(30); f.r('g',7,11,16,17,True); f.r('g',10,9,17,16,True); f.r('w',14,11,17,14); f.px('d',(8,13),(9,12),(11,15),(11,16),(10,14))
    wschwanz(f,[(6,15),(5,14),(4,13),(4,12)] if wedel else [(6,16),(5,16),(4,15 if i else 16)])
    f.r('g',15,14,17,16); f.r('w',15,17,18,17); f.r('w',10,17,13,17); wkopf(f,12,3,zu,zunge); f.r('c',12,10,17,10); f.px('y',(16,11)); return f
def wkratzen(i):
    f=wsitzen(0,True); y=(9,7,8)[i]; f.px('g',(8,11),(9,11),(9,10),(9,y+1)); f.r('w',9,y,10,y); return f
def wschlafen(i,links=False):
    f=F(30); t=10+i; f.r('g',5,t,18,17,True); f.px('d',(8,t+1),(9,t+2),(12,t+1),(13,t+2)); wschwanz(f,[(4,17),(3,16)]); f.px('g',(5,17)); f.r('w',14,17,18,17); wkopf(f,15,11,True); zett(f,(23,25)[i],(5,1)[i],links); return f
def wstrecken(i):
    f=F(30); wschwanz(f,[(5,8),(4,7),(3,6),(3,5-i)]); f.r('g',5,8+i,12,13,True); f.r('g',10,11,18,16,True); f.r('g',6,13,7,16); f.r('d',9,13,10,16); f.r('w',6,17,7,17); f.r('w',9,17,10,17)
    f.r('g',16,17,20,17); f.r('w',21,17,23,17); f.px('d',(7,9+i),(8,10+i)); wkopf(f,15,9,True); return f

def dtatzen(i):
    f=dsitzen(0); y=(11,15)[i]; f.r('g',21,13,23,14); f.r('w',24,y,26,y+1); f.px('g',(23,12+2*i),(24,12+2*i)); return f
def wtatzen(i):
    f=wsitzen(0,False,True); y=(12,15)[i]; f.r('g',18,13,20,14); f.r('w',21,y,23,y+1); f.px('g',(20,13+i),(21,13+i)); return f
def hund(lauf,sitz,kratz,schlaf,streck,tatz):
    s=[sitz(0),sitz(1),sitz(0,True)]
    return [f.bild() for f in [lauf(i) for i in range(4)]+s+[kratz(i) for i in range(3)]+[schlaf(0),schlaf(1),streck(0),streck(1),s[0],sitz(0,False,True)]+[s[0]]*8+[tatz(0),tatz(1),schlaf(0,True),schlaf(1,True)]]
def wolle():
    f=F()
    for y in range(9):
        for x in range(9):
            if (x-4)**2+(y-4)**2<=20: f.px('r',(x+1,y+1))
    f.px('R',(3,2),(4,3),(5,4),(6,5),(7,6),(2,4),(3,5),(4,6),(5,7),(6,2),(7,3)); f.px('h',(5,2),(3,3),(6,4),(4,5)); im=f.bild().crop((0,0,11,11)); return im
def alle_bilder():
    fr=[laufen(i) for i in range(4)]+[sitzen(i) for i in range(3)]+[lecken(i) for i in range(3)]+[schlafen(i) for i in range(2)]+[strecken(i) for i in range(2)]
    fr+=[steh(hoch,18,8,False),steh(hoch2,18,9,False),steh(hoch,18,5,True),steh(hoch2,19,6,True),steh(hoch,17,6,True,0,1),steh(hoch2,16,5,True,0,1)]+[streichen(i) for i in range(4)]+[tatzen(0),tatzen(1)]+[schlafen(0,True),schlafen(1,True)]
    return [f.bild() for f in fr]

def streifen(bilder,oben,unten,datei):
    w=bilder[0].width; s=Image.new('RGBA',(w*len(bilder),bilder[0].height))
    for i,b in enumerate(bilder): s.paste(b,(i*w,0))
    s=s.crop((0,oben,s.width,unten)); s.resize((s.width*8,s.height*8),0).save(BILDER/datei)
FELL={'grau':((150,158,176),(104,111,130),(38,36,50)),'orange':((232,156,84),(190,108,48),(58,34,28)),'schwarz':((74,74,90),(50,50,64),(128,130,152)),'creme':((240,222,194),(204,172,136),(70,54,48))}
for name,(hell,streif,rand) in reversed(FELL.items()):
    C['g'],C['d'],OUT=hell,streif,rand; C['o']=rand
    K,B=alle_bilder(),klettern()
    streifen(K,1,19,f'katze-{name}.png'); streifen(B,0,KH,f'klettern-{name}.png')
    KL=kaetzchen(); streifen(KL,1,19,f'kaetzchen-{name}.png')
KATZENFARBEN=dict(C),OUT
OUT=C['k']=(48,26,20); C.update(g=(164,90,48),d=(112,58,34),w=(222,160,100),c=(214,64,72)); DA=hund(dlaufen,dsitzen,dkratzen,dschlafen,dstrecken,dtatzen); streifen(DA,1,19,'hund-dackel.png')
OUT=C['k']=(78,48,24); C.update(g=(238,190,108),d=(206,146,74),w=(252,228,176),c=(64,120,210)); WE=hund(wlaufen,wsitzen,wkratzen,wschlafen,wstrecken,wtatzen); streifen(WE,1,19,'hund-welpe.png')
C.clear(); C.update(KATZENFARBEN[0]); OUT=KATZENFARBEN[1]
W0=wolle(); W0.resize((88,88),0).save(BILDER/'wolle.png')

# Vorschau: sitzen, ueber die Leiste klettern, schlafen, mit Hund
# Klettern: (Bild, Anteil der Leistenhoehe), hinter der Leiste ist der Anteil 1
KLETTERN=[(0,0),(1,0),(0,0),(2,0),(2,0),(3,0),(4,.2),(3,.4),(4,.6),(3,.8),(2,1),(0,1),(1,1),(0,1),(5,1),(6,1),(5,1),(7,1),(8,1),(9,1),(10,1),(11,1),(11,1),(11,1),(12,1),(12,1),(13,1),(13,1),(14,1),(15,1),(16,1),(16,1),(17,1),(17,1),(18,1),(18,1),(16,1),(19,1),(16,1),(20,1),(16,1),(20,1),(16,1),(21,1),(22,1),(23,1),(23,1),(24,1),(23,1),(25,1),(26,.8),(27,.55),(26,.3),(27,.1),(25,0),(23,0),(24,0),(23,0)]
def leiste(b,h):
    s=Image.new('RGBA',(W+8,46),(96,132,160,255)); s.paste((45,50,60,255),(0,27,W+8,46)); s.paste(b,(4,45-round(18*h)-b.height),b); return s.resize((s.width*6,s.height*6),0).convert('P',palette=Image.ADAPTIVE)
v=[leiste(K[i],0) for i in (4,5,4,6,4,7,8,9,8)]+[leiste(B[b],h) for b,h in KLETTERN]+[leiste(K[i],0) for i in (4,4,10,10,11,11,12,13)]
def mithund(a,b): s=Image.new('RGBA',(W+8,46),(96,132,160,255)); s.paste((45,50,60,255),(0,27,W+8,46)); s.paste(a,(-5,26),a); s.paste(b,(11,26),b); return s.resize((s.width*6,s.height*6),0).convert('P',palette=Image.ADAPTIVE)
v+=[mithund(K[a],WE[b]) for a,b in ((4,4),(4,24),(4,25),(5,24),(6,25),(4,4),(7,5),(8,4),(10,10),(10,10),(11,11),(11,11))]
v[0].save(BASIS/'docs/vorschau.gif',save_all=True,append_images=v[1:],duration=200,loop=0)
