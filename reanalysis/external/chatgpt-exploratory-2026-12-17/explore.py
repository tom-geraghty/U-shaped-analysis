import zipfile,io,pandas as pd,numpy as np,statsmodels.formula.api as smf
from scipy.stats import t
z=zipfile.ZipFile('/mnt/data/p3r2q-osfstorage-archive.zip')
def load(s,ver='paper'):
 return pd.read_stata(io.BytesIO(z.read(f'DatafileStudy{s}_{ver}.dta')),convert_categoricals=False).astype('float64')
# duplicate check
p,u=load(1),load(1,'updated'); print('DEDUP',p.drop_duplicates().reset_index(drop=True).equals(u.reset_index(drop=True)));print('dup group distribution',p[p.duplicated()].NameOrg.value_counts().to_dict());print('duplicates safety perf means',p[p.duplicated()][['PsychoSafety','PerformanceIndvidual']].mean().to_dict());print('duplicates high',sum(p[p.duplicated()].PsychoSafety>4.75));
# independent raw descriptive and continuous piecewise (not original two-lines)
for s,v,y,cov,g,fe,k in [(1,'paper','PerformanceIndvidual','TotalYTOrg','NameOrg','NameOrg',4.75),(1,'updated','PerformanceIndvidual','TotalYTOrg','NameOrg','NameOrg',4.75),(2,'paper','WorkPerformance','NurTenureDep','Department','Department',6.3),(3,'paper','Unit_Performance','NumofYearsTotal','Unit','Org',3.7),(4,'paper','Unit_Performance','NumofYearsTotal','Org','Org',5.56),(5,'paper','SQ_3','Branch_Seniority','Branch','Branch',4.09)]:
 d=load(s,v).rename(columns={'PsychoSafety':'x',y:'y',cov:'cov',g:'g'});d['fe']=d['g'] if fe==g else d[fe];d=d.dropna(subset=['x','y','cov','g','fe']);d['hi']=(d.x-k).clip(lower=0);d['lo']=(d.x-k).clip(upper=0)
 print('\nSTUDY',s,v,'n',len(d),'k',k,'upper',sum(d.x>k),'upper groups',d[d.x>k].g.nunique(),'distinct upper x',d[d.x>k].x.nunique())
 print('raw means',d.groupby(pd.cut(d.x,[-np.inf,d.x.quantile(.8),k,np.inf],duplicates='drop'),observed=True).agg(n=('y','size'),x=('x','mean'),y=('y','mean')).round(3).to_string() if d.x.quantile(.8)<k else 'n/a')
 # continuous hinge: common intercept and controls; CR1 asymptotic with t G-1
 f=smf.ols('y~lo+hi+cov+C(fe)',d).fit(cov_type='cluster',cov_kwds={'groups':d.g},use_t=True)
 print('continuous hinge slope',f.params[['lo','hi']].round(3).to_dict(),'CI upper',f.conf_int().loc['hi'].round(3).tolist(),'p',round(f.pvalues['hi'],4))
 if s==5:
  for yy in ['y','Productivity_P']:
   for formula in [f'{yy}~x+cov',f'{yy}~x+cov+C(fe)',f'{yy}~x+cov+C(fe)+C(Year)']:
    f=smf.ols(formula,d).fit(cov_type='cluster',cov_kwds={'groups':d.g},use_t=True);print(formula,'slope',round(f.params['x'],3),'CI',f.conf_int().loc['x'].round(3).tolist())
# corners + joint support
for s,ca,g in [(3,'Accountability','Unit'),(4,'Accountability','Org'),(5,'CoreV_2','Branch')]:
 d=load(s);x=d.PsychoSafety;a=d[ca];mask=(x>=x.mean()+x.std())&(a<=a.mean()-a.std());third=(x>=x.quantile(2/3))&(a<=a.quantile(1/3));print('CORNER',s,'r',x.corr(a),'SD',mask.sum(),d[mask][g].nunique(),'thirds',third.sum(),d[third][g].nunique(),'limits',x.mean()+x.std(),a.mean()-a.std());print('unique group scores',d.groupby(g)[['PsychoSafety',ca]].nunique().describe().round(2).to_string())
