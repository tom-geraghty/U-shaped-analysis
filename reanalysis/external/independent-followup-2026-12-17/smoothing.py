from pathlib import Path
exec(Path(__file__).with_name('audit.py').read_text().split("print('CHECKSUMS');")[0])
from scipy.spatial.distance import cdist
from scipy.linalg import solve
from statsmodels.nonparametric.smoothers_lowess import lowess

def stata_manual_lowess(x,y,bwidth=.8):
 # Stata manual rank-centred neighbourhood truncated at endpoints, tricube weights.
 # Stable sort; ties within x may differ by order in Stata.
 ix=np.argsort(x,kind='stable');x=x[ix];y=y[ix];n=len(x);k=int(np.floor((n*bwidth-.5)/2));z=[]
 for i in range(n):
  lo=max(0,i-k);hi=min(n,i+k+1);dx=x[lo:hi]-x[i];yy=y[lo:hi];delta=1.0001*max(abs(dx));w=(1-(abs(dx)/delta)**3)**3 if delta else np.ones(len(dx));s0=w.sum();s1=w@dx;s2=w@(dx*dx);t0=w@yy;t1=w@(dx*yy);det=s0*s2-s1*s1;z.append((s2*t0-s1*t1)/det if det>1e-15 else t0/s0)
 return np.c_[x,z]

for i,y,sg,la,up in [(1,'y',2,7.84460930919194,False),(1,'y',2,7.84460930919194,True),(2,'y',2,13.2347189791249,False),(2,'service',2.00727206098156,189.795222359581,False),(3,'y',2.98630097344711,28.1098241801801,False),(4,'y',5.00808313121669,.398107170553497,False),(5,'service',2.03022612923144,13.740444022134,False),(5,'productivity',2.01505639088907,1.62501495464661,False)]:
 d=load(i,up).dropna(subset=['x','t',y]); X=d[['x','t']].to_numpy();
 if i in [3,4]:X=np.c_[X,pd.get_dummies(d['org' if i==3 else 'g'],drop_first=True).to_numpy()]
 ys=d[y].to_numpy(); xs=(X-X.mean(0))/X.std(0,ddof=1); yc=(ys-ys.mean())/ys.std(ddof=1);K=np.exp(-cdist(xs,xs,'sqeuclidean')/sg);c=solve(K+la*np.eye(len(K)),yc,assume_a='pos');eff=(-2/sg)*((xs[:,0,None]-xs[None,:,0])*K)@c*ys.std(ddof=1)/X[:,0].std(ddof=1)
 a=lowess(eff,X[:,0],frac=.8,it=0,delta=.01*np.ptp(X[:,0])); b=stata_manual_lowess(X[:,0],eff); print(i,y,up,'R-style endpoint',a[-1,1],'Stata manual endpoint',b[-1,1], 'max-x Stata mean',b[b[:,0]==b[-1,0],1].mean(), 'Stata peak',b[:,1].max())
