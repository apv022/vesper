"""Rose Market weighing house. Coordinates in facade metres, outward positive Z."""
from pathlib import Path
from math import sin, cos, pi, tau, sqrt
from random import Random
import bpy
import bmesh
from mathutils import Vector as V

home = Path(__file__).resolve().parent
game = home.parents[1]/'game'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
rng = Random(1737)
materials = []
for key in ['tufa','cedar','copper','glass','linen']:
    mat = bpy.data.materials.new(key)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bs = nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(1,1,1,1)
    bs.inputs['Roughness'].default_value=.86
    if key=='copper':
        bs.inputs['Metallic'].default_value=.73
        bs.inputs['Roughness'].default_value=.38
    materials.append(mat)

stone='e8cda0'
sand='c99865'
wine='98372d'
timber='633824'
blue='16605c'
shadow='201c20'
gold='dd9847'
cream='eed9a5'


class Layer:
    def __init__(self,name):
        self.name=name
        self.points=[]
        self.faces=[]
        self.appearance=[]

    def pt(self,p):
        self.points.append((p[0],-p[2],p[1]))
        return len(self.points)-1

    def face(self,indices,color,material,shade=1):
        self.faces.append(indices)
        self.appearance.append((material,color,shade))

    def extrude(self,outline,z,depth,color,m=0):
        rings=[[self.pt((x,y,q)) for x,y in outline] for q in [z-depth,z]]
        shade=rng.uniform(.91,1.)
        self.face(rings[0][::-1],color,m,shade*.68)
        self.face(rings[1],color,m,shade)
        for i in range(len(outline)):
            a,b=rings
            self.face([a[i-1],a[i],b[i],b[i-1]],color,m,shade*.73)

    def panel(self,x,y,z,w,h,d,color,m=0,cut=.012):
        u,v=w/2,h/2
        r=min(cut,u*.45,v*.45)
        corners=[(-u+r,-v),(u-r,-v),(u,-v+r),(u,v-r),(u-r,v),(-u+r,v),(-u,v-r),(-u,-v+r)]
        self.extrude([(x+a,y+b) for a,b in corners],z,d,color,m)

    def sweep(self,path,r,color,m=1,n=6):
        prev=None
        path=list(map(V,path))
        guide=V((0,0,1))
        for i,p in enumerate(path):
            tangent=(path[min(len(path)-1,i+1)]-path[max(0,i-1)]).normalized()
            if abs(tangent.dot(guide))>.96:guide=V((1,0,0))
            u=tangent.cross(guide).normalized()
            guide=u.cross(tangent).normalized()
            ring=[self.pt(p+r*(u*cos(tau*j/n)+guide*sin(tau*j/n))) for j in range(n)]
            if prev:
                for j in range(n):self.face([prev[j-1],ring[j-1],ring[j],prev[j]],color,m)
            else:self.face(ring[::-1],color,m)
            prev=ring
        self.face(prev,color,m)

    def finish(self):
        mesh=bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.points,[],self.faces)
        slots=sorted(set(m for m,_,_ in self.appearance))
        for slot in slots:mesh.materials.append(materials[slot])
        mesh.update()
        uv=[]
        shades=[]
        for poly,(m,color,shade) in zip(mesh.polygons,self.appearance):
            poly.material_index=slots.index(m)
            axis=max(range(3),key=lambda a:abs(poly.normal[a]))
            rgba=[(v/255.)**2.2*shade for v in bytes.fromhex(color)]+[1.]
            for idx in poly.vertices:
                p=self.points[idx]
                i,j=[(1,2),(0,2),(0,1)][axis]
                uv.extend((p[i]*.74,p[j]*.58))
                shades.extend(rgba)
        mesh.uv_layers.new().data.foreach_set('uv',uv)
        mesh.color_attributes.new(name='Pigment',type='FLOAT_COLOR',domain='CORNER').data.foreach_set('color',shades)
        bm=bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
        bm.to_mesh(mesh)
        bm.free()
        ob=bpy.data.objects.new(self.name,mesh)
        bpy.context.collection.objects.link(ob)
        return ob


