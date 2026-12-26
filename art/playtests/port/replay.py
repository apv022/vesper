"""Recreate Wreck Bay comparison snapshots in a fresh Linux scratch directory."""
from pathlib import Path
import os
import resource
import shutil
import subprocess as sp
import sys
import tempfile

HERE = Path(__file__).resolve().parent
BASE = '9c1b98c4933c9ab34af0231bf0f3e202d11682a1'
COAST = 'b2f9b98fb66b76145fb15816608d28d4d6aa181b'
PORT = '24adbbcdc0391e0f7cb4274cc0c93335e61c7a1e'
LARK = '029a4e5335b4de2e09a6cfc99f25ab653e0ddcda'
LOD = '53ede07de89c779623488a121aa8dc03d9dc4a2c'
CITY = ['game/headland','game/kingdom.gd','game/nature/land.gdshader']
WRECK = ['game/brine.gd','game/saltreach.gd','game/lighter']
HERO = ['game/lark','game/plate.gd']
LAYERS = {
    'base': [],
    'old': [(COAST,CITY),(LARK,HERO)],
    'new': [(PORT,CITY+WRECK),(LOD,HERO)],
}


def extract(root, ref, entries):
    with sp.Popen(['git','archive',ref,*entries], stdout=sp.PIPE) as archive:
        sp.run(['tar','-xf','-','-C',str(root)], stdin=archive.stdout, check=True)
    if archive.returncode:
        raise RuntimeError('Missing git snapshot '+ref)


def main():
    out = Path(tempfile.mkdtemp(prefix='vesper-wreck-'))
    print('Results',out,flush=True)
    exe = os.environ.get('GODOT','godot')
    env = dict(os.environ, LP_NUM_THREADS='2', XDG_CACHE_HOME=str(out/'cache'))
    for key, layers in LAYERS.items():
        root = out/key
        root.mkdir()
        for ref, entries in [(BASE,['game']),*layers]:
            extract(root,ref,entries)
        env['XDG_DATA_HOME'] = str(out/('vesper-test-import-'+key))
        with (out/(key+'-import.log')).open('w') as log:
            sp.run([exe,'--headless','--path',str(root/'game'),'--import'],
                   stdout=log,stderr=sp.STDOUT,check=True,env=env)
    # Run a fresh Python parent for each process to avoid carrying the
    # previous child's lifetime high-water mark into the next RSS reading.
    for label in ('base1','old1','new1','new2','old2','base2'):
        key = label[:-1]
        user = out/('vesper-test-'+label)
        user.mkdir()
        env['XDG_DATA_HOME'] = str(user)
        args = ['taskset','-c','0,1,2',exe,'--path',str(out/key/'game'),
                '--resolution','960x540','--fixed-fps','24','--audio-driver','Dummy',
                '--script',str(HERE/'port_profile.gd'),'--']
        if key!='base':
            args += ['--coast-pilot','--lark']
        with (out/(label+'.log')).open('w') as log:
            sp.run([sys.executable,__file__,'--child',*args], env=env,
                   stdout=log, stderr=sp.STDOUT, check=True)
        for scene in ['shore','port','portrait']:
            shutil.copyfile(user/(scene+'.png'),out/(label+'-'+scene+'.png'))
    sp.run([sys.executable,str(HERE/'collect.py'),'base1','old1','new1',
            'new2','old2','base2'],cwd=out,check=True)


if __name__=='__main__':
    if sys.argv[1:]==[]:
        main()
    elif sys.argv[1]=='--child':
        result=sp.run(sys.argv[2:])
        print('PEAK_RSS_KIB',resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss)
        sys.exit(result.returncode)
