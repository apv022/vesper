"""Rebuild both GLBs with Python, numpy, Pillow and scipy."""
import json
import struct
from pathlib import Path
from math import pi, sin, cos, acos, atan2, sqrt
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter


def texture():
    rng = np.random.default_rng(41)
    field = rng.standard_normal((512,512))
    grain = field*7
    for r in (1,5,18,43):
        noise = gaussian_filter(field,r,mode='wrap')
        grain += 8*noise/noise.std()
    marks = Image.new('L',(512,512))
    draw = ImageDraw.Draw(marks)
    for x,y in rng.integers(512,size=(290,2)):
        draw.line((x,y,x+rng.integers(-16,17),y+rng.integers(2,41)),fill=int(rng.integers(24,112)))
    wear = np.asarray(marks,dtype=float)
    value = np.clip(201+grain+wear,55,255)
    Image.fromarray(value.astype('uint8')).save(OUT/'Patina.png')
    rough = np.clip(181-grain*1.45-wear,52,255)
    Image.fromarray(np.stack((rough*0+255,rough,rough*0+255),axis=2).astype('uint8')).save(OUT/'Scuff.png')

from scipy.spatial.transform import Rotation

OUT = Path(__file__).resolve().parents[2] / 'game/ashcourt'
TAU = pi*2


