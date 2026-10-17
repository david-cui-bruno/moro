import json,urllib.request,uuid
from pathlib import Path
from manage import config
v=config();base='https://'+v['project_ref']+'.supabase.co';keys={x['name']:x['api_key'] for x in v['keys']}
email=f'moro-native-test-{uuid.uuid4()}@example.invalid'
req=urllib.request.Request(base+'/auth/v1/admin/generate_link',data=json.dumps({'type':'magiclink','email':email}).encode(),headers={'apikey':keys['service_role'],'Authorization':'Bearer '+keys['service_role'],'Content-Type':'application/json'})
with urllib.request.urlopen(req) as r: data=json.load(r)
Path('.secrets/native-smoke-user.json').write_text(json.dumps({'id':data['id'],'email':email}))
Path('.secrets/native-login.yaml').write_text('appId: com.moro.recipes\n---\n- tapOn: Email address\n- inputText: '+email+'\n- tapOn: Email code \\(if provided\\)\n- inputText: "'+data['email_otp']+'"\n- tapOn: Verify code\n- extendedWaitUntil:\n    visible: Cookbook\n    timeout: 15000\n')
print('Prepared isolated native login flow; no email sent.')
