"""Run the fourth note's checks. Python 3.10+, standard library only."""
from rigorous import *
import twotag, signed, check_regions, tests
def main():
    print('=== 1   Taylor models, results from notes II and III ===')
    old()
    print('=== 2   Fourth note, two marks ===')
    d,u,h,e,up,down,target,marked=twotag.result(True)
    y=Q('1.3185')
    limit=(h**2+e)/C
    fail=(2*y*d+penalty(y))/C-y*y
    report('T cap',limit,'4.14652087614','4.14652087615')
    report('T failure lower',fail,'1.71858970061','1.71858970062')
    report('composite average threshold',d/C,'1.3107')
    print('=== 3   Fourth note, signed test ===')
    margin=signed.improved()
    report('margin certified',margin,'0.0702763303980','0.0702763303982')
    report('F for 0.07',(margin-Q('0.07'))/2,'0.000138')
    report('F for 0.046',(margin-Q('0.046'))/2,'0.012138')
    da=2*g((1/a+1)/2)-c+target
    ua=2*G((1/a+1)/2)-c-twotag.gain(twotag.start,a,-1)
    report('upper S(a)',ua,None,'4.891')
    report('Z threshold',da+margin,'4.94457855')
    report('F for 4.9445',(da+margin-Q('4.9445'))/2,'0.000039')
    def plain(sign):
        return integrate(lambda v,f,_:f(0,sign)/v/(1-v),a,b,[Arc(1,-1,a)],Q(1,200))/2
    w=plain(1);cw=-K(1/a)-plain(-1)
    report('Z unreflected',J(1/a)+cw,'4.88215115','4.88215116')
    report('E lower B',J(1/a)-w+cw,'2.11683')
    print('=== 4   Exponents and finite controls ===')
    check_regions.run()
    tests.shapes();tests.finite();tests.lift();tests.negative_controls()
    print('PASS: arithmetic and finite tests only. No claim of a proof of Goldbach.')
if __name__=='__main__':main()
