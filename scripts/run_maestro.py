"""Fresh Maestro process pinned to the dedicated test simulator; redact credential input logs."""
import os,subprocess,sys,re
from pathlib import Path
root=Path(__file__).resolve().parents[1]
cli=root.parent/'tooling/maestro/bin/maestro'
env=os.environ.copy();env['JAVA_HOME']='/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home';env['MAESTRO_CLI_NO_ANALYTICS']='1'
result=subprocess.run([str(cli),'--device',os.environ.get('MORO_TEST_DEVICE','9B27A813-6C68-4422-94EB-154E2A456C03'),'test',*sys.argv[1:]],cwd=root,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=300)
(root/'.secrets/last-maestro.log').write_text(result.stdout)
for line in result.stdout.splitlines():
 if 'Input text' in line:print('Input text [redacted]')
 else:print(re.sub(r'(moro://gift\?token=)[a-fA-F0-9]+',r'\1[REDACTED]',line))
sys.exit(result.returncode)
