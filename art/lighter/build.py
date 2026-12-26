"""Author a clinker-built salt lighter in Blender. All lengths in metres."""
from pathlib import Path
from math import sin, cos, pi, tau
from random import Random
import bmesh
import bpy
from mathutils import Vector as V

HERE = Path(__file__).resolve().parent
DEST = HERE.parents[1] / 'game' / 'lighter'
bpy.ops.wm.read_factory_settings(use_empty=True)
rng = Random(1442)
wood, jade, chalk, brass, rope = (1,.89,.71), (.085,.36,.39), (.79,.65,.43), (.84,.49,.16), (.47,.31,.15)


def material(name, rough, metal=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bs = m.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value = (1,1,1,1)
    bs.inputs['Roughness'].default_value = rough
    bs.inputs['Metallic'].default_value = metal
    return m


oak = material('Salt oak', .85)
cloth = material('Ochre and verdigris', .81)
bronze = material('Burnished copper', .37, .68)
tree = oak.node_tree
shader = tree.nodes.get('Principled BSDF')
for index, key in enumerate(['diff', 'nor_gl', 'arm']):
    tex = tree.nodes.new('ShaderNodeTexImage')
    tex.image = bpy.data.images.load(str(HERE / (key+'.jpg')))
    tex.image.name = 'Planks_' + key
    tex.location = (-840, index*-360)
    socket = tex.outputs[0]
    if key != 'diff':
        tex.image.colorspace_settings.name = 'Non-Color'
        node = tree.nodes.new('ShaderNodeNormalMap' if index == 1 else 'ShaderNodeSeparateColor')
        node.location = (-490, -index*340)
        tree.links.new(socket, node.inputs['Color'])
        socket = node.outputs[index-1]
    tree.links.new(socket, shader.inputs[['Base Color','Normal','Roughness'][index]])


class Surface:
    def __init__(self, name, mats):
        self.name, self.mats = name, mats
        self.points, self.polys, self.indices, self.uv, self.colors = [], [], [], [], []

    def add(self, p):
        self.points.append((p[0], -p[2], p[1]))
        return len(self.points)-1

    def face(self, indices, mat=0, color=wood, uv=None):
        self.polys.append(indices)
        self.indices.append(mat)
        self.uv.extend(uv or [(0.,0.)]*len(indices))
        self.colors.extend([(*color,1)]*len(indices))

    def finish(self):
        mesh = bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.points, [], self.polys)
        for m in self.mats:
            mesh.materials.append(m)
        if self.mats:
            uv = mesh.uv_layers.new()
            uv.data.foreach_set("uv", [x for pair in self.uv for x in pair])
            col = mesh.color_attributes.new(name='Salt', type='FLOAT_COLOR', domain='CORNER')
            col.data.foreach_set("color", [x for rgba in self.colors for x in rgba])
            for i, face in enumerate(mesh.polygons):
                face.material_index = self.indices[i]
                face.use_smooth = True
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts)>4])
        for e in bm.edges:
            if e.is_manifold and e.calc_face_angle() > .93:
                e.smooth = False
        bm.to_mesh(mesh)
        bm.free()
        mesh.update()
        ob = bpy.data.objects.new(self.name, mesh)
        bpy.context.collection.objects.link(ob)
        return ob


shell = Surface('Keel', [oak,cloth,bronze])
fine = Surface('Lashings', [cloth,bronze])
proxy = Surface('WreckPhysics', [])


def strip(surface, path, profile, material=0, tint=wood, guide=(0,1,0)):
    # Transport the section along the keel or rope. Each board uses a single
    # grain band, and its UV length follows actual centreline arc length.
    path = list(map(V, path))
    rings = []
    start = rng.random()
    band = rng.randrange(13)/13
    length = 0
    for i,p in enumerate(path):
        tangent = (path[min(i+1,len(path)-1)]-path[max(i-1,0)]).normalized()
        a = tangent.cross(V(guide)).normalized()
        b = a.cross(tangent)
        ring = [surface.add(p+a*x+b*y) for x,y in profile]
        if i:
            u = start + length*.44
            length += (p-path[i-1]).length
            v = start + length*.44
            for j in range(len(ring)):
                low = band+.036+profile[j-1][1]*.31
                high = band+.036+profile[j][1]*.31
                surface.face([rings[-1][j-1],ring[j-1],ring[j],rings[-1][j]],material,tint,
                             [(u,low),(v,low),(v,high),(u,high)])
        rings.append(ring)
    surface.face(rings[0],material,tint)
    surface.face(rings[-1][::-1],material,tint)


