import json,urllib.request,uuid,sys
from pathlib import Path
from manage import config
v=config();base='https://'+v['project_ref']+'.supabase.co';keys={x['name']:x['api_key'] for x in v['keys']}
email=sys.argv[1] if len(sys.argv)>1 else f'moro-native-test-{uuid.uuid4()}@example.invalid'
assert email.startswith('moro-native-test-') and email.endswith('@example.invalid')
req=urllib.request.Request(base+'/auth/v1/admin/generate_link',data=json.dumps({'type':'magiclink','email':email}).encode(),headers={'apikey':keys['service_role'],'Authorization':'Bearer '+keys['service_role'],'Content-Type':'application/json'})
with urllib.request.urlopen(req) as r: data=json.load(r)
Path('.secrets/native-smoke-user.json').write_text(json.dumps({'id':data['id'],'email':email}))
flow = f"""appId: com.moro.recipes
---
- tapOn: Email address
- eraseText
- inputText: {email}
- tapOn:
    id: account-keyboard-done
- tapOn: Email code \\(if provided\\)
- eraseText
- inputText: "{data['email_otp']}"
- tapOn:
    id: account-keyboard-done
- tapOn: Verify code
- extendedWaitUntil:
    visible: Cookbook
    timeout: 15000
"""
Path('.secrets/native-login.yaml').write_text(flow)
print('Prepared isolated native login flow; no email sent.')
