"""Read-only comparison of GINGR launcher logs; Python 3.10+, no dependencies."""
import argparse, json, re, statistics
from pathlib import Path

def summarize(path):
    sessions=[]; current=None
    for line in Path(path).open(encoding='utf-8',errors='replace'):
        if 'Spawning Play:' in line or 'Spawning Game:' in line or 'Spawning Gameplay:' in line or 'Phase arguments: ["run"' in line:
            current=None
        if 'hitch: frame interval exceeded threshold' in line:
            if current is None:
                current=[]; sessions.append(current)
            values={k:float(v) for k,v in re.findall(r'\b(\w+)=([0-9]+(?:\.[0-9]+)?)',line)}
            if 'dt_ms' in values: current.append(values)
        if 'Operation terminal:' in line: current=None
    def report(rows):
        result={'sampled_hitches':len(rows),'suppressed_reported':sum(int(r.get('suppressed_hitches',0)) for r in rows)}
        for key in ('dt_ms','thin_wait_ms','prep_ms','gpu_wait_ms','pso_wait_ms','frame_wait_ms','draws'):
            a=[r[key] for r in rows if key in r]
            if a: result[key]={'median':round(statistics.median(a),2),'max':max(a)}
        return result
    return {'file':Path(path).name,'sessions':[report(r) for r in sessions if r], 'warning':'Hitch-only samples, not all frames. Timing categories may overlap; rate-limited samples are not directly comparable to exhaustive counts.'}

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__); p.add_argument('logs',nargs='+'); args=p.parse_args(); print(json.dumps([summarize(x) for x in args.logs],indent=2))