def round_beam(surface, path, radius, mat=0, color=wood, count=8):
    delta = (V(path[-1])-V(path[0])).normalized()
    guide = (1,0,0) if abs(delta.y)>.83 else (0,1,0)
    profile = [(radius*cos(tau*i/count),radius*sin(tau*i/count)) for i in range(count)]
    strip(surface,path,profile,mat,color,guide)


def line(a,b,sag=0.):
    path = [V(a).lerp(V(b),i/12)+V((0,-sag*sin(pi*i/12),0)) for i in range(13)]
    round_beam(fine,path,.018,0,rope,6)


def rim(t,h):
    # Flared sides on a rising keel. The strakes meet at opposing stems.
    breadth = .085+1.46*(1-abs(t)**2.18)*(.34+.66*sin(h*pi*.485))
    return breadth, -.25+1.94*h+(.45+.55*h)*(.79*t**4+.15*t), t*(4.25+.49*h)


def point(t,h,side,offset=0):
    b,y,z = rim(t,h)
    return V((side*(b+offset),y,z))


board = [(-.064,-.119),(.032,-.119),(.052,-.095),(.044,.103),(.028,.12),(-.055,.12)]
for side in [-1,1]:
    for j in range(10):
        h = (j+.5)/10
        # Torn-away midship planks expose the frames.
        cuts = [(-1,1)]
        if side==1 and j>=4:
            cuts = [(-1,-.41+rng.uniform(-.18,.14)),(.05+rng.uniform(-.06,.18),1)]
        elif side==-1 and j in [6,7,8]:
            cuts = [(-1,.29+rng.random()*.16),(.57+rng.random()*.15,1)]
        tint = rng.uniform(.60,.99)*(.56 if j<3 else 1)
        color = tuple(c*tint for c in (jade if j in [7,8] else wood))
        for a,b in cuts:
            n=max(4,round(18*(b-a)))
            points=[point(a+(b-a)*i/n,h,side,.02*(j%2)) for i in range(n+1)]
            if len(cuts)>1:
                # Peel and fracture the exposed strakes at the breach.
                tip=0 if a>-1 else -1
                points[tip]+=V((.11*side,rng.uniform(-.22,.18),0))
                start=points[tip]
                direction=(start-points[1 if tip==0 else -2]).normalized()
                for k in [-1,1]:
                    p=start+V((0,k*.052,0))
                    q=p+direction*rng.uniform(.07,.36)+V((.06*side,.06*k,0))
                    round_beam(shell,[p,q],.033,0,wood,5)
            strip(shell,points,board,0,color)
    for a,b in ([(-1,-.44),(.09,1)] if side==1 else [(-1,1)]):
        path = [point(a+(b-a)*i/26,1,side) for i in range(27)]
        round_beam(shell,path,.085,0,wood,10)
        for h in [.705,.9]:
            round_beam(shell,[point(a+(b-a)*i/26,h,side,.073) for i in range(27)],.023,2,brass,6)
    for n in range(-8,9):
        t=n/9
        end=(.5+.27*sin(1.8*n)) if side==1 and n in [-3,-2,-1,0] else 1.02
        round_beam(shell,[point(t,i*end/9,side,-.095) for i in range(10)],.078,0,wood,8)
        for j in (3,5,8,9):
            if j/10>end:continue
            p=point(t,(j+.5)/10,side,.064)
            round_beam(fine,[p,p+V((.035*side,0,0))],.026,1,brass,7)
    # Physical outer skin follows both curvature and the breach.
    rings=[]
    for n in range(-18,19):
        rings.append([proxy.add(point(n/18,h,side)) for h in [0,.39,.73,1.03]])
        if len(rings)>1:
            for j in range(3):
                if side==1 and -7<=n<=1 and j>0:continue
                proxy.face([rings[-2][j],rings[-1][j],rings[-1][j+1],rings[-2][j+1]])

