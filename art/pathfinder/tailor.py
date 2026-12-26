"""Blender 4.3.2, run with -- /path/to/makehuman/data. See README.md."""
from pathlib import Path
import sys, json, bpy, numpy as np
from math import sin, cos, tan, pi, exp, sqrt, atan2
from mathutils import Vector
from collections import defaultdict

src = Path(__file__).resolve().parent
data = Path(sys.argv[-1])
bpy.ops.wm.open_mainfile(filepath=str(src.parent/'ashcourt/Crimson.blend'))
arm = bpy.data.objects['Armature']
for obj in list(bpy.context.scene.objects):
    if obj != arm: bpy.data.objects.remove(obj, do_unlink=True)
arm.data.pose_position='REST'
bpy.context.view_layer.objects.active=arm
arm.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
def add_joint(name,parent,a,b):
    bone=arm.data.edit_bones.new(name)
    bone.parent=arm.data.edit_bones[parent]
    bone.head=a
    bone.tail=b
add_joint('Tress','Head',(0,.142,1.674),(0,.200,1.57))
add_joint('Weave','Tress',(0,.200,1.57),(0,.239,1.466))
add_joint('Tassel','Weave',(0,.239,1.466),(0,.257,1.368))
for sign,k in [(-1,'R'),(1,'L')]:
    add_joint('Wisp'+k,'Head',(.086*sign,-.065,1.697),(.086*sign,-.054,1.60))
bpy.ops.object.mode_set(mode='OBJECT')
arm.animation_data_clear()
bpy.context.preferences.filepaths.save_version=0
rng=np.random.default_rng(301)
tau=2*pi
def image(name,h):
    tex=bpy.data.images.new(name, width=h.shape[1],height=h.shape[0],alpha=False)
    tex.colorspace_settings.name='Non-Color'
    tex.pixels.foreach_set(h.astype('f').ravel())
    tex.pack()
    return tex

y,x=np.mgrid[:512,:512]*(tau/512)
grain=rng.normal(0,.045,x.shape)
rough=grain+0.84*np.sin(67*x+np.sin(4*y))*np.sin(67*y+np.sin(9*x))*.08
for scale in (2,4,8,16,32):
    rough+=.02*np.sin(scale*x+np.sin(5*y))*np.cos(scale*y+np.sin(2*x))
nx,ny=np.gradient(rough)
weave=image('Twill',np.stack([.5+nx,.5+ny,np.sqrt(1-np.minimum(nx*nx+ny*ny,1))*.5+.5,np.ones_like(x)],-1))
# Surface wear at medium as well as weave scale survives mip selection.
patina=np.zeros_like(x)
for freq in (4,8,16,32,64):
    grid=rng.normal(0,.048,(freq,freq))
    u=x*(freq/tau)
    v=y*(freq/tau)
    a,b=u.astype(int),v.astype(int)
    for i in (0,1):
        for j in (0,1):
            patina+=grid[(a+i)%freq,(b+j)%freq]*(1-np.abs(u-a-i))*(1-np.abs(v-b-j))
dust=np.clip(.76+rough+patina,.26,1)
pigment=image('Mottle',np.stack([dust,dust,dust,np.ones_like(x)],-1))
materials=[]
def mat(name,color,metal=0,rough=.77,power=.4):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    nt=m.node_tree
    shader=nt.nodes.get('Principled BSDF')
    shader.inputs['Metallic'].default_value=metal
    shader.inputs['Roughness'].default_value=rough
    shader.inputs['Base Color'].default_value=(*color,1)
    if power:
        node=nt.nodes.new('ShaderNodeTexImage')
        node.image=weave
        node.location=(-650,-280)
        nm=nt.nodes.new('ShaderNodeNormalMap')
        nm.location=(-270,-280)
        nm.inputs['Strength'].default_value=power
        nt.links.new(node.outputs[0],nm.inputs['Color'])
        nt.links.new(nm.outputs[0],shader.inputs['Normal'])
        dye=nt.nodes.new('ShaderNodeTexImage')
        dye.image=pigment
        dye.location=(-720,240)
        mult=nt.nodes.new('ShaderNodeMixRGB')
        mult.location=(-350,240)
        mult.blend_type='MULTIPLY'
        mult.inputs[0].default_value=1
        mult.inputs[2].default_value=(*color,1)
        nt.links.new(dye.outputs[0],mult.inputs[1])
        nt.links.new(mult.outputs[0],shader.inputs['Base Color'])
    materials.append(m)
    return len(materials)-1
