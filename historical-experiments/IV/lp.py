from scan import *
from scipy.sparse import coo_matrix
from collections import Counter,defaultdict
import sys,time
N=100
a=0.115;b=.355
A=12;B=35
def cells():
 z=defaultdict(float)
 def rec(t,m0,n,v):
    if len(t)>0 and n>=A:
        z[tuple(sorted(t+(n,)))]+=v
    for u in range(m0,n-A+1):
        d=1+t.count(u)
        rec(t+(u,),u,n-u,v/(u*d))
 rec((),A,N,1)
 return z
def lv(v):
    if v<=mu:return .5+v*.5
    if v<=.25:return .890625-1.5*v
    return .5
def triple(t):
    dx=max(min(1-x/N,(57/32+3*x/N)/5) for x in t)
    if dx<=.5:return 3.432467
    return H-max(FF(dx/(2*dx-1))-c,.00759159)
def solve(roll=True,tuples=True,trace=False,origin=True,free=False):
 z=cells()
 lst=[(N,)]+list(z)
 mx=[(0,None)]+[(0,(triple(t) if len(t)==3 else 3.432467)*u) for t,u in z.items()]
 print('size',len(z),'mass',[(k,round(sum(v for t,v in z.items() if len(t)==k),5)) for k in range(2,9)])
 side=defaultdict(dict)
 obj=[1.]
 one=[1.]
 cuts=list(range(A,25,1)) if roll else [A]
 for i,t in enumerate(lst[1:],1):
    k=sum(x<=B for x in t)
    obj.append((-1)**len(t)*(1-.5*k))
    one.append(0.)
    for y in t:
        if y>43:continue
        oth=list(t);oth.remove(y)
        for x in cuts:
            if min(oth)<x:break
            d0=side[y,x]
            d0[i]=d0.get(i,0.)+1
    if tuples:
        for j,y in enumerate(t[:-1]):
         for s in range(j+1,len(t)):
            w=t[s]
            if w+y>42:break
            oth=[t[i0] for i0 in range(len(t)) if i0 not in (j,s)]
            for x in cuts[:3]:
                if min(oth)<x:break
                d0=side[y,w,x]
                d0[i]=d0.get(i,0.)+1
 row=[];col=[];val=[];rhs=[];labels=[]
 def add(d0,up,name):
    idx=len(rhs)
    for i,v in d0.items():
        row.append(idx);col.append(i);val.append(v)
    rhs.append(up);labels.append(name)
 def both(d0,l,r,name):
    add(d0,r,(name,'+'))
    if l>0:add({k:-v for k,v in d0.items()},-l,(name,'-'))
 d0={i:1 for i in range(len(lst))}
 both(d0,D(a)+.006336,U(a)-.0063,'tot')
 for key,d0 in side.items():
    if len(key)==2:
        y,x=key;v=y/N;q=(x-.5)/N;bb=lv(v)-v
        m=log((y+.5)/(y-.5))
        if y==25:bb=.25
    else:
        y,w,x=key;t=(y+w)/N;q=(x-.5)/N
        bb=max(lv(t),lv(y/N) if 2*w/N<=b0(y/N) else .5,lv(w/N) if 2*y/N<=b0(w/N) else .5)-t
        m=log((y+.5)/(y-.5))*log((w+.5)/(w-.5))/(1+(y==w))
    u=ff(bb/q)*m/q
    o=FF(bb/q)*m/q
    both(d0,u,o,key)
 mat=coo_matrix((val,(row,col)),shape=(len(rhs),len(lst))).tocsr()
 res=linprog(np.array(obj) if not free else np.array(one),A_ub=mat,b_ub=rhs,bounds=mx)
 print('ok',res.success,'cost',res.fun,'trivial',D(a)+.006336-.5*I(lambda v:mark(v,a)/v,a,b,[mu,.25])-sum(mx[i][1] for i,t in enumerate(lst) if len(t)==3 and t[1]>B))
 if not res.success:return
 x=res.x
 print('mass',[((k,j),round(sum(x[i] for i,t in enumerate(lst) if len(t)==k and sum(v<=B for v in t)==j),5)) for k in range(1,7) for j in range(k+1) if any(len(t)==k and sum(v<=B for v in t)==j for t in lst)])
 if trace:
    print('dual',[(l,round(-v,5)) for l,v in zip(labels,res.ineqlin.marginals) if v<-1e-6])
 return res
if __name__=='__main__':
 solve(False,False,True)
 solve(True,False,True)
 solve(True,True,True)
