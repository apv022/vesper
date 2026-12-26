"""Close-only sculpt pass in Blender. Coordinates use metres and +Z up."""
from math import sin, cos, pi, exp
from mathutils import Vector
import bmesh


def ease(v):
    a = max(0., min(1., v))
    return a*a*(3-2*a)


def dress(actor, name):
    """Add tapered swept tresses, loose temples and flyaways to the close LOD."""
    if name == 'Tavi':
        # The close study's inward-facing thumbs reach into the trouser
        # mask. Assign the skin only on hand-weighted faces before export.
        ink = actor.material_slots.find('Ink')
        skin = actor.material_slots.find('Complexion')
        assert min(ink, skin) >= 0
        for face in actor.data.polygons:
            x, _, h = face.center
            if face.material_index == ink and .70 < h < .84 and abs(x) > .18:
                if any(actor.vertex_groups[w.group].name.startswith('Hand')
                       for v in face.vertices for w in actor.data.vertices[v].groups):
                    face.material_index = skin
    bm = bmesh.new()
    bm.from_mesh(actor.data)
    weights = bm.verts.layers.deform.verify()
    uv = bm.loops.layers.uv.verify()
    bone = actor.vertex_groups['Head'].index
    hair = actor.material_slots.find('Locks')
    assert hair >= 0
    for v in bm.verts:
        x, y, h = v.co
        if h < 1.697 or any(f.material_index != hair for f in v.link_faces):
            continue
        # Break the centreline with a swept part, lifted wave or cropped crown.
        rise = ease((h-1.697)/.1)
        if name == 'Sela':
            v.co.x -= rise*.009
            v.co.z += rise*(.009*sin(60*x+12*y)+.007)
        elif name == 'Tavi':
            v.co.z += rise*(.007*sin(91*x+41*y)-.006)
        elif name == 'Isla':
            v.co.y += rise*.015
        elif name == 'Bram':
            v.co.x += rise*.018
            v.co.z += rise*.01*cos(33*x)

    def lock(fn, radius, count=10, sides=5):
        pts = [Vector(fn(i/count)) for i in range(count+1)]
        last = []
        for i, p in enumerate(pts):
            d = (pts[min(i+1,count)] - pts[max(0,i-1)]).normalized()
            a = d.cross(Vector((0,1,0))).normalized()
            c = d.cross(a)
            t = i/count
            radius_here = radius*(.025+.975*sin((.22+.78*t)*pi)**.75)
            ring = []
            for j in range(sides):
                u = 2*pi*j/sides
                v = bm.verts.new(p+radius_here*(a*cos(u)+c*.68*sin(u)))
                v[weights][bone] = 1.
                ring.append(v)
            if i:
                for j in range(sides):
                    k = (j+1)%sides
                    f = bm.faces.new([last[j],last[k],ring[k],ring[j]])
                    f.material_index = hair
                    f.smooth = True
                    for l,(s,h) in zip(f.loops,[(0,0),(1,0),(1,1),(0,1)]):
                        l[uv].uv = ((j+s)*.04,(i+h)/count)
            last = ring

    if name != 'Watch':
        # Different hairlines for the loose side part, a baker's curls,
        # the porter’s swept fringe and the scribe’s bound hair.
        for i in range(10):
            p = i/9
            def fringe(t):
                if name == 'Sela':
                    return (-.047+.093*t+.026*p, -.035-.082*sin(t*1.91)-.004*p,
                            1.786-.098*t+.019*sin(pi*t)-.021*p)
                if name == 'Tavi':
                    return (-.062+.119*p+.009*sin(9*t+2*i), -.048-(.068-.023*(2*p-1)**2)*sin(2*t),
                            1.769-.066*t+.006*sin(11*t+i)+.011*sin(p*12))
                if name == 'Bram':
                    return (.069-.105*t-.039*p, -.029-.086*sin(t*1.83),
                            1.75+.048*sin(t*pi)-.052*t-.022*p*t)
                return (-.04+.101*t+.008*p, -.04-.064*sin(2*t),
                        1.788-.108*t+.023*sin(pi*t)-.013*p)
            lock(fringe,(.0065 if name=='Tavi' else .009) if i%3 else .0025)
    for side in (-1,1):
        for i in range(7):
            p = i/6
            def temple(t):
                x = side*(.061+.028*sin(t*2.3)+.006*sin(7*t+i))
                if name == 'Watch':
                    return (x*.87, .01+.082*p, 1.736-t*(.125+.032*p))
                height = {'Sela':.196,'Isla':.163,'Tavi':.113,'Bram':.14}[name]
                return (x, -.049+.1*p+.018*sin(t*5+i), 1.733-t*height*(1-.15*sin(i)))
            lock(temple,.006 if i%2 else .0025)
    if name == 'Isla':
        for i in range(4):
            def weave(t):
                a = i*pi*.5+t*17
                return (.012*sin(a)+.025*t, .059+.069*sin(t*2.17)+.011*cos(a), 1.738-.245*t)
            lock(weave,.013,17,6)
    if name == 'Bram':
        # Blend the cut ends into the jaw with overlapping strokes.
        for s in (-1,1):
            for j in range(3):
                def jaw(t):
                    return (s*(.004+.065*t),-.117+.07*t*t-.003*j,
                            1.577+.066*t-.006*j)
                lock(jaw,.008-.001*j,12,5)
            def moustache(t):
                return (s*(.001+.048*t),-.122+.04*t*t,1.612-.027*t)
            lock(moustache,.006,10)
        for i in range(11):
            def whisker(t):
                p = (i-5)/5
                return (.038*p*(1-.54*t)+.005*sin(i+6*t), -.086-.028*sin(2*t)+.012*p*p,
                        1.588-(.076-.022*p*p)*t)
            lock(whisker,.006)
    bm.to_mesh(actor.data)
    bm.free()
    actor.data.update()


