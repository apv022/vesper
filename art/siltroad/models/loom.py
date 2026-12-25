"""Rebuild the Silt Road scenery. Python 3.10+ and NumPy. Units in meters."""
from pathlib import Path
from math import sin, cos, pi
from collections import defaultdict
import struct
import json
import random
import numpy as np

ROOT = Path(__file__).resolve().parents[3] / "game/siltroad/models"
TAU = 2 * pi
Y = np.array([0., 1., 0.])
X = np.roll(Y, -1)
Z = np.roll(Y, 1)
rng = random.Random(4127)
pieces = defaultdict(list)
rope = "papyrus"
iron = "brass"
wood = "wood"
dark = "603420"
red = "bb3e22"
white = "ffffff"


def unit(a):
    return a / np.linalg.norm(a)


def patch(mat, pts, uv, tint=white, flip=False):
    """Rectangular grid with outward winding and smoothed normals."""
    pts = np.array(pts)
    h, w = pts.shape[:2]
    p = pts.reshape(-1, 3)
    idx = np.arange(h*w).reshape(h,w)[:-1,:-1].ravel()
    faces = np.stack((idx,idx+w,idx+1,idx+1,idx+w,idx+w+1),1).reshape(-1,3)
    if flip:
        faces = faces[:,::-1]
    a,b,c = p[faces].transpose(1,0,2)
    norm = np.cross(b-a,c-a)
    ns = np.zeros_like(p)
    for n in range(3):
        np.add.at(ns,faces[:,n],norm)
    if np.allclose(pts[:,0],pts[:,-1]):
        seam = ns[::w]+ns[w-1::w]
        ns[::w] = ns[w-1::w] = seam
    ns /= np.maximum(1e-12,np.linalg.norm(ns,axis=1)[:,None])
    col = (np.array(list(bytes.fromhex(tint)))/255)**2.2
    pieces[mat].append((p,ns,np.array(uv).reshape(-1,2),np.tile(col,(len(p),1)),faces))


def grid(mat, f, cols=1, rows=1, tint=white, tu=1, tv=1, flip=False):
    uv = np.mgrid[0:1:complex(rows+1),0:1:complex(cols+1)].transpose(1,2,0)[:,:,::-1]
    patch(mat,[[f(u,v) for u,v in row] for row in uv],uv*[tu,tv],tint,flip)


def axis(y):
    x = unit(np.cross(y,Z if abs(y@Z)<.92 else X))
    return x,np.cross(x,y)


def disc(mat,center,normal,r,n=16,tint=white):
    z = unit(np.asarray(normal))
    x,_ = axis(z)
    y = np.cross(z,x)
    grid(mat,lambda u,v:center+(x*sin(u*TAU)+y*cos(u*TAU))*r*(.001+.999*v),n,1,tint,flip=True)
    p,no,uv,col,faces = pieces[mat][-1]
    # Centered radial medallion.
    uv[:] = np.stack(((p-center)@x,-(p-center)@y),1)/r*.5+.5


def lathe(mat, origin, rows, normal=Y, tint=white, n=16, repeat=1, cap=True):
    """Top-down pairs of height/radius, with real V for painted registers."""
    y = unit(np.asarray(normal))
    x,z = axis(y)
    coords = []
    uvs = []
    for j,(h,r) in enumerate(rows):
        coords.append([origin+y*h+r*(x*sin(TAU*i/n)+z*cos(TAU*i/n)) for i in range(n+1)])
        uvs.append([(i/n*repeat,j/(len(rows)-1)) for i in range(n+1)])
    patch(mat,coords,uvs,tint)
    if cap:
        for (h,r),normal in [(rows[0],y),(rows[-1],-y)]:
            disc(mat,origin+y*h,normal,r,n,tint)


def rod(mat,a,b,r,tint=white,n=8,cap=True,top=None):
    delta = np.subtract(b,a)
    lathe(mat,a,[(np.linalg.norm(delta),top or r),(0,r)],delta,tint,n,cap=cap)


def beam(a,b,w,d,tint=white):
    """Octagonal bevels maintain a readable rim in raking light."""
    y = unit(np.subtract(b,a))
    x,z = axis(y)
    corners = [(-.78,1),(.78,1),(1,.78),(1,-.78),(.78,-1),(-.78,-1),(-1,-.78),(-1,.78)]
    pts = [x*u*w*.5+z*v*d*.5 for u,v in corners]
    for j,p in enumerate(pts):
        q = pts[(j+1)%len(pts)]
        grid(wood,lambda u,v:p+(q-p)*u+np.array(b)*(1-v)+np.array(a)*v,tint=tint)
    for end,flip in [(b,False),(a,True)]:
        patch(wood,[np.array(pts+[pts[0]])*.001+end,np.array(pts+[pts[0]])+end],
              [[(.5,.5)]*9,[(.5+u*.5,.5-v*.5) for u,v in corners+[corners[0]]]],tint,flip)


