"""Inspect an exported static GLB and import it into an empty background session."""
import bpy, sys, json, struct, math, hashlib
from pathlib import Path
if not bpy.app.background or '--' not in sys.argv:
    raise SystemExit('Run using Blender background mode with -- path-to-glb')
path=Path(sys.argv[sys.argv.index('--')+1]).resolve(strict=True)
data=path.read_bytes()
magic,version,total,n,kind=struct.unpack_from('<4sIIII',data)
def check(test,msg):
    if not test: raise ValueError(msg)
check(magic==b'glTF' and version==2 and total==len(data) and kind==0x4e4f534a, 'Invalid GLB 2 header')
doc=json.loads(data[20:20+n])
check(not any('uri' in entry for group in ['buffers','images'] for entry in doc.get(group,[])), 'Use a self-contained GLB')
check(not doc.get('cameras') and not doc.get('extensions',{}).get('KHR_lights_punctual'),'Remove preview objects')
check(doc.get('meshes'), 'No mesh')
bpy.ops.wm.read_factory_settings(use_empty=True)
check('FINISHED' in bpy.ops.import_scene.gltf(filepath=str(path)),'Import failed')
meshes=[]
for o in bpy.context.scene.objects:
    if o.type!='MESH': continue
    m=o.data
    m.calc_loop_triangles()
    check(0<len(m.loop_triangles)<=20000,'Static mesh triangle check failed')
    check(all(math.isfinite(v) for p in m.vertices for v in p.co),'Non-finite vertex')
    check(len(m.uv_layers)>0,'Expected an atlas UV layer')
    check(all(math.isfinite(v) for p in m.uv_layers.active.data for v in p.uv),'Non-finite UV')
    meshes.append({'name':o.name,'triangles':len(m.loop_triangles),'dimensions_blender':[round(float(v),4) for v in o.dimensions],'materials':len(m.materials)})
check(meshes,'Empty import')
if path.stem=='HarborStall':
    check(len(meshes)==1 and meshes[0]['materials']==1,'Sample should be one visual with one material')
    check(len(doc.get('images',[]))>=1,'Missing sample color atlas')
    check(any(i.size[0]==512 and i.size[1]==512 for i in bpy.data.images),'Bad atlas resolution')
report={'file':path.name,'sha256':hashlib.sha256(data).hexdigest(),'blender':bpy.app.version_string,'meshes':meshes,'embedded_images':len(doc.get('images',[])),'studio':'NOT RUN','mobile':'NOT RUN'}
dest=path.with_suffix('.audit.json')
with dest.open('x',encoding='utf8') as f: json.dump(report,f,indent=2)
print('ROUND TRIP PASS',report)