skin=mat('Copper skin',(.56,.24,.125),0,.54,.15)
hair=mat('Umber',(.039,.017,.012))
eye=mat('Sclera',(.32,.20,.14),0,.35,0)
iris=mat('Iris',(.029,.014,.008),0,.21,0)
linen=mat('Flax',(.61,.411,.233))
plate=mat('Blued steel',(.105,.17,.218),.7,.38,.18)
gold=mat('Aged brass',(.61,.325,.104),.59,.48,.14)
hide=mat('Oxhide',(.104,.043,.025),0,.57)
wool=mat('Saffron',(.74,.365,.113),0,.8,.72)
cowl=mat('Woad',(.021,.122,.156),0,.87,.72)
highlight=mat('Chestnut',(.113,.048,.019),0,.56,.15)
garnet=mat('Enamel',(.017,.36,.34),.24,.19,0)
# Paint features in a projected 20 x 30 cm face chart. Keep the occiput off it.
fy,fx=np.mgrid[:512,:512]/511
fx=fx*.2-.1
fy=fy*.3+1.50
def spot(x,y,w,h):
    return np.exp(-((np.abs(fx)-x)/w)**2-((fy-y)/h)**2)
def soft(a):
    return np.clip(a+.5,0,1)
brow=spot(.029,1.677,.021,.008)
socket=spot(.031,1.666,.024,.012)
cheek=spot(.041,1.631,.023,.019)
nose=spot(0,1.63,.012,.016)
lipshade=spot(0,1.596,.021,.006)
stubble=soft((1.571+.046*soft((np.abs(fx)-.035)*32)-fy)*50)
stubble*=.62+.27*rng.random(fx.shape)
copper=.87-.22*brow-.24*socket-.06*cheek-.07*nose-.31*lipshade-.51*stubble
copper+=.05*rng.normal(size=fx.shape)+.035*np.sin(220*fx)*np.cos(340*fy)
red=.086*cheek+.095*nose+.13*lipshade
scar=soft((.002-np.abs(fx-.037+.24*(fy-1.665)))*700)*spot(.035,1.662,.014,.027)
# Follow the lip seam and planes of the cheek rather than a uniform tint.
philtrum=spot(.003,1.613,.002,.006)
nostril=spot(.009,1.622,.004,.0025)
mouth=spot(.006,1.601,.016,.005)
copper+=.13*scar-.17*nostril-.06*philtrum-.17*mouth
copper-=.11*spot(.046,1.607,.021,.023)+.15*spot(.026,1.677,.027,.006)
copper+=.085*spot(.041,1.647,.021,.009)+.045*spot(0,1.652,.008,.018)
red+=.14*mouth+.028*spot(.038,1.65,.017,.014)
face_img=image('Salt and sun',np.clip(np.stack([copper+red*.5,copper-red,copper-red*.7,np.ones_like(fx)],-1),.05,1))
for node in materials[skin].node_tree.nodes:
    if node.type=='TEX_IMAGE' and node.image==pigment:node.image=face_img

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
# Retarget MakeHuman's A pose to the Ash Court bind, retaining artist weights.
obj=(data/'3dobjs/base.obj').read_text().splitlines()
v=np.array([l.split()[1:] for l in obj if l.startswith('v ')],float)
for region,w in [('caucasian',.55),('african',.45)]:
    for l in open(data/f'targets/macrodetails/{region}-male-young.target'):
        if not l.startswith('#'):
            i,*d=l.split()
            v[int(i)]+=np.array(d,float)*w
sk=json.load(open(data/'rigs/default.mhskel'))
def pivot(n):
    return v[sk['joints'][sk['bones'][n]['head']]].mean(0)
def link(n):
    side=n[-1]
    for prefix,bone in [('upperarm','Arm'),('lowerarm','Forearm'),('wrist','Hand'),('finger','Hand'),('metacarpal','Hand'),('upperleg','Leg'),('lowerleg','Shin'),('foot','Foot'),('toe','Foot')]:
        if n.startswith(prefix):return bone+side
    if n.startswith(('root','pelvis','spine05','spine04')):return 'Hips'
    if n.startswith(('neck01','shoulder','spine','clavicle','breast')):return 'Body'
    return 'Head'
influences=defaultdict(lambda:defaultdict(float))
for name,entries in json.load(open(data/'rigs/default_weights.mhw'))['weights'].items():
    for i,w in entries:
        influences[i][link(name)]+=w
def rotation(a,b):
    return Vector(a).rotation_difference(Vector(b)).to_matrix()
