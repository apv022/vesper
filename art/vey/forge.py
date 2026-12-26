"""Blender 4.3.2, run with -- /path/to/makehuman/data. See README.md."""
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
skin=mat('Copper skin',(.37,.153,.08),0,.54,.15)
hair=mat('Umber',(.039,.017,.012))
eye=mat('Sclera',(.32,.20,.14),0,.35,0)
iris=mat('Iris',(.029,.014,.008),0,.21,0)
linen=mat('Indigo linen',(.045,.079,.117))
plate=mat('Blued steel',(.107,.205,.211),.63,.44,.18)
gold=mat('Sun gilt',(.823,.462,.142),.63,.4,.14)
hide=mat('Oxhide',(.104,.043,.025),0,.57)
wool=mat('Madder',(.417,.041,.019),0,.88,.8)
garnet=mat('Enamel',(.34,.015,.019),.24,.19,0)
grey=mat('Pewter grey',(.127,.083,.061))
russet=mat('Carmine',(.223,.014,.017))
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
red=.089*cheek+.084*nose+.11*lipshade
scar=soft((.003-np.abs(fx-.037+.24*(fy-1.665)))*700)*spot(.035,1.662,.014,.027)
copper+=.30*scar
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
for region,age,w in [('caucasian','young',.21),('african','young',.48),('african','old',.31)]:
    for l in open(data/f'targets/macrodetails/{region}-male-{age}.target'):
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
    wrist=np.array(rotation(pivot('finger3-1.'+k)-p,[.035*s,-1,.08]))
    hand=(v-p)@wrist.T*.094
    if s<0:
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
    lookup[i]=vert(p,w,((p[0]+.1)*5,(p[1]-1.50)/.3) if p[1]>1.48 else None)
    return lookup[i]
group=''
for line in obj:
    if line.startswith('g '):group=line.split()[1]
    if group=='body' and line.startswith('f '):
        ids=[int(it.split('/')[0])-1 for it in line.split()[1:]]
        f=[adapt(i) for i in ids]
        x,z,y=np.mean([vertices[i] for i in f],axis=0)
        m=linen
        if y>1.50 and abs(x)<.105:
            m=skin
            if (z>-.035 and y>1.65) or (y>1.705):m=hair
        elif y<.39 or (.73<y<1.11 and abs(x)>.18):m=hide
        elif .91<y<1.04:m=hide
        # Cull buried torso and leg faces while preserving skinning at openings.
        if 1.043<y<1.45 and abs(x)<.16: continue
        if 1.32<y<1.53 and abs(x)>.141: continue
        if .86<y<.97 and abs(x)<.14: continue
        if y>1.73: continue
        if y>.115:face(m,*f)
for s,k in ((1,'L'),(-1,'R')):
    p=pivot('eye.'+k)*.1+[0,.82,-.049]
    oval(eye,'Head',p,(.012,.010,.012),20)
    oval(iris,'Head',p+[0,-.001,.011],(.0062,.0053,.0016),16)
    cord(hair,'Head',[(s*(.012+.041*t),1.684+.007*sin(t*pi)+.001*t,.109-.017*t*t)for t in np.linspace(0,1,10)],lambda j:.0036-.00029*j)
    # Fine upper lash line, narrow lid and dark limbal ring
    cord(hair,'Head',[(s*(.017+.026*t),1.67+.004*sin(t*pi)+.001*t,.096-.006*t+.004*sin(t*pi))for t in np.linspace(0,1,15)],lambda j:.00065+.0005*sin(j*pi/14))
    oval(iris,'Head',p+[0,.0002,.012],(.004,.004,.001),14)
# Open bronze brow and cheek guards. The inlaid reed pattern echoes the shield.
H='Head'
lathe(plate,H,[(1.691,.09,.12),(1.708,.102,.127),(1.745,.102,.127),(1.774,.089,.112),(1.807,.061,.074),(1.822,.027,.047),(1.826,.001,.001)],n=56,
      fold=lambda x,y,z,a,j:(x,y-.046*(1-j/6)*max(0,-cos(a)),z))
band(gold,H,0,1.706,.111,.137,.021)
band(hide,H,0,1.724,.108,.132,.013)
for a in np.linspace(-1.3,1.3,9):
    oval(gold,H,(.109*sin(a),1.724,.133*cos(a)),(.004,.005,.004),8)
for s in (-1,1):
    def cheek(u,t):
        a=1.49-.41*u-.25*t
        return (s*(.099-.027*t)*sin(a),1.711-.147*t+.028*t*u,.126*cos(a)+.011*t)
    patch(plate,H,cheek,9,6)
    cord(gold,H,[cheek(1,t) for t in np.linspace(0,1,10)],.003)
    oval(gold,H,(s*.092,1.682,.046),(.009,.018,.017))
    # Pewter fillets sweep from temple to crest.
    for a in (.48,.97,1.47,1.98,2.51):
        cord(gold,H,[(s*.109*sin(a)*cos(t),1.735+.095*sin(t),.136*cos(a)*cos(t)) for t in np.linspace(0,pi/2,13)],.003)