def build(royal):
    name = 'Crimson' if royal else 'Warden'
    bones = {}
    def joint(key, parent, x,y,z=0):
        bones[key] = parent,np.array([x,y,z])
    joint('Hips',None,0,.94)
    joint('Body','Hips',0,1.06)
    joint('Head','Body',0,1.55)
    joint('Mantle','Body',0,1.49,-.14)
    joint('Hem','Mantle',0,1,-.235)
    for s,k in [(1,'L'),(-1,'R')]:
        joint('Arm'+k,'Body',s*.235,1.463)
        joint('Forearm'+k,'Arm'+k,s*.265,1.16)
        joint('Hand'+k,'Forearm'+k,s*.265,.904)
        joint('Leg'+k,'Hips',s*.11,.94)
        joint('Shin'+k,'Leg'+k,s*.11,.51)
        joint('Foot'+k,'Shin'+k,s*.11,.08)
    joint('Sword','HandR',-.265,.835)
    ids = list(bones)
    surfaces = [[] for _ in range(5)]
    steel,gold,cloth,hide,black = range(5)
    rng = np.random.default_rng(324)
    # Cross sections from bottom to top. The front of each section is angle zero.
    def loft(b,m,rows,x=0,z=0,n=20,shape=None,flute=0,shade=1):
        v = []
        faces = []
        weights = []
        for j,row in enumerate(rows):
            y,w,d,*dz = row
            for i in range(n):
                a = TAU*i/n
                r = 1 + flute*cos(a*12)
                point = [x+sin(a)*w*r,y,z+cos(a)*d*r+sum(dz)]
                if shape:
                    point = shape(*point,a,j)
                v.append(point)
                mix = np.clip((1.1-y)*5,0,1) if b=='Mantle' else 0
                weights.append([1-mix,mix,0,0])
                if j:
                    h = j*n+i
                    t = j*n+(i+1)%n
                    faces.extend([(h-n,t-n,h),(h,t-n,t)])
        for i in range(1,n-1):
            end = n*(len(rows)-1)
            faces.extend([(0,i+1,i),(end,end+i,end+i+1)])
        v = np.array(v)
        f = np.array(faces)
        normals = np.zeros_like(v)
        a,c,d = v[f].transpose(1,0,2)
        cross = np.cross(c-a,d-a)
        cross /= np.maximum(np.linalg.norm(cross,axis=1)[:,None],1e-10)
        for i in range(3):
            np.add.at(normals,f[:,i],cross)
        normals /= np.maximum(np.linalg.norm(normals,axis=1)[:,None],1e-10)
        colors = np.repeat((shade*rng.uniform(.76,1,len(v)))[:,None],3,axis=1)
        surfaces[m].append((v,normals,colors,[[ids.index(b),4,0,0]]*len(v),weights,f))

    def stud(b,m,x,y,z,r,h=None,d=None,n=10):
        h,d = h or r,d or r
        loft(b,m,[(y+h*sin(a),r*cos(a),d*cos(a)) for a in np.linspace(-1.48,1.48,7)],x,z,n)
    def band(b,m,y,w,d,h,x=0,z=0,**kw):
        loft(b,m,[(y-h*.5,w*.97,d*.97),(y-h*.34,w,d),(y+h*.35,w,d),(y+h*.5,w*.97,d*.97)],x,z,**kw)
    B,H,P = 'Body','Head','Hips'
    # Waist, articulated fauld and keel-ridged cuirass.
    loft(P,hide,[(.79,.186,.133),(.94,.194,.14),(1.15,.15,.117)])
    for i in range(4):
        y = .846+i*.068
        w = .233-i*.018
        def dip(x,y,z,a,j):
            return x,y-.032*cos(a)**8,z
        band(P,steel,y,w,.164-i*.011,.092,shape=dip,n=36)
        band(P,gold,y-.036,w+.002,.166-i*.011,.008,shape=dip,n=36)
    band(P,hide,1.045,.19,.151,.074)
    for i in range(18):
        a = TAU*i/18
        stud(P,gold,.19*sin(a),1.045,.151*cos(a),.008,n=6)
    stud(P,gold,0,1.045,.155,.054,.048,.014)
    stud(P,black,0,1.045,.168,.036,.031,.007)
    def keel(x,y,z,a,j):
        return x,y-(.048 if y<1.32 else .018)*max(cos(a),0)**6,z+.045*max(cos(a),0)**18
    loft(B,steel,[(1.106,.178,.135),(1.13,.184,.14),(1.23,.19,.142),(1.36,.231,.163),(1.418,.232,.155),(1.48,.204,.117),(1.516,.127,.102)],n=48,shape=keel,flute=.025)
    for y,w,d in [(1.113,.188,.143),(1.185,.193,.15)]:
        band(B,gold,y,w,d,.009,n=48,shape=keel)
    # Heraldic sunburst.
    for i in range(16):
        a = TAU*i/16
        length = .122 if i%2==0 else .083
        def ray(x,y,z,t,j):
            u = y-1.35
            X = u*sin(a)+x*cos(a)
            Y = u*cos(a)-x*sin(a)
            return X,1.35+Y,.213+z-.055*(1-np.exp(-240*X*X))-1.75*Y*Y
        loft(B,gold,[(1.37,.004,.005),(1.405,.011,.009),(1.35+length,.0006,.002)],n=6,shape=ray)
    stud(B,gold,0,1.35,.216,.048,.048,.014)
    stud(B,cloth,0,1.35,.229,.032,.032,.012)
    # Pleated cloak, contrasting woven edge and wrapped collar.
    def folds(x,y,z,a,j):
        return x,y+.034*sin(5*a)**2*(y<bottom+.06),z+.023*sin(11*x*4+y*2)+.38*x*x
    for m,off in [(cloth,0),(gold,.041)]:
        bottom = .27 if royal else .61
        rows = [(bottom+off,.399,.022,-.324 if royal else -.29),(bottom+off+.012,.398,.022,-.324 if royal else -.29)]
        if not off:
            rows += [(.85,.308,.03,-.272),(1,.285,.039,-.24),(1.27,.29,.056,-.192),(1.47,.29,.074,-.143),(1.51,.18,.05,-.122)]
        else:
            rows = [(y,.396,.033,z+.004) for y,w,d,z in rows]
        loft('Mantle',m,rows,n=80,shape=folds)
    stud(B,hide,0,1.532,0,.107,.131,.102)
    for i in range(4):
        band(B,cloth,1.488+i*.026,.222-i*.019,.168-i*.013,.053,shape=lambda x,y,z,a,j:(x,y+.034*sin(a+i*.66)-.038*cos(a),z),n=36)
    # Close helm, split visor, vents and crown.
    loft(H,black,[(1.55,.075,.08),(1.62,.116,.129),(1.709,.119,.136),(1.8,.087,.1)],n=32)
    loft(H,steel,[(1.684,.129,.153),(1.704,.129,.15),(1.761,.116,.134),(1.807,.082,.097),(1.833,.038,.045),(1.84,.005,.006)],n=40,flute=.018)
    def visor(x,y,z,a,j):
        return x,y-.014*cos(a)**6,z+.047*max(0,cos(a))**12
    loft(H,steel,[(1.542,.064,.092),(1.58,.103,.123),(1.649,.126,.145),(1.671,.121,.143)],n=40,shape=visor)
    band(H,gold,1.668,.124,.145,.007,n=40,shape=visor)
    for s in (-1,1):
        stud(H,gold,s*.122,1.662,0,.014,.032,.032)
        for i in range(5):
            a = .33+i*.145
            stud(H,black,s*.124*sin(a),1.622,.141*cos(a)+.047*cos(a)**12,.005,.019,.006,n=6)
    band(H,gold,1.712,.133,.156,.031,n=40)
    if royal:
        for i in range(12):
            a = TAU*i/12
            h = .181 if i%3==0 else .109
            loft(H,gold,[(1.704,.026,.026),(1.75,.021,.022),(1.71+h,.001,.001)],.124*sin(a),.146*cos(a),8,lambda x,y,z,t,j:(x+sin(a)*(y-1.71)*.24,y,z+cos(a)*(y-1.71)*.24))
            stud(H,cloth,.144*sin(a),1.733,.166*cos(a),.012,.022,.012)
    for s,k in [(1,'L'),(-1,'R')]:
        A,F,G,T,S,D = [p+k for p in ('Arm','Forearm','Hand','Leg','Shin','Foot')]
        x = s*.265
        stud(B,gold,s*.176,1.463,.119,.042,.042,.022)
        stud(B,cloth,s*.176,1.463,.139,.025,.025,.012)
        loft(A,hide,[(1.131,.054,.057),(1.25,.066,.074),(1.4,.085,.087),(1.491,.073,.073)],x)
        for i in range(3):
            y = 1.288+i*.056
            r = .086+i*.012
            band(A,steel,y,r,r*1.18,.076,x)
            band(A,gold,y-.03,r+.002,r*1.18+.002,.009,x)
        stud(A,steel,x,1.444,0,.135,.116,.155,n=28)
        band(A,gold,1.44,.138,.157,.018,x,n=28)
        for a in np.linspace(-1,1,6):
            stud(A,gold,x+.131*sin(a),1.471,.15*cos(a),.007,n=6)
        stud(F,steel,x,1.161,0,.078,.075,.077)
        loft(F,steel,[(.899,.048,.05),(.97,.056,.06),(1.085,.075,.074),(1.15,.063,.063)],x,n=36,flute=.043)
        for y,r in [(.916,.054),(1.103,.078)]:
            band(F,gold,y,r,r,.018,x)
        stud(G,hide,x,.845,0,.05,.095,.062)
        for i in range(4):
            stud(G,steel,x+s*.01,.794+i*.031,.012,.048,.019,.059,n=8)
        stud(G,hide,x-s*.032,.86,.054,.027,.05,.025)
        x = .11*s
        loft(T,hide,[(.474,.073,.072),(.69,.098,.113),(.84,.106,.119),(.965,.091,.105)],x)
        for i in range(3):
            y = .651+i*.07
            band(T,steel,y,.103,.119,.088,x,.009)
            band(T,gold,y-.036,.105,.121,.009,x,.009)
        stud(S,steel,x,.516,.036,.092,.11,.089)
        stud(S,gold,x,.525,.12,.037,.052,.009)
        loft(S,steel,[(.073,.053,.057),(.195,.058,.071),(.364,.086,.096,-.016),(.464,.077,.08),(.514,.07,.071)],x,n=36,flute=.033)
        for y,r in [(.12,.06),(.436,.085)]:
            band(S,gold,y,r,r+.009,.018,x,-.008)
        band(D,hide,.027,.076,.152,.052,x,.068)
        loft(D,steel,[(.041,.077,.149,.068),(.076,.076,.145,.065),(.114,.061,.086,.019),(.151,.054,.06)],x)
        for i in range(3):
            stud(D,steel,x,.079-i*.009,.1+i*.041,.074,.034,.044,n=12)
    W = 'Sword'
    def sword(x,y,z,a,j):
        return -.265+x,.835-z,y
    loft(W,hide,[(-.153,.018,.018),(.124,.018,.018)],shape=sword)
    loft(W,gold,[(-.19,.009,.009),(-.159,.036,.036),(-.128,.02,.02)],shape=sword,n=8)
    loft(W,gold,[(.107,.149,.014),(.126,.163,.019),(.146,.076,.017)],shape=sword,n=8)
    loft(W,steel,[(.137,.041,.013),(.245,.042,.015),(.863,.021,.009),(1.013,.001,.001)],shape=sword,n=4)
    loft(W,gold,[(.139,.008,.015),(.26,.008,.016),(.786,.002,.011)],shape=sword,n=4)
    data = bytearray()
    accessors,views,nodes,animations = [],[],[],[]
    def acc(values,kind='VEC3',fmt=5126):
        ar = np.array(values,dtype='<f4' if fmt==5126 else '<u2')
        while len(data)%4:
            data.append(0)
        views.append(dict(buffer=0,byteOffset=len(data),byteLength=ar.nbytes))
        data.extend(ar.tobytes())
        accessors.append(dict(bufferView=len(views)-1,componentType=fmt,count=len(ar),type=kind,
                              min=ar.reshape(len(ar),-1).min(0).tolist(),max=ar.reshape(len(ar),-1).max(0).tolist()))
        return len(views)-1
    materials,primitives = [],[]
    palette = [('485867',.79,.32),('e6ab54' if royal else 'b8c6cb',.76,.31),
               ('851122' if royal else '15535a',.06,.73),('31201d',.12,.55),('100f16',.1,.7)]
    for parts,(color,metal,rough) in zip(surfaces,palette):
        rgb = [(v/255)**2.2 for v in bytes.fromhex(color)]
        materials.append(dict(pbrMetallicRoughness=dict(baseColorFactor=rgb+[1],metallicFactor=metal,roughnessFactor=rough*1.34,baseColorTexture=dict(index=0),metallicRoughnessTexture=dict(index=1))))
        indices = []
        offset = 0
        for part in parts:
            indices.extend((part[-1]+offset).flatten())
            offset += len(part[0])
        p,n,c,j,w = [np.concatenate(vals) for vals in list(zip(*parts))[:5]]
        primitives.append(dict(attributes=dict(POSITION=acc(p),TEXCOORD_0=acc(np.stack((p[:,0]+.71*p[:,2],p[:,1]-.31*p[:,2]),axis=1)*2.8,"VEC2"),NORMAL=acc(n),COLOR_0=acc(c),JOINTS_0=acc(j,'VEC4',5123),WEIGHTS_0=acc(w,'VEC4')),
                               indices=acc(indices,'SCALAR',5123),material=len(materials)-1))
        print(name,color,len(p),len(indices)//3)
    inverse = []
    for key,(parent,pos) in bones.items():
        rest = pos-bones[parent][1] if parent else pos
        node = dict(name=key,translation=rest.tolist())
        children = [ids.index(k) for k,(p,_) in bones.items() if p==key]
        if children:
            node['children'] = children
        nodes.append(node)
        mat = np.eye(4)
        mat[3,:3] = -pos
        inverse.append(mat.flatten())
    nodes.append(dict(name='Harness',mesh=0,skin=0))
    skin = dict(joints=list(range(len(ids))),inverseBindMatrices=acc(inverse,'MAT4'),skeleton=0)
    for clip,duration in [('Idle',3),('Walk',1),('Run',.66),('Guard',2),('Dodge',.8),('Attack',1),('Hit',.5),('Death',1.3)]:
        samplers,channels = [],[]
        times = np.linspace(0,duration,round(duration*30)+1)
        ti = acc(times,'SCALAR')
        frames = [pose(t/duration,clip) for t in times]
        # Keep the rigid body above the floor throughout the somersault.
        # Loose cloth and the blade are excluded from the support calculation.
        if clip == 'Dodge':
            xyz = np.concatenate([part[0] for surface in surfaces for part in surface])
            joint_ids = np.concatenate([part[3] for surface in surfaces for part in surface])[:,0]
            local = {k: xyz[joint_ids==i]-bones[k][1] for i,k in enumerate(ids)}
            for frame in frames:
                world = {}
                bottom = 0.
                for k,(parent,pos) in bones.items():
                    r = Rotation.from_euler('YXZ',frame.get(k,(0,0,0))).as_matrix()
                    center = np.array(frame['pos'])
                    if parent:
                        pr,pc = world[parent]
                        center = pc+pr@(pos-bones[parent][1])
                        r = pr@r
                    world[k] = r,center
                    if k not in ['Mantle','Hem','Sword']:
                        bottom = min(bottom,center[1]+(local[k]@r[1]).min())
                frame['pos'] = (0,frame['pos'][1]-bottom,0)
        def channel(i,path,values,kind):
            channels.append(dict(sampler=len(samplers),target=dict(node=i,path=path)))
            samplers.append(dict(input=ti,output=acc(values,kind)))
        channel(0,'translation',[f['pos'] for f in frames],'VEC3')
        for i,key in enumerate(ids):
            qs = Rotation.from_euler('YXZ',[f.get(key,(0,0,0)) for f in frames]).as_quat()
            for j in range(1,len(qs)):
                if qs[j]@qs[j-1]<0:
                    qs[j] *= -1
            channel(i,'rotation',qs,'VEC4')
        animations.append(dict(name=clip,samplers=samplers,channels=channels))
    gltf = dict(asset=dict(version='2.0'),nodes=nodes,meshes=[dict(primitives=primitives)],materials=materials,
                images=[dict(uri="Patina.png"),dict(uri="Scuff.png")],textures=[dict(source=0),dict(source=1)],skins=[skin],animations=animations,scenes=[dict(nodes=[0,len(ids)])],scene=0,
                buffers=[dict(byteLength=len(data))],accessors=accessors,bufferViews=views)
    header = json.dumps(gltf,separators=(',',':')).encode()
    header += b' '*(-len(header)%4)
    data.extend(bytes(-len(data)%4))
    (OUT/(name+'.glb')).write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(header)+len(data),len(header),b'JSON')+header+struct.pack('<I4s',len(data),b'BIN\0')+data)


