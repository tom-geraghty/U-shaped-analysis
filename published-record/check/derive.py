import csv, itertools, pathlib
import numpy as np
from scipy.stats import norm,t
P=pathlib.Path(__file__).parent
rows=list(csv.DictReader(open(P/'transcribed_slopes.csv')))
def groups():
 for k,g in itertools.groupby(rows, key=lambda r:(r['study'],r['outcome'],r['ca'])):
  yield k,list(g)
def params(y,s):
 a=np.mean(y); b=(y[2]-y[0])/2
 C=s[1]**2; B=(s[2]**2-s[0]**2)/2; A=(s[0]**2+s[2]**2)/2-C
 return a,b,A,B,C
def intervals(y,s,q):
 a,b,A,B,C=params(y,s)
 poly=[b*b-q*q*A,2*a*b-q*q*B,a*a-q*q*C]
 roots=[float(r.real) for r in np.roots(poly) if abs(r.imag)<1e-8]
 if b: roots.append(-a/b)
 cuts=[-np.inf]+sorted(set(roots))+[np.inf]; ans=[]
 for l,h in zip(cuts,cuts[1:]):
  m=(l+h)/2 if np.isfinite(l+h) else (h-1 if np.isneginf(l) and np.isfinite(h) else l+1 if np.isfinite(l) else 0)
  v=A*m*m+B*m+C
  if v>0 and abs(a+b*m)>q*np.sqrt(v):
   sg='+' if a+b*m>0 else '-'
   if ans and ans[-1][0]==sg and ans[-1][2]==l: ans[-1]=(sg,ans[-1][1],h)
   else: ans.append((sg,l,h))
 return ans
def fmt(i,mu=0,sd=1):
 return '; '.join(f'{sg}: {mu+sd*l:.4f} to {mu+sd*h:.4f}' for sg,l,h in i) or 'none'
def alt(y,s,q):
 # local linear interpolation of SE only between the printed points, no extrapolation
 a,b,*_=params(y,s); ans=[]
 for j,(lo,hi) in enumerate([(-1,0),(0,1)]):
  d=s[j+1]-s[j]; c=s[j]-d*lo
  cuts=[lo,hi]
  for sign in [-1,1]:
   if b-sign*q*d:
    r=(sign*q*c-a)/(b-sign*q*d)
    if lo<r<hi:cuts.append(r)
  cuts.sort()
  for l,h in zip(cuts,cuts[1:]):
   m=(l+h)/2; z=(a+b*m)/(c+d*m)
   if abs(z)>q: ans.append(('+' if z>0 else '-',l,h))
 return ans
for k,g in groups():
 y=np.array([float(r['B']) for r in g]); s=np.array([float(r['SE']) for r in g]); a,b,A,B,C=params(y,s)
 df=int(g[0]['df'].strip() or 300); mu=float(g[0]['mean'] or 0); sd=float(g[0]['sd'] or 1)
 print(k,'B midpoint gap',y[0]+y[2]-2*y[1], 'var matrix min eig',np.linalg.eigvalsh([[C,B/2],[B/2,A]])[0]); print('slope',a,b,'var',A,B,C)
 for p in [.05,.10]:
  q=norm.ppf(1-p/2); i=intervals(y,s,q); ti=intervals(y,s,t.ppf(1-p/2,df)); corners=[]
  for signs in itertools.product([-1,1],repeat=3):
   ss=s+np.array(signs)*.0005; _,_,aa,bb,cc=params(y,ss)
   if np.linalg.eigvalsh([[cc,bb/2],[bb/2,aa]])[0]>=0: corners.append(intervals(y,ss,q))
  print(p,'normal',fmt(i),'score',fmt(i,mu,sd),'t df',df,fmt(ti,mu,sd),'t conservative df=3',fmt(intervals(y,s,t.ppf(1-p/2,3)),mu,sd))
  if all([len(z)==len(i) and [v[0] for v in z]==[v[0] for v in i] for z in corners]):
   print(' SE corners endpoint ranges:', [[(round(min(mu+sd*z[j][h] for z in corners),4),round(max(mu+sd*z[j][h] for z in corners),4)) for h in [1,2]] for j in range(len(i))])
  else: print('SE corner topology varies', [fmt(z,mu,sd) for z in corners])
  if k[0] in ('3','5'): print(' alternative cluster-count proxy df',30 if k[0]=='3' else 228,fmt(intervals(y,s,t.ppf(1-p/2,30 if k[0]=='3' else 228)),mu,sd))
  print(' piecewise SE [-1,1]',fmt(alt(y,s,q),mu,sd))
