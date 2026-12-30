import lp as p
from lp import *
def calc(N,A,T=0,base=0):
    p.N=N;p.A=A;p.a=(A-.5)/N
    z=p.cells()
    a=p.a
    odds={t:n for t,n in z.items() if len(t)%2==1}
    top=int(N*.43)
    xx=np.zeros(len(odds)+top+1)
    def lev(x):
        if base==0:return .5
        return max(.5,min((1+x)/2,57/64-1.5*x,57/32-5*x))
    for i in range(A,top+1):
        v=i/N
        xx[i]=I(lambda x:FF((lev(x)-x)/a)/(x*a),v-.5/N,v+.5/N,[mu,57/224,41/160])
    m=[];n=[];c=[];rhs=[]
    for k,(t,u) in enumerate(odds.items()):
        xx[top+1+k]=2*(triple(t) if len(t)==3 and base else (3.43247 if base else 4))*u
        rhs.append(-1)
        for i in t+(top+1+k,):
            if i<=top or i==top+1+k:
                c.append(-1);m.append(k);n.append(i)
    mat=coo_matrix((c,(m,n)),shape=(len(rhs),len(xx))).tocsr()
    res=linprog(xx,A_ub=mat,b_ub=rhs)
    y=res.x
    print(N,A,a,round((D(a) if base else 2*g(.5/a))-res.fun,6),[(i,round(float(x),3)) for i,x in enumerate(y[:top+1]) if x>.001])
if __name__=='__main__':
 for n,a in [(100,11),(100,12),(100,13),(100,14),(100,15),(100,16),(100,17)]:
    calc(n,a,base=1)
 for a in (10,12,14):
    calc(100,a)
