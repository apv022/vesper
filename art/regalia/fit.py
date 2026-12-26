"""Model gilded fittings around a read-only copy of the current traveler."""
from pathlib import Path
from math import sin, cos, pi, sqrt
from mathutils import Vector
import bpy,bmesh,numpy as np
src=Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(src.parent/"pathfinder/Wayfarer.blend"))
bpy.context.preferences.filepaths.save_version=0
ref=bpy.data.objects["Wayfarer"]
arm=ref.find_armature()
arm.data.pose_position='REST'
tau=2*pi
# Shared modeling helpers from Vesper's Pathfinder tailor. Coordinates Y up.
vertices=[];faces=[];weights=[];slots=[];uv=[]
def vert(p,b,tex=None):
    x,y,z=p
    vertices.append((x,-z,y))
    weights.append({b:1} if type(b)==str else b)
    uv.append(tex if tex is not None else ((x+z*.42)*3,(y-z*.42)*3))
    return len(vertices)-1
def face(m,*f):
    slots.append(m)
    faces.append(f)
def patch(m,b,fn,n,h,wrap=False,uvscale=(1,1),reverse=False):
    rows=[]
    for j in range(h+1):
        t=j/h
        row=[]
        for i in range(n if wrap else n+1):
            u=i/n
            row.append(vert(fn(u,t),b(u,t) if callable(b) else b,(u*uvscale[0],t*uvscale[1])))
        if rows:
            for i in range(n):
                k=(i+1)%len(row)
                ids=(rows[-1][i],rows[-1][k],row[k],row[i])
                face(m,*(ids[::-1] if reverse else ids))
        rows.append(row)
