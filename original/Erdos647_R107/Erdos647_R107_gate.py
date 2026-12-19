# Independent finite gate, Python 3.9+. Run without -O.
from math import gcd, lcm, isqrt
from functools import lru_cache
@lru_cache(None)
def divisors(n):
    return {d for j in range(1,isqrt(n)+1) if n%j==0 for d in (j,n//j)}
s=1
rows=0
exceptions=set()
for p in (2,4,3,8,5,9,7,11,13):
    for r in range(gcd(s,p),p,gcd(s,p)):
        k=min(k for k in divisors(s) if k<=24 and k%p==r and 2*len(divisors(lcm(k,p)))>k+2)
        rows+=1
        d=lcm(k,p)
        for e in divisors(d):
            n=d*e+k
            if n>24 and n%s==0 and n%p==r:
                j=next(j for j in range(1,n) if len(divisors(n-j))>j+2)
                exceptions.add((n,j))
    s=lcm(s,p)
assert s==360360 and rows==39 and exceptions=={(36,1),(48,3)}
print(s,rows,sorted(exceptions))
