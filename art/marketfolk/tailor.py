"""Generate an interchangeable wardrobe and one set of skeletal tracks."""
import json
import struct
import sys
from math import sin, cos, pi, sqrt, atan2, acos
from pathlib import Path

import numpy as np
from scipy.spatial.transform import Rotation as R

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/'ashcourt'))
from forge import pose

OUT = HERE.parents[1]/'game/marketfolk'
TAU = 2*pi
names = ['Merchant','Noble','Mason','Scholar','Priest','Guard','Traveler','Bandit']
bones = {}


def joint(name,parent,x,y,z=0):
    bones[name] = parent,np.array([x,y,z])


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
joint('GripL','HandL',.265,.835)
joint('Pack','Body',0,1.335,-.15)
joint('Belt','Hips',0,1.02,.144)
joint('Jaw','Head',0,1.642,.008)
ids = list(bones)
parts = {}
rng = np.random.default_rng(71)
gold,iron,boot,linen,ink,wood = 'daa253','7d8d98','3c2826','ead6af','252030','92532f'


def color(code):
    return (np.array(list(bytes.fromhex(code)))/255)**2.2


def tube(b,c,rows,x=0,z=0,n=12,shape=None,fold=0):
    """Swept rings with local paint masks. b may return a list of weighted bones."""
    vs,fi,weights,joints,colors = [],[],[],[],[]
    base = color(c)
    for j,(y,w,d,*bias) in enumerate(rows):
        for i in range(n):
            a = TAU*i/n
            f = 1+fold*cos(7*a+y*3)
            p = (x+w*sin(a)*f,y,z+d*cos(a)*f+sum(bias))
            if shape:
                p = shape(*p,a,j)
            vs.append(p)
            paint = b(*p) if callable(b) else [(b,1)]
            joints.append([ids.index(key) for key,_ in paint]+[0]*(4-len(paint)))
            weights.append([v for _,v in paint]+[0]*(4-len(paint)))
            colors.append(base*rng.uniform(.78,1)*(.9+.1*cos(a*7+y*3) if fold else 1))
            if j:
                u,v = j*n+i,j*n+(i+1)%n
                fi.extend([(u-n,v-n,u),(u,v-n,v)])
    top = n*(len(rows)-1)
    for i in range(1,n-1):
        fi.extend([(0,i+1,i),(top,top+i,top+i+1)])
    v = np.array(vs)
    faces = np.array(fi)
    normals = np.zeros_like(v)
    a,p,q = v[faces].transpose(1,0,2)
    cross = np.cross(p-a,q-a)
    cross /= np.maximum(np.linalg.norm(cross,axis=1)[:,None],1e-10)
    for i in range(3):
        np.add.at(normals,faces[:,i],cross)
    normals /= np.maximum(np.linalg.norm(normals,axis=1)[:,None],1e-10)
    parts[slot].append((v,normals,colors,joints,weights,faces))


def oval(b,c,x,y,z,w,h,d,n=10):
    tube(b,c,[(y+h*sin(a),w*cos(a),d*cos(a)) for a in np.linspace(-1.48,1.48,7)],x,z,n)


def band(b,c,x,y,z,w,h,d,n=16,**kw):
    tube(b,c,[(y-h/2,.95*w,.95*d),(y-.39*h,w,d),(y+.39*h,w,d),(y+h/2,.95*w,.95*d)],x,z,n,**kw)


def box(b,c,x,y,z,w,h,d):
    band(b,c,x,y,z,w*1.414,h,d*1.414,4,shape=lambda X,Y,Z,a,j:
         (x+np.sign(sin(a+.78))*w*(.95 if j in [0,3] else 1),Y,z+np.sign(cos(a+.78))*d*(.95 if j in [0,3] else 1)))


def mix(a,b,t):
    t = min(1,max(0,t))
    t = t*t*(3-2*t)
    return [(a,1-t),(b,t)]


def skin(x,y,z):
    return mix('Hips','Body',(y-.965)/.21)


def skirt(x,y,z):
    leg = min(1,max(0,(.956-y)*4.9))
    left = min(1,max(0,.5+x*4.6))
    return [('Hips',1-leg),('LegL',left*leg),('LegR',(1-left)*leg)]