def line(mat,pts,r,tint=white,n=6):
    pts = np.array(pts)
    rings = []
    x,z = axis(unit(pts[1]-pts[0]))
    for j,p in enumerate(pts):
        direction = unit(pts[min(j+1,len(pts)-1)]-pts[max(j-1,0)])
        x = unit(x-direction*(direction@x))
        z = np.cross(x,direction)
        rings.append([p+r*(x*sin(TAU*i/n)+z*cos(TAU*i/n)) for i in range(n+1)])
    patch(mat,rings[::-1],[[(i/n,j/5) for i in range(n+1)] for j in range(len(pts))],tint)


def lash(p,r,count=4,normal=Y,tint=white):
    x,z = axis(normal)
    line(rope,[p+normal*(.015*i/10)+r*(x*sin(TAU*i/10)+z*cos(TAU*i/10))
               for i in range(count*10+1)],.009,tint,5)


def pot(x,y,z,r,h,tint=white, pigment=None):
    p = np.array((x,y,z))
    lathe("ceramic",p,[(h*k,r*d) for k,d in [(1,.57),(.93,.58),(.91,.46),(.81,.48),
        (.72,.78),(.58,1),(.37,.97),(.13,.66),(.08,.53),(0,.52)]],tint=tint,n=18,repeat=2,cap=False)
    disc("wood",p+Y*(h+.001),Y,r*.445,tint="251311")
    if pigment:
        lathe("papyrus",p,[(h+.046,.013),(h+.017,r*.32),(h+.002,r*.44)],tint=pigment,n=12)
    else:
        for sign in [-1,1]:
            line("ceramic",[p+X*(r*(.5+.64*sin(pi*t))*sign)+Y*h*(.866-.32*t)
                 for t in np.linspace(0,1,10)],r*.058,tint)


def stall():
    # Set-back high ridge and a taut pitched canopy dragged down between rafters.
    for x in [-1.312,1.312]:
        for z,h in [(-.702,2.997),(.698,2.524)]:
            p = np.array((x,0,z))
            beam(p,p+Y*h,.121,.121)
            lathe(iron,p,[(h+.041,.014),(h+.018,.067),(h-.058,.067)],n=10)
            lash(p+Y*(h-.196),.088)
            lash(p+Y*.243,.091,3,tint=red)
        beam((x,2.89,-.771),(x,2.417,.77),.088,.097)
        beam((x,1.81,.69),(x,2.56,.223),.078,.084)
    for z,h in [(-.706,2.9),(.7,2.432)]:
        beam((-1.463,h,z),(1.463,h,z),.106,.095)
    def roof(u,v):
        return np.array([(u-.5)*2.97,2.968-v*.516-.199*sin(pi*u)-.09*sin(pi*v)
                         +.021*cos(TAU*(u*9+v*.08)),-.812+1.651*v])
    grid("indigo",roof,42,12)
    grid("indigo",lambda u,v:roof(u,v)-Y*.006,42,12,flip=True)
    def hem(u,v):
        return roof(u,1)+np.array([0,-v*(.224+.096*sin(5*pi*u)**2),v*.026+.016*sin(37*u)*v])
    grid("stripe",hem,60,4,tu=5)
    grid("stripe",lambda u,v:hem(u,v)-Z*.006,60,4,tu=5,flip=True)
    line(rope,[hem(u,1) for u in np.linspace(0,1,61)],.012)
    for i in range(31):
        p = hem(i/30,1)
        rod(rope,p,p-Y*.057,.005)
        rod(iron,p-Y*.058,p-Y*.078,.015,n=6)
        rod(rope,p-Y*.078,p-Y*(.204 if i%6==3 else .132),.009,red if i%2 else white,6,top=.023)
    # Backdrop and suspended drying samples.
    for i in range(3):
        x = -.847+.846*i
        def cloth(u,v):
            return (x+.844*(u-.5),2.65-2.46*v-.07*sin(pi*u),-.638+.059*sin(TAU*(u*4+.08*v)))
        grid("stripe" if i==1 else "indigo",cloth,24,8)
    for i in range(4):
        x = -.99+i*.426
        rod(rope,(x,2.17,.188),(x,2.468,.188),.009)
        beam((x-.194,2.162,.188),(x+.194,2.162,.188),.037,.037)
        grid("indigo" if i%2 else "stripe",lambda u,v:(x+.359*(u-.5),2.175-v*(.58+.109*(i%3)),
            .21+.018*cos(16*u+.8*v)),14,4)
    # Bench and low planks, lashed table feet.
    for x in [-1.086,1.086]:
        for z in [.019,.658]:
            beam((x,0,z),(x,.874,z),.105,.11)
    for j in range(6):
        z = -.042+j*.154
        beam((-1.249,.856,z),(1.249,.856,z),.079,.15)
    for x in [-.903,0,.903]:
        beam((x-.41,.462,.626),(x+.41,.462,.626),.762,.089,dark)
    grid("indigo",lambda u,v:((u-.5)*1.286,.897-.78*v,.827+.029*cos(39*u+v)),28,5)
    for i in range(8):
        x = -.562+i*.16
        rod(iron,(x,.853,.846),(x,.853,.875),.02,n=8)
    # Folded rolls, exposed cores and dyestuff pots.
    for j in range(3):
        for i in range(3-j):
            p = np.array((-.925+i*.174+j*.087,.987+j*.153,.04))
            rod("stripe" if (i+j)%2 else "indigo",p,p+Z*.704,.087,n=16)
            rod(wood,p-Z*.019,p+Z*.74,.034,n=10)
            lash(p+Z*.503,.089,2,Z)
    for i,pigment in enumerate(["e54919","efb326","32358b","3f876d"]):
        pot(-.26+i*.286,.895,.536,.136,.231+.047*(i%2),pigment=pigment)
    for i in range(3):
        pot(.05+i*.396,.895,.074,.185,.474-.052*i)
    pot(1.021,.895,.489,.179,.391)
    pot(-.923,.006,.464,.215,.548)
    pot(.909,.004,.452,.231,.632)
    for i in range(2):
        x = .809+i*.269
        rod(rope,(x,2.22,.782),(x,1.922,.782),.009,red)
        disc("stamp",(x,1.813,.795),Z,.129,n=20)
        rod(iron,(x,1.813,.765),(x,1.813,.793),.137,n=20)


