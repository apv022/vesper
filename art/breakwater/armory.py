"""Build the Breakwater pair on Marketfolk's exact bind pose."""
import sys
import struct
import json
from pathlib import Path
from math import sin,cos,pi,atan2,acos,sqrt
import numpy as np
from scipy.spatial.transform import Rotation as R

HERE = Path(__file__).resolve().parent
OUT = HERE.parents[1]/'game/breakwater'
sys.path.insert(0,str(HERE.parent/'marketfolk'))
import tailor as loom
from tailor import tube, band, oval, box, skin, skirt, mix, bones, ids, parts, TAU

bronze,brass,steel,coal = '9e5833','edb45b','54697e','20212a'
jade,linen,rust,night = '1e6868','dbcbaa','8d2d20','252c4c'
B,H,P,W = 'Body','Head','Hips','Sword'


def select(name):
    loom.slot = name
    parts[name] = []


def rod(b,c,start,end,r,tip=None,n=8):
    delta = np.subtract(end,start)
    axis = delta/np.linalg.norm(delta)
    side = np.cross(axis,[0,0,1] if abs(axis[2])<.92 else [1,0,0])
    side /= np.linalg.norm(side)
    face = np.cross(side,axis)
    tip = r if tip is None else tip
    tube(b,c,[(0,r,r),(1,tip,tip)],n=n,
         shape=lambda x,y,z,a,j:tuple(start+delta*y+side*x+face*z))


def arc(b,c,x,y,z,r,t,start=0,end=TAU,count=24):
    def point(a):
        return x+r*sin(a),y+r*cos(a),z
    for a,d in zip(np.linspace(start,end,count+1),np.linspace(start,end,count+1)[1:]):
        rod(b,c,point(a),point(d),t,n=6)


def undercoat(sea):
    select('TideWeave' if sea else 'BeaconWeave')
    fabric = jade if sea else night
    trim = linen if sea else rust
    tube(skin,coal,[(.857,.19,.149),(.996,.209,.154),(1.085,.19,.14),
                    (1.25,.207,.163),(1.437,.239,.154),(1.513,.128,.101)],n=20)
    tube(skirt,fabric,[(.651,.274,.221),(.764,.268,.219),(.9,.254,.201),(1.05,.2,.161)],
         n=32,fold=.068,shape=lambda x,y,z,a,j:(x,y+(.085*sin(5*a)**2 if sea else .041*cos(2*a))*(j==0),z))
    band(skirt,trim,0,.675,0,.278,.022,.223,n=32,fold=.068,
         shape=lambda x,y,z,a,j:(x,y+(.085*sin(5*a)**2 if sea else .041*cos(2*a)),z))
    for i in range(4):
        band(B,trim if i==1 else fabric,0,1.445+i*.036,0,.236-i*.023,.07,.183-i*.016,
             shape=lambda x,y,z,a,j:(x,y+.026*sin(a+i)-.064*cos(a),z),n=28,fold=.029)
    # Split tails are bound to the existing Mantle and Hem bones.
    for s,k in [(1,'L'),(-1,'R')]:
        def cloak(x,y,z):
            return mix('Hem','Mantle',(y-.827)/.37)
        def tail(x,y,z,a,j):
            return x+s*.058*(1.48-y),y+.09*sin(a*3)**2*(j==0),z+.021*sin(x*54+2*y)
        tube(cloak,trim if sea else night,[(.32 if sea else .183,.126,.016,-.312),
             (.647,.121,.021,-.284),(.935,.129,.03,-.224),(1.19,.138,.034,-.189),
             (1.468,.14,.042,-.141)],s*.134,n=26,shape=tail)
        def elbow(x,y,z):
            if y>1.389:
                return mix('Arm'+k,B,(.224-abs(x))/.067)
            return mix('Forearm'+k,'Arm'+k,(y-1.08)/.154)
        tube(elbow,coal,[(.865,.054,.056),(1.05,.074,.073),(1.116,.068,.069),(1.16,.069,.07),
              (1.199,.074,.074),(1.35,.089,.1),(1.452,.097,.109),(1.495,.068,.071)],s*.258,n=16,fold=.051)
        def knee(x,y,z):
            return mix('Shin'+k,'Leg'+k,(y-.434)/.153)
        tube(knee,coal,[(.072,.062,.069),(.337,.078,.091),(.44,.074,.081),(.501,.08,.083),
             (.55,.085,.093),(.787,.109,.122),(.933,.098,.117)],s*.11,n=16)
        oval('Hand'+k,'412622',s*.265,.851,0,.061,.092,.064)
        oval('Hand'+k,'412622',s*.224,.86,.044,.026,.049,.027,8)
        for j in range(4):
            oval('Hand'+k,coal,s*.26,.792+.031*j,.029,.053,.019,.048,8)
        band('Foot'+k,coal,s*.11,.025,.063,.081,.049,.163)