def head(i):
    H = 'Head'
    flesh = ['9e5735','d89b78','79432d','aa6447','b47a58','c98859','754335','ba7654'][i]
    hair = ['342126','603226','201e26','aca196','dad1be','3b2525','201721','703b2b'][i]
    jaw = [.083,.066,.093,.077,.073,.089,.072,.081][i]
    brow = [.104,.092,.107,.096,.098,.105,.1,.094][i]
    # Neck and jaw hinge. Oral opening is controlled by the Jaw track.
    tube(lambda x,y,z:mix('Body',H,(y-1.49)/.105),flesh,[(1.463,.08,.078),(1.546,.066,.067),(1.634,.075,.079)])
    tube(H,flesh,[(1.565,.043,.057,.035),(1.59,jaw,.084,.017),(1.64,brow*.93,.102,.012),
                  (1.674,brow,.108,.008),(1.699,brow*.97,.102,.005),(1.731,brow,.117),
                  (1.775,brow*.94,.109),(1.81,.061,.076),(1.821,.019,.027)],n=20)
    nose = .123+.004*(i%4)
    tube(H,flesh,[(1.641,.017,.012,.113),(1.65,.02,.017,nose),(1.664,.014,.016,nose),(1.705,.009,.01,.103)],n=10)
    oval('Jaw','753d36',0,1.62,.113,.03,.005,.005)
    oval(H,'522c28',0,1.626,.114,.032,.003,.005)
    for s,k in [(1,'L'),(-1,'R')]:
        xx = s*(.037+.002*(i%3))
        oval(H,flesh,s*brow,1.656,.003,.016,.033,.022)
        oval(H,'dfc1a4',xx,1.687,.103,.018,.007,.006)
        oval(H,'251c21',xx,1.687,.109,.006,.007,.004)
        tube(H,hair,[(1.703,.025,.006),(1.711,.022,.008)],xx,.104,8,
             lambda x,y,z,a,j:(x,y+s*(x-xx)*(.21 if i in [2,5,7] else -.12),z-.47*s*(x-xx)))
        if i in [0,1,6]:
            oval(H,gold,s*brow,1.619,.022,.007,.017,.008)
        hand = 'Hand'+k
        oval(hand,flesh,s*.265,.851,0,.04,.084,.047)
        for j in range(4):
            oval(hand,flesh,s*.268,.787-.005*sin(j),-.03+j*.019,.024,.038,.011,6)
        oval(hand,flesh,s*.241,.841,.039,.017,.044,.019,6)
    # Hairline around temples with a longer nape.
    tube(H,hair,[(1.681,brow+.006,.124),(1.754,brow+.011,.127),(1.797,brow,.112),(1.833,.056,.073),(1.842,.019,.025)],
         n=24,shape=lambda x,y,z,a,j:(x,y+(.072*cos(a)+.009*sin(4*a))*(j==0),z),fold=.027)
    if i in [0,3,4,7]:
        length = [.08,0,0,.045,.132,0,0,.028][i]
        tube('Jaw',hair,[(1.569-length,.028,.034,.071),(1.57,jaw,.062,.05),(1.608,jaw+.004,.069,.047)],
             n=18,fold=.053)
        for s in [-1,1]:
            oval('Jaw',hair,.024*s,1.635,.112,.03,.009,.009)
    if i in [1,6]:
        oval(H,hair,0,1.812,-.088,.079,.076,.084)
        band(H,gold,0,1.81,-.088,.083,.014,.086)
        for s in [-1,1]:
            for j in range(6):
                oval(H,hair,s*(.085+.008*sin(j*3)),1.718-j*.034,-.048,.025,.036,.034,8)
    if i==2:
        for a in np.arange(12)*TAU/12:
            oval(H,hair,.091*sin(a),1.76,.108*cos(a),.036,.052,.037,8)
    if i==3:
        for s in [-1,1]:
            for a in np.arange(12)*TAU/12:
                oval(H,gold,s*.04+.029*sin(a),1.684+.028*cos(a),.12,.009,.008,.003,6)