mapped={'Head':v*.1+[0,.82,-.049],'Body':v*.1+[0,.84,-.021],'Hips':v*.1+[0,.81,0]}
for s,k in ((1,'L'),(-1,'R')):
    for a,b,name,end in [('upperarm01','lowerarm01','Arm','Forearm'),('lowerarm01','wrist','Forearm','Hand'),('upperleg01','lowerleg01','Leg','Shin'),('lowerleg01','foot','Shin','Foot')]:
        start=pivot(a+'.'+k)
        vec=pivot(b+'.'+k)-start
        p,q=[arm.data.bones[part+k].head_local for part in (name,end)]
        target=np.array([p.x,p.z,-p.y])
        delta=np.array([q.x,q.z,-q.y])-target
        r=np.array(rotation(vec,delta))
        mapped[name+k]=(v-start)@r.T*(np.linalg.norm(delta)/np.linalg.norm(vec))+target
    mapped['Foot'+k]=(v-pivot('foot.'+k))*.1+[s*.11,.08,0]
    # Relax the left hand, curl right fingers about the grip.
    p=pivot('wrist.'+k)
    # Set a palm frame from the wrist and metacarpal fan. Thumb points
    # toward the quillon. The left hand keeps its original relaxed flexion.
    down=pivot('finger3-1.'+k)-p
    down/=np.linalg.norm(down)
    across=pivot('finger2-1.'+k)-pivot('finger5-1.'+k)
    normal=np.cross(across,down)
    normal/=np.linalg.norm(normal)
    hand=(v-p)@np.vstack([normal,-down,np.cross(normal,-down)]).T*.084
    x,d,z=hand[:,0].copy(),-hand[:,1].copy(),hand[:,2].copy()
    if s<0:
        # Bend the metacarpals around a 34 mm diameter leather grip.
        # Follow the arc length of each finger instead of scaling a fist.
        radius=np.clip(.031-x+.38*np.maximum(d-.090,0),.018,.047)
        arc=np.clip((d-.079+.22*np.maximum(-z,0))/.026,0,4.30)
        spread=np.clip(d/.079,0.,1.)
        thumb=np.clip((z-.032)*100,0,1)*np.clip((x-.009)*60,0,1)
        hand[:,0]=np.where(d<.079,x-.029*spread,-radius*np.cos(arc))
        hand[:,1]=np.where(d<.079,-d*.875,-.069-radius*np.sin(arc))
        hand[:,0]=hand[:,0]*(1-thumb)+(.023+.25*(x-.030))*thumb
        hand[:,1]=hand[:,1]*(1-thumb)+(-d*.72)*thumb
        hand[:,2]=z*.88+.007-thumb*.024
    else:
        hand[:,0]+=d*.060
        hand[:,0]-=np.maximum(d-.105,0)**2*2.2
    mapped['Hand'+k]=hand+[s*.265,.904,0]
lookup={}
def adapt(i):
    if i in lookup:return lookup[i]
    influence=influences[i]
    w={k:a/sum(influence.values()) for k,a in influence.items()}
    p=sum(a*mapped[k][i] for k,a in w.items())
    lookup[i]=vert(p,w,((p[0]+.1)*5,(p[1]-1.50)/.3) if p[1]>1.50 and p[2]>.007 else None)
    return lookup[i]
group=''
for line in obj:
    if line.startswith('g '):group=line.split()[1]
    if group=='body' and line.startswith('f '):
        ids=[int(it.split('/')[0])-1 for it in line.split()[1:]]
        f=[adapt(i) for i in ids]
        x,z,y=np.mean([vertices[i] for i in f],axis=0)
        m=linen
        if y>1.49:
            m=skin
            if (z>-.035 and y>1.65) or (y>1.724):m=hair
        elif y<.39 or (.73<y<1.11 and abs(x)>.18):m=hide
        elif .91<y<1.04:m=hide
        # Cull buried torso and leg faces while preserving skinning at openings.
        if 1.043<y<1.484 and abs(x)<.16: continue
        if 1.192<y<1.548 and abs(x)>.114: continue
        if .86<y<.97 and abs(x)<.14: continue
        if y>1.738: continue
        if y>.115:face(m,*f)
