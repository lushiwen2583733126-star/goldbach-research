import numpy as np
from math import *
from scipy.optimize import linprog
from scipy.sparse import lil_matrix
from scipy.integrate import quad
m=25/128; c=exp(-np.euler_gamma); H=3.442002
# functions
def l(u):
 return (1-u)/2 if u<=m else (.890625-2.5*u if u<.2229 else .5-u)
def cost(u,a):
 w= .562 if (1-u)/a>3 else (1+log(max(1,(1-u)/a-1)))/((1-u)/a)
 x=l(u)
 if u>.49: return H*w/a
 return min(H*w/a,2/x*(1+quad(lambda t: log(t-1)/t,2,max(2,x/a-1))[0]))
def goal(a):
 if a<=m: return 4*log((1/a-1)/2)-c
 return 4*log((1/m-1)/2)-c-quad(lambda v:2/v/l(v),m,a,points=[.2229])[0]
def solve(a=.20,h=.005):
 u0=np.arange(a,1-2*a-.1*h,h)+.5*h
 n=len(u0)
 triples=[]
 for i,x in enumerate(u0):
  for j in range(i,n):
   y=u0[j]
   z=1-x-y
   if z<y-.5*h: break
   k=min(n-1,round((z-a)/h-.5))
   triples.append((i,j,k,2*H*h*h/(x*y*z)*(0.5 if i==j else 1)*np.clip(.5+(z-y)/(2*h),0,1)))
 e=np.array([cost(x,a)/x*h for x in u0]+[t[-1] for t in triples])
 A=lil_matrix((len(triples),len(e)))
 for t,(i,j,k,ww) in enumerate(triples):
  for w in (i,j,k,n+t):A[t,w]-=1
 X=linprog(e,A.tocsr(),-np.ones(len(triples)),bounds=(0,1))
 print(f'{a:.3f}',round(goal(a),4),round(goal(a)-X.fun,4),round(goal(a)-sum(e[n:]),4),[(round(u0[i],3),round(f,3)) for i,f in enumerate(X.x[:n]) if f>0 and (i==0 or abs(X.x[i-1]-f)>1e-4)][:12])
if __name__=='__main__':
 for a in [.15,.16,.17,.18,.19,.195,.20,.21,.22,.23,.24,.25]: solve(a,.002)
