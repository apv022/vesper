"""Bake hand-designed components to an intermediate triangle stream for bake.gd."""
import itertools
import json
import random
from math import sin, cos, pi
from pathlib import Path

import numpy as np
from scipy.spatial import ConvexHull

root = Path('../../game/crimson_env')
sand, pale, ash, dark, brick = 'deb382','f8d49a','958475','534848','c47954'
gold, red, iron, wood, lime = 'ffbb51','a01c28','433e3e','a26540','f8dfbb'
modules = {}
rand = random.uniform


def face(v, color, scale=1, flip=False):
    v = np.array(v, float)
    normal = np.cross(v[1]-v[0], v[2]-v[0])
    normal /= np.linalg.norm(normal)
    # Godot fronts wind clockwise. Project by dominant axis for stable texel density.
    if flip:
        normal *= -1
    else:
        v = v[::-1]
    uv = v[:, [(2,1),(0,2),(0,1)][np.argmax(abs(normal))]] * [.65,-.65]
    if color == wood:
        uv *= [1.4,.48]
    rgb = np.array(list(bytes.fromhex(color)))/255
    shade = np.clip(.77+v[:,1]*.5,.65,1)*scale
    data[color == wood].append(np.column_stack((v, np.tile(normal,(3,1)), uv, shade[:,None]*rgb)))


def quad(a,b,c,d,color,scale=1,both=False):
    for tri in ((a,b,c),(a,c,d)):
        face(tri,color,scale)
        if both:
            face(tri,color,scale,True)


def hull(points, color, scale=1):
    cloud = np.array(points)
    shape = ConvexHull(cloud)
    for idx, eq in zip(shape.simplices,shape.equations):
        a,b,c = cloud[idx]
        face([a,b,c],color,scale,np.cross(b-a,c-a) @ eq[:3] < 0)


def box(x,y,z,w,h,d,color=sand,edge=.025,angle=0):
    e = min(edge,w*.22,h*.22,d*.22) if near else 0
    points = []
    for signs in itertools.product((-1,1),repeat=3):
        chip = e*rand(.55,1.35)
        for i in range(3 if e else 1):
            a,b,c = signs*(np.array([w,h,d])*.5-np.eye(3)[i]*chip)
            points.append((x+a*cos(angle)-b*sin(angle),y+a*sin(angle)+b*cos(angle),z+c))
    hull(points,color,rand(.85,1.07))