def plate(sea):
    select('TidePlate' if sea else 'BeaconPlate')
    metal = bronze if sea else steel
    edge = 'd69b62' if sea else brass
    # Lamellar abdomen and a keeled breastplate.
    for i in range(4):
        y = 1.075+i*.061
        def dip(x,y,z,a,j):
            return x,y-.041*max(0,cos(a))**6,z
        band(skin,metal,0,y,0,.213+i*.008,.081,.167+i*.006,shape=dip,n=28)
        band(skin,edge,0,y-.03,0,.216+i*.008,.012,.17+i*.006,shape=dip,n=28)
    tube(B,metal,[(1.253,.238,.19),(1.301,.264,.202),(1.394,.273,.197),(1.46,.239,.149),
                  (1.51,.176,.122)],n=36,fold=.022)
    for j in range(-4,5):
        x = j*.041
        z = .202*sqrt(1-(x/.271)**2)
        rod(B,edge,(x,1.274,z+.004),(x*.82,1.425,z-.011),.007,.002)
    oval(B,coal,0,1.354,.208,.08,.08,.019,18)
    arc(B,edge,0,1.354,.225,.078,.01)
    if sea:
        rod(B,edge,(0,1.301,.235),(0,1.403,.235),.009)
        arc(B,edge,0,1.354,.235,.052,.009,2.0,4.28,12)
        arc(B,edge,0,1.391,.235,.015,.006,count=10)
    else:
        for j in range(8):
            a = j*pi/4
            rod(B,edge,(0,1.354,.242),(.064*sin(a),1.354+.064*cos(a),.23),.015,.001)
    band(P,coal,0,1.01,0,.227,.09,.177)
    for i in range(22):
        a = i*TAU/22
        oval(P,edge,.226*sin(a),1.012,.178*cos(a),.01,.014,.011,6)
    box('Belt',edge,0,1.01,.177,.055,.081,.014)
    box('Belt',jade if sea else night,0,1.01,.192,.033,.046,.006)
    for s,k in [(1,'L'),(-1,'R')]:
        A,F,T,S,D = [name+k for name in ['Arm','Forearm','Leg','Shin','Foot']]
        x = s*.265
        for i in range(3):
            y = 1.281+.065*i
            r = .104+i*.018
            band(A,metal,x,y,0,r,.081,r*1.13)
            band(A,edge,x,y-.032,0,r+.002,.012,r*1.13+.003)
        r = (.213 if s>0 else .139) if sea else .173
        oval(A,metal,x,1.461,0,r,.156,r*1.093,20)
        band(A,edge,x,1.463,0,r+.004,.027,r*1.1,24)
        for j in range(8):
            a = j*pi/8
            oval(A,edge,x+s*r*sin(a),1.493,r*1.093*cos(a),.011,.012,.012,6)
        if sea and s>0:
            # Barnacle spines on the leading shoulder.
            for i in range(5):
                a = (i-2)*.55
                root = (x+.137*cos(a),1.534,.193*sin(a))
                rod(A,linen,root,(root[0]+.128*cos(a),1.719-.03*abs(i-2),root[2]+.066*sin(a)),.046,.002)
        if not sea:
            for i in range(3):
                base = x+s*(.051+.043*i)
                rod(A,edge,(base,1.544,0),(base+s*.181,1.856-.102*i,-.069),.049,.003,6)
        oval(F,metal,x,1.154,0,.092,.081,.084)
        tube(F,metal,[(.893,.061,.065),(.979,.074,.08),(1.104,.088,.089),(1.141,.077,.082)],x,n=24,fold=.044)
        for y,r in [(.922,.07),(1.083,.091)]:
            band(F,edge,x,y,0,r,.024,r+.004)
        x = s*.11
        for i in range(1):
            y = .627+i*.094
            band(T,metal,x,y,0,.107,.109,.133)
            band(T,edge,x,y-.042,0,.11,.011,.135)
        oval(S,metal,x,.515,.033,.102,.125,.111)
        rod(S,edge,(x,.444,.122),(x,.569,.132),.026,.008)
        tube(S,metal,[(.076,.064,.068),(.209,.071,.078),(.347,.092,.105),(.471,.085,.094)],x,n=24,fold=.039)
        for y,r in [(.127,.073),(.417,.096)]:
            band(S,edge,x,y,0,r,.023,r+.01)
        tube(D,metal,[(.036,.083,.161,.064),(.076,.08,.158,.064),(.112,.069,.103,.025),(.159,.063,.071)],x)
        for j in range(3):
            oval(D,metal,x,.091-.011*j,.113+.039*j,.079,.031,.049)


