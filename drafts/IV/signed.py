"""Refine the marked-prime and switched triple terms for the original W."""
from twotag import *
V1=Q(57,224)
V2=Q(33,128)
def upper_tail():
    # bar F(s)=2/s throughout this interval. Includes the coefficient 1/2.
    return sum(integrate(lambda v,j,_:(1/(Q(1,2)-v)-1/(m-k*v))/v,l,r,step=Q(1,500))
               for l,r,m,k in [(Q(1,4),V1,Q(57,64),Q(5,2)),
                                (V1,V2,Q(19,16),Q(11,3))])
def ln(x):
    x=rat(x)
    check(x>0,'positive logarithm')
    k=0
    while x>=2:x/=2;k+=1
    while x<1:x*=2;k-=1
    return J(1+x)-1+k*(J(3)-1)
def logaff(q):
    # q is positive and affine, with exact left endpoint from the caller.
    u,x=q
    d=x.a[1] if len(x.a)>1 else 0
    check(len(x.a)<=2,'log of affine function')
    # x differs from u+d/S*t by <= |x[0]-u|+x.e.
    eps=abs(x.a[0]-u*S)+x.e
    lo=x.bounds()[0]
    check(lo>0,'log lower')
    dev=ceil(eps.numerator*S,eps.denominator*lo)
    ratio=Q(d,S)/u
    check(abs(ratio)<1,'split log')
    tail=abs(ratio)**(ORDER+1)/((ORDER+1)*(1-abs(ratio)))
    cf=[0]; pw=Q(1)
    for i in range(1,ORDER+1):
        pw*=-ratio
        cf.append((-pw*S)//i)
    return ln(u)+T(cf,dev+ORDER+ceil(tail.numerator*S,tail.denominator))
def switch_gain(down,aa=a,bb=b,verbose=False):
    # Pick the better one of the two large prime factors. x=winning exponent.
    # Integrate only a subdomain on which the gain is certified positive.
    # Enforce A>=.5689 by the slightly stronger cutoff .569.
    amin=Q(569,1000)
    tau=Q(57,160);m=Q(3,5);peak=Q(103,256)
    check((1-aa)/2>peak and bb<peak,'geometry')
    check((FF_const(amin)-c-down).bounds()[0]>0,'improvement domain')
    total=scalar(0)
    for low,high,u,v in [(max(bb,(amin-tau)/m),peak,tau,m),
                         (peak,min(1-amin,1-aa-bb),1,-1)]:
        if high<=low:continue
        # A=u+v*x; alternatives y with A(y)<=A(x) have
        # y <= (A-tau)/m or y >= 1-A.
        arc=Arc(u,v,2*u-1,2*v)
        B=(bb,Q(0)); Z=(1-aa,-Q(1))
        L=((u-tau)/m,v/m);R=(1-u,-v)
        edges={low,high}
        for p in (B,Z,L,R):
            for q in (B,Z,L,R):
                if p[1]!=q[1]:
                    z=(q[0]-p[0])/(p[1]-q[1])
                    if low<z<high:edges.add(z)
        edges.update(arc.edges(low,high))
        # Additional splits to keep every log accurate.
        t=low
        while t+Q(1,300)<high:
            t+=Q(1,300);edges.add(t)
        slope_sum=scalar(0)
        for l,r in zip(sorted(edges),sorted(edges)[1:]):
            mid=(l+r)/2
            def at(pair):return pair[0]+pair[1]*mid
            segs=((B,min(L,Z,key=at)),(max(R,B,key=at),Z))
            x=variable(l,r)
            def lf(y):
                yl=y[0]+y[1]*l
                yy=y[0]+y[1]*x
                return logaff((yl,yy))-logaff((1-l-yl,1-x-yy))
            fac=scalar(0)
            for y0,y1 in segs:
                if at(y0)<at(y1):fac+=lf(y1)-lf(y0)
            xx=arc(x)
            sav=(compose(1,arc,l,r)+compose(-1,arc,l,r))/xx-c-down
            res=(sav*fac/x/(1-x)).integral()*(r-l)
            slope_sum+=res
        total+=slope_sum
        if verbose:report('saving on '+('left' if v>0 else 'right'),slope_sum)
    return total
def FF_const(d):return G(d/(2*d-1))/(d/(2*d-1))
def improved(verbose=True):
    _,_,h,_,_,down,delta_d,delta_r=result(False)
    tail=upper_tail()
    triple=switch_gain(down,verbose=verbose)
    Da=2*g((1/a+1)/2)-c+delta_d
    R=R_old()-delta_r-tail
    Qm=h*vol(a,b)-triple
    if verbose:
        report('extra R saving',tail)
        report('triple saving',triple)
        report('D(a) improved',Da)
        report('R improved',R)
        report('ordinary lower',Da-R)
        report('triple upper',Qm)
        report('improved same-W margin',Da-R-Qm)
    return Da-R-Qm
if __name__=='__main__':improved()
