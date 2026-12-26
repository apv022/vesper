"""Blender 4.3.2, run with -- MODEL /path/to/makehuman/data. See README.md."""
from pathlib import Path
import sys, json, bpy, numpy as np
from math import sin, cos, tan, pi, exp, sqrt, atan2
from mathutils import Vector
from collections import defaultdict

src = Path(__file__).resolve().parent
data = Path(sys.argv[-1])
bpy.ops.wm.open_mainfile(filepath=str(src.parent/'marketfolk/Wardrobe.blend'))
arm = bpy.data.objects['Armature']
for obj in list(bpy.context.scene.objects):
    if obj != arm: bpy.data.objects.remove(obj, do_unlink=True)
arm.data.pose_position='REST'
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

# Per-character recipes. Morph contributions sum to one.
identity=sys.argv[-2]
watch=identity=='Watch'
person=1 if watch else ['Sela','Tavi','Bram','Isla'].index(identity)
woman=person in (0,3)
morphs=[
 [('caucasian-female-young',.56),('asian-female-young',.32),('caucasian-female-old',.12)],
 [('african-male-young',.77),('asian-male-young',.23)],
 [('caucasian-male-old',.55),('caucasian-male-young',.29),('african-male-old',.16)],
 [('asian-female-old',.27),('african-female-young',.55),('asian-female-young',.18)]
][person]
if watch:
    morphs=[('asian-male-young',.42),('caucasian-male-young',.29),('african-male-old',.29)]
skin=mat('Complexion',[(.67,.345,.211),(.484,.223,.116) if watch else (.334,.122,.056),(.5,.246,.144),(.45,.198,.105)][person],0,.66,.12)
hair=mat('Locks',[(.087,.022,.013),(.021,.010,.008),(.116,.074,.055),(.032,.016,.012)][person],0,.75,.17)
eye=mat('Ivory',(.55,.48,.41),0,.39,0)
iris=mat('Ink',(.015,.009,.007),0,.38,0)
linen=mat('Doublet',[(.036,.211,.172),(.453,.153,.045),(.16,.207,.25),(.295,.038,.074)][person])
gold=mat('Brass',(.805,.461,.153),.63,.4,.14)
hide=mat('Boot',(.087,.036,.017),0,.59)
wool=mat('Shawl',[(.24,.045,.1),(.48,.354,.203),(.298,.146,.046),(.06,.13,.22)][person],0,.88,.75)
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
lipshade=spot(0,1.600,.023,.008)
stubble=soft((1.571+.046*soft((np.abs(fx)-.035)*32)-fy)*50)
stubble*=.62+.27*rng.random(fx.shape)
copper=.87-.22*brow-.24*socket-.06*cheek-.07*nose-.49*lipshade-(.0 if woman else .41)*stubble
copper+=.05*rng.normal(size=fx.shape)+.035*np.sin(220*fx)*np.cos(340*fy)
red=.089*cheek+.084*nose+.22*lipshade
copper-=.32*spot(.006,1.626,.003,.002)+.18*spot(0,1.599,.019,.002)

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
# Retarget MakeHuman's A pose to the Marketfolk bind, retaining artist weights.
obj=(data/'3dobjs/base.obj').read_text().splitlines()
v=np.array([l.split()[1:] for l in obj if l.startswith('v ')],float)

for morph,w in morphs:
    for l in open(data/f'targets/macrodetails/{morph}.target'):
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

# Align the gaze and clavicle with the shared Wardrobe rest transforms.
eyes=pivot('eye.L')*.1
head_offset=[0,1.67-eyes[1],.080-eyes[2]]
hip=pivot('upperleg01.L')
shoulder=pivot('upperarm01.L')
torso=(v-hip*[0,1,0])*[.1,.51/(shoulder[1]-hip[1]),.1]+[0,.91,-.02]
mapped={'Head':v*.1+head_offset,'Body':torso,'Hips':torso}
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
    # Relax both hands.
    p=pivot('wrist.'+k)
    wrist=np.array(rotation(pivot('finger3-1.'+k)-p,[.035*s,-1,.08]))
    hand=(v-p)@wrist.T*.094
    if watch and s<0:
        t=np.maximum(-hand[:,1]-.068,0)*31
        radial=.032+hand[:,0]
        hand[:,0]=radial*np.cos(t)-.032
        hand[:,1]=np.where(t>0,-.068-radial*np.sin(t),hand[:,1])
        hand[:,0]+=.024
    mapped['Hand'+k]=hand+[s*.265,.904,0]