def clothing(i):
    main = ['1b7375','71345e','a25a31','263b64','ddd0ac','3c5867','496745','57262b'][i]
    trim = ['e09742','efbc67','caaa85','b98544','a6452d','bac2c0','a36a36','857877'][i]
    pants = ['44313b','352c43','454037','262335','6d3738','2b303c','4c372b','242232'][i]
    waist = [.23,.154,.212,.163,.19,.19,.167,.176][i]
    chest = [.241,.211,.252,.2,.218,.241,.211,.222][i]
    depth = [.184,.129,.161,.132,.154,.152,.137,.141][i]
    end = [.664,.464,.804,.57,.381,.737,.766,.79][i]
    tube(skin,main,[(.906,.194,.144),(1.03,waist,depth),(1.177,waist+.009,depth+.012),
                    (1.327,chest,.162),(1.419,chest,.144),(1.476,.204,.114),(1.51,.105,.082)],n=26,fold=.026)
    tube(skirt,main,[(end,.254,.19),((end+.94)/2,.235,.176),(.916,.212,.154),(1.034,waist+.008,depth+.004)],n=28,fold=.048)
    band(skirt,trim,0,end+.019,0,.258,.032,.194,n=28,fold=.048)
    band(skin,boot,0,1.034,0,waist+.019,.078,depth+.017)
    box('Belt',gold,0,1.033,depth+.021,.044,.051,.009)
    box('Belt',boot,0,1.033,depth+.032,.028,.027,.004)
    for j in range(5):
        oval(skin,trim,.005,1.13+j*.066,.164+(depth-.15)*max(0,1-j/3),.009,.01,.006,6)
    for s,k in [(1,'L'),(-1,'R')]:
        def sleeve(x,y,z):
            if y>1.38:
                return mix('Arm'+k,'Body',(.225-abs(x))/.079)
            return mix('Forearm'+k,'Arm'+k,(y-1.08)/.16)
        def leg(x,y,z):
            if y>.79:
                return mix('Leg'+k,'Hips',(y-.79)/.19)
            return mix('Shin'+k,'Leg'+k,(y-.43)/.15)
        puff = [.09,.118,.084,.079,.09,.102,.083,.078][i]
        tube(sleeve,linen if i in [0,2,6] else main,
             [(.894,.046,.052),(.976,.063,.067),(1.077,.071,.075),(1.151,.063,.067),
              (1.195,.072,.078),(1.279,puff,.089),(1.402,puff,.101),(1.467,puff*.79,.085),(1.507,.043,.053)],
             s*.258,n=16,fold=.041)
        band(sleeve,trim,s*.258,.939,0,.065,.06,.069)
        band(sleeve,trim,s*.258,1.286,0,puff+.004,.032,.093)
        tube(leg,pants,[(.242,.062,.069),(.432,.074,.081),(.506,.069,.073),(.572,.079,.084),
                        (.758,.097,.108),(.849,.104,.116),(.938,.093,.105)],s*.11,n=14)
        high = .405 if i>=5 else .266
        tube('Shin'+k,boot,[(.068,.057,.066),(.183,.066,.075),(high,.087,.095)],s*.11)
        band('Shin'+k,trim,s*.11,high,0,.09,.023,.098)
        band('Foot'+k,ink,s*.11,.02,.061,.074,.039,.15)
        tube('Foot'+k,boot,[(.032,.074,.149,.061),(.074,.073,.143,.058),(.114,.064,.086,.018),(.144,.054,.065)],s*.11)
    band('Body',trim,0,1.484,0,.149,.069,.122)
    if i in [1,3,4]:
        for s in [-1,1]:
            tube(skin,trim,[(1.072,.019,.009,depth+.006),(1.241,.022,.01,.164),(1.378,.025,.012,.156),(1.487,.03,.01,.111)],s*.073)
    if i in [2,0]:
        box('Hips',boot if i==2 else '954836',0,.874,.186,.144,.259,.016)
        box('Hips',wood,.03,.878,.206,.078,.102,.008)
    if i==5:
        tube(skin,iron,[(1.081,.205,.157),(1.208,.21,.177),(1.353,.256,.194),(1.444,.24,.162),(1.494,.146,.121)],n=20)
        for s,k in [(1,'L'),(-1,'R')]:
            oval('Arm'+k,iron,s*.263,1.435,0,.122,.108,.146)
            band('Arm'+k,gold,s*.263,1.413,0,.124,.019,.148)
        oval('Body',gold,0,1.36,.193,.048,.073,.011)
    if i in [6,7]:
        for j in range(3):
            band('Body',trim if i==6 else ink,0,1.445+j*.038,0,.21-.024*j,.062,.168-.012*j,
                 shape=lambda x,y,z,a,m:(x,y+.048*sin(a+j*.6),z))