def hoist():
    for z in [-.422,.422]:
        beam((-.577,.098,z),(.554,.098,z),.177,.174)
        beam((-.386,.14,z),(-.32,3.475,z),.157,.166)
        beam((.429,.124,z),(-.355,1.558,z),.113,.124)
        beam((-.567,3.432,z),(.576,3.432,z),.179,.161)
        beam((-.326,2.402,z),(.518,3.393,z),.117,.126)
        for y in [1.288,2.94,3.302]:
            lash(np.array((-.351,y,z)),.122,3)
    for x,h,r in [(-.311,1.911,.155),(.378,3.166,.175)]:
        p = np.array((x,h,0.))
        rod(iron,p-Z*.565,p+Z*.561,.045)
        rod(wood,p-Z*.378,p+Z*.378,r,n=16)
        for sign in [-1,1]:
            rod(iron,p+Z*sign*.314,p+Z*sign*.351,r+.04,n=16)
        lash(p-Z*.302,r+.004,40,Z,tint="ddb579")
    line(rope,[(-.474,1.918,0),(-.466,2.238,0),(.236,3.263,0),
               (.333,3.358,0),(.504,3.326,0),(.568,3.161,0),(.56,1.165,0)],.024)
    beam((-.31,1.91,.526),(-.58,1.669,.518),.079,.079)
    rod(wood,(-.58,1.67,.51),(-.58,1.67,.641),.036)
    # Hook and canvas freight sling.
    for s in [-1,1]:
        line(rope,[(.56,1.165,0),(.44,.83,.277*s),(.412,.307,.289*s),(.412,.255,0)],.023)
    rod("stripe",(.407,.541,-.264),(.407,.541,.264),.263,n=20)
    for y in [.42,.57,.694]:
        rod(iron,(-.456,y,.521),(-.456,y,.566),.023)
    beam((-.491,.324,.509),(-.443,.775,.52),.094,.051,dark)


def reeds():
    for i,(x,z,h) in enumerate([(-.236,-.088,1.49),(.182,-.11,1.15),(.033,.163,.72)]):
        for j in range(25):
            a = j*TAU*.382
            r = .122*(j/24)**.5
            top = h*rng.uniform(.836,1.037)
            tip = np.array((x+1.38*r*cos(a),top,z+1.38*r*sin(a)))
            rod(rope,(x+r*cos(a),.004,z+r*sin(a)),tip,.019,
                ["ccab65","d6c18a","a6a457","fbebad"][j%4],6)
            if j%3==0:
                rod(rope,tip-Y*.052,tip+Y*.044,.034,"8d9942",6,top=.009)
        for height in [.22,.631]:
            p = np.array((x,h*height,z))
            lash(p,.15,4,tint=red if i==1 else dark)
            rod("stripe",p-Y*.035,p+Y*.091,.146,n=16)
    pot(.325,.002,.168,.139,.286,pigment="352529")


