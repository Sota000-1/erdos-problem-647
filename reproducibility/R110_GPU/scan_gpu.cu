// CUDA C++ port of the R107 sieve. Exact integer arithmetic only.
// CPU_TEST builds the same per-word algorithm on a CPU for testing.
#include <algorithm>
#include <array>
#include <chrono>
#include <charconv>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <limits>
#include <numeric>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>
#include <gmpxx.h>
#ifndef CPU_TEST
#include <cuda_runtime.h>
#define HD __host__ __device__
#else
#define HD
#endif
using U=unsigned long long; using Z=__uint128_t;
static_assert(sizeof(U)==8 && sizeof(unsigned long)==8,"Linux x86_64 LP64 is required");
constexpr U M=360360,W=118864,D=M*W,F=29*31*37,S=W*F;
constexpr U UNIT=10000000000000000000ULL, BLOCK=64*S;
constexpr unsigned STRIDE=1024, THREADS=256;
struct Row { U r; std::vector<int> k; };
using std::gcd;
int tau(U n) {
    if(!n) throw std::runtime_error("tau(0)");
    int t=1;
    for(U p=2;p<=n/p;++p) if(n%p==0) {
        int j=1; do {n/=p;++j;} while(n%p==0); t*=j;
    }
    return t*(n==1?1:2);
}
template<class T> T parse(const char* p) {
    T x{};std::string s=p;
    auto a=std::from_chars(s.data(),s.data()+s.size(),x);
    if(a.ec!=std::errc()||a.ptr!=s.data()+s.size())throw std::runtime_error("Invalid integer: "+s);
    return x;
}
std::vector<Row> rows() {
    std::vector<U> divs;
    for(U i=1;i<=D/i;++i)if(D%i==0){divs.push_back(i);if(i!=D/i)divs.push_back(D/i);}
    std::unordered_map<U,int> tc;
    for(U x:divs)tc[x]=tau(x);
    // Identical divisor predicates to the archived R107.
    std::unordered_map<U,int> kill,mark;
    for(U g:divs) {
        int a=0,b=0;
        for(U e:divs)if(g%e==0) {
            if(Z(e)*e<UNIT-168)a=std::max(a,2*tc.at(e)-2);
            if(e<=2070)b=std::max(b,4*tc.at(e)-2);
        }
        kill[g]=a;mark[g]=b;
    }
    std::vector<Row> rs;
    for(U r=0;r<W;++r){
        Row z{r,{}};bool ok=true;
        for(int k=1;k<=168;++k) {
            U g=gcd(M*r+D-k,D);
            if(k<kill.at(g)){ok=false;break;}
            if(k<=120&&k<mark.at(g))z.k.push_back(k);
        }
        if(ok)rs.push_back(std::move(z));
    }
    if(rs.size()!=2346)throw std::runtime_error("Unexpected class count");
    return rs;
}
struct Prime { unsigned p; U recip; };
// floor(2^64/p) reciprocal. q is at most one below exact quotient.
HD unsigned modp(U x, Prime a) {
#ifdef __CUDA_ARCH__
    U q=__umul64hi(x,a.recip);
#else
    U q=U((Z(x)*a.recip)>>64);
#endif
    U r=x-q*a.p;
    return (unsigned)(r>=a.p?r-a.p:r);
}
HD unsigned bitindex(U mask) {
#ifdef __CUDA_ARCH__
    return unsigned(__ffsll((long long)mask)-1);
#else
    return unsigned(__builtin_ctzll(mask));
#endif
}
HD unsigned bitcount(U mask) {
#ifdef __CUDA_ARCH__
    return unsigned(__popcll(mask));
#else
    return unsigned(__builtin_popcountll(mask));
#endif
}
HD U stage199(U t,U hi,const Prime* ps,const U* table,unsigned h) {
    U mask=~0ULL;
    for(unsigned i=3;i<h;++i) {
        mask &= table[i*STRIDE+modp(t,ps[i])];
        if(!mask)return 0;
    }
    U limit=(hi-t)/S+1;
    if(limit<64)mask&=(1ULL<<limit)-1;
    return mask;
}
HD bool stage1021(U v,const Prime* ps,const U* table,unsigned h,unsigned np) {
    for(unsigned i=h;i<np;++i)
        if(!table[i*STRIDE+modp(v,ps[i])])return false;
    return true;
}
#ifndef CPU_TEST
void cuda_check(cudaError_t e,const char* call) {
    if(e!=cudaSuccess)throw std::runtime_error(std::string(call)+": "+cudaGetErrorString(e));
}
#define CUDA(x) cuda_check((x),#x)
template<class T> struct Dev {
    T* ptr=nullptr;
    explicit Dev(size_t n){CUDA(cudaMalloc(reinterpret_cast<void**>(&ptr),n*sizeof(T)));}
    ~Dev(){if(ptr)cudaFree(ptr);}
    Dev(const Dev&)=delete;Dev& operator=(const Dev&)=delete;
};
__global__ void check_mods(const Prime* ps,unsigned np,unsigned* bad) {
    unsigned j=blockIdx.x*blockDim.x+threadIdx.x;
    if(j>=np)return;
    Prime p=ps[j]; U x=0x920eb5e6c0a7f121ULL+j;
    for(unsigned i=0;i<100;++i){
        x=x*6364136223846793005ULL+1;
        if(modp(x,p)!=x%p.p||modp(~0ULL,p)!=(~0ULL)%p.p)atomicAdd(bad,1u);
    }
}
__global__ void search_words(const U* starts,U hi,unsigned off,unsigned nstarts,
                             const Prime* ps,const U* table,unsigned h,unsigned np,
                             unsigned* stats,U* result,unsigned cap) {
    unsigned j=blockIdx.y;
    if(j>=nstarts)return;
    U t=starts[off+j]+(U(blockIdx.x)*blockDim.x+threadIdx.x)*BLOCK;
    if(t>hi)return;
    U mask=stage199(t,hi,ps,table,h);
    if(!mask)return;
    atomicAdd(stats,bitcount(mask));
    while(mask) {
        U v=t+S*bitindex(mask);
        mask&=mask-1;
        if(stage1021(v,ps,table,h,np)){
            unsigned slot=atomicAdd(stats+1,1u);
            if(slot<cap)result[slot]=v;
        }
    }
}
#endif
bool reject(U t) {
    mpz_class n,m,q,rem,base=2,ex;
    n=static_cast<unsigned long>(t);n*=static_cast<unsigned long>(M);
    for(int k:{2,1,3,4,5,6,8,9,10,12,18,20,24}){
        m=n-k;U l=k*k*k,g=gcd(l,U(mpz_fdiv_ui(m.get_mpz_t(),l)));int z=tau(g);
        if(2*z>k+2 && m>static_cast<unsigned long>(g*g))return true;
        if(4*z<=k+2)continue;
        q=m/static_cast<unsigned long>(g);
        if(q<=2||gcd(g,U(mpz_fdiv_ui(q.get_mpz_t(),g)))!=1||mpz_perfect_square_p(q.get_mpz_t()))continue;
        ex=q-1;mpz_powm(rem.get_mpz_t(),base.get_mpz_t(),ex.get_mpz_t(),q.get_mpz_t());
        if(rem!=1)return true;
    }
    #pragma omp critical(r107_check_output)
    std::cout<<"CHECK "<<n<<std::endl;
    return false;
}
void save_row(const std::filesystem::path& folder,U r,const std::vector<U>& v) {
    if(folder.empty())return;
    std::ofstream f(folder/(std::to_string(r)+".bin"),std::ios::binary);
    for(U t:v) {
        unsigned char b[8];for(int j=0;j<8;++j)b[j]=static_cast<unsigned char>(t>>(j*8));
        f.write(reinterpret_cast<char*>(b),8);
    }
    if(!f)throw std::runtime_error("Candidate file write failed");
}
int main(int argc,char** argv) try {
    if(argc<3)throw std::runtime_error("Usage: scan_gpu A B [--sample] [--t-range LO HI] [--records NEW_DIR] [--device ID]");
    int a=parse<int>(argv[1]),b=parse<int>(argv[2]);
    if(a<1||a>=b||b>10000)throw std::runtime_error("Require 1 <= A < B <= 10000 (units 10^19)");
    U lo=U(Z(a)*UNIT/M+1),hi=U(Z(b)*UNIT/M);
    int device=0;std::filesystem::path folder;
    for(int i=3;i<argc;++i){
        std::string arg=argv[i];
        if(arg=="--sample")hi=std::min(hi,lo+49999999999ULL);
        else if(arg=="--t-range"&&i+2<argc){
            U l=parse<U>(argv[++i]),u=parse<U>(argv[++i]);
            if(l<lo||u>hi||l>u)throw std::runtime_error("t range outside interval");
            lo=l;hi=u;
        }else if(arg=="--records"&&i+1<argc)folder=argv[++i];
        else if(arg=="--device"&&i+1<argc)device=parse<int>(argv[++i]);
        else throw std::runtime_error("Unknown/incomplete option: "+arg);
    }
    if(!folder.empty()&&!std::filesystem::create_directory(folder))
        throw std::runtime_error("Records directory must be new (parent must exist)");
    auto rs=rows();std::vector<Prime> ps;
    for(unsigned p=29;p<=1021;++p)if(tau(p)==2)
        ps.push_back({p,U((Z(1)<<64)/p)});
    unsigned h=3;while(h<ps.size()&&ps[h].p<=199)++h;
    if(ps.size()!=163||h!=37||ps[0].p!=29||ps[1].p!=31||ps[2].p!=37)
        throw std::runtime_error("Unexpected prime table");
    // Check exact division at boundary and pseudo-random values.
    U x=0x920eb5e6c0a7f121ULL;
    for(auto p:ps)for(unsigned j=0;j<100;++j){
        x=x*6364136223846793005ULL+1;
        if(modp(x,p)!=x%p.p||modp(~0ULL,p)!=(~0ULL)%p.p)
            throw std::runtime_error("Reciprocal arithmetic check failed");
    }
#ifndef CPU_TEST
    CUDA(cudaSetDevice(device));
    cudaDeviceProp prop{};CUDA(cudaGetDeviceProperties(&prop,device));
    std::cout<<"backend CUDA device "<<device<<" "<<prop.name<<std::endl;
    Dev<Prime> dps(ps.size());CUDA(cudaMemcpy(dps.ptr,ps.data(),ps.size()*sizeof(Prime),cudaMemcpyHostToDevice));
    Dev<U> dtable(ps.size()*STRIDE),dstarts(F);
    Dev<unsigned> dstats(2);
    CUDA(cudaMemset(dstats.ptr,0,2*sizeof(unsigned)));
    check_mods<<<1,THREADS>>>(dps.ptr,unsigned(ps.size()),dstats.ptr);
    CUDA(cudaGetLastError());CUDA(cudaDeviceSynchronize());
    unsigned bad_mod=0;CUDA(cudaMemcpy(&bad_mod,dstats.ptr,sizeof(bad_mod),cudaMemcpyDeviceToHost));
    if(bad_mod)throw std::runtime_error("Device reciprocal arithmetic failed");
    std::cout<<"device modulo self-test PASS"<<std::endl;
    constexpr unsigned CAP=1048576;
    Dev<U> dout(CAP);
#else
    std::cout<<"backend CPU_TEST (no GPU execution)"<<std::endl;
#endif
    std::cout<<"classes "<<rs.size()<<" t "<<lo<<".."<<hi<<std::endl;
    U total=0,after=0,unresolved=0,words=0;
    auto start=std::chrono::steady_clock::now();
    for(size_t ri=0;ri<rs.size();++ri){
        auto& row=rs[ri];std::vector<U> table(ps.size()*STRIDE,0);
        for(size_t i=0;i<ps.size();++i){
            unsigned p=ps[i].p;std::vector<unsigned char> allowed(p,1);
            for(int k:row.k)allowed[k%p]=0;
            U step=M*(S%p)%p;
            for(unsigned l=0;l<p;++l){
                U mask=0,x0=M*l%p;
                for(unsigned j=0;j<(i<3||p>199?1u:64u);++j){
                    mask|=U(allowed[x0])<<j;
                    x0+=step;if(x0>=p)x0-=p;
                }
                table[i*STRIDE+l]=mask;
            }
        }
        std::vector<U> starts,results;U maxwords=0;
        for(U u=row.r;u<S;u+=W){
            if(!table[u%29]||!table[STRIDE+u%31]||!table[2*STRIDE+u%37])continue;
            U first=lo+(u+S-lo%S)%S;
            if(first>hi)continue;
            starts.push_back(first);
            U w=(hi-first)/BLOCK+1;
            words+=w;maxwords=std::max(maxwords,w);
        }
        if(!starts.empty()){
#ifndef CPU_TEST
            CUDA(cudaMemcpy(dtable.ptr,table.data(),table.size()*sizeof(U),cudaMemcpyHostToDevice));
            CUDA(cudaMemcpy(dstarts.ptr,starts.data(),starts.size()*sizeof(U),cudaMemcpyHostToDevice));
            unsigned gx=unsigned((maxwords+THREADS-1)/THREADS);
            if(gx>unsigned(prop.maxGridSize[0]))throw std::runtime_error("GPU grid too large");
            // Limit the work per launch. Stats[0] and stats[1] cannot overflow
            // because each word contributes at most 64 candidates.
            U padded=U(gx)*THREADS;
            if(padded*64>=std::numeric_limits<unsigned>::max())throw std::runtime_error("Interval too wide for GPU launch; split it");
            unsigned batch=unsigned(std::max<U>(1,4194304ULL/padded));
            batch=std::min(batch,unsigned(prop.maxGridSize[1]));
            for(unsigned off=0;off<starts.size();off+=batch){
                unsigned take=std::min<unsigned>(batch,unsigned(starts.size())-off);
                if(U(take)*padded*64>=std::numeric_limits<unsigned>::max())throw std::runtime_error("Counter bound exceeded");
                CUDA(cudaMemset(dstats.ptr,0,2*sizeof(unsigned)));
                search_words<<<dim3(gx,take),THREADS>>>(dstarts.ptr,hi,off,take,dps.ptr,dtable.ptr,h,unsigned(ps.size()),dstats.ptr,dout.ptr,CAP);
                CUDA(cudaGetLastError());CUDA(cudaDeviceSynchronize());
                unsigned stats[2];CUDA(cudaMemcpy(stats,dstats.ptr,sizeof(stats),cudaMemcpyDeviceToHost));
                if(stats[0]>U(take)*padded*64||stats[1]>stats[0]||stats[1]>CAP)
                    throw std::runtime_error("GPU count/capacity error; no result certified. Split the interval.");
                total+=stats[0];
                size_t old=results.size();results.resize(old+stats[1]);
                if(stats[1])CUDA(cudaMemcpy(results.data()+old,dout.ptr,stats[1]*sizeof(U),cudaMemcpyDeviceToHost));
            }
#else
            for(U first:starts)for(U t=first;t<=hi;t+=BLOCK){
                U mask=stage199(t,hi,ps.data(),table.data(),h);
                total+=bitcount(mask);
                while(mask){
                    U v=t+S*bitindex(mask);mask&=mask-1;
                    if(stage1021(v,ps.data(),table.data(),h,unsigned(ps.size())))results.push_back(v);
                }
            }
#endif
        }
        std::sort(results.begin(),results.end());
        if(std::adjacent_find(results.begin(),results.end())!=results.end())
            throw std::runtime_error("Duplicate result");
        // Every GPU-returned candidate is independently checked on the host.
        U bad=0,row_unresolved=0;
        #pragma omp parallel for if(results.size() >= 256) schedule(static) reduction(+:bad,row_unresolved)
        for(std::int64_t j=0;j<static_cast<std::int64_t>(results.size());++j){
            U t=results[j];bool valid=t>=lo&&t<=hi&&t%W==row.r;
            if(valid)for(unsigned i=0;i<ps.size();++i){
                // Native CPU remainder deliberately differs from device reciprocal.
                if(!(table[i*STRIDE+(t%ps[i].p)]&1ULL)){valid=false;break;}
            }
            if(!valid){++bad;continue;}
            if(!reject(t))++row_unresolved;
        }
        if(bad)throw std::runtime_error("Returned candidate failed CPU sieve check");
        unresolved+=row_unresolved;
        after+=results.size();save_row(folder,row.r,results);
        if((ri+1)%100==0||ri+1==rs.size())
            std::cerr<<"progress "<<ri+1<<"/"<<rs.size()<<" survivors1021 "<<after<<std::endl;
    }
    std::cout<<"interval "<<a<<" "<<b<<" words "<<words<<" survivors199 "<<total
             <<" survivors1021 "<<after<<" unresolved "<<unresolved<<" seconds "
             <<std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count()<<std::endl;
    return unresolved?4:0;
} catch(const std::exception& e) {
    std::cerr<<"ERROR: "<<e.what()<<std::endl;return 2;
}
