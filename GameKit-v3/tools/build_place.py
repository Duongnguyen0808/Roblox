"""Package the sample source as a local Studio XML place. Run from a clean distribution."""
from pathlib import Path
import xml.etree.ElementTree as ET
import itertools
ROOT = Path(__file__).resolve().parents[1]
EXAMPLE = ROOT / 'payload/gamekit/example/src'
place=ET.Element("roblox",version="4")
ET.SubElement(place,'External').text='null'
ET.SubElement(place,'External').text='nil'
refs=itertools.count()
def prop(node,ty,k,v=None):
    el=ET.SubElement(node.find('Properties'),ty,name=k)
    if v is not None: el.text=str(v)
    return el
def item(parent,kind,name=None):
    el=ET.SubElement(parent,'Item',{'class':kind,'referent':'RBX'+str(next(refs))})
    ET.SubElement(el,'Properties')
    prop(el,'string','Name',name or kind)
    return el
ws=item(place,'Workspace')
def part(kind,name,size,pos):
    ob=item(ws,kind,name)
    prop(ob,'bool','Anchored','true')
    prop(ob,'bool','CanCollide','true')
    vec=prop(ob,'Vector3','size')
    cf=prop(ob,'CoordinateFrame','CFrame')
    for i,k in enumerate('XYZ'):
        ET.SubElement(vec,k).text=str(size[i])
        ET.SubElement(cf,k).text=str(pos[i])
    for i in range(3):
        for j in range(3):
            ET.SubElement(cf,'R%d%d'%(i,j)).text=str(int(i==j))
    return ob
part('Part','DemoFloor',(90,1,90),(0,-.5,0))
spawn=part('SpawnLocation','DemoSpawn',(6,.4,6),(0,.2,6))
prop(spawn,'bool','Neutral','true')
prop(spawn,'int','Duration',0)
item(item(place,'ServerStorage'),'Folder','GameKitTemplates')
server=item(item(place,'ServerScriptService'),'Folder','GameKitServer')
shared=item(item(place,'ReplicatedStorage'),'Folder','GameKitShared')
client=item(item(item(place,'StarterPlayer'),'StarterPlayerScripts'),'Folder','GameKitClient')
for folder,parent in [('server',server),('shared',shared),('client',client)]:
    for src in sorted((EXAMPLE/folder).glob('*.luau')):
        kind='Script' if src.name.endswith('.server.luau') else 'LocalScript' if src.name.endswith('.client.luau') else 'ModuleScript'
        script=item(parent,kind,src.name.split('.')[0])
        prop(script,'ProtectedString','Source',src.read_text(encoding='utf-8'))
        if kind!='ModuleScript': prop(script,'bool','Disabled','false')
dest=ROOT/'HarborDemo.rbxlx'
ET.indent(place)
with dest.open('xb') as f: ET.ElementTree(place).write(f,encoding='utf-8')
sources=[p.text for p in ET.parse(dest).findall('.//ProtectedString')]
assert sorted(sources)==sorted(p.read_text(encoding='utf-8') for p in EXAMPLE.rglob('*.luau'))
print('Packaged and compared',len(sources),'scripts')