house=Layer('Arcade')
join=Layer('Shutters')
trim=Layer('Inlay')


def arc(x,y,r,a=0,b=pi,n=24):
    return [(x+r*cos(a+t*(b-a)/n),y+r*sin(a+t*(b-a)/n)) for t in range(n+1)]


def arch(x,y,r,base,z):
    # Deep arched opening, mortared voussoirs and a proud keystone.
    house.extrude([(x-r,base),(x+r,base)]+arc(x,y,r),z,.15,shadow,1)
    edge=.19 if r>.75 else .121
    for i in range(13):
        a,b=i*pi/13+.006,(i+1)*pi/13-.006
        outer=r+edge+rng.uniform(-.013,.01)+(.061 if i==6 else 0)
        brick=arc(x,y,r,a,b,3)+arc(x,y,outer,b,a,3)
        house.extrude(brick,z+.16+rng.uniform(-.01,.01),.25,stone if i%2==0 else sand)
    for s in [-1,1]:
        u=x+s*(r+edge*.5)
        house.panel(u,(y+base)/2,z+.134,edge-.016,y-base,.2,stone)
        for h in (base+.06,y-.065):
            house.panel(u,h,z+.2,edge+.1,.115,.28,sand)
    join.sweep([(a,b,z+.146) for a,b in arc(x,y,r-.015)],.031,timber)


def grille(x,y,r,base,z,lit):
    house.extrude([(x-r,base),(x+r,base)]+arc(x,y,r),z,.036,'ffa849' if lit else '20272b',3 if lit else 1)
    for s in [-1,1]:
        for j in range(-3,4):
            u=j*r*.29
            span=sqrt(r*r-u*u)
            lo,hi=max(s*u,-span),span
            if hi<=lo:continue
            a,b=u*.707,lo*.707
            c=hi*.707
            trim.sweep([(x+a+s*b,y+b-s*a,z+.054),(x+a+s*c,y+c-s*a,z+.054)],.014,gold,2,5)
    join.sweep([(x-r,y,z+.07),(x+r,y,z+.07)],.04,timber)
    for j in (-1,0,1):
        join.sweep([(x+j*r*.49,base,z+.058),(x+j*r*.49,y,z+.058)],.031,timber)
    join.panel(x,base-.065,z+.22,2*r+.48,.157,.39,sand,0,.031)


def bloom(x,y,r,z):
    for j in range(8):
        a=tau*j/8
        points=[]
        for k in range(10):
            b=tau*k/10
            u,v=r*(.55+.43*cos(b)),r*.146*sin(b)
            points.append((x+u*cos(a)-v*sin(a),y+u*sin(a)+v*cos(a)))
        trim.extrude(points,z,.032,gold,2)
    trim.extrude(arc(x,y,r*.19,0,tau*.92,11),z+.017,.053,cream,2)


# Three bays, three courses, weathered base and stepped eaves.
for x in [-2.94,2.94]:
    for j in range(22):
        house.panel(x,.22+j*.432,.283,.28+.094*(j%2),.42,.29,stone if j%3 else sand,0,.034)
for floor in (1,2,3):
    h=.22+3.1*floor
    house.panel(0,h,.31,6.28,.214,.21,timber,1)
    house.panel(0,h+.12,.365,6.35,.085,.26,sand)
    for j in range(-6,7):
        x=j*.463
        join.extrude([(x-.067,h-.08),(x-.066,h-.31),(x+.065,h-.23),(x+.076,h-.08)],.438,.38,timber,1)
    for j,x in enumerate((-1.92,0,1.92)):
        if floor==3:continue
        base=h+.55
        arch(x,base+1.11,.565,base,.227)
        grille(x,base+1.11,.54,base,.253,(floor+j)%3!=1)
        for s in [-1,1]:
            u=x+.786*s
            join.panel(u,base+.52,.365,.24,1.16,.1,blue,1)
            for k in range(7):trim.panel(u,base+.093+k*.142,.397,.189,.077,.048,'35837c',1)
        if j==1:
            for t in range(-6,7):
                a=t*pi/14
                join.sweep([(x+.82*sin(a),base-.04,.45+.44*cos(a)),(x+.82*sin(a),base+.43,.45+.44*cos(a))],.022,timber)
            for y in (base,base+.44):
                join.sweep([(x+.82*sin(t*pi/28),y,.45+.44*cos(t*pi/28)) for t in range(-12,13)],.048,timber)
            join.extrude([(x-.82,base-.17),(x+.82,base-.17),(x+.82,base-.056),(x-.82,base-.056)],.85,.68,sand)

