import numpy as np
from scipy.optimize import linprog

def go(n,m=2,ng=4000,vis=False,diag=0.0,tail=False):
    N=round(n*m)
    c=np.zeros(N+1)
    c[0]=.5+1/(6*n*n)
    c[1:n]=np.arange(1,n)/(n*n)
    c[n]=(3*n-1)/(6*n*n)
    c[0]-=diag/(2*n)
    c[1:]-=diag/n
    if tail:
        for k in range(n, min(N,3*n//2)):
            a=1.5-k/n
            c[k]+=a/(2*n)-1/(6*n*n)
            c[k+1]+=a/(2*n)-1/(3*n*n)
    M=np.cos(np.pi/ ng*np.outer(np.arange(ng+1),np.arange(N+1)))
    M[:,0]=0.5
    p=linprog(c,A_ub=-M,b_ub=np.zeros(ng+1),bounds=[(None,None)]*n+[(-1,-1)]+[(None,0)]*(N-n),method='highs')
    if not p.success:
        print(p.message)
        return
    a=p.x
    if vis:
        print('support',[(i,round(x,6)) for i,x in enumerate(a) if abs(x)>1e-6])
    print(n,m,p.fun,0.59432033111336*p.fun)
    return p.x

if __name__=='__main__':
    for n in [2,3,4,5,6,8,10,12,16,24,32]:
        for m in [2,3]:
            go(n,m,2000,vis=(m==2 and n in (4,8,12,24)))