def gear(i):
    H = 'Head'
    if i==0:
        for j in range(4):
            band(H,['be702a','d39b51'][j%2],0,1.777+j*.027,0,.145-.006*j,.052,.156-.004*j,
                 shape=lambda x,y,z,a,m:(x,y+.016*sin(a+j),z))
        oval('Belt',wood,.189,.947,.106,.069,.091,.06)
        oval('Belt',gold,.197,.956,.164,.016,.016,.008)
    elif i==1:
        band(H,gold,0,1.765,0,.118,.025,.137)
        for j in range(7):
            a = (j-3)*.29
            oval(H,gold,.114*sin(a),1.791,.131*cos(a),.016,.03,.012)
        for s,k in [(1,'L'),(-1,'R')]:
            oval('Arm'+k,'c5a072',s*.256,1.45,0,.12,.096,.124)
        oval('Body','6badb0',0,1.44,.149,.031,.05,.015)
    elif i==2:
        band(H,'855136',0,1.752,0,.136,.054,.14)
        tube('Sword',wood,[(-.126,.019,.019),(.375,.019,.019)],shape=lambda x,y,z,a,j:(x-.265,.835-z,y))
        box('Sword',iron,-.265,.835,.331,.059,.248,.055)
    elif i==3:
        band(H,'30344d',0,1.798,0,.14,.103,.158)
        band(H,gold,0,1.758,0,.142,.015,.16)
        for j in range(3):
            band('Pack',linen,-.094+j*.094,1.371,-.185,.045,.487,.046)
            band('Pack',boot,-.094+j*.094,1.321,-.185,.049,.062,.049)
        box('GripL','843733',.265,.868,.094,.087,.255,.029)
        box('GripL',linen,.265,.868,.097,.082,.245,.03)
    elif i==4:
        tube(H,'a54533',[(1.752,.126,.136),(1.816,.126,.138),(1.95,.066,.081),(1.977,.012,.012)])
        band(H,gold,0,1.764,0,.13,.029,.141)
        for j in range(17):
            a = -1.4+j*.175
            oval('Body',wood,.14*sin(a),1.326+.132*a*a/2,.171-.028*a*a,.015,.016,.014,6)
        oval('Body',gold,0,1.291,.175,.03,.046,.012)
    elif i==5:
        tube(H,iron,[(1.726,.134,.156),(1.785,.13,.151),(1.839,.088,.102),(1.871,.009,.01)])
        band(H,iron,0,1.735,0,.179,.025,.191)
        band(H,gold,0,1.754,0,.136,.018,.158)
        box('GripL',wood,.265,.839,.129,.165,.453,.033)
        box('GripL',iron,.265,.839,.162,.16,.436,.012)
        oval('GripL',gold,.265,.839,.184,.081,.088,.036)
    elif i==6:
        band(H,'bb8743',0,1.754,0,.241,.026,.257,n=24)
        tube(H,'bb8743',[(1.749,.136,.153),(1.837,.107,.122),(1.86,.076,.084)])
        band(H,boot,0,1.781,0,.134,.029,.15)
        box('Pack',wood,0,1.285,-.219,.191,.415,.091)
        for s in [-1,1]:
            box('Pack',boot,s*.12,1.285,-.315,.021,.395,.011)
        tube('Pack','767d59',[(-.249,.07,.07),(.249,.07,.07)],shape=lambda x,y,z,a,j:(y,1.517-x,z-.239))
    else:
        tube(H,'432330',[(1.532,.167,.153,-.08),(1.74,.139,.15,-.034),(1.851,.107,.123,-.023),(1.907,.015,.019,-.042)])
        band(H,ink,0,1.616,.029,.111,.094,.122)
        tube('Body',boot,[(1.09,.043,.012,.129),(1.194,.042,.012,.165),
            (1.347,.042,.012,.168),(1.476,.042,.012,.116)],n=8,
            shape=lambda x,y,z,a,j:(x+y-1.281,y,z))
        for j in range(4):
            oval('Body',iron,-.087+j*.048,1.194+j*.048,.179,.009,.009,.006,6)
    if i in [5,7]:
        tube('Sword',boot,[(-.121,.019,.019),(.118,.019,.019)],shape=lambda x,y,z,a,j:(x-.265,.835-z,y))
        box('Sword',gold,-.265,.835,.112,.114,.031,.014)
        tube('Sword',iron,[(.121,.035,.012),(.384,.031,.011),(.818 if i==5 else .538,.001,.001)],n=4,
             shape=lambda x,y,z,a,j:(x-.265,.835-z,y))