for s,k in ((1,'L'),(-1,'R')):
    p=pivot('eye.'+k)*.1+[0,.82,-.049]
    oval(eye,'Head',p,(.012,.010,.012),20)
    oval(iris,'Head',p+[0,-.001,.011],(.0062,.0053,.0016),16)
    cord(hair,'Head',[(s*(.012+.041*t),1.683+.005*sin(t*pi)-.0006*t,.109-.017*t*t)for t in np.linspace(0,1,10)],lambda j:.00265-.00024*j)
    # Fine upper lash line, narrow lid and dark limbal ring
    cord(hair,'Head',[(s*(.017+.026*t),1.67+.004*sin(t*pi)+.001*t,.096-.006*t+.004*sin(t*pi))for t in np.linspace(0,1,15)],lambda j:.00065+.0005*sin(j*pi/14))
    oval(iris,'Head',p+[0,.0002,.012],(.004,.004,.001),14)
    # Gilt over overlapping temple pieces
    oval(gold,'Head',(s*.077,1.648,.018),(.004,.013,.009))
    oval(garnet,'Head',(s*.080,1.647,.018),(.004,.007,.006))
# Loose, side-parted crown. Direct the strands back toward a woven knot.
H='Head'
groom_start=len(vertices)
def scalp(a,t):
    front=cos(a)
    line=1.615+.104*((front+1)*.5)**1.36+.007*sin(4*a+.9)+.002*sin(a*15)
    y=line+(1.807-line)*t
    r=sqrt(max(.0001,1-((y-1.681)/.126)**2))
    a+=.43*t+.04*sin(6*t+a)
    return (.092*r*sin(a),y,.002+.12*r*cos(a))
patch(hair,H,lambda u,t:scalp(tau*u,t),56,16,True)

# Parallel transport keeps each flattened lock from twisting about a steep tangent.
def lock(m,b,points,width,depth=.68,n=6):
    prior=None
    axis=Vector((0,1,0))
    for j,p in enumerate(points):
        t=j/(len(points)-1)
        d=(Vector(points[min(j+1,len(points)-1)])-Vector(points[max(0,j-1)])).normalized()
        if abs(d.dot(axis))>.98:axis=Vector((1,0,0))
        axis=(axis-d.dot(axis)*d).normalized()
        normal=d.cross(axis)
        radius=width*(.04+.8*(1-t)**.48+.38*sin(t*pi))
        w=b if not callable(b) else b(t)
        row=[vert(Vector(p)+radius*(axis*cos(tau*i/n)+normal*depth*sin(tau*i/n)),w,(i/n,t)) for i in range(n)]
        if prior:
            for i in range(n):face(m,prior[i],prior[(i+1)%n],row[(i+1)%n],row[i])
        else:face(m,*reversed(row))
        prior=row
    face(m,*prior)
def curve(a,b,c,d,res=14):
    return [tuple((1-t)**3*x+3*t*(1-t)**2*y+3*t*t*(1-t)*z+t**3*w for x,y,z,w in zip(a,b,c,d)) for t in np.linspace(0,1,res)]
def sweep(path,w,i,b=H):
    lock(hair if i%5 else highlight,b,path,w,.79)
    # Fine chestnut filaments on the convex edge share the same weights.
    if i%3==2:return
    line=[]
    for j,(x,y,z) in enumerate(path):
        t=j/(len(path)-1)
        radial=Vector((x,y-1.675,z)).normalized()
        line.append(Vector((x,y,z))+radial*(w*(.66+.33*sin(t*pi))*(1.-t**4)))
    lock(highlight,b,line,.0013,.95,4)

# Full side and back locks angle around the ear, fanning into the tie.
for s in (-1,1):
    for i in range(13):
        f=i/12
        path=curve((s*(.078-.048*f),1.663+.133*f,.043+.014*f),
                   (s*(.111-.062*f),1.69+.119*f,.005),
                   (s*(.1-.074*f),1.58+.18*f,-.128),
                   (s*(.013+.017*f),1.678+.031*f,-.132))
        sweep(path,.011+.002*sin(i),i)
    # Split, swept fringe. One side arches higher than the other.
    for i in range(10):
        f=i/9
        arch=.016 if s==-1 else -.006
        path=curve((-.031+.014*f,1.731+.08*f,.089-.107*f),
                   (s*(.023+.037*f),1.695+.135*f+arch,.163-.111*f),
                   (s*(.112-.044*f),1.734+.078*f+arch,.078-.161*f),
                   (s*(.085-.061*f),1.658+.075*f,-.01-.122*f),17)
        sweep(path,.013+.002*sin(4*i),i+1)
    for i in range(4):
        path=curve((-.031,1.741+i*.011,.083-i*.012),
                   (s*.012,1.679+i*.012,.169-i*.009),
                   (s*(.084+.004*i),1.759-i*.012,.088),
                   (s*(.076+.004*i),1.644+i*.009,.036))
        lock(highlight if i==2 else hair,H,path,.0026,.86,5)
    for i in range(5):
        # Curved flyaways brush the cheek independently from the heavy plait.
        phase=.012*sin(i*2)
        path=curve((s*.063,1.724,.065),
                   (s*(.119+phase),1.705,.034+i*.008),
                   (s*(.057+i*.006),1.656,.102+phase),
                   (s*(.093+phase),1.586+.013*i+(.028 if s>0 else 0.),.047+phase))
        def temple(t):
            alpha=min(1,max(0,(t-.27)*1.83))
            return {H:1-alpha,'WispL' if s>0 else 'WispR':alpha}
        sweep(path,.0054 if i<2 else .0026,i+2,temple)
    for i in range(5):
        path=curve((s*.057,1.682,-.067),(s*.116,1.615,-.05),
                   (s*.05,1.599,-.137),(s*(.044+.01*i),1.556+.012*i,-.101))
        lock(hair,H,path,.005 if i<2 else .002,.88,5)

