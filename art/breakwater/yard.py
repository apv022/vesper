"""Blender source for Breakwater. Design space is Godot Y up, bow toward -Z."""
import bpy
from mathutils import Vector as V
from math import pi, sin, cos, tau
from pathlib import Path
import random

here = Path(__file__).resolve().parent
root = here.parents[1] / 'game/breakwater'
rand = random.uniform
oak, pitch, teal, brass = 'a87c59','4b3734','326967','e5b26a'
bone, wine, cord = 'efe0b8','983438','c6a574'
up = V((0,1,0))
modules = []
def material(name):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes, link = mat.node_tree.nodes, mat.node_tree.links.new
    bsdf = nodes.get("Principled BSDF")
    bsdf.location = (150,200)
    tint = nodes.new("ShaderNodeVertexColor")
    tint.layer_name = "Pigment"
    tint.location = (-790,530)
    mix = nodes.new("ShaderNodeMixRGB")
    mix.blend_type = 'MULTIPLY'
    mix.inputs[0].default_value = 1
    mix.location = (-260,430)
    link(tint.outputs[0],mix.inputs[1])
    link(mix.outputs[0],bsdf.inputs["Base Color"])
    normal = nodes.new("ShaderNodeNormalMap")
    normal.location = (-260,-250)
    normal.inputs["Strength"].default_value = .83
    link(normal.outputs[0],bsdf.inputs["Normal"])
    for suffix,y,socket in [('',300,mix.inputs[2]),('_r',-10,bsdf.inputs["Roughness"]),('_n',-340,normal.inputs[1])]:
        tex = nodes.new("ShaderNodeTexImage")
        tex.location = (-790,y)
        tex.image = bpy.data.images.load(str(root/(name+suffix+'.png')))
        if suffix:
            tex.image.colorspace_settings.name = 'Non-Color'
        link(tex.outputs[0],socket)
    return mat


def face(points, color, mat=0, tint=1, axis=None):
    pts = list(map(V,points))
    ids = []
    normal = (pts[1]-pts[0]).cross(pts[2]-pts[0]).normalized()
    if normal.length < .1:
        return
    if axis is None:
        axis = V((1,0,0)) if abs(normal.x)<.85 else V((0,0,1))
    across = normal.cross(axis).normalized()
    along = across.cross(normal).normalized()
    for i,p in enumerate(pts):
        rgb = [c/255 for c in bytes.fromhex(color[i] if isinstance(color,list) else color)]
        key = (p.x,-p.z,p.y)
        if key not in index:
            index[key] = len(vertices)
            vertices.append(key)
        ids.append(index[key])
        uv.append((p.dot(along)*.68,p.dot(across)*.68))
        shade = tint*min(1,.65+max(0,p.y)*(.38 if mat!=2 else 1.25))
        pigment.append((*[min(1,c*shade) for c in rgb],1))
    faces.append(ids)
    slots.append(mat)


def beam(start,end,w,d,color=oak,sides=4,tip=1,mat=0):
    a,b = V(start),V(end)
    v = (b-a).normalized()
    right = v.cross(up if abs(v.y)<.95 else V((0,0,1))).normalized()
    above = v.cross(right)
    profile = [(-1,-1),(1,-1),(1,1),(-1,1)] if sides==4 else [
        (cos(tau*j/sides),sin(tau*j/sides)) for j in range(sides)]
    rings = [[p+(right*x*w+above*y*d)*s*.5 for x,y in profile] for p,s in [(a,1),(b,tip)]]
    face(rings[0][::-1],color,mat,.84)
    face(rings[1],color,mat,.89)
    for j in range(sides):
        face([rings[0][j-1],rings[0][j],rings[1][j],rings[1][j-1]],color,mat,rand(.89,1.09),v)


def cable(a,b,sag=.35,width=.037):
    last = V(a)
    n = 9 if near else 3
    for i in range(1,n+1):
        t = i/n
        p = V(a).lerp(V(b),t)-up*(4*t*(1-t)*sag)
        beam(last,p,width,width,cord,5 if near else 3)
        last = p


