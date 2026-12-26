import json,sys,statistics as stats
from pathlib import Path
rows=[]
for name in sys.argv[1:]:
 source=Path(name+'.log')
 log=(source if source.exists() else source.with_suffix(".txt")).read_text()
 assert 'ERROR:' not in log and 'DEVICE ' in log
 samples=[json.loads(s[7:]) for s in log.splitlines() if s.startswith('SAMPLE ')]
 assert len(samples)==3
 peak=int(log.split('PEAK_RSS_KIB ')[-1].strip())/1024
 for s in samples:
  f=s['frame_ms']
  rows.append(dict(run=name,view=s['view'],med=round(stats.median(f),1),p95=round(sorted(f)[18],1),prims=int(s['primitives']),calls=int(s['calls']),peak=round(peak,1),static=round(s['static_bytes']/1048576,1),camera=s['camera']))
print('run view median_ms p95_ms prims calls peak_rss_MiB engine_static_MiB camera')
for row in rows:print(*row.values())