# Loose fringe grazes one brow and curls towards the temple.
for i in range(6):
    d=i*.0025
    path=curve((-.045,1.74+d,.083),(-.023,1.672+d*1.8,.162),(.053,1.743-d*1.7,.095),(.069+d,1.658+d,.063-d),19)
    lock(hair if i!=4 else highlight,H,path,.0038 if i>0 else .0013)
# Asymmetric comb lines sweep diagonally across the crown to the knot.
for i in range(12):
    f=i/11
    pts=curve((-.042-.018*f,1.726+.054*f,.085-.066*f),
              (.036,1.721+.133*f,.16-.101*f),
              (.106-.084*f,1.776+.084*f,.052-.193*f),
              (.079-.067*f,1.672+.05*f,-.052-.086*f),17)
    sweep(pts,.0074+.002*sin(i*1.8),i+1)
# Ease high rolls back to a continuous rounded silhouette.
for i in range(groom_start,len(vertices)):
    x,z,y=vertices[i]
    if y<1.733:continue
    envelope=1.828-4.9*(x-.007)**2-2.9*z*z+.0018*cos(64*x+10*z)
    excess=y-envelope
    y-=.5*(excess+sqrt(excess*excess+.00009))
    vertices[i]=(x,z,y)
# Cinch the gathered hair behind the head, leaving a few windblown loops.
oval(hair,H,(.002,1.708,-.11),(.052,.045,.053),18)
for i in range(13):
    a=tau*i/13
    lock(highlight if i%4==1 else hair,H,[(.056*cos(a+1.7*t)*sin(t*pi),1.71+.051*cos(t*pi),-.111+.054*sin(a+1.7*t)*sin(t*pi)) for t in np.linspace(0,1,13)],.008)
for j in range(3):
    band(wool,H,0,1.667+j*.006,.034,.032,.007,-.142)
def plait(t):
    return 1.674-.306*t,-.142-.115*t-.022*sin(pi*t)
def strand(t,i):
    phase=t*17.5+i*tau/3
    y,z=plait(t)
    return (.018*sin(phase)*(1-.57*t),y,z+.009*sin(2*phase)*(1.-.64*t))
def influence(t):
    # Smooth transitions at the root, middle and lower joints.
    for a,b,k in [('Head','Tress',.03),('Tress','Weave',.34),('Weave','Tassel',.68)]:
        if t<k+.12:
            v=max(0,(t-k+.12)/.24) if k>.1 else min(1,t/.13)
            v=v*v*(3-2*v)
            return {a:1-v,b:v}
    return {'Tassel':1.}
for i in range(3):
    pts=[strand(t,i) for t in np.linspace(0,.865,40)]
    lock(highlight if i==1 else hair,lambda t:influence(t*.865),pts,.014,.96,8)
    for side in (-1,1):
        line=[(x+.004*side,y,z-.011*(1-j/45)) for j,(x,y,z) in enumerate(pts)]
        lock(highlight if i!=1 else hair,lambda t:influence(t*.865),line,.0019,.95,4)
for j in range(2):
    y,z=plait(.813+j*.026)
    band(gold,'Tassel',0,y,.019,.017,.008,z)
for i in range(14):
    a=i*tau/14
    y,z=plait(.833)
    pts=curve((.009*cos(a),y,z+.009*sin(a)),(.014*cos(a),y-.018,z-.022),
              (.022*cos(a),y-.044,z+.015*sin(a)),(.023*cos(a),y-.06+.014*sin(3*a),z-.008+.021*sin(a)),9)
    lock(highlight if i%4==2 else hair,'Tassel',pts,.006,.83,5)
