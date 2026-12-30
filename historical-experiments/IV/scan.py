import numpy as np
from scipy.interpolate import CubicSpline
from scipy.integrate import quad as _quad
from scipy.optimize import linprog
from math import log,exp,sqrt
c=exp(-np.euler_gamma)
def table(sign):
    grid=[]
    for i in range(1,16):
        y=np.linspace(i,i+1,301)
        f=np.ones_like(y) if i==1 else grid[-1](i)+sign*grid[-1].antiderivative()(y-1)
        # previous derivative should be J(t-1)/(t-1)
        if i>1:
            val=grid[-1](i)
            der=CubicSpline(y,sign*grid[-1](y-1)/(y-1))
            f=val+der.antiderivative()(y)
        grid.append(CubicSpline(y,f))
    def out(t):
        if t>=16:return c*t if sign==1 else 0.
        if t<=2:return 1.
        if t<=3:return 1+sign*log(t-1)
        return float(grid[int(t)-1](t))
    return out
J=table(1);K=table(-1)
def G(t):return J(t)+K(t)
def g(t):return J(t)-K(t)
def ff(t):return g(t)/t
def FF(t):return G(t)/t
def I(f,l,r,breaks=[]):
    if r<=l:return 0.
    return _quad(f,l,r,epsabs=1e-10,points=[x for x in breaks if l<x<r])[0]
mu=25/128;astar=19/96
def D(z): return 2*g((1/z+1)/2)-c
def U(z): return 2*G((1/z+1)/2)-c
def d(x):
    if x<=mu:return (1+x)/2
    if x<=.25:return 57/64-1.5*x
    return .5
def b0(x):return d(x)-x
def HH(z):
    return U(mu)-I(lambda v:ff(b0(v)/v)/v**2,mu,z)
H=HH(astar)
def mark(x,z):return FF(b0(x)/z)/z
def vol(z,b):return I(lambda x:log((1-x-b)/b)/(x*(1-x)),z,1-2*b)
def base(z,w):
    r=I(lambda x: mark(x,z)/x,z,w,[mu,.25])
    return D(z)-.5*r-H*vol(z,w)
def migli(x,z,up):
    # upper -> subtract lower improved
    f=ff if up else FF
    def delta(y):
        e=max(d(x),d(x+y) if x+y<=.25 else .5)
        if x<=min(.25,(1-y)/4) and y<=mu:e=max(e,d(y))
        if e<=d(x):return 0.
        return (f((e-x-y)/y)-f((d(x)-x-y)/y))/y**2
    cap=min(z,b0(x)/3 if up else b0(x)/2)
    return (1 if up else -1)*I(delta,.012,cap,[mu-x,.25-x,(57/64-d(x))*2/3-x,1-4*x,2*d(x)-1])
def gain(z,w):
    # Improved total lower, H, and R
    s=I(lambda x:migli(x,x,True)/x,.03,z,[mu/2])
    h=I(lambda x:migli(x,x,False)/x,.03,astar,[mu/2,mu])
    r=I(lambda x:migli(x,z,True)/x,z,w,[mu/2,mu,.25])/2
    return s,h,r,s+r+h*vol(z,w)
if __name__=='__main__':
 print(c,J(7),H,base(.115,.357))
 for x in [.06,.075,.09,.1,.11,.115,.125,.14,.15,.17,.19,.196,.197,.21,.22,.24]:
    print(x,migli(x,x,True),migli(x,x,False),migli(x,.115,True))
 print(gain(.115,.357))
