import sys, pathlib, hashlib, itertools
import numpy as np,pandas as pd
from scipy import stats
import statsmodels.formula.api as smf
from numpy.linalg import lstsq
ROOT=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else pathlib.Path(__file__).parent
maps={1:{'NameOrg':'g','TotalYTOrg':'t','PsychoSafety':'x','PerformanceIndvidual':'y'},2:{'Department':'g','NurTenureDep':'t','PsychoSafety':'x','WorkPerformance':'y','NurseService':'service'},3:{'Unit':'g','Org':'org','NumofYearsTotal':'t','PsychoSafety':'x','Accountability':'a','Unit_Performance':'y'},4:{'Org':'g','Unit':'unit','NumofYearsTotal':'t','PsychoSafety':'x','Accountability':'a','Unit_Performance':'y'},5:{'Branch':'g','Year':'year','Branch_Seniority':'t','PsychoSafety':'x','CoreV_2':'a','SQ_3':'service','Productivity_P':'productivity'}}
def load(i,updated=False):
 return pd.read_stata(ROOT/f'DatafileStudy{i}_{"updated" if updated else "paper"}.dta',convert_categoricals=False).rename(columns=maps[i]).astype(float)
def ols(d,formula,cl='g'):
 m=smf.ols(formula,d).fit(); groups=d.loc[m.model.data.row_labels,cl]; r=m.get_robustcov_results(cov_type='cluster',groups=groups,use_correction=True,df_correction=True,use_t=True); return m,r

def contrast(m,r,terms):
 l=np.zeros(len(m.params));
 for k,v in terms.items():l[m.params.index.get_loc(k)]=v
 b=float(l@m.params); se=float(np.sqrt(l@r.cov_params()@l)); df=getattr(r,'df_resid_inference',r.df_resid); p=2*stats.t.sf(abs(b/se),df); q=stats.t.ppf(.975,df); return b,se,p,b-q*se,b+q*se

def icc(d,v):
 z=d[[v,'g']].dropna(); a=z.groupby('g')[v]; n=a.size(); N=len(z); J=len(n); grand=z[v].mean(); B=sum(n*(a.mean()-grand)**2)/(J-1); W=sum(a.apply(lambda x: ((x-x.mean())**2).sum()))/(N-J); k=(N-(n*n).sum()/N)/(J-1); return (B-W)/(B+(k-1)*W),(B-W)/B,k

def grid(d,v,k):
 x=d[v].dropna().values; tol=1e-6; den=np.zeros(len(x),int)
 for q in range(1,401):den[(den==0)&(np.abs(x*q-np.rint(x*q))<tol)]=q
 exact=np.mean(abs(x*k-np.rint(x*k))<tol); prorate=np.mean(np.isin(den,np.arange(1,k+1))); return len(x),exact,prorate,np.mean(den==0),pd.Series(den).value_counts().head(6).to_dict()

print('CHECKSUMS');
for f in sorted(ROOT.glob('Data*.dta')):print(f.name,hashlib.md5(f.read_bytes()).hexdigest())
print('ICCS');
for i in [1,2,3]:
 d=load(i)
 for v in ['x','y']+(['service'] if i==2 else ['a'] if i==3 else []): print(i,v,*icc(d,v))
print('S3 descriptives',load(3)[['t','x','a','y']].describe(),load(3)[['t','x','a','y']].corr(),sep='\n')
print('S3 unit labels across orgs',load(3).groupby('g').org.nunique().value_counts().to_dict())
for v in ['a','x','y']:
 d=load(3); counts=d.groupby('g')[v].nunique(); print('S3 within unit',v, 'constant units',sum(counts==1),'of',len(counts),'distinct distribution',counts.value_counts().to_dict())
