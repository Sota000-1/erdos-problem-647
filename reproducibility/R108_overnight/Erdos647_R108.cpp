// g++ -O3 -std=c++17 -fopenmp Erdos647_R107.cpp -lgmpxx -lgmp -o scan
// ./scan 1250 1260   endpoints in 10^19, left open right closed
#include <bits/stdc++.h>
#include <gmpxx.h>
#include <omp.h>
using namespace std;
using U=uint64_t;using Z=__uint128_t;
constexpr U M=360360,W=118864,D=M*W,F=29*31*37,S=W*F;
constexpr Z unit=Z(10000000000000000000ULL);
int tau(U n){int t=1;for(U p=2;p*p<=n;p++)if(n%p==0){int j=1;do{n/=p;j++;}while(n%p==0);t*=j;}return t*(n==1?1:2);}
struct Row{U r;vector<int> k;};
struct Filter{int p; U pass[1024];};
int main(int argc,char**argv){
 if(argc!=3)return 1;
 int a=atoi(argv[1]),b=atoi(argv[2]);if(!(a>=1&&a<b&&b<=10000))return 2;
 U lo=Z(a)*unit/M+1,hi=Z(b)*unit/M;
 vector<Row> rows; vector<int> primes;
 for(int p=29;p<=1021;++p)if(tau(p)==2)primes.push_back(p);
 vector<U> divs;for(U i=1;i*i<=D;i++)if(D%i==0){divs.push_back(i);if(i*i!=D)divs.push_back(D/i);}
 unordered_map<U,int> tc;for(U x:divs)tc[x]=tau(x);
 for(U r=0;r<W;r++){
  Row z{r,{}};bool ok=true;
  for(int k=1;k<=168;k++){
   U g=gcd(M*r+D-k,D);
   if(2*tc.at(g)>k+2){
    bool killed=false;for(U e:divs)if(g%e==0&&2*tc.at(e)>k+2&&Z(e)*e<unit-168){killed=true;break;}
    if(killed){ok=false;break;}
   }
   if(k<=120)for(U e:divs)if(e<=2070&&g%e==0&&4*tc.at(e)>k+2){z.k.push_back(k);break;}
  }
  if(ok)rows.push_back(z);
 }
 cerr<<"classes "<<rows.size()<<" t "<<lo<<".."<<hi<<endl;
 if(rows.size()!=2346)return 3;
 U total=0,after=0,unresolved=0,words=0;double start=omp_get_wtime();
 #pragma omp parallel for schedule(dynamic) reduction(+:total,after,unresolved,words)
 for(int ii=0;ii<int(rows.size());ii++){
  auto &row=rows[ii];vector<Filter> f(primes.size());
  for(int i=0;i<int(f.size());i++){
   int p=primes[i];auto &h=f[i];h.p=p;
   bool allowed[1024];fill_n(allowed,p,true);
   for(int k:row.k)allowed[k%p]=false;
   U step=M*(S%p)%p;
   for(int l=0;l<p;l++){
    U mask=0;int x=M*l%p;
    for(int j=0;j<(i<3||p>199?1:64);j++){
     mask|=U(allowed[x])<<j;x+=step;if(x>=p)x-=p;
    }
    h.pass[l]=mask;
   }
  }
  int h=3;while(f[h].p<=199)h++;
  int inc[64],pos[64];for(int i=3;i<h;i++)inc[i]=64*S%f[i].p;
  mpz_class n,m,q,rem,base=2,ex;
  for(U u=row.r;u<S;u+=W){
   if(!f[0].pass[u%29]||!f[1].pass[u%31]||!f[2].pass[u%37])continue;
   U first=lo+((u+S-lo%S)%S);if(first>hi)continue;
   for(int i=3;i<h;i++)pos[i]=first%f[i].p;
   for(U t=first;t<=hi;t+=64*S){
    words++;
    U mask=~U(0);
    for(int i=3;i<h;i++){
     int x=pos[i];mask&=f[i].pass[x];x+=inc[i];pos[i]=x-(x>=f[i].p?f[i].p:0);
    }
    while(mask){
     U v=t+S*__builtin_ctzll(mask);mask&=mask-1;if(v>hi)continue;
     total++;
     int i=h;for(;i<int(f.size());i++)if(!f[i].pass[v%f[i].p])break;
     if(i!=int(f.size()))continue;
     after++;n=v;n*=M;bool reject=false;
     for(int k:{2,1,3,4,5,6,8,9,10,12,18,20,24}){
      m=n-k;U l=k*k*k,g=gcd(l,mpz_fdiv_ui(m.get_mpz_t(),l));int z=tau(g);
      if(2*z>k+2){reject=true;break;}
      if(4*z<=k+2)continue;
      q=m/g;
      if(gcd(g,mpz_fdiv_ui(q.get_mpz_t(),g))!=1||mpz_perfect_square_p(q.get_mpz_t()))continue;
      ex=q-1;mpz_powm(rem.get_mpz_t(),base.get_mpz_t(),ex.get_mpz_t(),q.get_mpz_t());
      if(rem!=1){reject=true;break;}
     }
     if(!reject){
      unresolved++;
      #pragma omp critical
      cout<<"CHECK "<<n<<endl;
     }
    }
   }
  }
 }
 cout<<"interval "<<a<<" "<<b<<" words "<<words<<" survivors199 "<<total<<" survivors1021 "<<after<<" unresolved "<<unresolved<<" seconds "<<omp_get_wtime()-start<<endl;
 return unresolved?4:0;
}