clips = dict(Idle=3,Look=3.4,Rest=2.6,Talk=2,Point=1.5,Carry=2,Work=1.4,Walk=1,WalkBack=1,
             WalkLeft=1,WalkRight=1,Run=2/3,RunBack=2/3,RunLeft=2/3,RunRight=2/3,TurnLeft=.86,
             TurnRight=.86,Flee=.6,Guard=2,Attack=1,Punch=.72,Dodge=.8,Flinch=.5,Knockdown=2.2,Death=1.3)


def motion(t,clip):
    a = TAU*t
    def window(start,end):
        v = np.clip((t-start)/(end-start),0,1)
        return v*v*(3-2*v)
    def bell(start,end):
        return sin(pi*np.clip((t-start)/(end-start),0,1))**2
    walk = clip.startswith('Walk')
    run = clip.startswith('Run') or clip=='Flee'
    turn = clip.startswith('Turn')
    if clip=='Knockdown':
        return pose(min(t/.39,1,(1-t)/.51),'Death')
    base = {'Flinch':'Hit','Punch':'Attack'}.get(clip,clip)
    f = pose(t,'Run' if run else 'Walk' if walk else base if base in ['Idle','Guard','Attack','Dodge','Death','Hit'] else 'Idle')
    if walk or run or turn:
        if run:
            f["pos"] = (0,f["pos"][1]-.016,0)
        sign = -1 if clip.endswith('Right') else 1
        side = clip.endswith(('Right','Left'))
        backwards = clip.endswith('Back')
        theta = sign*pi/2 if side else pi if backwards else 0
        if turn:
            # Counter-rotate legs beneath a yawing parent, stepping one foot at a time.
            yaw = sign*pi/2*window(0,1)
            f['Head'] = (sign*.49*bell(0,.68),0,0)
            f['Body'] = (sign*.26*bell(.06,.88),.07,0)
        for s,k in [(1,'L'),(-1,'R')]:
            phase = (t+(0 if s>0 else .5))%1
            contact = (1/3 if clip=="Flee" else .35) if run else .53
            swing = max(0,(phase-contact)/(1-contact))
            stride = (.346 if run else .247)*(1-2*min(phase/contact,1)+2*swing**2*(3-2*swing))
            forward = stride*cos(theta)
            lateral = stride*sin(theta)*.56
            lift = (.29 if run else .145)*sin(pi*swing)**2
            foot_yaw = 0
            if turn:
                offset = 0 if s==sign else .5
                foot_yaw = sign*pi/2*window(offset,offset+.5)-yaw
                lateral = s*.11*(cos(foot_yaw)-1)
                forward = -s*.11*sin(foot_yaw)
                lift = .083*bell(offset,offset+.5)
            y = f['pos'][1]-.08-lift
            knee = 2*acos(min(1,sqrt(y*y+lateral*lateral+forward*forward)/.86))
            pitch = -atan2(forward,sqrt(y*y+lateral*lateral))-knee/2
            bank = atan2(lateral,y)
            thigh = R.from_euler('ZX',[bank,pitch])
            f['Leg'+k] = thigh.as_euler('YXZ')
            f['Shin'+k] = (0,knee,0)
            f['Foot'+k] = ((thigh*R.from_euler('X',knee)).inv()*R.from_euler('Y',foot_yaw)).as_euler('YXZ')
            if backwards:
                f['Arm'+k] = (0,-.12-s*cos(a)*(.53 if run else .36),s*.21)
            if clip=='Flee':
                f['Arm'+k] = (0,-.35+s*cos(a)*.93,s*.32)
                f['Body'] = (-.21*cos(a),.36,.04*sin(a))
                f['Head'] = (.48*bell(.13,.97),-.18,0)
    if clip=='Look':
        f['Head'] = (.82*sin(a),-.08+.14*sin(2*a),.08*sin(a))
        f['Body'] = (.2*sin(a),.024,.03*cos(a))
    if clip=='Rest':
        f['ArmL'] = (0,.49,.55)
        f['ForearmL'] = (-.73,-1.33,-.36)
        f['Body'] = (.14,.047,.06+.04*sin(a))
    if clip in ['Talk','Point']:
        emphasis = bell(.04,.96)
        f['Head'] = (.26*sin(a),.116*sin(2*a),-.08*sin(a))
        f['ArmR'] = (.33*emphasis,-.12-emphasis*(1.33 if clip=='Point' else .39),-.24)
        f['ForearmR'] = (0,-.31-(.91+.37*sin(2*a))*emphasis*(clip=='Talk'),0)
        f['HandR'] = (0,.24*sin(2*a),.37*emphasis)
        f['Jaw'] = (.0,.19*sin(a*3)**2,0)
    if clip=='Carry':
        f['Body'] = (0,.128+.02*cos(a),0)
        for s,k in [(1,'L'),(-1,'R')]:
            f['Arm'+k] = (-s*.17,-.27,s*.14)
            f['Forearm'+k] = (-s*.33,-1.19,0)
    if clip=='Work':
        up = window(.05,.49)-window(.49,.69)
        down = bell(.49,.97)
        f['ArmR'] = (0,-.48-1.58*up,-.35)
        f['ForearmR'] = (0,-.57-.61*up,0)
        f['HandR'] = (0,.59*down,0)
        f['Body'] = (-.31*up+.26*down,.17+.38*down,0)
    if clip=='Guard':
        f['GripL'] = (0,1.73,0)
    if clip=='Punch':
        power = bell(.19,.73)
        f['ArmR'] = (.2,-.32-1.25*power,-.19)
        f['ForearmR'] = (0,-1.6+1.51*power,0)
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
                                                        material=int(name.startswith('Gear')))]))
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
                    roughnessFactor=rough)) for name,metal,rough in [('Cloth',.03,.77),('Hardware',.36,.46)]]
    gltf = dict(asset=dict(version='2.0'),nodes=nodes,meshes=meshes,materials=materials,
                images=[dict(uri='../ashcourt/Patina.png')],textures=[dict(source=0)],skins=[skin_data],
                animations=animations,scenes=[dict(nodes=[0]+list(range(len(ids),len(nodes))))],scene=0,
                buffers=[dict(byteLength=len(data))],accessors=accessors,bufferViews=views)
    header = json.dumps(gltf,separators=(',',':')).encode()
    header += b' '*(-len(header)%4)
    data.extend(bytes(-len(data)%4))
    (OUT/'Wardrobe.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(header)+len(data),len(header),b'JSON')+header+struct.pack('<I4s',len(data),b'BIN\0')+data)


if __name__=='__main__':
    for i,name in enumerate(names):
        for category,fn in [('Face',head),('Suit',clothing),('Gear',gear)]:
            slot = category+name
            parts[slot] = []
            fn(i)
    slot = 'Crate'
    parts[slot] = []
    box('Body',wood,0,1.116,.377,.236,.274,.145)
    for x in [-.197,.197]:
        box('Body',boot,x,1.116,.525,.021,.284,.009)
    save()