print('SCORE GRIDS n, exact, prorated, no denominator, counts (0=none)')
for i,v,k in [(1,'x',7),(1,'y',4),(2,'x',7),(3,'x',7),(3,'a',8),(3,'y',3)]:print(i,v,k,grid(load(i),v,k))
print('MODERATION: b,se,p,lo,hi');
for i,y,fe in [(3,'y','t+C(g)'),(4,'y','t+C(g)'),(5,'service','t+C(g)'),(5,'productivity','t+C(g)'),(5,'service','C(g)+C(year)'),(5,'productivity','C(g)+C(year)')]:
 d=load(i); d['x2']=d.x**2; m,r=ols(d,f'{y}~(x+x2)*a+{fe}'); x=d.x.mean()+d.x.std(); a=d.a.mean()-d.a.std(); ah=d.a.mean()+d.a.std(); print(i,y,fe,'interaction',contrast(m,r,{'x2:a':1}), 'low slope',contrast(m,r,{'x':1,'x2':2*x,'x:a':a,'x2:a':2*x*a}),'high slope',contrast(m,r,{'x':1,'x2':2*x,'x:a':ah,'x2:a':2*x*ah}),'slope difference',contrast(m,r,{'x:a':ah-a,'x2:a':2*x*(ah-a)}));
 if i==4:
  print('S4 omit one organisation at a time')
  for g in sorted(d.g.unique()):
   mm,rr=ols(d[d.g!=g],f'{y}~(x+x2)*a+{fe}');print(g,contrast(mm,rr,{'x2:a':1}))
print('TWO LINES FIXED REPO BREAKPOINTS (not independent breakpoint selection)');
for i,y,xc,fe in [(1,'y',2.95,'t+C(g)'),(2,'y',3.3333333333333335,'t+C(g)'),(3,'y',3.1437495709243,'t+C(g)'),(4,'y',5.80053059098308,'t+C(g)'),(5,'service',3.68176429623773,'t+C(g)'),(5,'service',3.06666664880438,'C(g)+C(year)')]:
 d=load(i).dropna(subset=[y]);
 for j in [1,2]:
  d['low']=np.where(d.x<=xc if j==1 else d.x<xc,d.x-xc,0);d['high']=np.where(d.x>xc if j==1 else d.x>=xc,d.x-xc,0);d['jump']=(d.x>xc if j==1 else d.x>=xc).astype(int);m,r=ols(d,f'{y}~low+high+jump+{fe}');print(i,y,xc,j,contrast(m,r,{'low' if j==1 else 'high':1}))
print('STUDY 5 TIME CHECKS');d=load(5); bal=d[d.g.isin(d.groupby('g').size().loc[lambda x:x==4].index)];print('annual all',d.groupby('year')[['x','a','service','productivity']].mean(),sep='\n');print('annual balanced',bal.groupby('year')[['x','a','service','productivity']].mean(),sep='\n')
for label,z in [('all',d),('balanced',bal)]+[(f'omit {int(yr)}',d[d.year!=yr]) for yr in sorted(d.year.unique())]:
 for y in ['service','productivity']:
  for f in ['t+C(g)','C(g)+C(year)']:
   m,r=ols(z,f'{y}~x+{f}');print(label,y,f,len(z),contrast(m,r,{'x':1}))
print('YEAR SPECIFIC CROSS SECTION');
for yr,z in d.groupby('year'):
 for y in ['service','productivity']:
  m=smf.ols(f'{y}~x+t',z).fit(cov_type='HC3',use_t=True); print(yr,y,m.params.x,m.bse.x,m.pvalues.x)
print('FIRST DIFFERENCE IN CONSECUTIVE YEARS');
for v in ['x','service','productivity','year']:d['D'+v]=d.sort_values(['g','year']).groupby('g')[v].diff()
z=d[d.Dyear==1].copy()
for y in ['service','productivity']:
 for f in ['', '+C(year)']:
  m,r=ols(z,f'D{y}~Dx{f}');print(y,f,len(z),contrast(m,r,{'Dx':1}))
print('CORNER COUNTS')
for i in [3,4,5]:
 d=load(i); hi=d.x>=d.x.mean()+d.x.std();lo=d.a<=d.a.mean()-d.a.std();print(i,int((hi&lo).sum()),int(((d.x>=d.x.quantile(2/3))&(d.a<=d.a.quantile(1/3))).sum()))
