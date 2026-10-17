"""Creates isolated synthetic accounts; verifies Moro RLS and cleans up those accounts."""
import json,urllib.request,urllib.error,uuid,secrets
from manage import config
v=config();base='https://'+v['project_ref']+'.supabase.co'
keys={x['name']:x['api_key'] for x in v['keys']};admin=keys['service_role'];anon=keys['anon']
def api(path,body=None,token=None,method=None,service=False):
 key=admin if service else anon
 req=urllib.request.Request(base+path,data=None if body is None else json.dumps(body).encode(),method=method,headers={'apikey':key,'Authorization':'Bearer '+(token or key),'Content-Type':'application/json','Prefer':'return=representation'})
 try:
  with urllib.request.urlopen(req) as r:
   data=r.read();return r.status,json.loads(data) if data else None
 except urllib.error.HTTPError as e:
  data=e.read()
  if path.startswith("/rest/v1/recipes") and e.code>=400: print("Recipe API error:",data.decode())
  return e.code,None
users=[]
try:
 for i in range(3):
  email=f'moro-test-{uuid.uuid4()}@example.invalid';password=secrets.token_urlsafe(28)
  status,u=api('/auth/v1/admin/users',{'email':email,'password':password,'email_confirm':True},service=True);assert status==200,status
  users.append(u['id'])
  status,s=api('/auth/v1/token?grant_type=password',{'email':email,'password':password});assert status==200
  if i==0:A=s['access_token'];aid=u['id']
  if i==1:B=s['access_token'];bid=u['id'];bemail=email
  if i==2:C=s['access_token']
 rid=str(uuid.uuid4());payload={'title':'Synthetic test recipe','author':'Test','ingredients':'1 egg','equipment':'Pan','method':'Cook egg','originalText':'test','isSample':False,'sourceLanguage':'English','warningText':'','translatedText':'','sourcePaths':[],'audioPaths':{}}
 assert api('/rest/v1/recipes',{'id':rid,'owner_id':aid,'payload':payload},A)[0]==201
 assert api('/rest/v1/recipes?id=eq.'+rid,token=B)[1]==[]
 status,gift=api('/rest/v1/rpc/create_recipe_gift',{'recipe':rid,'recipient':bemail,'greeting':'Private greeting'},A);assert status==200,status
 assert api('/rest/v1/rpc/accept_recipe_gift',{'token':gift['token']},C)[0]>=400
 # Raw private media access, including guessed object paths.
 path='gifts/'+gift['id']+'/synthetic.m4a'
 req=urllib.request.Request(base+'/storage/v1/object/recipe-media/'+path,data=b'synthetic-audio-fixture',method='POST',headers={'apikey':anon,'Authorization':'Bearer '+A,'Content-Type':'audio/mp4'})
 with urllib.request.urlopen(req) as response: assert response.status==200
 assert api('/rest/v1/rpc/set_gift_greeting',{'gift':gift['id'],'path':path},A)[0]==204
 def read_media(token):
  req=urllib.request.Request(base+'/storage/v1/object/authenticated/recipe-media/'+path+'?check='+str(uuid.uuid4()),headers={'apikey':anon,'Authorization':'Bearer '+token})
  try:
   with urllib.request.urlopen(req) as response:return response.status
  except urllib.error.HTTPError as e:return e.code
 assert read_media(C)>=400
 assert api('/rest/v1/rpc/accept_recipe_gift',{'token':gift['token']},B)[0]==200
 assert read_media(B)==200
 assert len(api('/rest/v1/recipes?id=eq.'+rid,token=B)[1])==1
 status,rows=api('/rest/v1/recipes?id=eq.'+rid,{'payload':payload},B,method='PATCH');assert status==200 and rows==[]
 assert api('/rest/v1/recipes?id=eq.'+rid,token=C)[1]==[]
 assert api('/rest/v1/recipe_gifts',token=C)[1]==[]
 assert api('/rest/v1/recipe_messages',{'id':str(uuid.uuid4()),'recipe_id':rid,'sender_id':bid,'body':'Thanks'},B)[0]==201
 assert api('/rest/v1/recipe_messages',token=C)[1]==[]
 assert api('/rest/v1/rpc/revoke_recipe_gift',{'gift':gift['id']},A)[0]==204
 assert api('/rest/v1/recipes?id=eq.'+rid,token=B)[1]==[]
 assert api('/rest/v1/recipe_messages',token=B)[1]==[]
 assert api('/rest/v1/rpc/can_read_media', {'path':path}, B)[1] is False
 assert read_media(B)>=400
 req=urllib.request.Request(base+'/storage/v1/object/recipe-media',data=json.dumps({'prefixes':[path]}).encode(),method='DELETE',headers={'apikey':admin,'Authorization':'Bearer '+admin,'Content-Type':'application/json'})
 with urllib.request.urlopen(req) as response: assert response.status==200
 print('PASS: owner write, unrelated isolation, email-bound acceptance, recipient read-only, private messages, revocation')
 
except:
 raise
finally:
 for uid in users:
  api('/auth/v1/admin/users/'+uid,method='DELETE',service=True)