oval(gold,H,(0,1.728,.131),(.018,.033,.008))
oval(garnet,H,(0,1.733,.14),(.011,.019,.006))
# Short horsehair crest, bound along the sagittal ridge.
def crest(a,t):
    return (0,1.738+(.085+.086*t)*cos(a),(.12+.085*t)*sin(a)-.033*t)
cord(gold,H,[crest(a,0.)for a in np.linspace(-1.89,1.11,36)],.018,8)
for i in range(37):
    a=-1.89+3*i/36
    points=[]
    for t in np.linspace(0,1,5):
        x,y,z=crest(a,t)
        points.append((.003*sin(72*a+t),y+.006*sin(a*36)*t,z))
    cord(wool if i%4 else russet,H,points,lambda j:.014-j*.0008,6)
# Short sideburns and tapered beard following the jaw.
for i in range(39):
    a=(i/38-.5)*pi*.82
    points=[]
    for t in np.linspace(0,1,5):
        x=(.067-.017*t)*sin(a)
        y=1.576+.065*(1-cos(a))-.045*t
        z=.028+(.082-.019*t)*cos(a)
        points.append((x,y,z))
    cord(hair if i%6 else grey,H,points,lambda j:.006-.00096*j,5)
B='Body'
# Narrow fluted breastplate, tapering to a curved point over the abdomen.
def emboss(x,y,z,a,j):
    f=1+.020*cos(18*a)+.08*exp(-12*abs(sin(a)))
    return x*f,y-.046*max(cos(a),0)**4,z*f
lathe(plate,B,[(1.094,.149,.124),(1.15,.15,.128),(1.248,.168,.139),(1.348,.195,.157),(1.407,.185,.152),(1.468,.166,.111),(1.496,.105,.093)],n=96,fold=emboss)
for i in range(3):
    y=1.035+i*.04
    lathe(plate,B,[(y,.169-.007*i,.142-.004*i),(y+.026,.167-.006*i,.14-.004*i),(y+.065,.154-.004*i,.131-.004*i)],n=64,fold=emboss)
    lathe(gold,B,[(y,.17-.007*i,.144-.004*i),(y+.005,.17-.007*i,.144-.004*i)],n=64,fold=emboss)
lathe(russet,B,[(1.434,.156,.145),(1.498,.152,.124),(1.518,.119,.116),(1.54,.112,.103),(1.54,.064,.064)],n=56,
      fold=lambda x,y,z,a,j:(x,y+.006*cos(5*a)-.019*cos(a),z))
for i in range(4):
    # Rolled raised edges, distinct twists and gathered folds.
    def roll(x,y,z,a,j):
        fold=.012*cos(3*a+.69*i)+.004*sin(8*a+i)
        r=1+.034*sin(7*a+i)+.028*cos(4*a-.58*i)
        return x*r,y-(.037-.003*i)*cos(a)+fold+.008*sin(a+i),z*r
    lathe(wool,B,[(1.445+.023*i,.21-.021*i,.175-.014*i),(1.458+.023*i,.218-.021*i,.205-.014*i),(1.472+.023*i,.211-.021*i,.198-.014*i),(1.491+.023*i,.17-.02*i,.16-.014*i)],n=80,fold=roll)
    if i==0:
        cord(gold,B,[roll((.225-.021*i)*sin(a),1.458+.023*i,(.211-.014*i)*cos(a),a,1)for a in np.linspace(-1.24,1.24,33)],.0025)
for s,k in ((1,'L'),(-1,'R')):
    for i in range(2):
        cord(gold,B,[(s*(.148-.03*i)*sin(t),1.388-.116*cos(t)+.025*i,.171*cos(t)+.038*sin(t)) for t in np.linspace(0,1.2,33)])
    oval(gold,B,(s*.146,1.421,.122),(.035,.035,.028))
    oval(garnet,B,(s*.146,1.421,.143),(.017,.018,.011))
oval(gold,B,(0,1.284,.166),(.036,.049,.016),24)
oval(garnet,B,(0,1.284,.178),(.021,.03,.012),24)
band(hide,'Hips',0,1.01,.176,.155,.084)
for i in range(24):
    a=tau*i/24
    oval(gold,'Hips',(.176*sin(a),1.01,.155*cos(a)),(.006,.006,.006),8)
cord(gold,'Hips',[(.048*sin(a),1.01+.034*cos(a),.16) for a in np.linspace(0,tau,35)],.006)
def panel_weight(u,t):
    return {'Hips':1-t,'LegL':t*u,'LegR':t*(1-u)}
def panel(u,t):
    a=2*u-1
    return (a*(.08+.034*t),.981-.362*t+.06*abs(a)*t,.15+.015*t+.007*cos(4*a*pi)-.018*a*a)