def sun():
    # A stepped waymarker with concave shoulders and a framed glass lens.
    lathe("limestone",np.zeros(3),[(1.423,.223),(1.369,.355),(1.284,.361),(1.203,.246),
          (.337,.289),(.232,.386),(.137,.382),(.094,.462),(0,.455)],n=8,repeat=3)
    for y,r in [(1.325,.362),(.21,.39),(.384,.287)]:
        rod(iron,(0,y-.023,0),(0,y+.023,0),r,n=8)
    p = np.array((0.,1.644,0.))
    rod("limestone",p-Z*.089,p+Z*.089,.412,n=32)
    for s in [-1,1]:
        lathe(iron,p,[(.129,.356),(.12,.413),(.084,.434)],normal=Z*s,n=32)
        disc("sun",p+Z*.133*s,Z*s,.337,32)
        disc("stamp",(0,.921,.31*s),Z*s,.148,24)
        rod(iron,(0,.921,.237*s),(0,.921,.305*s),.157,n=24)
        for j in range(16):
            a = TAU*j/16
            pt = p+.379*(X*cos(a)+Y*sin(a))
            rod(iron,pt+Z*.121*s,pt+Z*.151*s,.019,n=6,top=.009)
    for i in [-1,1]:
        beam((i*.227,.164,0),(i*.326,1.461,0),.082,.117)
        lash(np.array((i*.302,1.12,0)),.078,4,tint=red)


def export(name):
    data = bytearray()
    accessors,views,images,materials,primitives = [],[],[],[],[]
    def acc(values,kind,fmt=5126):
        ar = np.asarray(values,dtype='<f4' if fmt==5126 else '<u2')
        data.extend(bytes(-len(data)%4))
        views.append(dict(buffer=0,byteOffset=len(data),byteLength=ar.nbytes))
        data.extend(ar.tobytes())
        vals = ar.reshape(len(ar),-1)
        accessors.append(dict(bufferView=len(views)-1,componentType=fmt,count=len(ar),type=kind,
                              min=vals.min(0).tolist(),max=vals.max(0).tolist()))
        return len(views)-1
    all_points = []
    total = 0
    for key,group in pieces.items():
        idx = []
        offset = 0
        for patch_data in group:
            idx.extend((patch_data[-1]+offset).flatten())
            offset += len(patch_data[0])
        p,n,uv,c = [np.concatenate(values) for values in list(zip(*group))[:4]]
        assert len(p)<65536 and np.isfinite(n).all()
        all_points.extend(p)
        total += len(idx)//3
        metal = key in ["brass","stamp"]
        image = len(images)
        images.extend([dict(uri=f"../surfaces/{key}{suffix}.png") for suffix in ["","_n"]])
        materials.append(dict(name=key,pbrMetallicRoughness=dict(baseColorTexture=dict(index=image),
                 metallicFactor=.67 if metal else .02,roughnessFactor=.42 if metal or key=="sun" else .83),
                 normalTexture=dict(index=image+1,scale=.65)))
        attrs = dict(POSITION=acc(p,"VEC3"),NORMAL=acc(n,"VEC3"),TEXCOORD_0=acc(uv,"VEC2"),COLOR_0=acc(c,"VEC3"))
        primitives.append(dict(attributes=attrs,indices=acc(idx,"SCALAR",5123),material=len(materials)-1))
    args = dict(asset=dict(version='2.0'),nodes=[dict(name=name,mesh=0)],meshes=[dict(primitives=primitives)],
                materials=materials,images=images,textures=[dict(source=i) for i in range(len(images))],
                scenes=[dict(nodes=[0])],scene=0,buffers=[dict(byteLength=len(data))],accessors=accessors,bufferViews=views)
    header = json.dumps(args,separators=(',',':')).encode()
    header += b' '*(-len(header)%4)
    data.extend(bytes(-len(data)%4))
    (ROOT/(name+'.glb')).write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(header)+len(data),len(header),b'JSON')+
                                   header+struct.pack('<I4s',len(data),b'BIN\0')+data)
    print(name,total,len(materials),np.round(np.min(all_points,0),3),np.round(np.max(all_points,0),3))


if __name__ == '__main__':
    for build in (stall,hoist,reeds,sun):
        pieces.clear()
        build()
        export(build.__name__)
