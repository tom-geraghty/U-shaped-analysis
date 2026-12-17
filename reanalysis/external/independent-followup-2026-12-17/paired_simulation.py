from pathlib import Path
exec(Path(__file__).with_name('audit.py').read_text().split("print('CHECKSUMS');")[0])
from scipy.spatial.distance import cdist
from scipy.linalg import solve
from statsmodels.nonparametric.smoothers_lowess import lowess
# Exploratory fixed-design test: actual corrected Study 1 x and tenure; synthetic continuous Gaussian outcome.
# Fixed published-matched kernel width and penalty, no penalty search. No synthetic row data saved.
d=load(1,True);X=d[['x','t']].to_numpy();m=smf.ols('y~x+t',d).fit();mu=m.fittedvalues.to_numpy();sd=np.sqrt(m.mse_resid);n=len(d);N=1000
rng=np.random.default_rng(20261217);Y=mu[:,None]+sd*rng.standard_normal((n,N));xs=(X-X.mean(0))/X.std(0,ddof=1);K=np.exp(-cdist(xs,xs,'sqeuclidean')/2);A=solve(K+7.84460930919194*np.eye(n),Y-Y.mean(0),assume_a='pos');E=-((xs[:,0,None]-xs[None,:,0])*K)@A/X[:,0].std(ddof=1)
# Stata endpoint formula: last rank's truncated window. Ties at maximum evaluated by final rank, same convention as smoothing.py.
ix=np.argsort(X[:,0],kind='stable');xx=X[ix,0];k=int(np.floor((n*.8-.5)/2));dx=xx[-k-1:]-xx[-1];w=(1-(abs(dx)/(1.0001*max(abs(dx))))**3)**3;s0=w.sum();s1=w@dx;s2=w@(dx*dx);a=w*(s2-s1*dx)/(s0*s2-s1*s1);stata=a@E[ix[-k-1:]]
r=np.array([lowess(E[:,j],X[:,0],frac=.8,it=0,delta=.01*np.ptp(X[:,0]))[-1,1] for j in range(N)])
raw=E[X[:,0]==X[:,0].max()].mean(0)
print('n',n,'simulations',N,'seed',20261217,'OLS DGP',m.params.to_dict(),'residual sd',sd,'fixed sigma 2 lambda 7.84460930919194; continuous outcomes; no clipping; no LOO re-selection')
for lab,z in [('R-style LOWESS',r),('Stata manual LOWESS',stata),('raw max-score mean',raw)]:print(lab,'negative',int(sum(z<0)),float(np.mean(z<0)),'mean slope',float(z.mean()))
print('paired endpoint signs: both negative',sum((r<0)&(stata<0)),'Stata only',sum((r>=0)&(stata<0)),'R only',sum((r<0)&(stata>=0)),'neither',sum((r>=0)&(stata>=0)))