lookup={}
def adapt(i):
    if i in lookup:return lookup[i]
    influence=influences[i]
    w={k:a/sum(influence.values()) for k,a in influence.items()}
    p=sum(a*mapped[k][i] for k,a in w.items())
    # Ease cloth around arms and trouser legs without altering finger weights.
    x,y,z=p
    sleeve=sum(t for k,t in w.items() if k.startswith(('Arm','Forearm')))
    leg=sum(t for k,t in w.items() if k.startswith(('Leg','Shin')))
    if sleeve:
        center=.255 if x>0 else -.255
        p[0]+=sleeve*.22*(x-center)
        p[2]+=sleeve*(.23*z+.004*sin(y*104+x*24))
    if leg:
        inset=max(0,min(1,(y-.51)/.21))
        center=.107 if x>0 else -.107
        p[0]+=leg*(.12-.4*inset)*(x-center)
        p[2]+=leg*(.18-.34*inset)*z
    lookup[i]=vert(p,w,((p[0]+.1)*5,(p[1]-1.50)/.3) if p[1]>1.48 else None)
    return lookup[i]
group=''
for line in obj:
    if line.startswith('g '):group=line.split()[1]
    if group!='body' or not line.startswith('f '):continue
    f=[adapt(int(it.split('/')[0])-1) for it in line.split()[1:]]
    x,minus_z,y=np.mean([vertices[i] for i in f],axis=0)
    z=-minus_z
    if y<.14 or (watch and y>1.728):continue
    if abs(x)<.16 and .875<y<1.456:continue
    m=linen
    if y>1.502 and abs(x)<.103:
        m=skin
        if y>1.724 or (y>1.626 and z<-.026):m=hair
    elif y<.82 and abs(x)<.206:m=iris
    elif y<.942 and abs(x)>.18:m=skin
    elif abs(x)>.18 and y<1.12:m=wool
    face(m,*f)
H='Head'
for s,k in ((1,'L'),(-1,'R')):
    p=pivot('eye.'+k)*.1+head_offset
    oval(eye,H,p+[0,0,.003],(.014,.012,.013),24)
    oval(iris,H,p+[0,.0004,.0155],(.0056,.0056,.0014),18)
    oval(eye,H,p+[.001,.002,.0169],(.0009,.0009,.0004),8)
    # Follow the supraorbital ridge and taper into the temple.
    cord(hair,H,[(s*(.011+.044*t),1.686+.005*sin(t*pi)-.002*t,.111-.021*t*t) for t in np.linspace(0,1,14)],lambda j:.0032-.00019*j,6)
    cord(iris,H,[(s*(.016+.026*t),1.671+.004*sin(t*pi)+.001*t,.095-.004*t+.002*sin(t*pi)) for t in np.linspace(0,1,15)],lambda j:.00055+.00052*sin(j*pi/14))

# Side part, wind-combed ridges and a point at the nape.
def locks(a,t):
    front=max(0,cos(a))
    reach=2.07-.855*front**1.2+.35*max(0,-cos(a))+.06*sin(5*a)
    angle=t*reach
    a+=.54*(1-t)+.135*sin(4*t)
    r=1+.025*sin(26*a+3*t)+.016*sin(13*a-t)+.027*sin(6*a+4*t)
    r*=1+.045*(person==1)*sin(16*t+16*a)
    return (.087*r*sin(a)*sin(angle)-.015*(1-t),1.677+.123*r*cos(angle),.008+.116*r*cos(a)*sin(angle))
if not watch:
    patch(hair,H,lambda u,t:locks(tau*u,1-t),104,20,True)
    for i in range(45):
        a=i*tau/45
        cord(hair,H,[locks(a,t) for t in np.linspace(.15,1+.023*sin(i),13)],lambda j:.0035*sin(.12+.24*j),5)
