#!/usr/bin/env python3
"""Run full R108-compatible CUDA intervals; independently validate fallback witnesses."""
import argparse, itertools, json, math, os, pathlib, re, subprocess, time
from sympy import factorint

ROOT = pathlib.Path(__file__).resolve().parent
M, UNIT = 360360, 10**19
PAT = re.compile(r'^interval (\d+) (\d+) words (\d+) survivors199 (\d+) survivors1021 (\d+) unresolved (\d+) seconds ([\d.eE+-]+)$', re.M)
def parse(text,a,b,require_gpu=False):
    def fail(msg): raise RuntimeError(msg)
    if require_gpu and (not re.search(r'^backend CUDA device \d+ .+',text,re.M) or 'device modulo self-test PASS' not in text):
        fail("CUDA backend/self-test missing")
    h=re.findall(r'^classes (\d+) t (\d+)\.\.(\d+)$',text,re.M)
    if h!=[tuple(map(str,(2346,a*UNIT//M+1,b*UNIT//M)))]: fail("Boundary/class mismatch")
    matches=PAT.findall(text)
    if len(matches)!=1: fail("Missing or duplicate summary")
    aa,bb,w,c,d,u=map(int,matches[0][:6])
    if (aa,bb)!=(a,b) or not 64*w>=c>=d>=u>=0: fail("Invalid counts")
    ns=sorted(int(x) for x in re.findall(r'^CHECK (\d+)$',text,re.M))
    if len(ns)!=u or len(set(ns))!=u or any(not(a*UNIT<n<=b*UNIT and n%M==0) for n in ns): fail("Invalid CHECK candidate list")
    return (w,c,d,u,ns)
def proofs_for(ns):
    proofs=[]
    for n in ns:
        for k in range(1,1001):
            fs=factorint(n-k,limit=10000)
            parts=[int(x)**int(y) for x,y in fs.items()]
            if math.prod(parts)==n-k and all(x>1 for x in parts) and all(math.gcd(x,y)==1 for x,y in itertools.combinations(parts,2)) and 2**len(parts)>k+2:
                p=dict(n=n,k=k,parts=parts,tau_lower=2**len(parts))
                proofs.append(p); print("EXCLUDED",p,flush=True); break
        else: raise RuntimeError(f"UNRESOLVED {n}; no certificate saved")
    return proofs
def scan(a,b,device,folder,reference=None):
    folder.mkdir(exist_ok=True,parents=True)
    log=folder/f'{a}_{b}.log'; cert=folder/f'{a}_{b}.json'
    raw=folder/f'{a}_{b}.cuda.txt'
    if log.exists() or cert.exists() or raw.exists() or log.with_suffix('.partial').exists(): raise RuntimeError(f"Existing output {a}_{b}; choose another output folder (no overwrite)")
    tmp=log.with_suffix('.partial')
    print(f"=== CUDA {a}..{b} ===",flush=True)
    with tmp.open('w') as f:
        p=subprocess.Popen([str(ROOT/'scan_gpu'),str(a),str(b),'--device',str(device)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
        for line in p.stdout:
            f.write(line); f.flush(); print(line,end='',flush=True)
        rc=p.wait()
    text=tmp.read_text()
    counts=parse(text,a,b,True)
    if rc!=(4 if counts[3] else 0): raise RuntimeError(f"Unexpected scanner exit {rc}")
    if reference is not None and counts!=reference: raise RuntimeError(f"CPU reference mismatch: {counts} != {reference}")
    proofs=proofs_for(counts[-1])
    jtmp=cert.with_suffix('.json.tmp')
    jtmp.write_text(json.dumps(dict(a=a,b=b,proofs=proofs),indent=2)+'\n')
    # Canonical R108-format log for existing validators; retain raw CUDA output.
    canonical='\n'.join(line for line in text.splitlines() if line.startswith(('classes ','CHECK ','interval ')))+'\n'
    if parse(canonical,a,b)!=counts: raise RuntimeError("Canonical log mismatch")
    ltmp=log.with_suffix('.log.tmp')
    ltmp.write_text(canonical)
    tmp.replace(raw); ltmp.replace(log); jtmp.replace(cert)
    print(f"COMPLETE {a}..{b}, final unresolved 0",flush=True)
    return counts
def main():
    p=argparse.ArgumentParser()
    p.add_argument('a',type=int,nargs='?'); p.add_argument('b',type=int,nargs='?')
    p.add_argument('--test',action='store_true'); p.add_argument('--device',type=int,default=int(os.environ.get('CUDA_DEVICE','0')))
    p.add_argument('--output',type=pathlib.Path); p.add_argument('--threads',type=int,default=24)
    x=p.parse_args()
    if x.device<0 or x.threads<1: p.error("Invalid device/threads")
    os.environ['OMP_NUM_THREADS']=str(x.threads)
    if x.test:
        ref=parse((ROOT/'1270_1280.log').read_text(),1270,1280)
        scan(1270,1280,x.device,x.output or ROOT/'pilot_logs',ref)
        print("PASS: CUDA vs R108 CPU reference counts, CHECK list, and fallback proofs")
    else:
        if x.a is None or x.b is None or not(1260<=x.a<x.b<=10000) or (x.b-x.a)%10: p.error("Require 1260 <= A < B <= 10000, step 10")
        for a in range(x.a,x.b,10):
            scan(a,a+10,x.device,x.output or ROOT/'R108_logs')
        print("All requested intervals completed",flush=True)
if __name__=='__main__': main()