def helm(sea):
    select('TideHelm' if sea else 'BeaconHelm')
    if sea:
        oval(H,bronze,0,1.695,0,.178,.198,.184,26)
        band(H,brass,0,1.568,0,.176,.049,.183,28)
        # Recessed diving glass within a bolted grille.
        oval(H,'0c2528',0,1.697,.167,.135,.13,.048,24)
        arc(H,brass,0,1.696,.195,.129,.018,count=32)
        for j in range(12):
            a = TAU*j/12
            oval(H,coal,.129*sin(a),1.696+.129*cos(a),.211,.008,.009,.008,6)
        for j in range(-2,3):
            x = .042*j
            dy = sqrt(.115**2-x*x)
            rod(H,bronze,(x,1.696-dy,.216),(x,1.696+dy,.216),.008)
        for s in [-1,1]:
            oval(H,'67ffd2',s*.046,1.698,.216,.031,.009,.006)
            oval(H,brass,s*.166,1.676,0,.041,.077,.076)
            rod(H,bronze,(s*.173,1.677,0),(s*.21,1.532,-.093),.029)
    else:
        tube(H,coal,[(1.53,.084,.095),(1.637,.123,.133),(1.733,.12,.142),(1.836,.072,.087)],n=24)
        tube(H,steel,[(1.695,.138,.161),(1.785,.12,.137),(1.867,.075,.09),(1.969,.007,.011)],n=28,fold=.047)
        band(H,brass,0,1.715,0,.146,.03,.163,n=28)
        for s in [-1,1]:
            oval(H,brass,s*.061,1.635,.106,.056,.081,.039)
            rod(H,brass,(s*.102,1.71,.118),(0,1.684,.177),.018,.007)
            oval(H,'ffc567',s*.048,1.671,.146,.034,.007,.005)
        rod(H,brass,(0,1.819,.111),(0,1.551,.169),.028,.002)
        arc(H,brass,0,1.748,-.108,.269,.015,-2.12,2.12,32)
        for j in range(-6,7):
            a = j*.301
            r = .385 if j%3==0 else .327
            rod(H,brass,(.267*sin(a),1.748+.267*cos(a),-.108),(r*sin(a),1.748+r*cos(a),-.109),.021,.001,6)


def weapon(sea):
    select('TideHook' if sea else 'BeaconSpear')
    x,y = -.265,.835
    rod(W,'633c2b',(x,y,-.258),(x,y,.937),.028,.023,12)
    for j in range(8):
        z = -.178+j*.057
        rod(W,bronze,(x,y,z),(x,y,z+.019),.032)
    if sea:
        for s in [-1,1]:
            rod(W,steel,(x,y,.933),(x+s*.302,y,.741),.061,.044)
            rod(W,steel,(x+s*.302,y,.741),(x+s*.314,y,.548),.048,.004)
            rod(W,brass,(x+s*.29,y,.719),(x+s*.211,y,.67),.046,.002)
        rod(W,steel,(x-.152,y,.371),(x+.152,y,.371),.028)
        arc(W,brass,x,y,.946,.079,.018,count=16)
    else:
        for j in [-1,0,1]:
            u = x+j*.119
            rod(W,brass,(x,y,.744),(u,y,.894),.043,.028)
            rod(W,linen,(u,y,.894),(u,y,1.365-.183*abs(j)),.046,.002,6)
        rod(W,brass,(x-.174,y,.163),(x+.174,y,.163),.023)


clips = {k:loom.clips[k] for k in ['Idle','Walk','WalkLeft','WalkRight','WalkBack','Run','RunLeft','RunRight','RunBack','Guard']}
clips.update(HookSweep=1.8,BeaconThrust=1.5,Windup=.6,Attack=.4,Follow=.4,Recovery=.4,
             GuardBreak=.7,Stagger=.9,Death=2)