for s in (-1,1):
    if woman:
        for i in range(12):
            q=i/12
            def fall(t):
                a=.86+.97*q+.18*sin(5*t+2*q)
                root=min(1,t*4)
                return s*(.081+.011*sin(8*t+q))*sin(a)*(.55+.45*root),1.751-(.22+.086*sin(3*q)+.072*(person==0))*t,.091*cos(a)*root-.051*t+.033*sin(7*t+q)
            cord(hair,H,[fall(t) for t in np.linspace(0,1,19)],lambda j:.001+.014*sin(pi*j/18)**.65,7)
        cord(gold,H,[(.078*s,1.625+.019*cos(t),.023+.014*sin(t)) for t in np.linspace(0,tau,21)],.002)
    if person==2:
        for i in range(19):
            a=i/18
            cord(hair,H,[(s*(.004+.063*a)*(1-.42*t),1.578+.065*a-(.059+.016*sin(4*a))*t,.111-.069*a*a-.021*t+.007*sin(t*pi)) for t in np.linspace(0,1,9)],lambda j:.009-.001*j,6)
        for i in range(3):
            cord(hair,H,[(s*(.002+.039*t),1.61-.017*t-.003*i,.118-.028*t*t) for t in np.linspace(0,1,8)],.004)

# Gored wool skirt and a fitted waist. Split leg influence below the sash.
B='Body'
P='Hips'
def fitting(x,y,z):
    if y>1.01:
        w=max(0,min(1,(y-1.01)/.235))
        return {B:w,P:1-w}
    w=max(0,min(1,(.96-y)/.29))
    left=max(0,min(1,.5+x*5))
    return {P:1-w,'LegL':w*left,'LegR':w*(1-left)}
def hem(x,y,z,a,j):
    t=max(0,1-y)
    r=1+(.022+t*.16)*sin(14*a+.4*sin(13*y))+.014*sin(8*a+21*y)
    return x*r,y+.009*cos(a*7)+t*.18*sin(a),z*r
waist=.141 if woman else .157
length=[.52,.72,.79,.64][person]
rows=[(length,.236,.207),(length+.035,.231,.2),(.848,.221,.182),(.936,.201,.158),(1.036,waist,.128),(1.083,waist+.01,.138),(1.125,waist+.005,.134),(1.221,.17,.143),(1.327,.187,.149),(1.39,.196,.141),(1.442,.19,.108),(1.468,.103,.078),(1.487,.055,.058)]
lathe(linen,fitting,rows,n=54,fold=hem)
for y,w,d in rows[:2]:
    cord(gold if person==0 else wool,fitting,[hem((w+.001)*sin(a),y+.002,(d+.001)*cos(a),a,0) for a in np.linspace(0,tau,74)],.004,5)
band(hide,P,0,1.025,waist+.018,.15,.081)
for off in [-1,1]:
    band(gold,P,0,1.025+off*.032,waist+.019,.152,.005)
cord(gold,P,[(.04*sin(a),1.024+.03*cos(a),.151) for a in np.linspace(0,tau,23)],.006,6)
for i in range(4):
    y=1.124+.059*i
    oval(gold,fitting(0,y,0),(0,y,.144+.004*i),(.008,.008,.005))
# Rolled shawl, asymmetrical folds caught at a bronze clasp.
for i in range(3):
    def roll(x,y,z,a,j):
        return x,y-.04*cos(a)-.015*sin(a*2)+.007*cos(4*a+i),z
    lathe(wool,B,[(1.393+i*.043,.176-i*.036,.148-i*.026),(1.433+i*.043,.229-i*.04,.192-i*.025),(1.457+i*.043,.22-i*.039,.185-i*.025),(1.492+i*.043,.158-i*.043,.133-i*.034)],n=48,fold=roll)
    if i==0:
        cord(gold,B,[roll(.23*sin(a),1.433,.193*cos(a),a,0) for a in np.linspace(-1.34,1.34,36)],.003)
# Tall inner roll rises above the upper edge of the shirt.
lathe(wool,B,[(1.44,.155,.14),(1.494,.157,.153),(1.533,.124,.127),(1.545,.089,.1),(1.546,.045,.05)],n=48)
oval(gold,B,(.112,1.395,.166),(.028,.031,.013),16)
oval(linen,B,(.112,1.395,.178),(.017,.023,.009),16)
for s,k in ((1,'L'),(-1,'R')):
    boot='Foot'+k
    shin='Shin'+k
    lathe(hide,boot,[(.005,.054,.128,.065),(.026,.058,.134,.065),(.058,.055,.127,.065),(.085,.052,.089,.026),(.153,.047,.054,.002)],s*.11,n=22)
    band(iris,boot,s*.11,.018,.061,.135,.019,.064)
    lathe(hide,shin,[(.081,.05,.06),(.17,.048,.057),(.286,.062,.069),(.37,.066,.072),(.414,.064,.066)],s*.11,n=22)
    for y,r in [(.15,.051),(.37,.069)]:band(hide,shin,s*.11,y,r,r+.008,.028)
    for y,r in [(.94,.041),(1.098,.057)]:
        band(wool,'Forearm'+k,s*.265,y,r,r+.008,.034)
        band(gold,'Forearm'+k,s*.265,y+.009,r+.002,r+.009,.005)

