"""Helpers restricted to disposable Moro end-to-end accounts. No credentials printed."""
import json,urllib.request,subprocess,sys
from pathlib import Path
from manage import config,ROOT
v=config();base='https://'+v['project_ref']+'.supabase.co';keys={x['name']:x['api_key'] for x in v['keys']}
def call(path,body=None,method=None):
 req=urllib.request.Request(base+path,data=None if body is None else json.dumps(body).encode(),method=method,headers={'apikey':keys['service_role'],'Authorization':'Bearer '+keys['service_role'],'Content-Type':'application/json'})
 with urllib.request.urlopen(req) as r:
  raw=r.read();return json.loads(raw) if raw else None
def owner():
 u=json.loads((ROOT/'.secrets/flow-owner.json').read_text());assert u['email'].startswith('moro-native-test-') and u['email'].endswith('@example.invalid');return u
if __name__=='__main__':
 action=sys.argv[1]
 if action=='recipe':
  rows=call('/rest/v1/recipes?owner_id=eq.'+owner()['id']+'&select=id,payload')
  rows=[r for r in rows if not r['payload']['isSample']];assert len(rows)==1, len(rows)
  row=rows[0];p=row['payload'];assert '2 tomatoes' in p['originalText'] and '3 eggs' in p['originalText'];assert p['ingredients'] and p['method']
  (ROOT/'.secrets/flow-recipe.json').write_text(json.dumps(row));print('Created recipe verified: source retained, ingredients and method uploaded;',len(p['method'].splitlines()),'cooking steps')
 if action=='gift-link':
  result=subprocess.run(['xcrun','simctl','pbpaste','9B27A813-6C68-4422-94EB-154E2A456C03'],capture_output=True,text=True,check=True).stdout.strip()
  assert result.startswith('moro://gift?token=') and len(result.split('token=')[1])==64,'Expected actual shared invitation link'
  (ROOT/'.secrets/gift-link.txt').write_text(result)
  (ROOT/'.secrets/open-gift.yaml').write_text('appId: com.moro.recipes\n---\n- openLink: '+result+'\n- assertVisible: Accept recipe\n- tapOn: Accept recipe\n- extendedWaitUntil:\n    notVisible: Accept recipe\n    timeout: 15000\n- tapOn: Cookbook\n')
  print('Actual UI-generated gift link captured without displaying token.')
 if action=='receipt':
  recipe=json.loads((ROOT/'.secrets/flow-recipe.json').read_text());rid=recipe['id'];rows=call('/rest/v1/recipe_messages?recipe_id=eq.'+rid)
  matches=[r for r in rows if r['body']=='Flow test: made it, thank you!'];assert len(matches)==1,len(matches)
  assert matches[0]['photo_path'],'Thank-you photo was not uploaded'
  assert matches[0]['sender_id']!=owner()['id'],'Expected recipient account'
  members=call('/rest/v1/recipe_members?recipe_id=eq.'+rid);assert any(x['user_id']==matches[0]['sender_id'] for x in members)
  print('Verified actual recipient membership, exactly one thank-you and private uploaded photo.')
