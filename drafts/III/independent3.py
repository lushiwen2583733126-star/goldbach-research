"""Optional second method using mpmath. Cross-check only, not a proof of enclosures."""
import mpmath as mp
mp.mp.dps=42
q=mp.mpf
l=mp.log
c=mp.exp(-mp.euler)
x=q(23)/200
y=q(357)/1000
m=q(25)/128
a=q(19)/96
def integr(f,u,v):
 return 0 if u>=v else mp.quad(f,[u,v])
def ker(t):
 return l(t-1)/t
def G(s):
 assert 1<=s<=5
 return 2+2*integr(ker,2,s-1)
def g(s):
 assert 2<=s<=6
 return 2*l(s-1)+2*integr(lambda t:ker(t)*l((s-1)/(t+1)),2,s-2)
def signed_mark(lo,hi,u,d):
 # b(v)=u-dv. Integrate 1/(v b(v)) before the linear sieve correction.
 def core(top):
  if top<=lo:return 0
  return l(top*(u-d*lo)/(lo*(u-d*top)))/u
 j=(u-d*hi)/x-1
 k=(u-d*lo)/x-1
 assert k<=4
 return core(hi)*(1+integr(ker,2,j))+integr(lambda t:ker(t)*core((u-x*(t+1))/d),max(2,j),k)
da=2*g((1/x+1)/2)-c
r=signed_mark(x,m,q('.5'),q('.5'))+signed_mark(m,q('.25'),q(57)/64,q('2.5'))+signed_mark(q('.25'),y,q('.5'),q(1))
v=integr(lambda t:l((1-t-y)/y)/(t*(1-t)),x,1-2*y)
# dy/dv for s=(57/64)/v-5/2. dq/(q b) becomes -ds/((57/64)*s).
dh=integr(lambda s:2*l(s-1)/s,2,q('2.06'))*64/57
h=2*G((1/m+1)/2)-c-dh
for key,val,low,high in [('D(a)',da,'4.867959','4.867969'),('R',r,'3.928304','3.928597'),('V',v,'.259366','.259405'),('H*',h,'3.440052','3.440065'),('margin',da-r-v*h,'.046996','.047428')]:
 print(key,mp.nstr(val,20))
 if not q(low)<val<q(high):raise ArithmeticError(key)
