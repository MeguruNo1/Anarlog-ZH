import os,base64,hashlib,re
from pathlib import Path
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey
root=Path('dist')
version=(root/'version').read_text().strip()
if not re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+',version):raise ValueError('version')
v,rev=version.rsplit('.',1)
tag=f'v{v}-zh.{rev}'
data=(root/'Anarlog-arm64.zip').read_bytes()
key=Ed25519PrivateKey.from_private_bytes(base64.b64decode(os.environ.pop('SPARKLE_PRIVATE_KEY')))
signature=key.sign(data)
public=Ed25519PublicKey.from_public_bytes(base64.b64decode(Path('sparkle.pub').read_text()))
public.verify(signature,data)
url=f'https://github.com/MeguruNo1/Anarlog-ZH/releases/download/{tag}/Anarlog-arm64.zip'
(root/'appcast.xml').write_text(f'''<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
<channel><title>Anarlog</title><item>
<title>Anarlog {v} 简体中文更新 {rev}</title>
<sparkle:version>{version}</sparkle:version>
<sparkle:shortVersionString>{v}</sparkle:shortVersionString>
<sparkle:minimumSystemVersion>15.0</sparkle:minimumSystemVersion>
<description>同步上游 {v}，更新中文界面。请先停止录音并保存笔记。</description>
<enclosure url="{url}" sparkle:edSignature="{base64.b64encode(signature).decode()}" length="{len(data)}" type="application/octet-stream"/>
</item></channel></rss>''')
(root/'SHA256SUMS').write_text(''.join(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.name}\n' for p in sorted(root.iterdir()) if p.name!='SHA256SUMS'))
print(tag)
