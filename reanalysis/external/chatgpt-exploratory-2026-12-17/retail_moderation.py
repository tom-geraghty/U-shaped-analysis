exec(open(__import__('pathlib').Path(__file__).with_name('explore.py')).read().split('# duplicate check')[0])
d=load(5).rename(columns={'PsychoSafety':'x','SQ_3':'service','Productivity_P':'productivity','CoreV_2':'a','Branch_Seniority':'seniority','Branch':'store','Year':'year'})
for y in ['service','productivity']:
 for year in [False,True]:
  cov='C(store)+C(year)' if year else 'C(store)+seniority'
  form=f'{y}~(x+I(x**2))*a+{cov}'
  f=smf.ols(form,d).fit(cov_type='cluster',cov_kwds={'groups':d.store},use_t=True)
  a=d.a.mean()-d.a.std(); x=d.x.mean()+d.x.std(); L=np.zeros(len(f.params));
  for term,val in {'x':1,'I(x ** 2)':2*x,'x:a':a,'I(x ** 2):a':2*x*a}.items(): L[f.params.index.get_loc(term)]=val
  tt=f.t_test(L); print(y,'year',year,'interaction',f.params['I(x ** 2):a'],f.bse['I(x ** 2):a'],f.pvalues['I(x ** 2):a'],'slope at high x low a',float(tt.effect[0]),float(tt.pvalue),tt.conf_int().tolist())
  if not year:
   ff=smf.ols(form,d).fit();print('classical quadratic interaction',ff.params['I(x ** 2):a'],ff.bse['I(x ** 2):a'],ff.pvalues['I(x ** 2):a'])