def oval(m,b,p,r,n=12):
    x,y,z=p;w,h,d=r
    patch(m,b,lambda u,t:(x+w*sin(tau*u)*sin(pi*t),y-h*cos(pi*t),z+d*cos(tau*u)*sin(pi*t)),n,n//2,True)
def lathe(m,b,rows,x=0,n=32,fold=None):
    rings=[]
    for j,row in enumerate(rows):
        y,w,d,*rest=row
        z=rest[0] if rest else 0
        ring=[]
        for i in range(n):
            a=tau*i/n
            p=(x+w*sin(a),y,z+d*cos(a))
            if fold:p=fold(*p,a,j)
            ring.append(vert(p,b if not callable(b) else b(*p),(i*2/n,y*4)))
        if rings:
            for i in range(n):
                k=(i+1)%n
                face(m,rings[-1][i],rings[-1][k],ring[k],ring[i])
        rings.append(ring)
def cord(m,b,pts,r=.003,n=4):
    rings=[]
    for j,p in enumerate(pts):
        d=(Vector(pts[min(j+1,len(pts)-1)])-Vector(pts[max(0,j-1)])).normalized()
        a=d.cross(Vector((0,0,1)) if abs(d.z)<.95 else Vector((0,1,0))).normalized()
        c=d.cross(a)
        ring=[vert(Vector(p)+(a*cos(tau*i/n)+c*sin(tau*i/n))*(r(j) if callable(r) else r),b if not callable(b) else b(*p)) for i in range(n)]
        if rings:
            for i in range(n):
                k=(i+1)%n
                face(m,rings[-1][i],rings[-1][k],ring[k],ring[i])
        rings.append(ring)
def band(m,b,x,y,w,d,h,z=0):
    lathe(m,b,[(y-h/2,w-.004,d-.004,z),(y-h*.38,w,d,z),(y+h*.38,w,d,z),(y+h/2,w-.004,d-.004,z)],x)
steel,gold,ruby,lining=range(4)
H,B='Head','Body'

# A continuous bias-cut facing turns the five open rolled edges into a
# closed collar. The inner edge tracks the neck, the lower edge the chest.
def facing(u,t):
    a=tau*u
    width,depth,y=[(.182,.155,1.45),(.155,.136,1.492),(.12,.114,1.53),
                   (.102,.102,1.549),(.084,.091,1.561),(.062,.066,1.56),
                   (.043,.043,1.543)][round(t*6)]
    bias=.006*sin(3*a+.41)+.004*sin(5*a+3*t)
    return (width*sin(a),y-.027*cos(a)+bias,depth*cos(a))
def facing_weight(u,t):
    q=.67*max(0.,(t-.48)/.52)
    return {B:1.-q,H:q}
patch(lining,facing_weight,facing,48,6,True,(2.4,.63))

# The two rigid shoulder stacks pivot with the upper arm. A short articulated
# steel lame bridges each inner edge to the collar without freezing the arm.
for sign,suffix in [(-1,"R"),(1,"L")]:
    def bridge(u,t,lift=0.):
        a=(u-.5)*3.87
        x=.097+.132*t+.014*abs(sin(a))+.005*cos(2*a)
        h=1.564-.009*t-.123*(1-cos(a))-.030*t*t
        r=.174-.039*t+lift
        return sign*x,h+lift*cos(a),r*sin(a)
    def bind(t):
        arm_share=.76*t*t
        return {B:1.-arm_share,"Arm"+suffix:arm_share}
    patch(steel,lambda u,t:bind(t),bridge,30,6,reverse=sign<0)
    # Turn both ends under. A solid return covers the gap between the
    # torso and the rotating upper arm on steep views or a raised guard.
    for edge in (0.,1.):
        def returned(u,v):
            x,y,z=bridge(u,edge)
            x-=sign*.018*v
            return (x,y+v*(1.434-y)*.74,z*(1.-.49*v))
        patch(steel,lambda u,v:bind(edge),returned,30,2,reverse=(sign<0)==bool(edge))
    for t,radius in [(.025,.003),(.998,.004)]:
        cord(gold,bind(t),[bridge(u,t,.003) for u in np.linspace(0,1,24)],radius)
    for u in (.19,.38,.62,.81):
        oval(gold,bind(.75),bridge(u,.75,.003),(.004,.004,.004),8)

# Diadem with eight pierced reed finials and cabochons. The back of the hoop
# sweeps upward to let the wearer's gathered hair through under the band.
def crown(a,y=0,d=0):
    return ((.109+d)*sin(a),1.736+.038*max(0,-cos(a))**3+y,(.137+d)*cos(a))
def ribbon(a,t):
    h=.003*cos(8*a)
    return crown(a,.028*t+h,.003*sin(t*pi))
patch(gold,H,lambda u,t:ribbon(u*tau,t),80,4,True)
for h in [.001,.027]:
    cord(gold,H,[crown(a,h+.003*cos(8*a),.003) for a in np.linspace(0,tau,81)],.0038,5)
for i in range(8):
    a=i*tau/8
    height=(.112 if not i else .082 if i%2==0 else .065)
    for sign in (-1,1):
        cord(gold,H,[crown(a+sign*(.176*(1-t)+.025*sin(2*pi*t)),.023+t*height,.003+.005*t) for t in np.linspace(0,1,10)],lambda j:.0056-.00022*j,6)
    oval(gold,H,crown(a,.018,.004),(.013,.024,.013))
    oval(ruby,H,crown(a,.02,.012),(.011,.016,.009),10)
    oval(gold,H,crown(a,height+.022,.009),(.005,.009,.005),8)
    oval(gold,H,crown(a+pi/8,.012,.004),(.005,.005,.005),8)
    cord(gold,H,[crown(a,.022+t*height,.003) for t in (0.,.4,1.)],.0029,5)
# A pointed, fluted breastplate wraps around the sash. Leave the cape free.
def plate(a,t,d=0):
    fold=.003*cos(18*a)+.009*max(0,cos(a))**18
    x=(.207+.014*t+fold+d)*sin(a)
    y=1.081+(.36-.087*max(0,cos(a))**2)*t-.024*(1-t)*max(0,cos(a))**6
    z=(.205-.016*t+fold+d)*cos(a)+.021*sin(a)**2-.009
    return x,y,z
patch(steel,B,lambda u,t:plate(3.46*(u-.5),t),68,10)
for t in [.012,.06]:
    cord(gold,B,[plate(a,t,.002) for a in np.linspace(-1.73,1.73,63)],.003)
# Scalloped edge following the dipped cowl, raised above the steel.
def collar(a,t):
    r=.223+.004*sin(a*8)
    return (r*sin(a),1.343+.027*t+.078*abs(sin(a))**1.4,(r-.003)*cos(a)+.003)
patch(gold,B,lambda u,t:collar((u-.5)*1.85,t),52,3)
for t in (.03,.95):
    cord(gold,B,[collar(a,t) for a in np.linspace(-.925,.925,46)],.0038,6)
for s in (-1,1):
    for i in range(3):
        cord(gold,B,[plate(s*(.42+.15*i+.37*t),.32+.56*t,.003)for t in np.linspace(0,1,24)],.0026)
    for i in range(4):
        oval(gold,B,plate(s*1.25,.1+i*.23,.002),(.005,.005,.005),8)
# A chased solar device at the sternum above the long lower point.
for i in range(16):
    a=i*tau/16
    def ray(x,y,z,r,j):
        u=y*cos(a)-x*sin(a)
        v=y*sin(a)+x*cos(a)
        return (v,1.271+u,.216+z-1.91*v*v-.047*u)
    lathe(gold,B,[(.026,.004,.005),(.059,.011,.007),(.093 if i%2==0 else .073,.001,.001)],n=6,fold=ray)
oval(gold,B,(0,1.271,.217),(.047,.047,.014),16)
oval(ruby,B,(0,1.271,.23),(.032,.032,.012),14)
# Ridged vambraces and greaves, with separate knee cops.
for s,k in ((1,"L"),(-1,"R")):
    for part,x,y,h,w,d in [("Forearm",.265,.929,.177,.054,.061),("Shin",.11,.119,.314,.063,.069)]:
        bone=part+k
        def guard(a,t,lift=0):
            ridge=.009*max(cos(a),0)**8
            bulge=.018*t+.005*sin(t*pi)
            return (x*s+(w+bulge+lift)*sin(a),y+h*t+.013*cos(a)*(2*t-1),(d+bulge+ridge+lift)*cos(a))
        patch(steel,bone,lambda u,t:guard((u-.5)*4.21,t),22,6)
        for t in (.015,.966):
            cord(gold,bone,[guard(a,t,.003)for a in np.linspace(-2.1,2.1,28)],.0034)
        for a in [-1.98,0.,1.98]:
            cord(gold,bone,[guard(a,t,.003) for t in np.linspace(0,1,8)],.0025)
    def knee(u,t):
        a=(u-.5)*3.32
        rise=sin(pi*t)
        return (s*.11+(.05+.032*rise)*sin(a),.394+.203*t+.014*cos(a),(.089+.036*rise)*cos(a)+.018)
    patch(steel,"Shin"+k,knee,24,9)
    for t in (.91,.98):
        cord(gold,"Shin"+k,[knee(u,t) for u in np.linspace(0,1,25)],.0032)
    oval(gold,"Shin"+k,(s*.11,.517,.14),(.014,.021,.006),10)

# Gilt sun embroidered in the royal mantle. Follow the same cloth chart and
# continuous Mantle/Hem skin blend as the underlying traveler.
def cloak(u,t,d=0):
    a=(u-.5)*2
    w=.206+.086*t**.7
    z=-.167-.147*t+.065*a*a+(.012+.017*t)*cos(a*6*pi+.8*sin(4*t+a))
    return (a*w+.03*t*t,1.474-.992*t+.098*t*a*a+.17*a*t+.012*t*sin(9*a),z-d)
def drape(x,y,z):
    blend=max(0,min(1,(1.15-y)/.32))
    return {'Mantle':1-blend,'Hem':blend}
def thread(a,r):
    return cloak(.5+r*1.92*sin(a),.42+r*cos(a),.006)
for r in (.057,.073,.161):
    cord(gold,drape,[thread(a,r) for a in np.linspace(0,tau,76)],.0045)
for i in range(12):
    a=tau*i/12
    for s in (-1,1):
        cord(gold,drape,[thread(a+s*.178*(1-t),.073+(.122 if i%2 else .081)*t) for t in np.linspace(0,1,12)],.0037)
mesh=bpy.data.meshes.new("Sunplate")
mesh.from_pydata(vertices,[],faces)
mesh.update()
actor=bpy.data.objects.new("Sunplate",mesh)
bpy.context.collection.objects.link(actor)
actor.parent=arm
mod=actor.modifiers.new("Ash Court","ARMATURE")
mod.object=arm
for label,rgb,metal in [("Night steel",(.096,.154,.215),.77),("Burnished gold",(.95,.55,.124),.62),("Pomegranate",(.47,.008,.024),.23),
                        ("Bias lining",(.32,.01,.031),0.)]:
    m=bpy.data.materials.new(label)
    m.diffuse_color=(*rgb,1.)
    m.roughness=.37
    m.metallic=metal
    mesh.materials.append(m)
groups={b.name:actor.vertex_groups.new(name=b.name) for b in arm.data.bones}
for i,inf in enumerate(weights):
    assert abs(sum(inf.values())-1)<.00001
    for k,w in inf.items():
        if w>0:groups[k].add([i],w,'REPLACE')
layer=mesh.uv_layers.new()
for f,m in zip(mesh.polygons,slots):
    f.material_index=m
    f.use_smooth=True
for loop in mesh.loops:layer.data[loop.index].uv=uv[loop.vertex_index]
bm=bmesh.new()
bm.from_mesh(mesh)
bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.000015)
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
bm.to_mesh(mesh)
bm.free()
bpy.ops.object.select_all(action='DESELECT')
actor.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active=actor
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Sunplate.blend'),compress=True)