def pose(t,clip):
    def ramp(a,b):
        u = np.clip((t-a)/(b-a),0,1)
        return u*u*(3-2*u)
    def pulse(a,b,c,d):
        return ramp(a,b)*(1-ramp(c,d))
    angle = TAU*t
    gait = clip in ('Walk','Run')
    run = clip=='Run'
    breath = sin(angle) if clip in ('Idle','Guard') else 0
    guard = float(clip=='Guard')
    wind = pulse(0,.24,.26,.45) if clip=='Attack' else 0
    strike = pulse(.26,.45,.49,.76) if clip=='Attack' else 0
    follow = pulse(.47,.7,.73,1) if clip=='Attack' else 0
    hit = pulse(0,.21,.26,1) if clip=='Hit' else 0
    roll = clip=='Dodge'
    tuck = pulse(0,.25,.73,1) if roll else 0
    spin = TAU*ramp(.13,.86) if roll else 0
    dead = ramp(.16,.8) if clip=='Death' else 0
    fall = -pi*.5*dead
    twist = -.56*wind+.43*strike+.68*follow+.3*guard+.23*hit
    lean = .045+.018*breath+.17*run+.16*guard+.21*strike-.24*hit+.72*tuck
    height = .912+.005*breath-.065*guard-.073*wind-.055*strike-.066*hit
    if gait:
        height = (.817 if run else .882)-(.048 if run else .037)*cos(2*angle)
        twist = -.15*cos(angle)
    height += (.53+.335*max(0,-cos(spin-.4))-height)*tuck
    height += (.184-height)*(1-cos(fall))
    f = dict(pos=(0,height,0),Hips=(0,spin+fall,0),Body=(twist,lean,-.11*hit),
             Head=(-.78*twist,-.6*lean+.89*tuck+.28*dead,0),
             Mantle=(0,.06+.052*sin(angle)+.26*run-.215*dead+.78*tuck,0),
             Hem=(0,.075*sin(angle-.8)+.1*run+.83*tuck,0))
    for s,k in [(1,'L'),(-1,'R')]:
        z = s*(.065+.157*guard+.14*strike-.117*wind)
        lift = 0
        swing = 0
        if gait:
            phase = (t+(0 if s==1 else .5))%1
            contact = .36 if run else .53
            u = min(phase/contact,1)
            v = max((phase-contact)/(1-contact),0)
            z = (.346 if run else .247)*(1-2*u+2*v*v*(3-2*v))
            lift = (.306 if run else .145)*sin(pi*v)**2
            swing = s*cos(angle)*(.68 if run else .41)
        # Planar two-link solve, equal 43 cm links.
        y = height-.08-lift
        knee = 2*acos(np.clip(sqrt(y*y+z*z)/.86,0,1))
        thigh = -atan2(z,y)-knee/2
        thigh += (-2.25-thigh)*tuck
        knee += (2.44-knee)*tuck
        thigh *= 1-dead
        knee *= 1-dead
        f['Leg'+k] = (0,thigh,0)
        f['Shin'+k] = (0,knee,0)
        f['Foot'+k] = (0,-thigh-knee+.32*tuck,0)
        arm = swing-.12-.27*hit-.63*tuck-.48*guard
        bend = -.31-.65*run-.78*guard-.92*tuck
        outward = .205+.32*dead
        if s<0:
            arm -= 1.71*wind+1.31*strike+.48*follow
            bend += -.69*wind+.21*strike
            outward += .74*wind+.28*strike
            f['HandR'] = (-.49+.89*follow+.53*strike,-.58*guard-.25*wind+.94*strike+.53*follow+.64*tuck+1.95*dead,.09)
        else:
            arm += .56*strike-.61*wind
            bend -= .72*wind
        f['Arm'+k] = (-s*.27*guard,arm,s*outward)
        f['Forearm'+k] = (0,bend,0)
    return f


if __name__=='__main__':
    texture()
    build(True)
    build(False)