# Worn, cross-wrapped linen, lapped edge and a shoulder bag worn at hip height.
B='Body'
def pleats(x,y,z,a,j):
    crease=.006*sin(12*a+3*y)+.005*cos(20*a-y*4)+.002*cos(30*a)
    return x+crease*sin(a),y+.009*cos(3*a+j*.55),z+crease*cos(a)
lathe(linen,B,[(1.012,.171,.146),(1.05,.164,.136),(1.082,.17,.15),(1.106,.162,.139),(1.144,.16,.134),(1.233,.171,.136),(1.31,.187,.144),(1.382,.195,.151),(1.422,.197,.147),(1.461,.185,.124),(1.49,.142,.11),(1.51,.104,.082)],n=64,fold=pleats)
def sash(u,t):
    f=u-.5
    x=-.144+.319*t+.043*f
    y=1.114+.348*t-.045*f
    z=.042+.122*sqrt(max(.006,1-(x/.194)**2))+.005*sin(pi*t*4)-.053*min(1,max(0,(t-.748)*8))
    return x,y,z
patch(hide,B,sash,5,26)
for u in [.08,.92]:
    cord(wool,B,[sash(u,t)for t in np.linspace(0,1,26)],.0025)
for t in [.43,.47]:
    cord(gold,B,[sash(u,t) for u in np.linspace(-.05,1.05,11)],.005)
# Indigo cowl, tucked under a brass penannular clasp.
for i in range(5):
    y=1.417+i*.026
    w=.254-.036*i
    d=.204-.017*i
    def roll(x,y,z,a,j):
        fold=.013*cos(3*a+.69*i)+.004*sin(8*a+i)
        r=1+.034*sin(7*a+i)+.028*cos(4*a-.58*i)
        return x*r,y-(.046-.005*i)*cos(a)+fold+.013*sin(a+i),z*r
    lathe(cowl,B,[(y,w-.025,d-.016),(y+.012,w,d),(y+.029,w-.009,d-.003),(y+.058,w-.043,d-.023)],n=60,fold=roll)
    if i in (0,):
        cord(wool,B,[roll((w+.001)*sin(a),y+.012,(d+.001)*cos(a),a,1)for a in np.linspace(-1.24,1.24,33)],.003)
oval(hide,B,(.15,1.408,.157),(.039,.041,.024))
cord(gold,B,[(.15+.029*sin(t),1.408+.029*cos(t),.178)for t in np.linspace(0,5.8,24)],.005)
oval(garnet,B,(.15,1.408,.182),(.014,.017,.007))
# A woven waist wrap keeps the undershirt tucked over the belt.
for i in range(3):
    lathe(cowl,B,[(1.027+i*.025,.178,.163),(1.04+i*.025,.194,.171),(1.072+i*.025,.178,.16)],n=64,
          fold=lambda x,y,z,a,j:(x,y+.021*sin(a+i*.42),z+.0025*cos(a*16)))
