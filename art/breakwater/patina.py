"""Seamless relief from periodic noise, mineral veins and wind-worn planking."""
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates

rng = np.random.default_rng(794)
out = Path('../../game/breakwater')


def field(xn, yn):
    return map_coordinates(rng.normal(size=(yn, xn)), (y*yn, x*xn), mode='grid-wrap')


def save(suffix, array):
    Image.fromarray(np.clip(array, 0, 255).astype('uint8')).save(out/(name+suffix+'.png'))


for name, n in [('drift',1024), ('slate',1024), ('flax',512)]:
    y, x = np.indices((n,n))/n
    dust, cloud, grit = field(n,n), field(5,6), field(154,154)
    if name == 'drift':
        warp = cloud*.33+field(9,14)*.062
        grain = np.sin(2*np.pi*(y*71+warp))
        streak = field(17,455)
        split = np.maximum(field(6,203)+.23*streak-1.02,0)
        salt = np.maximum(.5*cloud+.6*field(33,87)+.33*dust-.45,0)
        h = .18*grain+.15*streak-.91*split+.08*dust
        a = 191+15*grain+14*streak-69*split+15*cloud+25*salt+9*dust
    elif name == 'slate':
        seams = np.abs(field(9,17)+.17*field(35,53)+.036*grit)
        vein = np.exp(-seams*17)
        pit = np.maximum(grit+.48*dust-1.02,0)
        h = 3*cloud+.36*grit+.14*dust-.51*pit-.8*vein
        a = 195+17*cloud+10*grit+10*dust-42*pit+28*vein
    else:
        weave = np.cos(2*np.pi*x*103)*np.sin(2*np.pi*y*107)
        h = .14*weave+.064*dust
        a = 205+16*cloud+16*weave+9*dust-19*np.maximum(grit-.91,0)
    normal = np.stack([(np.roll(h,-1,i)-np.roll(h,1,i))*s for i,s in [(1,-.5),(0,.5)]]+[np.ones_like(h)],axis=-1)
    save('_n',127.5+127.5*normal/np.linalg.norm(normal,axis=-1,keepdims=True))
    save('_r',179-.48*(a-205)+12*cloud)
    save('',np.stack([a,a-2,a-3],axis=-1))