def lathe(x,y,z,profile,color,n=16,flute=0):
    n = n if near else max(6,n//2)
    last = None
    for dy,r in profile:
        ring = [(x+cos(i*2*pi/n)*(r+flute*(i%2)),y+dy,z+sin(i*2*pi/n)*(r+flute*(i%2))) for i in range(n)]
        for i in range(n):
            if last:
                quad(last[i-1],ring[i-1],ring[i],last[i],color)
            else:
                face([(x,y+dy,z),ring[i-1],ring[i]],color)
        last = ring
    for i in range(n):
        face([(x,y+dy,z),ring[i],ring[i-1]],color)


def solid(x,y,z,w,h,d,angle=0):
    if near:
        collision.append([x,y,z,w,h,d,angle])


def module(func):
    global data, near, collision
    collision = []
    info = dict(collision=collision)
    for near,key in [(True,'near'),(False,'far')]:
        random.seed(315)
        data = [[],[]]
        func()
        info[key] = [len(group) for group in data]
        for i,group in enumerate(data):
            if group:
                np.array(group,'<f4').tofile(root/f'{func.__name__}_{key}{i}.bin')
    modules[func.__name__] = info
    return func


def course(x,y,z,w,h,d,count,color):
    if near:
        box(x,y,z,w-.041,h-.038 if d<1 else h+.001,d-.043,dark,0)
    if not near:
        count = 1
    cuts = [0]+[(i+rand(-.19,.19))*w/count for i in range(1,count)]+[w]
    for a,b in zip(cuts,cuts[1:]):
        box(x+(a+b-w)/2,y,z,b-a-.004,h-.004,d+rand(0,.025),color,.032)


def crest(x,y,z,size):
    # A split crown with a pendant lozenge.
    for k in [-1,1]:
        box(x+k*.23*size,y,z,.11*size,.61*size,.048,gold,.009,-k*.44)
        box(x+k*.13*size,y-.29*size,z,.1*size,.38*size,.05,gold,.008,k*.85)
    box(x,y+.05*size,z,.22*size,.22*size,.072,gold,.012,pi/4)


@module
def sun_pier():
    solid(0,2,0,.94,4,.94)
    for y,w,h,col in [(.15,1.3,.3,ash),(.39,1.13,.18,pale),(3.56,1.08,.24,ash),(3.85,1.35,.30,pale)]:
        box(0,y,0,w,h,w,col,.054)
    lathe(0,0,0,[(.48,.56),(.63,.47),(.72,.46),(3.03,.365),(3.44,.54)],sand,32 if near else 16,.041 if near else 0)
    if near:
        for y,r in [(.65,.51),(1.08,.49),(2.89,.437),(3.34,.55),(3.43,.583)]:
            lathe(0,y,0,[(0,r),(.055,r),(.085,r-.04)],gold,20)
        lathe(0,.76,0,[(0,.506),(.3,.493)],red,20)
        for i in range(12):
            a = i*pi/6
            hull([(r*cos(t),h,r*sin(t)) for r,h,t in [(.43,2.9,a),(.568,3.34,a-.22),(.568,3.34,a+.22),(.57,3.24,a)]],gold)


@module
def court_gate():
    for k in [-1,1]:
        x = k*2
        box(x,2.36,0,1.37,4.7,1.53,dark,0)
        solid(x,1.43,0,1.4,2.86,1.6)
        for j in range(7):
            box(x,j*.4+.2,0,1.4,.398,1.58,ash if j<2 else sand,.043)
        for y in [.18,2.71]:
            box(x,y,0,1.56,.31,1.85,pale,.04)
        if near:
            box(x,1.55,.817,.69,2.02,.09,red)
            box(x,1.69,.88,.614,.065,.066,gold)
            crest(x,2.11,.88,.69)
            for s in [-1,1]:
                box(x+s*.37,1.55,.89,.058,2.08,.08,gold)
                box(x+s*.505,1.46,.839,.145,2.18,.19,ash)
    solid(0,4.12,0,5.4,1.12,1.6)
    for k in [-1,1]:
        solid(k*1.84,3.21,0,1.72,.7,1.58)
    n = 17 if near else 9
    for i in range(n):
        a,b = i*pi/n,(i+1)*pi/n
        key = i==n//2
        r = 1.92 if key else 1.75
        depth = 1.04 if key else .91
        hull([(rad*cos(t),2.8+rad*sin(t),s*depth) for rad in (1.298,r) for t in (a,b) for s in [-1,1]],pale if i%2 else sand,rand(.86,1))
        # Masonry behind the projecting voussoirs, up to the lintel.
        hull([(1.32*cos(t),h,s*.787) for t in [a,b] for h in (2.8+1.32*sin(t),4.75) for s in (-1,1)],ash)
        if near:
            t = (a+b)/2
            box(1.56*cos(t),2.8+1.56*sin(t),depth,.13,.13,.05,gold if key else dark,.01,t+pi/4)
    for k in [-1,1]:
        for j in range(5):
            box(k*2.01,3+j*.39,0,1.38,.388,1.59,sand)
    box(0,4.84,0,5.62,.22,1.88,pale)
    box(0,5.08,0,5.4,.28,1.69,dark)
    box(0,5.32,0,5.78,.21,2.04,sand)
    if near:
        for i in range(-10,11):
            box(i*.25,5.08,.86,.155,.155,.12,gold,.008,pi/4)
    solid(0,5.06,0,5.4,.75,1.6)


@module
def rampart():
    solid(0,2.4,0,4,4.8,1.6)
    for i in range(12):
        course(0,i*.4+.2,0,4,.4,1.58,4+i%2,sand if i>1 else ash)
    for j in range(4):
        x = j-1.5
        box(x,5.22,0,.62,.84,1.52,ash)
        box(x,5.69,0,.69,.14,1.64,pale)
        solid(x,5.27,0,.64,.94,1.52)
    # Long ceremonial standard with a rippling hem, anchored beneath coping.
    box(0,4.37,.975,1.73,.089,.091,dark)
    count = 14 if near else 4
    def cloth(t,h,offset=0):
        return (t*.645+.09*(1-h),4.39-(2.32+.54*(1-abs(t)))*(1-h),
                1.02+.073*sin(t*8+h*2)+.08*(1-h)+offset)
    for i in range(count):
        a,b = 2*i/count-1,2*(i+1)/count-1
        for low,high in [(0,.055),(.055,.085),(.085,.94),(.94,.965),(.965,1)]:
            quad(cloth(a,low),cloth(b,low),cloth(b,high),cloth(a,high),
                 gold if low in (.055,.94) else red,1,True)
    if near:
        crest(.045,3.28,1.117,1.19)
        for k in [-1,1]:
            box(k*.826,4.37,.966,.128,.155,.15,gold)
    for y in [.75,4.61]:
        box(0,y,0,4,.22,1.83,pale)


@module
def river_steps():
    for i in range(6):
        h = (i+1)/6
        course(0,h/2,.9-.36*i,3,h,.36,3,pale)
    solid(0,.433,0,3,.2,2.38,.43395)
    solid(0,.24,-.57,3,.48,1.02)


@module
def lime_house():
    solid(0,1.82,0,4,3.64,3.6)
    box(0,2.02,0,3.98,2.93,3.55,lime,.072)
    for j in range(4):
        course(0,.107+j*.214,0,4,.214,3.61,9,brick)
    box(0,3.37,0,4.24,.17,3.92,wood)
    box(0,3.59,0,4.2,.26,3.89,sand)
    for k in [-1,1]:
        x = k*1.35
        box(x,2,1.79,.72,1.09,.075,dark)
        for y in [1.42,2.58]:
            box(x,y,1.88,.88,.139,.3,wood)
        if near:
            for i in range(5):
                box(x+(i-2)*.138,2,1.85,.079,1.03,.089,wood)
            for i in range(4):
                box(k*(.25+.47*i),3.18,1.93,.16,.23,.62,wood)
            for i in range(3):
                box(x,1.73+i*.29,1.893,.71,.05,.045,gold)
    box(0,2.72,1.82,1.86,.25,.34,ash)


@module
def cedar_door():
    solid(0,1.3,0,1.68,2.6,.19)
    box(0,1.28,0,1.68,2.56,.13,dark)
    for k in [-1,1]:
        box(k*.79,1.29,.081,.144,2.58,.15,wood)
        for i in range(5 if near else 1):
            box(k*((i+.5)*.14 if near else .35),1.26,.067,.134 if near else .69,2.5,.082,wood,.012)
        for y in [.21,.68,1.91,2.33]:
            box(k*.366,y,.13,.663,.117,.052,iron,.012)
            if near:
                for j in range(3):
                    box(k*(.119+j*.226),y,.17,.044,.044,.03,gold,.008,pi/4)
        if near:
            box(k*.167,1.39,.133,.2,.2,.065,iron,.01,pi/4)
            for i in range(12):
                a = pi*i/6
                box(k*.167+.081*cos(a),1.312+.081*sin(a),.192,.028,.049,.036,gold,0,a)
    if near:
        for k in [-1,1]:
            for j in range(22):
                box(k*rand(.019,.676),rand(.24,2.35),.109,.005,rand(.019,.24),.003,random.choice([ash,dark]),0,rand(-.096,.096))
    box(0,2.51,.075,1.74,.18,.21,wood)


@module
def wine_jar():
    lathe(0,0,0,[(0,.17),(.07,.21),(.43,.31),(.61,.29),(.72,.167),(.82,.142),(.86,.18),(.91,.18),(.91,.123),(.81,.119)],brick)
    if near:
        for y,r in [(.38,.305),(.44,.319),(.595,.3),(.827,.169)]:
            lathe(0,y,0,[(0,r),(.028,r)],pale)
        for k in [-1,1]:
            for j in range(8):
                a = pi*j/7
                box(k*(.217+.123*sin(a)),.684+.122*cos(a),0,.067,.052,.068,brick,0,-k*a)


@module
def votive():
    solid(0,.68,0,.54,1.36,.54)
    lathe(0,0,0,[(0,.36),(.13,.34),(.21,.22),(.75,.136),(.87,.238),(.96,.197),(1.1,.424),(1.17,.421),(1.18,.354),(1.075,.269)],iron)
    for y,r in [(.18,.27),(.82,.22),(1.11,.444)]:
        lathe(0,y,0,[(0,r),(.04,r)],gold)
    if near:
        for i in range(8):
            a = pi*i/4
            x,z = cos(a),sin(a)
            lathe(x*.225,1.08,z*.225,[(0,.052),(.12+i*.015,.052)],lime,8)
            lathe(x*.225,1.2+i*.015,z*.225,[(0,.026),(.092,.004)],gold,6)


@module
def scree():
    for i in range(10 if near else 3):
        x,z = rand(-.84,.84),rand(-.65,.65)
        r = .55/(1+i*.4)
        hull([(x+rand(-r,r),rand(-.12,r),z+rand(-r,r)) for _ in range(26 if near else 10)],random.choice([ash,sand,dark]))


@module
def escarpment():
    solid(0,1,0,2.9,2,1.93)
    for i in range(4 if near else 2):
        points = []
        for j in range(9):
            a = 2*pi*j/9
            for k in range(2):
                r = rand(.83,1.13)-i*.048
                points.append((2*r*cos(a)-i*.13,(i+k)*( .69 if near else 1.34)+rand(-.12,.1)-.1+.22*sin(a),1.35*r*sin(a)))
        hull(points, [ash,sand,ash,sand][i])


@module
def fan_aloe():
    for i in range(25 if near else 10):
        a = i*2.4
        k = i/(25 if near else 10)
        x,z = cos(a),sin(a)
        base = (x*.035,-.032,z*.035)
        tip = (x*(.09+.53*k),.89-.64*k,z*(.09+.53*k))
        edge = np.array([x*.25*k,.49-.23*k,z*.25*k])
        mid = edge+[x*.065,-.031,z*.065]
        for side in [-1,1]:
            corner = edge+np.array([z,0,-x])*side*(.068 if near else .093)
            quad(base,corner,tip,mid,'879959' if side>0 else '677a47',rand(.74,1.05),True)


@module
def dune():
    n = 14 if near else 4
    def point(i,j):
        x,z = (i/n-.5)*4,(j/n-.5)*4
        return (x,(.12+.06*sin(x*4+z))*sin(i*pi/n)*sin(j*pi/n),z)
    for i in range(n):
        for j in range(n):
            quad(point(i,j),point(i,j+1),point(i+1,j+1),point(i+1,j),'e1b984')
    solid(0,-.07,0,4,.22,4)


@module
def incense_cypress():
    solid(0,1.85,0,.36,3.7,.36)
    lathe(0,0,0,[(0,.246),(.5,.149),(4.16,.064)],dark,8)
    for j in range(9 if near else 5):
        t = j/(9 if near else 5)
        r = .8*(1-t**2)
        y = .76+t*4.28
        for k in range(4 if near else 1):
            a = k*1.57+j*2.4
            x,z = (r*cos(a)*.47,r*sin(a)*.47) if near else (0,0)
            points = [(x*.55,y,z*.55),(x*1.14,y+1.54,z*1.14)]
            for i in range(9 if near else 6):
                b = 2*pi*i/(9 if near else 6)
                w = r*rand(.42,.74) if near else r*.94
                points.append((x+w*cos(b),y+rand(.08,.84),z+w*sin(b)))
            hull(points,['485637','555e36','334839'][j%3],rand(.74,1.1))


(root/'build.json').write_text(json.dumps(modules,indent=2))
