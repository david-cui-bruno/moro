"""Remove only isolated Moro smoke-test identities and their test media."""
import json,urllib.request
from manage import config
v=config();base='https://'+v['project_ref']+'.supabase.co';key=next(x['api_key'] for x in v['keys'] if x['name']=='service_role')
def call(path,body=None,method=None):
 req=urllib.request.Request(base+path,data=None if body is None else json.dumps(body).encode(),method=method,headers={'apikey':key,'Authorization':'Bearer '+key,'Content-Type':'application/json'})
 with urllib.request.urlopen(req) as r:
  raw=r.read();return json.loads(raw) if raw else None
users=[u for u in call('/auth/v1/admin/users?per_page=1000')['users']
       if u.get('email','').startswith(('moro-native-test-','moro-import-test-','moro-test-'))
       and u.get('email','').endswith('@example.invalid')]
plans=[]
for u in users:
 recipes=call('/rest/v1/recipes?owner_id=eq.'+u['id']+'&select=id')
 gifts=call('/rest/v1/recipe_gifts?sender_id=eq.'+u['id']+'&select=id')
 plans.append((u,recipes,gifts))
owned={r['id'] for _,recipes,_ in plans for r in recipes}
for u,_,_ in plans:
 messages=call('/rest/v1/recipe_messages?sender_id=eq.'+u['id']+'&select=recipe_id')
 memberships=call('/rest/v1/recipe_members?user_id=eq.'+u['id']+'&select=recipe_id')
 assert all(r['recipe_id'] in owned for r in messages+memberships),'Test user references a non-test recipe; cleanup stopped'
for u,recipes,gifts in plans:
 for prefix in ['recipes/'+x['id'] for x in recipes]+['gifts/'+x['id'] for x in gifts]:
  entries=call('/storage/v1/object/list/recipe-media',{'prefix':prefix,'limit':1000})
  paths=[]
  for e in entries:
   path=prefix+'/'+e['name']
   if e.get('id') is None:
    paths += [path+'/'+x['name'] for x in call('/storage/v1/object/list/recipe-media',{'prefix':path,'limit':1000})]
   else:paths.append(path)
  if paths:call('/storage/v1/object/recipe-media',{'prefixes':paths},'DELETE')
# Remove test-owned recipe graphs before either identity; accepted gifts/messages reference both.
for u,_,_ in plans:
 call('/rest/v1/recipes?owner_id=eq.'+u['id'],method='DELETE')
for u,_,_ in plans:
 call('/auth/v1/admin/users/'+u['id'],method='DELETE')
print('Removed',len(plans),'isolated test identities and associated media.')
