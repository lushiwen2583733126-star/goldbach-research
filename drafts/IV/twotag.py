"""Two marked prime factors. Proof and notation in the accompanying note."""
from rigorous import *
start=Q(3,50)
end=Q(1,7)
turn=Q(25,224)
cut=Q(57,64)
def gain(l,r,sign):
    """sign=1: decrease of marked upper (raises total lower).
    sign=-1: increase of marked lower (reduces total upper).
    Sieve out a second factor w only up to min(v,(25/96-4v/3)).
    The residual b is (1-v)/2.  All integrals below include dv/v.
    """
    check(start<=l<=r<=end,'chosen v interval')
    total=scalar(0)
    pts=sorted({l,r}|{p for p in (mu/2,turn) if l<p<r})
    for L,R in zip(pts,pts[1:]):
        # z=min(v,mu-v), w=min(v,25/96-4v/3)
        z0,z1=(0,1) if R<=mu/2 else (mu,-1)
        w0,w1=(0,1) if R<=turn else (Q(25,96),Q(-4,3))
        arcs=[Arc(1,-1,2*w0,2*w1),Arc(1+z0,z1-1,2*z0,2*z1)]
        def sec(k0,k1):
            return Arc(cut-Q(3,2)*k0,-Q(5,2)-Q(3,2)*k1,k0,k1)
        extension=R>mu/2
        if extension:arcs.extend((sec(z0,z1),sec(w0,w1)))
        def fn(v,jk,_):
            def fnc(i):return jk(i)+sign*jk(i,-1)
            main=fnc(0)*2/(1-v)
            new=(2*fnc(1)-c)/(1-v)
            if extension:new-=(fnc(2)-fnc(3))/(cut-Q(5,2)*v)
            return sign*(main-new)/v
        total+=integrate(fn,L,R,arcs,Q(1,500))
    return total
def edge():
    def f(v,jk,_):
        t=(1-v)/v
        s=(cut-Q(5,2)*v)/v
        return ((jk(0)-jk(0,-1))/s)**2*t/v**2/jk(1)
    return integrate(f,mu,a0,[Arc(cut,-Q(5,2),0,1),Arc(1,-1,0,1)],Q(1,2000))
def result(verbose=False):
    up=gain(start,end,1)
    down=gain(start,end,-1)
    target=gain(start,a,1)
    marked_gain=gain(a,end,1)/2
    hnew=HH-down
    dnew=D+up
    unew=U-down
    e=correction(0)+edge()
    if verbose:
        report('D increment',up)
        report('U and H decrease',down)
        report('D(a) increment',target)
        report('R decrease',marked_gain)
        report('extra square integral',edge())
        report('H double',hnew)
        report('D double',dnew)
        report('U double',unew)
        report('T bound double',(hnew**2+e)/C)
        report('T<=1.56 gives F',dnew-C*sqrtq('1.56'))
        for y in (Q('1.3155'),Q('1.318'),Q('1.3185'),Q('1.319')):
            pen=penalty(y)
            report('T failure y='+str(float(y)),(2*y*dnew+pen)/C-y*y)
        report('without L threshold',dnew/C-1)
        Da=2*g((1/a+1)/2)-c+target
        R=R_old()-marked_gain
        report('D(a) double',Da)
        report('R double',R)
        report('same W margin double',Da-R-hnew*vol(a,b))
    return dnew,unew,hnew,e,up,down,target,marked_gain
if __name__=='__main__':result(True)
