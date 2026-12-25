"""Original textile, mineral, pottery and inlay surfaces for Silt Road.
Run with Python 3, NumPy, SciPy and Pillow. No external source images.
"""
from pathlib import Path
import math as m
from io import BytesIO
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, map_coordinates

ROOT = Path(__file__).resolve().parents[3] / 'game' / 'siltroad' / 'surfaces'
ROOT.mkdir(parents=True, exist_ok=True)
N, SS = 512, 3
rng = np.random.default_rng(19784)
y, x = np.mgrid[:N, :N]
tau = m.tau


def field(u,v=None):
    v = v or u
    z = rng.normal(size=(v,u))
    return map_coordinates(z, (y*v/N, x*u/N), order=3, mode='grid-wrap')


def sat(z):
    return np.clip(z,0,1)


def smooth(z,r):
    return gaussian_filter(z,r,mode='wrap')


def mix(a,b,t):
    return np.asarray(a)+(np.asarray(b)-a)*sat(t)[...,None]


def rgb(z):
    return np.array(list(bytes.fromhex(z)),float)


def save(name,c,h):
    # Derivatives on the torus. OpenGL tangent space has positive Y towards image top.
    dx = (np.roll(h,1,1)-np.roll(h,-1,1))*.5
    dy = (np.roll(h,-1,0)-np.roll(h,1,0))*.5
    normal = np.stack((dx,dy,np.ones_like(h)),axis=2)
    normal /= np.linalg.norm(normal,axis=2)[...,None]
    for suffix,a in [('',c),('_n',128+127*normal)]:
        target = ROOT/(name+suffix+'.png')
        image = Image.fromarray(np.round(np.clip(a,0,255)).astype('uint8'))
        encoded = BytesIO()
        image.save(encoded, format="PNG")
        if not target.exists() or target.read_bytes() != encoded.getvalue():
            target.write_bytes(encoded.getvalue())
    print(name,flush=True)


class Stencil:
    def __init__(self):
        self.image = Image.new('L',(N*SS,N*SS))
        self.d = ImageDraw.Draw(self.image)

    def circle(self,x,y,r,w=0,value=255):
        rect = [round(t*SS) for t in [x-r,y-r,x+r,y+r]]
        if w:
            self.d.ellipse(rect,outline=value,width=round(w*SS))
        else:
            self.d.ellipse(rect,fill=value)

    def line(self,p,w=2,value=255):
        self.d.line([(round(a*SS),round(b*SS)) for a,b in p],fill=value,width=round(w*SS),joint='curve')

    def poly(self,p,value=255):
        self.d.polygon([(round(a*SS),round(b*SS)) for a,b in p],fill=value)

    def mask(self):
        return np.asarray(self.image.resize((N,N),Image.Resampling.LANCZOS),float)/255


def seal(s,X,Y,size):
    # Two interlocked counterstamps and one shared pupil in a woven almond.
    def pos(a,b):
        return (X+a*size,Y+b*size)
    def path(p,w=3):
        s.line([pos(*pt) for pt in p],w*size)
    for sign in [-1,1]:
        path([(-105,0),(-66,sign*28),(-24,sign*42),(25,sign*42),(65,sign*28),(105,0)],7)
        path([(-57,sign*48),(0,sign*65),(57,sign*48)],4)
        path([(sign*26,sign*63),(sign*43,sign*84),(sign*50,sign*66)],4)
        s.circle(*pos(sign*26,0),36*size,6*size)
        s.circle(*pos(sign*78,0),4*size)
        s.circle(*pos(0,sign*86),9*size,3*size)
    s.poly([pos(0,-18),pos(6,0),pos(0,18),pos(-6,0)])


