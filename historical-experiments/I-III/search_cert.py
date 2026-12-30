import numpy as np
import os
from scipy.optimize import linprog
from scipy.fft import dct
from pathlib import Path
import math

def cost(n,N,tail=True):
    k=np.arange(N+1)
    c=np.zeros(N+1)
    c[0]=.5+1/(6*n*n)
    c[1:n]=np.arange(1,n)/(n*n)
    c[n]=(3*n-1)/(6*n*n)
    if tail:
        for k in range(n,min(N,3*n//2)):
            a=1.5-k/n
            c[k]+=a/(2*n)-1/(6*n*n)
            c[k+1]+=a/(2*n)-1/(3*n*n)
    return c

def attempt(n,m=3,samples=8000,digits=7,eps=2e-5,outer=True):
    N=int(n*m)
    c=cost(n,N,outer)
    start=np.linspace(0,1,samples+1)
    bounds=[(None,None)]*n+[(-1,-1)]+[(None,0)]*(N-n)
    for run in range(7):
        M=2*np.cos(np.pi*np.outer(start,np.arange(N+1)))
        M[:,0]=1
        p=linprog(c,A_ub=-M,b_ub=np.zeros(len(start)),bounds=bounds,method='highs',options={'dual_feasibility_tolerance':1e-8,'primal_feasibility_tolerance':1e-8})
        if not p.success:
            print(p.message)
            return
        f=p.x.copy()
        num=2**19
        s=dct(np.pad(f,(0,num-N)),type=1)
        ix=np.where((s[1:-1]<s[:-2])&(s[1:-1]<s[2:])&(s[1:-1]<-eps/8))[0]+1
        print('step',run, 'active minima',len(ix),'lowest',s.min(),flush=True)
        if s.min()>-eps/6: break
        start=np.unique(np.r_[start,ix/num])
    f[0]+=eps
    out=np.round(f*(10**digits)).astype('int64')
    B=cost(n,N,False)@out/(10**digits)
    B1=cost(n,N,True)@out/(10**digits)
    S=dct(np.pad(out.astype(float),(0,num-N)),type=1)
    print(n,m,N,B,B1,.594320919704*B,.594320919704*B1,S.min()/(10**digits),flush=True)
    fn=Path(__file__).with_name('coeff_'+str(n)+'_'+str(m)+'_'+str(outer)+'.txt')
    fn.write_text(' '.join(map(str,out)).rstrip(' 0')+'\n' if False else ' '.join(map(str,out[:np.nonzero(out)[0][-1]+1]))+'\n')

if __name__=='__main__':
    for n,m in [(24,3),(32,3),(40,4)]:
        attempt(n,m,samples=4200,eps=2e-5)
    attempt(32,3,samples=4200,eps=2e-5,outer=False)