band(hide,'Hips',0,1.008,.204,.176,.078)
cord(gold,'Hips',[(.045*sin(a),1.01+.029*cos(a),.181) for a in np.linspace(0,tau,32)],.005)
oval(hide,'Hips',(-.152,.941,.118),(.069,.089,.045),20)
band(hide,'Hips',-.152,.977,.072,.046,.036,.119)
oval(gold,'Hips',(-.152,.955,.161),(.008,.01,.006))
for s,k in ((1,'L'),(-1,'R')):
    a='Arm'+k
    f='Forearm'+k
    t='Shin'+k
    leg='Leg'+k
    boot='Foot'+k
    # Rolled short sleeves. Undyed linen reinforcement on the dominant arm.
    # Saddle-cut layers. A ridge over the clavicle slopes down to the
    # deltoid. Leave the inner arm in linen so it can turn into the chest.
    def saddle(u,t,layer,offset=0.):
        angle=(u-.5)*3.94
        run=layer*.041+.075*t
        rho=.126-.011*layer+.003*cos(4*angle)
        x=.160+run+.008*cos(angle)
        y=1.497-.35*run-.010*layer
        crown=.039-.009*layer
        reach=.98+.14*cos(angle)
        return (s*(x+.004*sin(angle)),y+(crown+offset)*cos(angle)-.061*(1-cos(angle))-.024*t*t*reach,
                (.004+(rho+offset)*sin(angle))*(1.-.045*t))
    for layer in (2,1,0):
        def tile(u,t):return saddle(u,t,layer)
        patch(hide if s<0 else plate,a,tile,22,6,reverse=s<0)
        cord(gold if layer==0 else hide,a,[saddle(u,.981,layer,.002) for u in np.linspace(0,1,24)],.0032,5)
        for edge in (.012,.988):
            cord(hide,a,[tile(edge,t) for t in np.linspace(0,1,8)],.004)
            oval(gold,a,saddle(edge,.80,layer,.003),(.005,.005,.004),8)
    # A pleated sleeve meets the underside of the shoulder guard.
    lathe(hide if s<0 else plate,a,[(1.385,.074,.081),(1.416,.067,.075),(1.461,.048,.052),(1.477,.032,.031),(1.482,.002,.002)],s*.221,n=28,
          fold=lambda x,y,z,r,j:(x-.010*s*j,y-.015*s*sin(r),z+.004*sin(11*r)))
    lathe(linen,a,[(1.205,.063,.068),(1.242,.074,.079),(1.267,.067,.069),(1.32,.073,.076),(1.415,.064,.083),(1.431,.043,.052)],s*.233,n=32,fold=lambda x,y,z,r,j: (x+s*.023*max(0,(1.45-y)/.23)+.005*sin(10*r),y+.01*cos(2*r),z+.005*sin(10*r)))
    for i in range(3):
        band(cowl,a,s*.255,1.209+.018*i,.083,.089,.022)
    lathe(hide,f,[(.926,.038,.044),(.976,.045,.048),(1.07,.056,.059),(1.116,.051,.055)],s*.265)
    for i in range(4):
        r=.046+i*.0047
        band(wool if s<0 else hide,f,s*.265,.944+.044*i,r,r+.004,.019)
    for y,r in [(.94,.044),(1.093,.057)]:
        band(gold,f,.265*s,y,r,r+.005,.006)
    for i in range(3):
        # Strap keepers and copper rivets.
        oval(gold,f,(s*.265,.971+i*.046,.054+i*.004),(.006,.007,.005),8)
    # Alternating panels are bound to each leg to avoid bridging the stride.
    def flap(u,t):
        a=(u-.5)*1.72
        return (s*(.103+.113*sin(a)),.995-.376*t+.056*t*u+.016*cos(6*a)*t,.032+.132*cos(a)+.006*sin(a*14))
    patch(cowl,lambda u,t:{'Hips':1-t,leg:t},flap,22,12)
    for j in (.936,.972):
        cord(wool,leg,[flap(u,j) for u in np.linspace(0,1,23)],.003)
    lathe(hide,boot,[(.005,.058,.133,.064),(.027,.061,.137,.064),(.06,.059,.132,.064),(.087,.052,.089,.026),(.13,.051,.058,.002)],s*.11)
    band(hide,boot,s*.11,.018,.064,.138,.019,.064)
    lathe(hide,t,[(.091,.052,.062),(.18,.048,.059),(.309,.064,.072),(.408,.067,.074),(.472,.055,.061)],s*.11)
    for y,w in [(.146,.052),(.36,.069),(.419,.067)]:
        band(hide,t,s*.11,y,w+.004,w+.01,.025)
    lathe(linen,leg,[(.585,.079,.081,.015),(.629,.09,.096,.022),(.701,.098,.109,.019),(.782,.092,.117,.012),(.934,.102,.128,.008),(.989,.092,.128)],s*.098,n=44,fold=lambda x,y,z,a,j:(x+.006*sin(10*a+.26*j),y+.021*cos(2*a),z+.006*sin(14*a-.3*j)))
# Wind-driven cloak with an asymmetric hem.
def cloak(u,t,d=0):
    a=(u-.5)*2
    w=.206+.086*t**.7
    z=-.167-.147*t+.065*a*a+(.012+.017*t)*cos(a*6*pi+.8*sin(4*t+a))
    return (a*w+.03*t*t,1.474-.992*t+.098*t*a*a+.17*a*t+.012*t*sin(9*a),z-d)
def drape(x,y,z):
    blend=max(0,min(1,(1.15-y)/.32))
    return {'Mantle':1-blend,'Hem':blend}
patch(cowl,lambda u,t:drape(*cloak(u,t)),cloak,72,32,False,(2,4))
def stitch(path,r=.006):
    cord(wool,drape,[cloak(u,t,.008) for u,t in path],r)
for i in [.014,.038]:
    for u in (i,1-i):stitch([(u,t)for t in np.linspace(0,1,34)])
    stitch([(u,1-i*.7)for u in np.linspace(0,1,73)])
# Diamond stitch motif across the trailing hem.
for i in range(10):
    u=.075+.085*i
    stitch([(u+.041*sin(a),.895+.04*cos(a)) for a in np.linspace(0,tau,17)],.0032)
