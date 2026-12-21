#!/usr/bin/env python3
"""Verification of submitted logs and fallback certificates, not a scanner replay."""
import ast, collections, hashlib, itertools, json, math, pathlib, re, zipfile
from decimal import Decimal
ROOT=pathlib.Path(__file__).resolve().parent
M=360360; UNIT=10**19
def require(v,msg):
    if not v: raise ValueError(msg)
def digest(b): return hashlib.sha256(b).hexdigest()
def load(p):
    z=zipfile.ZipFile(p)
    require(z.testzip() is None and len(z.namelist())==len(set(z.namelist())),f'ZIP integrity {p}')
    return z
def interval(z,root,a,raw=False):
    b=a+10
    stem=f'{root}/{a}_{b}'
    lines=z.read(stem+'.log').decode().splitlines()
    require(lines[0]==f'classes 2346 t {a*UNIT//M+1}..{b*UNIT//M}',f'boundary {a}')
    match=re.fullmatch(r'interval (\d+) (\d+) words (\d+) survivors199 (\d+) survivors1021 (\d+) unresolved (\d+) seconds ([\d.eE+-]+)',lines[-1])
    require(match is not None,f'summary {a}')
    aa,bb,w,c,d,u=map(int,match.groups()[:6]); secs=Decimal(match[7])
    require((a,b)==(aa,bb) and w>0 and 64*w>=c>=d>=u>=0 and secs.is_finite() and secs>0,f'counts {a}')
    ns=[]
    for l in lines[1:-1]:
        m=re.fullmatch(r'CHECK (\d+)',l)
        require(m is not None,f'CHECK line {a}')
        ns.append(int(m[1]))
    require(len(ns)==u==len(set(ns)),f'CHECK count {a}')
    data=json.loads(z.read(stem+'.json'))
    require((data['a'],data['b'])==(a,b),f'certificate interval {a}')
    proofs=data['proofs']
    require(sorted(p['n'] for p in proofs)==sorted(ns),f'certificate list {a}')
    for p in proofs:
        n,k,parts,lower=(p[x] for x in ('n','k','parts','tau_lower'))
        require(type(n)==type(k)==int and a*UNIT<n<=b*UNIT and n%M==0 and 1<=k<n,f'witness bounds {n}')
        require(all(type(x)==int and x>1 for x in parts) and math.prod(parts)==n-k,f'witness product {n}')
        require(all(math.gcd(x,y)==1 for x,y in itertools.combinations(parts,2)),f'witness coprimality {n}')
        require(lower==2**len(parts)>k+2,f'witness inequality {n}')
    if raw:
        t=z.read(stem+'.cuda.txt').decode()
        require(len(re.findall(r'^backend CUDA device 0 NVIDIA GeForce RTX 3060$',t,re.M))==1 and t.count('device modulo self-test PASS')==1,f'CUDA identity/test {a}')
        require([l for l in t.splitlines() if l.startswith(('classes ','CHECK ','interval '))]==lines,f'raw log mismatch {a}')
        progress=re.findall(r'^progress (\d+)/2346 survivors1021 (\d+)$',t,re.M)
        require([int(i) for i,_ in progress]==list(range(100,2301,100))+[2346],f'progress coverage {a}')
        seq=[int(c) for _,c in progress]
        require(seq==sorted(seq) and seq[-1]==d,f'progress final count {a}')
    return dict(a=a,b=b,words=w,survivors199=c,survivors1021=d,checks=u,seconds=secs,proofs=proofs,lines=lines)
def aggregate(rs):
    return {**{k:sum(r[k] for r in rs) for k in ('words','survivors199','survivors1021','checks','seconds')},'intervals':len(rs),'multiples_of_360360':sum(r['b']*UNIT//M-r['a']*UNIT//M for r in rs),'final_unresolved':0}
def compare_aggregate_log(z,path,rs):
    s=z.read(path).decode()
    blocks=list(re.finditer(r'^classes .*\n(?:CHECK \d+\n)*interval (\d+) \d+ .*?$',s,re.M))
    require([int(m[1]) for m in blocks]==[r['a'] for r in rs],path+' coverage')
    require(all(m[0].splitlines()==r['lines'] for m,r in zip(blocks,rs)),path+' summaries')
    ps=[ast.literal_eval(m[1]) for m in re.finditer(r'^EXCLUDED (\{.*\})$',s,re.M)]
    require(ps==[p for r in rs for p in r['proofs']],path+' printed proofs')
def main():
    cp=ROOT/'R108_source_logs.zip'; gp=ROOT/'R110_source_logs.zip'
    c=load(cp); g=load(gp);cr='R108_overnight/R108_logs';gr='R110_GPU/R108_logs'
    exp_c=list(range(1260,1310,10))+list(range(2000,10000,10));exp_g=list(range(1310,2000,10))
    for z,root,exp,raw in [(c,cr,exp_c,False),(g,gr,exp_g,True)]:
        for ext in (['log','json','cuda.txt'] if raw else ['log','json']):
            expected={f'{root}/{a}_{a+10}.{ext}' for a in exp}
            actual={n for n in z.namelist() if n.startswith(root+'/') and n.endswith('.'+ext)}
            require(actual==expected,f'file coverage {root} {ext}')
    rc=[interval(c,cr,a) for a in exp_c];rg=[interval(g,gr,a,True) for a in exp_g]
    compare_aggregate_log(c,'R108_overnight/overnight_1260_partial.log',rc[:5])
    compare_aggregate_log(c,'R108_overnight/overnight.log',rc[5:])
    require(c.read('R108_overnight/overnight.log').decode().rstrip().endswith('All requested intervals completed'),'CPU completion')
    rs=sorted(rc+rg,key=lambda r:r['a'])
    require([r['a'] for r in rs]==list(range(1260,10000,10)),'combined coverage')
    for left,right in zip(rs,rs[1:]):
        require(left['b']==right['a'] and left['b']*UNIT//M+1==right['a']*UNIT//M+1,'adjacency')
    ps=[p for r in rs for p in r['proofs']]
    require(len({p['n'] for p in ps})==len(ps),'duplicate candidates')
    pilot=interval(g,'R110_GPU/pilot_logs',1270,True)
    ref=rc[1]
    require([pilot[k] for k in ('words','survivors199','survivors1021','checks','proofs')]==[ref[k] for k in ('words','survivors199','survivors1021','checks','proofs')],'pilot/reference mismatch')
    require(c.read('R108_overnight/Erdos647_R108.cpp')==g.read('R110_GPU/Erdos647_R108.cpp'),'CPU source differs')
    result={'cpu':aggregate(rc),'gpu':aggregate(rg),'all':aggregate(rs),'pilot':{'cpu_seconds':ref['seconds'],'gpu_seconds':pilot['seconds'],'speedup':ref['seconds']/pilot['seconds']},'proof_k_counts':dict(collections.Counter(p['k'] for p in ps)), 'sha256':{'cpu_archive':digest(cp.read_bytes()),'gpu_archive':digest(gp.read_bytes()),'cpu_source':digest(c.read('R108_overnight/Erdos647_R108.cpp')),'gpu_source':digest(g.read('R110_GPU/scan_gpu.cu')),'gpu_runner':digest(g.read('R110_GPU/run_gpu.py'))}}
    print(json.dumps(result,indent=2,default=str))
    print('PASS: 874 log/certificate pairs; 69 raw CUDA logs; pilot; all fallback certificates; no gap or duplicate interval.')
if __name__=='__main__':main()
