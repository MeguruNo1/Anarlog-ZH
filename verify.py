import re,zlib,struct,pathlib
import sys,json
exe=pathlib.Path(sys.argv[1]).read_bytes()
for m in re.finditer(b'\x1f\x8b\x08',exe):
 try:
  dec=zlib.decompressobj(31); raw=dec.decompress(exe[m.start():m.start()+8000000])
  if raw.startswith(b'ANLG'):break
 except:pass
pos=m.start(); size=len(exe[pos:pos+8000000])-len(dec.unused_data)
def read(n):
 global off
 off+=n
 return raw[off-n:off]
def num(n=4):return int.from_bytes(read(n),'little')
off=8
n,l=num(),num()
ids=[read(num()).decode() for _ in range(n)]
cats={}
for _ in range(l):
 a,b=num(2),num();loc=read(a).decode();cats[loc]={}
 for i in range(b):
  j=num();cats[loc][ids[j]]=read(num()).decode()
print(pos,size,len(raw),n,l,len(cats['zh']),len(zlib.compress(raw,9)))
expected=json.load(open('zh.json'))
if any(cats['zh'].get(k)!=v for k,v in expected.items()) or set(ids)!=set(cats['zh']):
 raise SystemExit('Missing translations: '+str(sorted(set(ids)-set(cats['zh']))[:10]))
pathlib.Path('dist/translation-report.json').write_text(json.dumps({'translated':len(ids),'missing':0,'upstream':pathlib.Path('out/sha').read_text().strip()}))