for sign in [-1,1]:
    stem = [point(sign,h/10,1,-.085) for h in range(11)]
    tip = stem[-1]
    stem.extend([tip+V((0,.58*sin(i*.155),sign*.24*sin(i*.31))) for i in range(1,13)])
    round_beam(shell,stem,.128,0,wood,12)
    round_beam(shell,stem[-5:],.132,2,brass,12)
    round_beam(proxy,stem[::2],.142)
    # Mooring hawse with oxidised rim.
    for side in [-1,1]:
        p=point(.84*sign,.837,side,.105)
        ring=[p+V((-side*sign*.07*cos(i*tau/20),.11*sin(i*tau/20),.13*cos(i*tau/20))) for i in range(21)]
        round_beam(fine,ring,.028,1,brass,7)

for n in range(-5,6):
    x=n*.175
    z=4.*(1-abs(x)*.45)
    strip(shell,[(x,.44,-z),(x,.44,z)],[(b*.9,a) for a,b in board],0,wood)
for t in [-.66,.31,.62]:
    b,y,z=rim(t,.63)
    strip(shell,[(-b,y,z),(b,y,z)],[(-.14,-.05),(.14,-.05),(.14,.05),(-.14,.05)],0,wood)
    round_beam(proxy,[(-b,y,z),(b,y,z)],.12)
for i in range(-9,9):
    proxy.face([proxy.add(point(n/10,.38,side)) for n,side in [(i,-1),(i,1),(i+1,1),(i+1,-1)]])

foot=V((0,.27,-.23))
mast=V((-.84,6.33,.11))
yard=foot.lerp(mast,.8)
spar=V((1.05,.14,-2.57))
round_beam(shell,[foot,mast],.136,0,wood,14)
round_beam(proxy,[foot,mast],.14)
round_beam(shell,[yard-spar,yard+spar],.088,0,wood,12)
for side in [-1,1]:
    line(yard+side*spar,mast,.12)
    line(mast,point(side*.96,1,1),.24)
    for h in ([.32,.54] if side<0 else [.79,.86]):
        p=foot.lerp(mast,h)
        round_beam(fine,[p,p+V((-.008,.052,0))],.151,1,brass,16)
    for i in range(4):
        line(yard,point(i*.089-.23,1,side),.07)
    for i in range(1,10):
        a=point(-.23,1,side).lerp(yard,i/11)
        b=point(.037,1,side).lerp(yard,i/11)
        line(a,b,.03)

# A torn sail attached to the yard, curved under a crosswind. Separate
# panel boundaries permit actual open slits instead of an opacity mask.
for panel in range(7):
    rows=[]
    for i in range(9):
        u=(panel+i/8)/7
        hem=1.94+.31*cos(u*24)+.22*sin(39*u)+rng.uniform(-.09,.09)
        row=[]
        for j in range(11):
            v=j/10
            w=(u-.5)*1.88+(panel-3)*.009*v*v
            if i==0 or i==8:w+=(1 if i==0 else -1)*.018*v**3
            y=hem*v
            if j==10 and rng.random()<.29:y-=rng.uniform(.21,.55)
            p=yard+spar*w+V((.16*v,-y,.48*sin(pi*v*.77)+(.046+.078*v)*sin(u*59+v*3.4)+.14*v*cos(18*u)))
            p.x+=.43*sin(pi*v*.84)+.1*sin(u*47+3*v)
            row.append(shell.add(p))
            if i and j:
                tint = chalk if panel in (0,6) or j==2 else jade
                if j==3:tint=(.62,.26,.11)
                shell.face([rows[-1][j-1],rows[-1][j],row[j],row[j-1]],1,tint)
        rows.append(row)
    p=yard+spar*((panel-3)/3.7)
    round_beam(fine,[p-spar*.013,p+spar*.013],.102,0,rope,10)

for ob in [shell.finish(),fine.finish(),proxy.finish()]:
    ob.select_set(True)
bpy.context.view_layer.objects.active=bpy.data.objects['Keel']
bpy.ops.file.pack_all()
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(HERE/'lighter.blend'),compress=True)
for part in ['lighter','proxy']:
    for ob in bpy.context.scene.objects:
        ob.select_set((ob.name=='WreckPhysics')==(part=='proxy'))
    bpy.ops.export_scene.gltf(filepath=str(DEST/(part+'.glb')),use_selection=True,
                              export_tangents=True,export_vertex_color="ACTIVE",
                              export_active_vertex_color_when_no_material=True)