def motion(t,clip):
    def ramp(lo,hi):
        u = min(1,max(0,(t-lo)/(hi-lo)))
        return u*u*(3-2*u)
    f = loom.motion(t,clip if clip in loom.clips else 'Idle')
    if clip in ['HookSweep','BeaconThrust','Windup','Attack','Follow','Recovery']:
        thrust = clip=='BeaconThrust'
        if clip in ['Windup','Attack','Follow','Recovery']:
            start,end = dict(Windup=(0,18),Attack=(18,30),Follow=(30,42),Recovery=(42,54))[clip]
            t = (start+t*(end-start))/54
        # Four sections are exact samples from the same continuous action.
        f = loom.motion(t,'Idle')
        load = ramp(0,.305)*(1-ramp(.366,.57))
        hit = ramp(.37,.565)*(1-ramp(.582,.763))
        follow = ramp(.583,.763)*(1-ramp(.778,1))
        effort = load+hit+follow
        f['Body'] = (-.74*load+.46*hit+(.55 if thrust else .88)*follow,
                     .045+.17*load+.29*hit+.19*follow,-.12*load+.088*follow)
        f['Head'] = (-.83*f['Body'][0],-.65*f['Body'][1],.048*load)
        f['Mantle'] = (0,.075+.27*sin(pi*t)**2,-.16*hit)
        f['Hem'] = (0,.16*sin(TAU*t-.8)*effort,0)
        f['ArmR'] = (-.18*load+.11*hit+.48*follow,
                     -.12-(.13 if thrust else 1.52)*load-1.42*hit-.97*follow,
                     -.21-(.39 if thrust else .97)*load-.12*hit+.18*follow)
        f['ForearmR'] = (0,-.31-(1.14 if thrust else .64)*load+.24*hit-.21*follow,0)
        f['HandR'] = (.54*load-.34*hit+.43*follow,
                      .08+(.97 if thrust else .41)*load+1.196*hit+1.31*follow,.32*load)
        if thrust:
            # Aim at a fixed lane instead of letting torso twist sweep the prongs sideways.
            wrist = R.identity()
            center = np.array(f['pos'])
            for key in ['Body','ArmR','ForearmR','HandR']:
                parent,rest = bones[key]
                center += wrist.apply(rest-bones[parent][1])
                if key != 'HandR':
                    wrist = wrist*R.from_euler('YXZ',f[key])
            aim = R.from_euler('YX',[atan2(-center[0],1.365),atan2(center[1]-1.16,1.365)])
            hand = R.from_euler('YXZ',f['HandR'])
            delta = ((wrist*hand).inv()*aim).as_rotvec()
            f['HandR'] = (hand*R.from_rotvec(delta*effort)).as_euler('YXZ')
        f['ArmL'] = (0,-.12-.86*load+.62*hit+.43*follow,.205+.28*effort)
        f['ForearmL'] = (0,-.31-.71*load-.27*hit,0)
        f['pos'] = (0,.912-.112*load-.067*hit-.081*follow,.124*hit+.065*follow)
        # Compensate the pelvis drive so both heels stay at the authored marks.
        for s,k in [(1,'L'),(-1,'R')]:
            y,z = f['pos'][1]-.08,s*(.065+.105*effort)-f['pos'][2]
            knee = 2*acos(min(1,sqrt(y*y+z*z)/.86))
            thigh = -atan2(z,y)-knee/2
            f['Leg'+k] = (0,thigh,0)
            f['Shin'+k] = (0,knee,0)
            f['Foot'+k] = (0,-thigh-knee,0)
        return f
    if clip in ['GuardBreak','Stagger']:
        v = ramp(0,.21)*(1-ramp(.32,1))
        whiplash = ramp(.19,.44)*(1-ramp(.56,1))
        guard = clip=='GuardBreak'
        f = loom.motion(t,'Hit')
        f['Body'] = ((.51 if guard else -.42)*v,-.34*v+.34*whiplash,.18*v)
        f['Head'] = (-.32*v,-.28*v+.19*whiplash,.06*whiplash)
        for s,k in [(1,'L'),(-1,'R')]:
            f['Arm'+k] = (0,-.12-.89*v+.42*whiplash,s*(.21+(.94 if guard else .37)*v))
        f['HandR'] = (-.65*v,.54*whiplash,0)
    elif clip=='Death':
        f = loom.motion(ramp(.06,.93),'Death')
        f['HandR'] = (-.62,.08+1.94*ramp(.23,.73),0)
        f['Hem'] = (0,0,0)
        f['Head'] = (.26*ramp(.3,.8),.14*ramp(.16,.41),-.15*ramp(.28,.7))
    elif clip=='Guard':
        f['HandR'] = (.34,-.37,-.58)
        f['ArmL'] = (0,-.97,.48)
        f['ForearmL'] = (0,-1.13,0)
    else:
        f['HandR'] = (-.38,.08+.09*sin(TAU*t),.18)
        if clip=='Idle':
            f['ArmR'] = (0,-.12,-.21)
    return f


