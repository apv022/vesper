"""Generate seamless OpenGL relief, roughness and pigment from periodic erosion fields."""
from pathlib import Path
import numpy as np
from scipy.ndimage import map_coordinates
from PIL import Image

out = Path('../../game/crimson_env')
rng = np.random.default_rng(921)
n = 1024
y, x = np.indices((n,n))/n

def field(rows, cols):
    return map_coordinates(rng.normal(size=(rows,cols)), (rows*y,cols*x), mode='grid-wrap')

def save(name, pixels):
    Image.fromarray(np.clip(pixels,0,255).astype('uint8')).save(out/(name+'.png'))

for name in ('tufa','cedar'):
    dust = field(930,930)
    clouds = field(7,7)
    grit = field(174,174)
    if name == 'tufa':
        seams = abs(field(28,12)+.24*field(96,64)+.08*grit)
        pits = np.maximum(0,grit+.38*dust-1.3)
        vein = np.exp(-seams*12)
        strata = field(73,16)
        erosion = np.maximum(0,.7*field(41,32)+.68*grit+.6*dust-.93)
        pits += erosion*.83
        h = 3*clouds + .55*strata + .23*grit + .105*dust - pits - .42*vein
        a = 211+15*clouds+5*strata+10*grit+10*dust-52*pits-30*vein
    else:
        ring = np.sin(2*np.pi*(x*57+.72*clouds+.08*field(16,28)))
        cut = np.maximum(0,field(11,300)-1)
        h = .42*ring - .8*cut + .15*field(50,510)+.08*dust
        a = 192+16*clouds+17*ring-63*cut+21*field(40,520)+10*dust
    normal = np.stack([(np.roll(h,-1,i)-np.roll(h,1,i))*s for i,s in [(1,-.5),(0,.5)]]+[np.ones_like(h)],axis=-1)
    save(name+'_n',127.5+127.5*normal/np.linalg.norm(normal,axis=-1,keepdims=True))
    save(name+'_r',207-.36*(a-205)+10*clouds)
    save(name,np.stack([a,a-3,a-6],axis=-1))