W='Sword'
cord(hide,W,[(-.265,.835,-.159),(-.265,.835,.128)],.017,16)
oval(gold,W,(-.265,.835,-.17),(.028,.027,.042))
cord(gold,W,[(-.265+.158*t,.835,.113+.023*t*t) for t in np.linspace(-1,1,25)],.013,12)
for s in (-1,1):
    oval(gold,W,(-.265+.158*s,.835,.136),(.016,.017,.02))
lathe(plate,W,[(.12,.04,.01),(.29,.037,.009),(.86,.018,.007),(1.013,.001,.001)],n=8,fold=lambda x,y,z,a,j:(-.265+x,.835-z,y))
cord(gold,W,[(-.265,.846,.12),(-.265,.845,.789)],.003)
mesh=bpy.data.meshes.new('Wayfarer')
mesh.from_pydata(vertices,[],faces)
mesh.update()
actor=bpy.data.objects.new('Wayfarer',mesh)
bpy.context.collection.objects.link(actor)
actor.parent=arm
mod=actor.modifiers.new('Ash Court','ARMATURE')
mod.object=arm
groups={b.name:actor.vertex_groups.new(name=b.name) for b in arm.data.bones}
for i,inf in enumerate(weights):
    assert abs(sum(inf.values())-1)<1e-5
    for k,w in inf.items():
        if w>0:groups[k].add([i],w,'REPLACE')
for m in materials:mesh.materials.append(m)
layer=mesh.uv_layers.new()
for f,m in zip(mesh.polygons,slots):
    f.material_index=m
    f.use_smooth=True
for loop in mesh.loops:layer.data[loop.index].uv=uv[loop.vertex_index]
import bmesh
bm=bmesh.new()
bm.from_mesh(mesh)
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context="VERTS")
bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.000015)
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
bm.to_mesh(mesh)
bm.free()
# Shape keys are confined to the near mesh. Keep eyeballs recessed while
# the upper lid travels down and the lower lid rises to meet it.
actor.shape_key_add(name="Basis")
lid=actor.shape_key_add(name="Blink")
breath=actor.shape_key_add(name="Exertion")
facial={v:f.material_index for f in mesh.polygons if f.material_index in [skin,hair,eye,iris] for v in f.vertices}
for idx,slot in facial.items():
    x,depth,y=mesh.vertices[idx].co
    z=-depth
    if z<.069 or y<1.55:continue
    if slot in [eye,iris]:
        lid.data[idx].co.y+=.005
        continue
    lateral=abs(x)-.0293
    weight=max(0.,min(1.,( .0175-abs(lateral))/.006))
    if 1.656<y<1.681 and weight and z>.086:
        mid=1.668+.03*lateral
        falloff=max(0.,min(1.,(1.681-y)/.006,(y-1.656)/.006))
        lid.data[idx].co.z+=(mid-y)*weight*falloff
        lid.data[idx].co.y-=.0015*weight*falloff
    if slot==skin:
        jaw=max(0.,min(1.,(1.603-y)/.005))*exp(-((x/.045)**2))
        breath.data[idx].co.z-=jaw*.0038
        breath.data[idx].co.y+=jaw*.001
    if 1.68<y<1.697:
        breath.data[idx].co.z-=.0028*exp(-((abs(x)-.019)/.021)**2-((y-1.684)/.007)**2)
arm.data.pose_position='POSE'
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Wayfarer.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(src.parents[1]/'game/pathfinder/Wayfarer.glb'), export_format='GLB',use_visible=True,export_yup=True,export_skins=True,export_animations=False,export_animation_mode='NLA_TRACKS',export_force_sampling=True,export_rest_position_armature=True)
# Blender 4.3 glTF may discard the constant MixRGB tint when gathering textures.
import struct
file=src.parents[1]/'game/pathfinder/Wayfarer.glb'
raw=file.read_bytes()
offset=20+struct.unpack_from('<I',raw,12)[0]
gltf=json.loads(raw[20:offset])
for m in gltf['materials']:
    pbr=m['pbrMetallicRoughness']
    node=bpy.data.materials[m['name']].node_tree.nodes['Principled BSDF']
    pbr['baseColorFactor']=list(node.inputs['Base Color'].default_value)
payload=json.dumps(gltf,separators=(',',':')).encode()
payload+=b' '*(-len(payload)%4)
size=20+len(payload)+len(raw)-offset
file.write_bytes(struct.pack('<4sIII4s',b'glTF',2,size,len(payload),b'JSON')+payload+raw[offset:])