if watch:
    # The city guard wears a brimmed kettle helm and a shorter jack.
    plate=mat('Steel',(.159,.19,.2),.71,.4,.21)
    lathe(plate,H,[(1.68,.132,.155),(1.692,.134,.157),(1.721,.098,.128),(1.76,.091,.118),(1.797,.062,.087),(1.814,.036,.055),(1.838,.002,.002)],n=40,
          fold=lambda x,y,z,a,j:(x,y+max(0,3-j)*.009*cos(a),z))
    band(gold,H,0,1.726,.101,.131,.011)
    cord(hide,H,[(.09*sin(t),1.648-.094*cos(t),.032+.053*cos(t)) for t in np.linspace(-1.87,1.87,21)],.008,6)
    for s,k in ((1,'L'),(-1,'R')):
        for i in range(2):
            y=1.317+i*.07
            x=s*(.244-.011*i)
            lathe(plate,'Arm'+k,[(y,.079,.095),(y+.039,.082,.098),(y+.085,.071,.083),(y+.108,.057,.072),(y+.122,.01,.012)],x,n=20)
            band(gold,'Arm'+k,x,y+.005,.082,.099,.01)
        lathe(plate,'Forearm'+k,[(.92,.045,.05),(1.032,.056,.06),(1.106,.062,.07)],s*.265,n=16)
    S='GripL'
    def shield(u,t,d=0):
        a=tau*u
        x=.265+.205*t*sin(a)*(.9+.14*cos(a))
        y=.849+.306*t*cos(a)
        return x,y,.132+.061*(1.-t*t)+d
    patch(plate,S,shield,48,10,True)
    for t,d,r in [(1.,0.,.012),(.94,.002,.006),(.87,.003,.003),(.365,.003,.004)]:
        cord(gold if t<1. else hide,S,[shield(u,t,d)for u in np.linspace(0,1,55)],r,6)
    for i in range(12):
        u=i/12
        oval(gold,S,shield(u,.92,.007),(.007,.008,.006),8)
        for sign in (-1,1):
            cord(gold,S,[shield(u+sign*.033*(1.-v),.39+.433*v,.004) for v in np.linspace(0,1,7)],.0036)
    oval(gold,S,(.265,.849,.19),(.058,.082,.041),18)
    oval(wool,S,(.265,.849,.225),(.029,.048,.012))
    cord(hide,S,[(.265,.764,.125),(.265,.773,.009),(.265,.927,.009),(.265,.94,.124)],.019,10)
    W='Sword'
    cord(hide,W,[(-.265,.835,-.159),(-.265,.835,.128)],.017,16)
    oval(gold,W,(-.265,.835,-.17),(.028,.027,.042))
    cord(gold,W,[(-.265+.158*t,.835,.113+.023*t*t) for t in np.linspace(-1,1,25)],.013,12)
    for s in (-1,1):
        oval(gold,W,(-.265+.158*s,.835,.136),(.016,.017,.02))
    lathe(plate,W,[(.12,.04,.01),(.29,.037,.009),(.648,.018,.007),(.818,.001,.001)],n=8,fold=lambda x,y,z,a,j:(-.265+x,.835-z,y))
    cord(gold,W,[(-.265,.846,.12),(-.265,.845,.602)],.003)
name=identity
mesh=bpy.data.meshes.new(name)
mesh.from_pydata(vertices,[],faces)
mesh.update()
actor=bpy.data.objects.new(name,mesh)
bpy.context.collection.objects.link(actor)
actor.parent=arm
mod=actor.modifiers.new('Marketfolk','ARMATURE')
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
arm.data.pose_position='POSE'
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(src/(name+'.blend')),compress=True)