def module(fn):
    global vertices, faces, pigment, slots, uv, index, near
    for near in [True,False]:
        random.seed(138)
        vertices, faces, pigment, slots, uv, index = [],[],[],[],[],{}
        fn()
        name = fn.__name__+('_near' if near else '_far')
        mesh = bpy.data.meshes.new(name)
        # Remove coincident end caps between adjoining timbers.
        unique = {}
        offset = 0
        for f,m in zip(faces,slots):
            key = tuple(sorted(f))
            if key in unique:
                del unique[key]
            else:
                unique[key] = (f,m,offset)
            offset += len(f)
        keep = [j for f,m,k in unique.values() for j in range(k,k+len(f))]
        faces,slots,_ = zip(*unique.values())
        uv = [uv[j] for j in keep]
        pigment = [pigment[j] for j in keep]
        mesh.from_pydata(vertices,[],faces)
        used = sorted(set(slots))
        for i in used:
            mesh.materials.append(materials[i])
        for f,slot in zip(mesh.polygons,slots):
            f.material_index = used.index(slot)
        mesh.uv_layers.new()
        tint = mesh.color_attributes.new(name='Pigment',type='BYTE_COLOR',domain='CORNER')
        layer = mesh.uv_layers.active
        for i,c in enumerate(pigment):
            layer.data[i].uv = uv[i]
            tint.data[i].color_srgb = c
        mesh.update()
        assert not mesh.validate(verbose=True),name
        obj = bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        obj.location = ((len(modules)%4-1.5)*12,(1-len(modules)//4)*14+(0 if near else 62),0)
    modules.append(fn.__name__)
    return fn


bpy.ops.wm.read_factory_settings(use_empty=True)
materials = [material(name) for name in ('drift','slate','flax')]


def width(z):
    return 1.91-1.73*(max(0,abs(z)-2)/3.8)**1.64


def plank_point(side,z,h):
    lift = max(0,abs(z)-2)**2*.04
    return V((side*(width(z)*(.33+.67*sin(min(1,h/1.55)*pi/2))+.035*h),h+lift*h/2,z))


def hull(start,end):
    count = 6 if near else 3
    for i in range(count):
        a,b = [start+(end-start)*j/count for j in (i,i+1)]
        for side in [-1,1]:
            rows = 10 if near else 4
            for j in range(rows):
                h = j*2/rows
                if start==-2 and side==1 and abs((a+b)/2)<1.15 and h>=1:
                    continue
                if side==1 and a>3 and h>1.01+.37*cos(a*4):
                    continue
                p,q = [plank_point(side,z,h+.99/rows) for z in [a,b]]
                col = pitch if j==0 else teal if j==rows-2 else random.choice([oak,'8d694e','ac896b'])
                beam(p,q,.115,1.94/rows,col)
                if near and j in (2,5,8):
                    head = p.lerp(q,.13)
                    beam(head,head+V((side*.081,0,0)),.044,.044,brass,6)
            if not (start==-2 and side==1 and abs((a+b)/2)<1.15 or side==1 and a>3):
                beam(plank_point(side,a,2),plank_point(side,b,2),.21,.115,pitch)
                if near:
                    beam(plank_point(side,a,1.91),plank_point(side,b,1.91),.17,.035,brass)
            if near:
                rib = [plank_point(side,a,h)-V((side*.115,0,0)) for h in (.16,.61,1.24,2.08)]
                if side==1 and (abs(a)<1.12 or a>3):
                    rib = rib[:3]
                for u,v in zip(rib,rib[1:]):
                    beam(u,v,.14,.14,pitch)
        # Across the beam, caulked walking boards follow the diminishing sheer.
        n = 3 if near else 1
        for k in range(n):
            z = a+(k+.5)*(b-a)/n
            r = width(z)-.032
            beam((-r,1.178,z),(r,1.178,z),(b-a)/n-.012,.144,random.choice([oak,'b39370','be9c78']))
        beam((0,.12,a),(0,.12,b),.41,.33,pitch)
        if near:
            beam((-width(a),1.031,a),(width(a),1.031,a),.18,.169,pitch)


@module
def waist():
    hull(-2,2)
    if near:
        for side in [-1,1]:
            for i in range(3):
                beam((side*.31,1.27,.8+i*.16),(side*.31,1.27,.91+i*.16),.49,.033,pitch)
        # A coil of line stowed forward of the mast.
        def loop(t):
            r = .165+t*.0063
            return (-.93+cos(t)*r,1.28,-1.04+sin(t)*r)
        for j in range(56):
            beam(loop(j*.46),loop((j+1)*.46),.046,.046,cord,5)
        # Closed grating behind the mast.
        for i in range(10):
            x = -.54+.12*i
            beam((x,1.295,.72),(x,1.295,1.51),.052,.05,'79604d')
        for z in (.71,1.52):
            beam((-.62,1.292,z),(.62,1.292,z),.13,.082,pitch)


@module
def prow():
    hull(-5.8,-2)
    beam((0,.13,-5.49),(0,3.04,-6.02),.34,.38,pitch,8,.71)
    beam((0,2.66,-5.99),(0,3.42,-6.52),.24,.31,teal,6,.26)
    if near:
        for h in (2.31,2.45,2.59):
            beam((0,h,-5.93),(0,h+.072,-5.95),.427,.427,brass,10)
        for s in (-1,1):
            p = plank_point(s,-4.55,1.65)
            beam(p,p+V((s*.145,0,0)),.34,.34,brass,12)
            beam(p,p+V((s*.17,0,0)),.18,.18,pitch,8)


@module
def transom():
    hull(2,5.8)
    beam((0,.1,5.55),(0,2.52,5.93),.42,.45,pitch)
    beam((0,2.31,5.7),(0,2.69,6.49),.21,.18,oak)
    if near:
        for i in range(6):
            a = plank_point(1,3.09+i*.41,1.01)
            beam(a,a+V((rand(-.36,.32),rand(.4,.94),rand(-.2,.42))),.119,.103,oak,5,.07)


@module
def gangway():
    # From a slightly buried beach lip at +X to the open bulwark.
    for i in range(7 if near else 1):
        z = (i-3)*.21 if near else 0
        beam((1.67,1.19,z),(5.69,-.11,z),.201 if near else 1.46,.123,oak)
    for s in (-1,1):
        beam((1.67,1.08,s*.61),(5.66,-.21,s*.61),.16,.18,pitch)
    if near:
        for j in range(9):
            x = 1.94+j*.414
            y = 1.27-(x-1.67)*.32338
            beam((x,y,-.692),(x,y,.692),.079,.047,'b89a72')


@module
def shroud():
    a,b = V((0,1.23,0)),V((-.43,7.36,.59))
    beam(a,b,.39,.39,pitch,12 if near else 7,.49)
    l,r = V((-2.83,5.34,.34)),V((2.82,5.99,.51))
    beam(l,r,.152,.152,oak,8 if near else 5)
    for s in (-1,1):
        cable(b,(s*1.79,2,1.79),.26)
        cable(b,(s*1.79,2,-1.79),.19)
        cable(b,l if s<0 else r,.12)
    if near:
        for i in range(6):
            p = a.lerp(b,.06+i*.013)
            beam(p,p+up*.057,.424,.424,cord,12)
        for i in range(5):
            p = b+V((rand(-.11,.11),-.12,rand(-.079,.079)))
            beam(p,p+V((rand(-.19,.19),rand(.21,.56),.025)),.093,.086,oak,5,.08)
        cable(l,(-2.57,2.14,1.08),.42)
        cable(r,(2.89,3.21,1.12),.58)
        for i in range(1,10):
            t = i*.062
            cable(b.lerp(V((-1.79,2,1.79)),1-t)-up*.26*4*t*(1-t),
                  b.lerp(V((-1.79,2,-1.79)),1-t)-up*.19*4*t*(1-t),.073,.022)
    # Torn striped cloth with trailing strands, rolled edges and a split hem.
    columns, rows = (32,8) if near else (16,4)
    def sail(i,j):
        u,t = i/columns,j/rows
        point = l.lerp(r,.05+.9*u)
        tear = abs(sin(pi*5*u))*.38+(.82 if i in [columns//4,columns*3//4] else 0)
        point.y -= t*(2.41-tear+.26*sin(17*u))
        point.z += .46*sin(t*2.6)+.115*sin(31*u+t*3)*t
        point.x += t*(.38+.11*sin(u*34))
        return point
    for i in range(columns):
        for j in range(rows):
            if i==columns//2 and j>=rows//2 or i==columns//8 and j==rows-1:
                continue
            color = [wine,bone,teal,teal,teal,teal,bone,wine][i*8//columns]
            face([sail(i,j),sail(i+1,j),sail(i+1,j+1),sail(i,j+1)],color,2)
        if near and i%3==0:
            p = sail(i,rows)
            beam(p,p+V((.06,-rand(.1,.44),.06)),.029,.023,cord,3,.1)


@module
def ribs():
    # Open, sand-filled afterbody for the stripped variant.
    for i in range(7 if near else 4):
        z = 2.08+i*(.57 if near else 1.13)
        r = width(z)
        for s in (-1,1):
            p = V((0,.17,z))
            for a,h in [(.63,.37),(.94,.96),(1,rand(1.12,2.29))]:
                q = V((s*r*a,h,z+rand(-.079,.079)))
                beam(p,q,.186,.165,pitch if h<1 else oak,4,.42 if h>1 else 1)
                p = q
            if near:
                beam(p,p+V((s*.13,.29,.1)),.08,.08,oak,5,.06)
    beam((0,.19,2),(0,.22,5.91),.41,.33,pitch)
    beam((-1.83,1.04,2),(-.95,.69,4.63),.21,.36,teal)
    beam((1.52,.51,2.08),(1.06,.41,4.32),.16,.28,oak)


def stone(x,y,z,w,h,d,color,lean=.16):
    # Cut undercut ledges, bedding planes and irregular crown into a raked stone.
    n = 11 if near else 6
    angles = [(i+rand(-.19,.19))*tau/n for i in range(n)]
    cut = [rand(.81,1.09) for _ in angles]
    profile = [(-.13,.92),(.19,1),(.41,.84),(.45,.99),(.83,.91),(1,.67)] if near else [(-.13,.95),(.78,1),(1,.69)]
    if near and h>2:
        profile = [(-.14,.97),(.15,1),(.201,.88),(.218,.98),(.29,.96),(.312,.89),
                   (.36,.88),(.41,.91),(.55,.74),(.56,.91),(.76,.88),(.84,.77),(.9,.79),(1,.56)]
    last = None
    for j,(t,r) in enumerate(profile):
        ring = []
        for i,a in enumerate(angles):
            dx,dz = cos(a)*cut[i],sin(a)*cut[i]
            if near and h>2:
                dx *= 1+.042*sin(12*t+i*6.3)
                dz *= 1+.083*sin(16*t+i*3.4)
            ring.append(V((x+w*(r*dx+t*lean),y+h*(t+.093*dx+.035*dz+rand(-.012,.012)),z+d*(r*dz+.1*t))))
        if last:
            for i in range(n):
                c = '46454e' if t<.21 else 'b8a792' if near and j in (3,9) else '53535c' if near and j in (5,8,11) else color
                face([last[i-1],ring[i-1],ring[i],last[i]],c,1,rand(.8,1.07))
        else:
            face(ring,color,1)
        last = ring
    face(last[::-1],color,1,1.12)


@module
def sea_stack():
    stone(-.21,-.25,0,2.67,6.22,1.94,'877d78',-.23)
    stone(1.93,-.39,.23,1.69,4.93,1.64,'796d69',-.35)
    stone(-1.62,-.24,1.26,1.57,3.45,1.39,'a19484',-.23)
    if near:
        for i in range(7):
            stone(-2.51+i*.79,-.21,rand(1.27,1.72),rand(.46,.79),rand(1.59,3.97),rand(.49,1.25),'877c75',-.94)
        for i in range(9):
            stone(rand(-2.94,2.96),-.21,rand(1.35,2.36),rand(.31,.82),rand(.37,1.44),.68,'726c68')


@module
def reef():
    stone(0,-.26,0,1.48,1.49,1.07,'777476',-.32)
    stone(1,-.23,.16,.79,.98,.81,'99958e')
    if near:
        for i in range(7):
            stone(rand(-1.5,1.56),-.065,rand(.65,1.34),.25,rand(.12,.44),.24,'958575')


@module
def strand():
    n = 16 if near else 4
    def point(i,j):
        x,z = i*6/n-3,j*.75
        return (x,-z*.125+.032*sin(5*x+j)*sin(i*pi/n),z)
    sand = ['fff2d3','e3c499','c8ae89','a79580','887969','73675d','605e5b']
    for i in range(n):
        for j in range(6):
            a,b = sand[j:j+2]
            face([point(i,j),point(i,j+1),point(i+1,j+1),point(i+1,j)],[a,b,b,a],1)
    for i in range(17 if near else 3):
        z = rand(.56,2.18)
        stone(rand(-2.86,2.86),-z*.125-.026,z,rand(.065,.21),rand(.04,.123),.1,'8a7b73')


def blade(p,q,width,color):
    p,q = V(p),V(q)
    side = (q-p).cross(V((.21,.2,1))).normalized()*width
    mid = p.lerp(q,.49)+up*width*.82
    if near and width>.05:
        face([p,mid-side,q.lerp(mid,.3)-side*.72,q,q.lerp(mid,.3)+side*.72,mid+side],color,2,rand(.82,1.12))
    else:
        face([p,mid-side,q,mid+side],color,2,rand(.82,1.12))


@module
def marram():
    for i in range(93 if near else 23):
        a = i*2.4
        v = V((cos(a),0,sin(a)))
        r = rand(.02,.39)
        p = v*r-up*.045
        q = p+v*rand(.09,.36)+up*rand(.34,.88)+V((.18,0,0))
        blade(p,q,.018 if near else .045,random.choice(['cfb068','bec07a','859959']))
        if near and i%9==0:
            beam(q,q+V((.042,.13,0)),.029,.029,'f6d892',5,.31,2)


@module
def saltbush():
    for i in range(17 if near else 8):
        a = i*2.4
        v = V((cos(a),0,sin(a)))
        p = v*.12-up*.06
        q = v*rand(.29,.63)+up*rand(.43,.93)
        beam(p,q,.034,.034,'756048',4,.24,2)
        for j in range(15 if near else 6):
            t = j*2.4
            base = p.lerp(q,.24+.75*(j%5)/4)
            blade(base,base+V((.215*cos(t),.145,.215*sin(t))),.063 if near else .108,
                  random.choice(['829b79','aab58a','5b7966']))


@module
def thrift():
    for i in range(14 if near else 5):
        a = i*2.4
        p = V((.23*cos(a),-.019,.23*sin(a)))
        q = p+V((.064*cos(a),rand(.25,.55),.05*sin(a)))
        beam(p,q,.012,.012,'788a4d',3,.8,2)
        for j in range(7 if near else 4):
            v = V((cos(tau*j/7),0,sin(tau*j/7)))
            blade(p,p+v*.18+up*.18,.029,'7a9154')
            blade(q,q+v*.066+up*.055,.033 if near else .061,'ee7b9b' if i%3 else 'fac2ba')
        if near:
            beam(q,q+up*.059,.033,.033,'ffd066',5,1,2)


bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(here/'breakwater.blend'),compress=True,relative_remap=True)