def save():
    data = bytearray()
    accessors,views,nodes,animations,meshes = [],[],[],[],[]
    def acc(values,kind='VEC3',fmt=5126):
        ar = np.array(values,dtype='<f4' if fmt==5126 else '<u2')
        while len(data)%4:
            data.append(0)
        views.append(dict(buffer=0,byteOffset=len(data),byteLength=ar.nbytes))
        data.extend(ar.tobytes())
        accessors.append(dict(bufferView=len(views)-1,componentType=fmt,count=len(ar),type=kind,
                              min=ar.reshape(len(ar),-1).min(0).tolist(),max=ar.reshape(len(ar),-1).max(0).tolist()))
        return len(views)-1
    inverse = []
    for key,(parent,pos) in bones.items():
        node = dict(name=key,translation=(pos-bones[parent][1] if parent else pos).tolist())
        children = [ids.index(k) for k,(p,_) in bones.items() if p==key]
        if children:
            node['children'] = children
        nodes.append(node)
        mat = np.eye(4)
        mat[3,:3] = -pos
        inverse.append(mat.flatten())
    skin_data = dict(joints=list(range(len(ids))),inverseBindMatrices=acc(inverse,'MAT4'),skeleton=0)
    for name,group in parts.items():
        idx = []
        offset = 0
        for patch in group:
            idx.extend((patch[-1]+offset).flatten())
            offset += len(patch[0])
        p,n,c,j,w = [np.concatenate(vals) for vals in list(zip(*group))[:5]]
        assert np.allclose(w.sum(axis=1),1)
        print(name,len(p),len(idx)//3,'mixed vertices',sum((w>0).sum(axis=1)>1))
        uv = np.stack((p[:,0]+.63*p[:,2],p[:,1]-.36*p[:,2]),axis=1)*2.4
        attributes = dict(POSITION=acc(p),NORMAL=acc(n),TEXCOORD_0=acc(uv,'VEC2'),COLOR_0=acc(c),
                          JOINTS_0=acc(j,'VEC4',5123),WEIGHTS_0=acc(w,'VEC4'))
        nodes.append(dict(name=name,mesh=len(meshes),skin=0))
        meshes.append(dict(name=name,primitives=[dict(attributes=attributes,indices=acc(idx,'SCALAR',5123),
                                                        material=int(not name.endswith('Weave')))]))
    for clip,duration in clips.items():
        samplers,channels = [],[]
        times = np.linspace(0,duration,round(duration*30)+1)
        ti = acc(times,'SCALAR')
        frames = [motion(t/duration,clip) for t in times]
        def channel(i,path,values,kind):
            channels.append(dict(sampler=len(samplers),target=dict(node=i,path=path)))
            samplers.append(dict(input=ti,output=acc(values,kind)))
        channel(0,'translation',[f['pos'] for f in frames],'VEC3')
        for i,key in enumerate(ids):
            qs = R.from_euler('YXZ',[f.get(key,(0,0,0)) for f in frames]).as_quat()
            for j in range(1,len(qs)):
                if qs[j]@qs[j-1]<0:
                    qs[j] *= -1
            channel(i,'rotation',qs,'VEC4')
        animations.append(dict(name=clip,samplers=samplers,channels=channels))
    materials = [dict(name=name,pbrMetallicRoughness=dict(baseColorTexture=dict(index=0),metallicFactor=metal,
                    roughnessFactor=rough,metallicRoughnessTexture=dict(index=1))) for name,metal,rough in [('Cloth',.03,.77),('Hardware',.75,.52)]]
    gltf = dict(asset=dict(version='2.0'),nodes=nodes,meshes=meshes,materials=materials,
                images=[dict(uri='../ashcourt/Patina.png'),dict(uri='../ashcourt/Scuff.png')],textures=[dict(source=0),dict(source=1)],skins=[skin_data],
                animations=animations,scenes=[dict(nodes=[0]+list(range(len(ids),len(nodes))))],scene=0,
                buffers=[dict(byteLength=len(data))],accessors=accessors,bufferViews=views)
    header = json.dumps(gltf,separators=(',',':')).encode()
    header += b' '*(-len(header)%4)
    data.extend(bytes(-len(data)%4))
    (OUT/'Breakwater.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(header)+len(data),len(header),b'JSON')+header+struct.pack('<I4s',len(data),b'BIN\0')+data)



if __name__=='__main__':
    for sea in [True,False]:
        undercoat(sea)
        plate(sea)
        helm(sea)
        weapon(sea)
    save()