arch(0,1.89,.868,.035,.13)
for i in range(-6,7):
    x=i*.128
    y=1.89+sqrt(.83**2-x*x)
    join.panel(x,y*.5,.209,.12,y-.041,.073,blue if i%2 else '1c635e',1)
for s in [-1,1]:
    join.panel(s*.418,1.12,.265,.778,1.73,.052,'19423d',1)
    for y in [.68,1.54]:
        join.panel(s*.418,y,.296,.672,.76,.044,blue,1,.082)
        bloom(s*.418,y,.25,.326)
    trim.sweep([(s*.145+.081*cos(a*tau/20),1.18+.098*sin(a*tau/20),.363) for a in range(21)],.017,gold,2,7)
    for y in [.24,2.02]:
        join.panel(s*.43,y,.337,.77,.063,.057,'452e26',1)
        for n in range(4):trim.panel(s*(.21+.16*n),y,.363,.04,.039,.04,gold,2)
    x=1.97*s
    arch(x,1.94,.64,.84,.11)
    grille(x,1.94,.61,.84,.15,True)
    for n in range(3):
        house.panel(x,.17+.272*n,.286,1.63,.254,.24,stone if n%2 else sand)
    # Suspended, scalloped woven awning across the shop windows.
    for i in range(18):
        rows=[]
        for j in range(6):
            v=j/5
            row=[]
            for k in range(5):
                u=(i+k/4)/18
                height=3.08-.56*v-.094*sin(v*pi)-.058*sin(u*9*pi)**2
                if j==5:height-=.106+.087*sin(pi*k/4)
                row.append(join.pt((x+(u-.5)*1.89,height,.13+v*1.03)))
                if j and k:
                    color=cream if i%6==2 else wine
                    join.face([rows[-1][k-1],rows[-1][k],row[k],row[k-1]],color,4,.8+.18*sin(u*11*pi))
            rows.append(row)
    for k in [-1,1]:
        u=x+k*.91
        join.sweep([(u,2.97,.12),(u,2.45,1.16),(u,2.18,.11)],.041,timber)
    join.sweep([(x-.98,2.44,1.13),(x+.98,2.44,1.13)],.033,timber)

# A hanging balance marks a place of trade from across the street.
join.sweep([(0,3.51,.09),(0,3.51,1.18)],.055,timber)
for s in [-1,1]:
    trim.sweep([(s*.18,3.13,1.04),(0,3.48,1.04)],.013,gold,2)
    for q in [-1,1]:
        trim.sweep([(s*.31,3.14,1.04),(s*.31+q*.133,2.887,1.04)],.012,gold,2)
    trim.extrude(arc(s*.31,2.885,.141,pi,2*pi,11),1.069,.065,gold,2)
trim.sweep([(-.44,3.146,1.04),(.44,3.146,1.04)],.029,gold,2)
trim.sweep([(0,3.25,1.04),(0,2.71,1.04)],.023,gold,2)
bloom(0,3.165,.126,1.085)
for batch in [house,join,trim]:
    batch.finish()
bpy.ops.wm.save_as_mainfile(filepath=str(home/'weighhouse.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(game/'rose/weighhouse.glb'),export_format='GLB',export_tangents=True,export_vertex_color='ACTIVE')