def diamonds(d,Y,step,w):
    for i in range(-1,N//step+1):
        X = (i+.5)*step
        r = step*.45
        d.line([(X-r,Y),(X,Y-r*.6),(X+r,Y),(X,Y+r*.6),(X-r,Y)],w)
        d.circle(X,Y,w*1.25)


large,med,fine,grit = field(5),field(22),field(94),rng.normal(size=x.shape)
wear = sat((.68*med+.57*fine+.44*grit+large*.39-1.12)*1.2)
fade = large*8+med*4+fine*4+grit*4
# Warp and weft change dominance at every crossing.
warp = np.cos(tau*x/4)
weft = np.cos(tau*y/4)
weave = ((warp+weft)*.5 + .48*np.sin(tau*x/8)*np.sin(tau*y/8))
fiber = field(198,5)+field(6,184)
thread = weave*12+fiber*4+fade*.74
cloth_h = weave*.18+fiber*.041+grit*.024
weft_fold = np.cos((x+field(5,3)*8)*tau/64)
for name in ['indigo','stripe']:
    gold = Stencil()
    ink = Stencil()
    if name=='indigo':
        base = mix(rgb('10223e'),rgb('346481'),.46+.11*large+.055*weft_fold)
        for j in [64,224,288,448]:
            ink.line([(j,0),(j,N)],6)
        for i in [64,448]:
            for j in range(96,450,80):
                gold.poly([(i-9,j),(i,j-24),(i+9,j),(i,j+24)])
        seal(gold,256,256,1.28)
        for i in [0,512]:
            for j in [0,512]:
                a,b = (1 if i==0 else -1),(1 if j==0 else -1)
                gold.line([(i+a*107,j+b*79),(i+a*107,j+b*138),(i+a*177,j+b*138)],4)
                gold.line([(i+a*119,j+b*76),(i+a*119,j+b*124),(i+a*167,j+b*124)],3)
                gold.circle(i+144*a,j+101*b,12,4)
        for j in [38,474]:
            ink.line([(0,j),(N,j)],55)
            diamonds(gold,j,64,4)
        for j in [7,64,71,441,448,505]:
            gold.line([(0,j),(N,j)],3)
        dye = rgb('ac4632')
    else:
        base = mix(rgb('cd9a5a'),rgb('f1d6a2'),.69+.09*large)
        for i in range(-128,640,128):
            ink.line([(i,0),(i,N)],60)
            for sign in [-1,1]:
                ink.line([(i+sign*39,0),(i+sign*39,N)],6)
                gold.line([(i+sign*22,0),(i+sign*22,N)],2)
            for j in range(64,425,96):
                gold.line([(i-14,j),(i,j-23),(i+14,j),(i,j+23),(i-14,j)],3)
                gold.circle(i,j,4)
        for j in [24,430]:
            ink.line([(0,j),(N,j)],41)
            diamonds(gold,j,48,3)
            for k in [-22,22]:
                gold.line([(0,j+k),(N,j+k)],3)
        for i in range(8,513,16):
            ink.line([(i,451),(i,474)],3)
            ink.circle(i,474,5)
            ink.poly([(i,473),(i-6,499),(i+6,499)])
            gold.line([(i,478),(i+1,496)],1.5)
        dye = rgb('ae3921')
    masks = []
    for stencil in (ink,gold):
        mask = stencil.mask()
        masks.append(map_coordinates(mask,(y+med*.73,x+large*.79+fine*.34),order=1,mode='grid-wrap'))
    a,b = masks
    c = mix(base,dye,a*(1-.42*wear))
    c = mix(c,rgb('f2be62'),b*(1-.83*wear))
    save(name,c+(thread+weft_fold*5)[...,None],cloth_h+.17*b+.16*weft_fold)

# Wheel-thrown red clay. Glaze breaks and scratches at the shoulders.
blue,slip = Stencil(),Stencil()
for Y in [154,369]:
    blue.line([(0,Y),(N,Y)],62)
    diamonds(slip,Y,64,5)
    for offset in [-1,1]:
        for d,w in [(23,3),(31,5),(44,3)]:
            slip.line([(0,Y+offset*d),(N,Y+offset*d)],w)
        blue.line([(0,Y+offset*39),(N,Y+offset*39)],4)
for i in range(32,N,64):
    for s in [-1,1]:
        slip.line([(i+s*24,280),(i,232),(i-s*24,280)],4)
    blue.circle(i,265,6)
scratch = field(4,224)
body = mix(rgb('923f29'),rgb('ea9456'),.51+.1*large+.13*med)
c = mix(body,rgb('242e45'),blue.mask()*(1-.7*wear))
c = mix(c,rgb('f2d599'),slip.mask()*(1-.8*wear))
save('ceramic',c+(fade*.64+scratch*4)[...,None],scratch*.053+fine*.059+slip.mask()*.09)

# Oxide blooms, dings and burnished brass, with a stamped die and sun inlay.
rad = np.hypot(x-256,y-256)
angle = np.arctan2(y-256,x-256)
nick = field(190,12)
oxide = sat((field(7)*.64+med*.59+fine*.39+grit*.18-.78)*1.75)
bronze = mix(rgb('86502c'),rgb('deb365'),.55+.22*large+.13*med)
metal = mix(bronze,rgb('386e62'),oxide)
metal += (grit*7+fine*6+nick*3)[...,None]
dent = .046*grit+.036*nick+.12*med-.21*wear
save('brass',metal,dent)
for name in ['stamp','sun']:
    ribs,glass = Stencil(),Stencil()
    ribs.circle(256,256,245,9)
    ribs.circle(256,256,230,3)
    ribs.circle(256,256,186,7)
    for i in range(40):
        a = tau*i/40
        def pt(r,a=a):
            return 256+r*m.cos(a),256+r*m.sin(a)
        ribs.poly([pt(191),pt(209,a-.055),pt(225),pt(209,a+.055)])
        glass.circle(*pt(209),5)
    if name=='stamp':
        seal(ribs,256,256,1.53)
        for j in [108,404]:
            ribs.line([(180,j),(332,j)],4)
        for i in [128,384]:
            for j in [184,328]:
                ribs.circle(i,j,10,3)
    else:
        for i in range(20):
            a = tau*i/20
            r = 168 if i%2==0 else 122
            ribs.poly([pt(41,a-.14),pt(87,a-.085),pt(r,a),pt(87,a+.085),pt(41,a+.14)])
            if i%2==0:
                glass.circle(*pt(143,a+.157),10)
                ribs.circle(*pt(143,a+.157),12,3)
        ribs.circle(256,256,69)
        ribs.circle(256,256,170,5)
        glass.circle(256,256,52)
        ribs.circle(256,256,22)
    relief = ribs.mask()*(1-.4*wear)
    inset = glass.mask()*(1-.25*wear)
    shadow = smooth(relief,5)
    light = sat((rad-185)*.18)
    body = mix(rgb('143846') if name=='sun' else rgb('533324'),metal,.17+.13*large+light*.43)
    body = mix(body,rgb('201d1d'),shadow*.6)
    c = mix(body,metal+rgb('422e1b'),relief)
    c = mix(c,rgb('399487')+(med*15+fine*9)[...,None],inset)
    c += (fade*.55+np.sin(rad*.86)*4)[...,None]
    h = smooth(relief*2.8+inset*1.5,1.5)+dent*.62
    save(name,c,h)

# Layered, cross-laid reed fibers, with occasional cracks between strips.
fiber1,fiber2 = field(12,318),field(351,9)
seam = sat(.7+np.cos((x+field(37,6))*tau/32)*.75)**16
gap = sat((seam-.7)*3)*.16
paper = mix(rgb('c38c52'),rgb('f6e5ae'),.65+.2*large+.09*med-gap)
save('papyrus',paper+(fiber1*5+fiber2*9+fine*4+grit*4)[...,None],
     .089*fiber1+.106*fiber2+.034*grit-gap)

# Curved growth bands about knots, split fibers, and small raised grain.
u = x+field(7,3)*3.4+field(23,5)*.8
knot = np.zeros_like(u)
for cx,cy in [(151,224),(405,432),(273,67)]:
    dx = (x-cx+256)%512-256
    dy = ((y-cy+256)%512-256)*.52
    r = np.hypot(dx,dy)
    u -= dx*np.exp(-(r/32)**2)*.96
    knot += (np.sin(r*.92)*.57+.67)*np.exp(-(r/19)**2)
growth = ((1+np.cos(u*tau/16))*.5)**3
fiber = field(231,6)
split = sat((field(340,4)+field(24,3)*.33-1.53)*1.45)
wood = mix(rgb('573122'),rgb('c38850'),.65+.17*large+.074*med-.21*growth-.43*knot-.38*split)
save('wood',wood+(fiber*9+grit*5)[...,None],.1*fiber-.23*growth-.49*split-.31*knot)

# Fossil limestone, lightly striated with calcite and grain pits.
bed = field(4,51)
vein = np.exp(-np.square((large+.18*med+.055*fine)*22))
pit = sat((field(201)+fine*.63-1.77)*1.25)
stone = mix(rgb('b37b52'),rgb('ead5ac'),.63+.14*large+.12*med+.07*bed+.16*vein-.41*pit)
save('limestone',stone+(grit*5+fine*5)[...,None],.25*bed+.21*fine+.13*med+.07*grit-.62*pit+.06*vein)
