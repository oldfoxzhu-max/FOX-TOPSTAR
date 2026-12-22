"""Build public Windows downloads from approved artifacts, without running the programs."""
import hashlib, json, os, pathlib, re, subprocess, zipfile
from pathlib import Path
repo="oldfoxzhu-max/FOX-TOPSTAR"
def gh(*args):
    return subprocess.check_output(["gh",*args],text=True).strip()
def check(x, message):
    if not x: raise ValueError(message)
def build(manifest, root, parts):
    root.mkdir(exist_ok=True)
    artifacts=[]
    for a in manifest['items']:
        name=a['name']
        check(re.fullmatch(r'TOPSTAR_[A-Za-z0-9-]+_[0-9.]+(?:_Win64)?\.exe',name),"Unsupported asset")
        output=root/name
        with output.open('xb') as f:
            for part in a['parts']:
                check(re.fullmatch('[a-f0-9]{40}',part),"Bad part")
                data=parts(part)
                check(hashlib.sha1(f'blob {len(data)}\0'.encode()+data).hexdigest()==part,"Bad Git blob")
                f.write(data)
        check(output.stat().st_size==a['size'] and output.read_bytes()[:2]==b'MZ' and hashlib.sha256(output.read_bytes()).hexdigest()==a['sha256'],f"Asset mismatch {name}")
        if name.startswith('TOPSTAR_Desktop_'):
            package=root/(name.replace('_Win64.exe','.zip'))
            with zipfile.ZipFile(package,'x',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
                entry=zipfile.ZipInfo('双击启动 TOPSTAR.exe',(2026,12,22,12,0,0))
                entry.compress_type=zipfile.ZIP_DEFLATED
                z.writestr(entry,output.read_bytes(),compresslevel=9)
            artifacts.extend([package,output])
        else: artifacts.append(output)
    sums=root/'SHA256SUMS.txt'
    sums.write_text(''.join(hashlib.sha256(p.read_bytes()).hexdigest()+'  '+p.name+'\n' for p in artifacts),encoding='ascii')
    return artifacts+[sums]
if __name__=='__main__':
    m=json.loads(Path('publish/release.json').read_text())
    check(os.environ.get('GITHUB_REPOSITORY')==repo and os.environ.get('GITHUB_ACTOR')=='oldfoxzhu-max','Owner required')
    check(re.fullmatch(r'(?:studio-)?v[0-9]+\.[0-9]+\.[0-9]+',m['tag']),'Version')
    check(re.fullmatch(r'[0-9a-f]{40}',m['payload']),'Payload')
    studio=m['tag'].startswith('studio-v')
    if studio:
        check(len(m['items'])==1 and m['items'][0]['name']=='TOPSTAR_Studio_'+m['tag'][8:]+'.exe','Studio version')
    subprocess.run(['git','fetch','--quiet','--no-tags','--depth=1','origin',m['payload']],check=True)
    files=build(m,Path('dist'),lambda part: subprocess.check_output(['git','cat-file','blob',part]))
    print('All assets verified',flush=True)
    title = 'TOPSTAR Studio · '+m['tag'][8:] if studio else 'TOP STAR 明日之星 · '+m['tag']
    notes = 'publish/studio.md' if studio else 'publish/notes.md'
    gh('release','create',m['tag'],*[str(f) for f in files],'--repo',repo,'--target',os.environ['GITHUB_SHA'],'--title',title,'--notes-file',notes,*(['--latest=false'] if studio else []))
    print('Published',gh('release','view',m['tag'],'--repo',repo,'--json','url','--jq','.url'))
