"""Moro-only Management API runner. Never prints credentials."""
import base64,json,subprocess,urllib.request,sys,pathlib
ROOT=pathlib.Path(__file__).resolve().parents[1]
def config():return json.loads((ROOT/'.secrets/cloud.json').read_text())
def request(path, body=None, method=None):
 v=subprocess.run(['security','find-generic-password','-s','Supabase CLI','-w'],capture_output=True,text=True,check=True).stdout.strip()
 token=base64.b64decode(v.split(':',1)[1]).decode() if v.startswith('go-keyring-base64:') else v
 req=urllib.request.Request('https://api.supabase.com/v1/'+path,data=None if body is None else json.dumps(body).encode(),method=method,headers={'Authorization':'Bearer '+token,'Content-Type':'application/json'})
 with urllib.request.urlopen(req) as r:return json.load(r)
if __name__=='__main__':
 ref=config()['project_ref'];assert ref=='fwvkibymioaqxjzrbugp','Moro project required'
 if sys.argv[1]=='inspect':print(request(f'projects/{ref}/database/query',{'query':"select tablename from pg_tables where schemaname='public'"},'POST'))
 if sys.argv[1]=='migrate':
  sql=(ROOT/sys.argv[2]).read_text();print(request(f'projects/{ref}/database/query',{'query':sql},'POST'))