def expressions(actor, name):
    mesh = actor.data
    actor.shape_key_add(name="Basis")
    blink, talk, sway, swept = [actor.shape_key_add(name=n) for n in
                                ('Blink','Speak','Breeze','Bound')]
    sway.slider_min = -1.
    indices = {v:actor.material_slots[f.material_index].name for f in mesh.polygons
               for v in f.vertices}
    for i, material in indices.items():
        x, y, h = mesh.vertices[i].co
        z = -y
        if h < 1.42:
            continue
        if material in ('Ivory','Ink') and h > 1.64:
            blink.data[i].co.y += .016 if name=='Isla' else .008
            continue
        if material not in ('Complexion','Locks'):
            continue
        # The outer eyelid corners remain attached as the lids meet.
        if z > .077:
            edge = ease((.019-abs(abs(x)-.029))/.006)
            lid = edge*ease((1.683-h)/.007)*ease((h-1.656)/.007)
            if name=='Isla' and material=='Complexion':
                lid=ease((.021-abs(abs(x)-.027))/.006)*ease((1.684-h)/.006)*ease((h-1.656)/.006)
            blink.data[i].co.z += (1.668+.03*(abs(x)-.029)-h)*lid
            blink.data[i].co.y -= .0018*lid
            jaw = ease((1.603-h)/.009)*exp(-(x/.046)**2)*ease((h-1.517)/.04)
            talk.data[i].co.z -= jaw*.0042
            talk.data[i].co.y += jaw*.0012
            talk.data[i].co.z += .0028*exp(-((abs(x)-.029)/.018)**2-((h-1.687)/.006)**2)
        if material != 'Locks':
            continue
        # Leave brows and beard roots attached to the face.
        if z > .06 and h < 1.695 and abs(x)<.056:
            if name == 'Bram' and h < 1.569:
                sway.data[i].co.x += .006*ease((1.569-h)/.045)
            continue
        crown = ease((h-1.696)/.114)
        temple = ease((1.722-h)/.134)*ease((abs(x)-.045)/.03)
        tail = ease((1.69-h)/.19)*ease((y-.036)/.069)
        flutter = (.004*crown+.015*temple+.032*tail)
        sway.data[i].co.x += flutter*(.86+.12*sin(h*72+x*17))
        sway.data[i].co.y += .22*flutter
        sway.data[i].co.z += flutter*(1 if x>0 else -1)*.29
        swept.data[i].co.x -= .013*crown+.11*x*temple
        swept.data[i].co.y += .017*temple+.009*crown
        swept.data[i].co.z += .011*crown+.024*temple+.034*tail
