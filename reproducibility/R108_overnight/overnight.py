import subprocess, pathlib, re, math, itertools, json, os, sys
from sympy import factorint
root=pathlib.Path('R108_logs'); root.mkdir(exist_ok=True)
start=int(sys.argv[1]) if len(sys.argv)>1 else 1260
end=int(sys.argv[2]) if len(sys.argv)>2 else 10000
assert 1260<=start<end<=10000 and (end-start)%10==0
for a in range(start,end,10):
 b=a+10; log=root/f'{a}_{b}.log'; cert=root/f'{a}_{b}.json'
 # Always rerun unless a completed certificate file exists; validate its contents below by rerunning if absent.
 p=subprocess.run(['./scan',str(a),str(b)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,env={**os.environ,'OMP_NUM_THREADS':'24'})
 log.write_text(p.stdout); print(p.stdout,flush=True)
 m=re.search(rf'^interval {a} {b} words \d+ survivors199 \d+ survivors1021 \d+ unresolved (\d+) seconds [\d.eE+-]+$',p.stdout,re.M)
 ns=[int(x) for x in re.findall(r'^CHECK (\d+)$',p.stdout,re.M)]
 if not m or p.returncode not in (0,4) or int(m[1])!=len(ns) or len(set(ns))!=len(ns) or (p.returncode==0)!= (not ns): raise RuntimeError('Invalid scan result')
 proofs=[]
 for n in ns:
  assert a*10**19<n<=b*10**19
  for k in range(1,1001):
   f=factorint(n-k,limit=10000); parts=[int(x)**int(y) for x,y in f.items()]
   if math.prod(parts)==n-k and all(x>1 for x in parts) and all(math.gcd(x,y)==1 for x,y in itertools.combinations(parts,2)) and 2**len(parts)>k+2:
    proofs.append({'n':n,'k':k,'parts':parts,'tau_lower':2**len(parts)}); print('EXCLUDED',proofs[-1],flush=True); break
  else: raise RuntimeError(f'UNRESOLVED {n}; no shutdown')
 tmp=cert.with_suffix('.tmp'); tmp.write_text(json.dumps({'a':a,'b':b,'proofs':proofs},indent=2)); tmp.replace(cert)
print('All requested intervals completed',flush=True)
if start==1260 and end==10000 and '--shutdown' in sys.argv:
 subprocess.run(['shutdown.exe','/s','/t','60'],check=True)
