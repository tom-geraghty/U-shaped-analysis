# Independent extra checks. Import definitions only; audit.py executes its own report at top level.
from pathlib import Path
exec(Path(__file__).with_name('audit.py').read_text().split("print('CHECKSUMS');")[0])
from scipy.spatial.distance import cdist
from scipy.linalg import solve
from statsmodels.nonparametric.smoothers_lowess import lowess

def wild(m,cl,terms,B=9999,seed=20261217):
 X=m.model.exog;y=m.model.endog;n,k=X.shape;g,idx=np.unique(cl,return_inverse=True);G=len(g)
 L=np.zeros(k)
 for a,b in terms.items(): L[m.params.index.get_loc(a)]=b
 P=np.linalg.pinv(X); inv=P@P.T; v=inv@L; beta=P@y; bh=beta-v*(L@beta)/(L@v); y0=X@bh; e=y-y0
 adj=G/(G-1)*(n-1)/(n-k); T=L@P; group_matrix=(idx[:,None]==np.arange(G)).astype(float); S=group_matrix.T*T
 def ts(Y):
  bs=P@Y; E=Y-X@bs; se=np.sqrt(adj*np.sum((S@E)**2,axis=0)); return (L@bs)/se
 t0=float(ts(y[:,None])[0]);rng=np.random.default_rng(seed)
 if G==4: W=np.array(list(itertools.product([-np.sqrt(1.5),-1,-np.sqrt(.5),np.sqrt(.5),1,np.sqrt(1.5)],repeat=G))).T
 else: W=rng.choice([-1,1],(G,B))
 tb=ts(y0[:,None]+e[:,None]*W[idx]); return t0,len(tb),np.mean(abs(tb)>=abs(t0)-1e-10)
print('WILD CLUSTER BOOTSTRAP: independent restriction, S4 exact enumeration of all 1296 Webb weights; S3 Monte Carlo')
for i in [3,4]:
 d=load(i);d['x2']=d.x**2;m,r=ols(d,'y~(x+x2)*a+t+C(g)'); x=d.x.mean()+d.x.std(); a=d.a.mean()-d.a.std(); delta=2*d.a.std()
 for name,terms in [('quadratic interaction',{'x2:a':1}),('low slope',{'x':1,'x2':2*x,'x:a':a,'x2:a':2*x*a}),('slope difference',{'x:a':delta,'x2:a':2*x*delta})]: print(i,name,wild(m,d.g,terms))
print('TWO-LINES BOOTSTRAP at repository breakpoint, not new breakpoint search')
for i,xc in [(1,2.95),(3,3.1437495709243),(4,5.80053059098308)]:
 d=load(i)
 for j in [1,2]:
  d['low']=np.where(d.x<=xc if j==1 else d.x<xc,d.x-xc,0); d['high']=np.where(d.x>xc if j==1 else d.x>=xc,d.x-xc,0); d['jump']=(d.x>xc if j==1 else d.x>=xc).astype(int);m,r=ols(d,'y~low+high+jump+t+C(g)');print(i,j,wild(m,d.g,{'low' if j==1 else 'high':1}))
print('S3: aggregate accountability within units as paper says; compare quadratic moderation')
d=load(3);d['amean']=d.groupby('g').a.transform('mean');d['acw']=d.a-d.amean;d['x2']=d.x**2
for spec in ['y~x+x2+x:amean+x2:amean+t+C(g)','y~x+x2+x:amean+x2:amean+acw+x:acw+x2:acw+t+C(g)']:
 m,r=ols(d,spec);print(spec, 'between moderator',contrast(m,r,{'x2:amean':1}));
 if 'x2:acw' in m.params:print('within moderator',contrast(m,r,{'x2:acw':1}))
print('KRLS fixed matched width/penalty, independent Gaussian solve; LOWESS is Python version (delta=1% range), not exact R')
for i,y,sg,la,up in [(1,'y',2,7.84460930919194,False),(1,'y',2,7.84460930919194,True),(2,'y',2,13.2347189791249,False),(2,'service',2.00727206098156,189.795222359581,False),(3,'y',2.98630097344711,28.1098241801801,False),(4,'y',5.00808313121669,.398107170553497,False),(5,'service',2.03022612923144,13.740444022134,False),(5,'productivity',2.01505639088907,1.62501495464661,False)]:
 d=load(i,up).dropna(subset=['x','t',y]); X=d[['x','t']].to_numpy();
 if i in [3,4]:X=np.c_[X,pd.get_dummies(d['org' if i==3 else 'g'],drop_first=True).to_numpy()]
 ys=d[y].to_numpy(); xs=(X-X.mean(0))/X.std(0,ddof=1); yc=(ys-ys.mean())/ys.std(ddof=1);K=np.exp(-cdist(xs,xs,'sqeuclidean')/sg);c=solve(K+la*np.eye(len(K)),yc,assume_a='pos');eff=(-2/sg)*((xs[:,0,None]-xs[None,:,0])*K)@c*ys.std(ddof=1)/X[:,0].std(ddof=1); at=X[:,0]==X[:,0].max();print(i,y,up,'average',eff.mean(),'max x avg',eff[at].mean(),'lowess endpoint',lowess(eff,X[:,0],frac=.8,it=0,delta=.01*np.ptp(X[:,0]))[-1,1]);
print('STUDY 1 LOWESS sensitivity at published-matched KRLS settings')
d=load(1);X=d[['x','t']].to_numpy();ys=d.y.to_numpy();xs=(X-X.mean(0))/X.std(0,ddof=1);K=np.exp(-cdist(xs,xs,'sqeuclidean')/2);c=solve(K+7.84460930919194*np.eye(len(K)),(ys-ys.mean())/ys.std(ddof=1),assume_a='pos');eff=-((xs[:,0,None]-xs[None,:,0])*K)@c*ys.std(ddof=1)/X[:,0].std(ddof=1)
for span in [.15,.2,.3,.4,.5,.6,.7,.8,1]:
 for it in [0,3]:
  zz=lowess(eff,X[:,0],frac=span,it=it,delta=.01*np.ptp(X[:,0]));print(span,it,zz[-1,1],zz[np.argmax(zz[:,1]),0],zz[:,1].max())
