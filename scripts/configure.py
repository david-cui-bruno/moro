from manage import config,request,ROOT
import json
c=config();ref=c['project_ref']
# Only public client credentials are included in Info.plist; service keys stay ignored.
anon=next(x['api_key'] for x in c['keys'] if x['name']=='anon')
p=ROOT/'Config';p.mkdir(exist_ok=True)
(p/'Local.xcconfig').write_text('SUPABASE_URL = https:/$()/'+ref+'.supabase.co\nSUPABASE_ANON_KEY = '+anon+'\nIMPORT_API_URL = https:/$()/moro-importer-978814153641.us-central1.run.app\n')
request(f'projects/{ref}/config/auth',{'site_url':'moro://auth/callback','uri_allow_list':'moro://auth/callback,moro://gift','external_apple_enabled':False,'external_apple_client_id':'com.moro.recipes'},'PATCH')
print('Moro client configuration and native callback configured (Apple remains disabled until registered); no keys printed.')