patch(wool,panel_weight,panel,28,16,reverse=True)
for u in (.06,.94):
    cord(gold,lambda x,y,z:panel_weight(u,min(1,max(0,(.981-y)/.315))),[(x,y,z+.003)for x,y,z in (panel(u,t)for t in np.linspace(0,1,24))],.0035)
for s,k in ((1,'L'),(-1,'R')):
    a='Arm'+k
    f='Forearm'+k
    t='Shin'+k
    leg='Leg'+k
    boot='Foot'+k
    # Hinged shoulder lames and flared vambrace
    for i in range(3):
        y=1.284+i*.047
        x=s*(.245-.007*i)
        w=.070+.006*i
        lathe(plate,a,[(y,w,.094),(y+.036,w,.101),(y+.076,w-.014,.081)],x)
        band(gold,a,x,y+.005,w+.005,.101,.009)
    lathe(plate,a,[(1.413,.092,.113),(1.45,.084,.105),(1.477,.071,.085),(1.495,.052,.071),(1.51,.005,.012)],.226*s)
    band(gold,a,.226*s,1.414,.094,.115,.013)
    lathe(plate,f,[(.92,.041,.046),(.98,.044,.047),(1.065,.056,.059),(1.105,.052,.055),(1.118,.044,.051)],s*.265)
    for y,r in [(.93,.044),(1.082,.057),(1.104,.053)]:band(gold,f,.265*s,y,r,r+.005,.009)
    for i in range(3):
        z=.03*cos((i-1)*.58)
        cord(gold,f,[(s*.265+s*.044*sin((i-1)*.58),.94,z*1.55),(s*.265+s*.055*sin((i-1)*.58),1.07,z*2)],.0017)
    # Boot, articulated knee, and padded tabard.
    lathe(hide,boot,[(.005,.058,.133,.064),(.027,.061,.137,.064),(.06,.059,.132,.064),(.087,.052,.089,.026),(.13,.051,.058,.002)],s*.11)
    band(plate,boot,s*.11,.018,.064,.138,.019,.064)
    lathe(hide,t,[(.091,.052,.062),(.18,.048,.059),(.309,.064,.072),(.408,.067,.074),(.472,.055,.061)],s*.11)
    for y,w in [(.146,.052),(.36,.069),(.419,.067)]:band(hide,t,s*.11,y,w+.004,w+.01,.025)
    oval(plate,t,(s*.11,.498,.047),(.062,.087,.046),20)
    oval(gold,t,(s*.11,.498,.088),(.017,.023,.008))
    lathe(linen,leg,[(.668,.092,.106,.019),(.72,.094,.109,.019),(.823,.095,.12,.008),(.954,.091,.127)],s*.099,n=56,fold=lambda x,y,z,a,j:(x+.006*sin(12*a),y+.039*cos(2*a),z+.007*cos(14*a)))
    band(hide,leg,s*.11,.611,.074,.078,.046,.017)
# Flared shield, laminated rim and boss. Preserve the old grip and reach.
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
oval(garnet,S,(.265,.849,.225),(.029,.048,.012))
cord(hide,S,[(.265,.764,.125),(.265,.773,.009),(.265,.927,.009),(.265,.94,.124)],.019,10)
# Folded waist strips, entered through the existing leg transforms.
for s,k in [(1,'L'),(-1,'R')]:
    for i in range(4):
        def tassel(u,t):
            a=(.12+i*.394)+.34*(u-.5)
            return (s*(.192+.023*t)*sin(a),.985-(.302-.031*i)*t+.018*t*abs(2*u-1),.018+(.158+.019*t)*cos(a))
        patch(hide,lambda u,t:{'Hips':1.-t,'Leg'+k:t},tassel,4,5)
        cord(gold,'Leg'+k,[tassel(u,.963)for u in np.linspace(0,1,6)],.004)
        oval(gold,'Hips',tassel(.5,.094),(.008,.008,.008),8)
W='Sword'
cord(hide,W,[(-.265,.835,-.159),(-.265,.835,.128)],.017,16)
oval(gold,W,(-.265,.835,-.17),(.028,.027,.042))
cord(gold,W,[(-.265+.158*t,.835,.113+.023*t*t) for t in np.linspace(-1,1,25)],.013,12)
for s in (-1,1):
    oval(gold,W,(-.265+.158*s,.835,.136),(.016,.017,.02))
lathe(plate,W,[(.12,.04,.01),(.29,.037,.009),(.648,.018,.007),(.818,.001,.001)],n=8,fold=lambda x,y,z,a,j:(-.265+x,.835-z,y))
cord(gold,W,[(-.265,.846,.12),(-.265,.845,.602)],.003)
mesh=bpy.data.meshes.new('Vey')
mesh.from_pydata(vertices,[],faces)
mesh.update()
actor=bpy.data.objects.new('Vey',mesh)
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
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Vey.blend'),compress=True)
