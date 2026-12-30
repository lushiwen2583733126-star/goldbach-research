import numpy as np
from scipy.integrate import cumulative_trapezoid as ci,quad
from scipy.optimize import brentq
from math import log,exp
n=50000
c=exp(-np.euler_gamma)
t=np.linspace(1,12,n*11+1)
J=np.ones(len(t)); K=J.copy()
for h in range(1,11):
 a=slice((h-1)*n,h*n+1);b=slice(h*n,(h+1)*n+1)
 for X,sg in [(J,1),(K,-1)]:X[b]=X[h*n]+sg*ci(X[a]/t[a],dx=1/n,initial=0)
C=J[6*n]-1
W=lambda x:np.interp(x,t,J)/x
G=lambda x:np.interp(x,t,J+K)
g=lambda x:np.interp(x,t,J-K)
# vectorized
mu=25/128
m0=1/mu-1
D,U=2*g(4)-c,2*G(4)-c
print('D,U,CT',D,U,(D/C)**2,'star',2*G(1+m0/2)-c)
def h(u):
 d=1-u
 r=d/np.maximum(1e-5,2*d-1)
 v=np.minimum(d/3,mu)
 return np.where(d>=(1+mu)/2,2*G(1+m0/2)-c,G(d/v)/d+np.where(r>11,0,G(r)/r-c))
for u in [.2,.4,.403,.409,.415,.42,.43,.44,.45,.46,.47,.48,.49,.5]:
 print(u,h(u))
t0=np.linspace(1,6,n*5+1);u=1/(1+t0)
w=W(t0)
l=np.where(u<=mu,2*g(t0/2)/t0/w,0)
C1=np.where(u<=mu,2*G(t0/2)/t0/w,h(u))
I=lambda b: np.trapezoid(b*w,dx=1/n)
qstar=brentq(lambda x:I(np.minimum(x,C1))-D,1,1.5)
print('qstar',qstar,I(np.minimum(qstar,C1)**2)/C)
cost=lambda f:I((C1*(C1-f))*(C1+l>=f)+(l*(l-f))*(C1+l<f))
print('Tmin at upper',h(.3), I(l),I(l*l), h(.3)*U, cost(h(.3)),(h(.3)*U+cost(h(.3)))/C)
for z in [1,1.2,1.3,1.31,1.35]:
 q1=np.maximum(0,z-C1)
 print('T floor',z,(2*z*D-z*z*C+I(q1*q1))/C)
print('cap mass',I(C1*(C1+l>=h(.3))))
