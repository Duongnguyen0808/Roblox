"""Build an original market stall. Run in a fresh Blender background process."""
import bpy, sys, math, random, json
import numpy as np
from mathutils import Vector
from pathlib import Path
from math import sin, cos, pi
if not bpy.app.background or '--' not in sys.argv:
    raise SystemExit("Use background Blender and supply -- output_directory")
out = Path(sys.argv[sys.argv.index('--')+1]).resolve()
out.mkdir(parents=True, exist_ok=True)
if any(out.iterdir()):
    raise RuntimeError("Use an empty output directory")
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(123)
scene=bpy.context.scene
palette=['583329','915038','b86e42','df9858','f3c784','104849','237272','439991',
         'db5038','ff7541','ffedbb','efac37','482f37','77a046','b2cd4e','17626a']
V,F,C=[],[],[]
def poly(pts, faces, c):
    k=len(V)
    V.extend([tuple(p) for p in pts])
    for face in faces:
        F.append(tuple(k+i for i in face))
        C.append(c)
def prism(bottom,top,c):
    n=len(bottom)
    poly(bottom+top,[tuple(reversed(range(n))),tuple(range(n,2*n))]+
         [(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],c)
def box(x,y,z,w,d,h,c):
    def rect(a):
        return [(x+i*w/2,y+j*d/2,a) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    prism(rect(z-h/2),rect(z+h/2),c)
def rod(a,b,r,c,n=10,end=None):
    a,b=Vector(a),Vector(b)
    v=(b-a).normalized()
    u=v.orthogonal().normalized()
    w=v.cross(u)
    def ring(t,R):
        return [t+R*(u*cos(i*2*pi/n)+w*sin(i*2*pi/n)) for i in range(n)]
    prism(ring(a,r),ring(b,r if end is None else end),c)
def fruit(x,y,z,r,c):
    n=8
    rings=[[(x+r*cos(i*2*pi/n)*cos(j),y+r*sin(i*2*pi/n)*cos(j),z+r*sin(j))
            for i in range(n)] for j in (-1.28,-.55,.35,1.2)]
    faces=[tuple(reversed(range(n))),tuple(range(3*n,4*n))]
    for row in range(3):
        for i in range(n):
            a=row*n+i
            b=row*n+(i+1)%n
            faces.append((a,b,b+n,a+n))
    poly(sum(rings,[]),faces,c)
# Planked deck, cabinet and trim. Local origin is ground center.
for i in range(11):
    box((i-5)*.77,0,.115,.755,4.85,.23,2+i%2)
box(0,0,1.54,7.34,3.74,2.62,5)
for i in range(15):
    box((i-7)*.48,-1.89,1.57,.457,.09,2.12,6+(i%4==0))
for s in (-1,1):
    for j in range(7):
        box(3.69*s,(j-3)*.51,1.55,.09,.49,2.16,6+j%2)
for z,h,c in [(.45,.34,1),(.66,.085,3),(2.65,.23,1),(2.83,.16,3),(2.99,.18,4)]:
    box(0,0,z,7.85,4.03,h,c)
for x in (-3.47,3.47):
    for y in (-1.59,1.59):
        box(x,y,3.63,.31,.33,6.82,1)
        for z in (3.25,6.58):
            for j in range(3):rod((x,y,z+j*.073),(x,y,z+j*.073+.062),.249,4,12)
        rod((x,y,5.72),(x*.70,y,6.93),.135,2,4)
    box(x,0,6.93,.28,4.12,.21,2)
box(0,-1.65,6.93,7.8,.29,.24,0)
box(0,1.65,6.93,7.8,.29,.24,0)
# Arched striped canvas with scalloped valance.
for i in range(13):
    x=(i-6)*.69
    c=8 if i%2==0 else 10
    contour=[(-2.53,6.87),(-1.9,7.25),(-1.24,7.53),(-.63,7.7),(0,7.76),
             (.63,7.7),(1.24,7.53),(1.9,7.25),(2.53,6.87)]
    outline=contour+[(a,z-.085) for a,z in reversed(contour)]
    # Cross section in YZ, then extrude in X.
    outline.reverse()
    prism([(x-.345,a,z) for a,z in outline],[(x+.345,a,z) for a,z in outline],c)
    arc=[(x-.344,-2.53,6.87)]+[(x-.344*cos(pi*j/10),-2.53,6.61-.32*sin(pi*j/10)) for j in range(11)]+[(x+.344,-2.53,6.87)]
    prism([(u,-2.46,w) for u,v,w in arc],arc,c)
# Star medallion.
for y,r,col in [(-2.01,.95,0),(-2.11,.87,11),(-2.18,.75,5)]:
    rod((0,y+.14,1.63),(0,y,1.63),r,col,32)
star=[(sin(j*pi/5)*(.62 if j%2==0 else .28),-2.23,1.63+cos(j*pi/5)*(.62 if j%2==0 else .28)) for j in reversed(range(10))]
prism([(x,-2.17,z) for x,y,z in star],star,10)
# Two fresh fruit trays.
for x0,col in [(-1.95,9),(.43,14)]:
    box(x0,-.77,3.17,2.17,1.53,.18,1)
    for y in (-1.5,-.04):box(x0,y,3.34,2.22,.085,.34,3)
    for dx in (-1.05,1.05):box(x0+dx,-.77,3.34,.1,1.48,.34,2)
    for i in range(4):
        for j in range(3):
            fruit(x0+(i-1.5)*.49,-.77+(j-1)*.46,3.52,.25,col if random.random()>.25 else (11 if col==9 else 13))
    for i in range(3):
        for j in range(2):
            fruit(x0+(i-1)*.49,-.77+(j-.5)*.44,3.88,.25,col)
# Stacked sea-glass bottles.
for x,y,h,c in [(2.22,-.88,1.1,6),(2.81,-.48,.89,7),(2.21,.03,1.33,5)]:
    a=3.08
    for z,t,r,R,k in [(0,.60,.255,.255,c),(.6,.75,.255,.11,c),(.75,.96,.11,.11,c),(.96,1,.14,.14,11),(1,1.09,.09,.09,3),(.12,.44,.263,.263,10)]:
        rod((x,y,a+z*h),(x,y,a+t*h),r,k,12,R)
# Warm brass lanterns.
for x in (-2.51,2.51):
    y=-1.56
    rod((x,y,6.02),(x,y,6.89),.034,0,6)
    for z,t,r,R,c in [(5,5.15,.21,.37,0),(5.15,5.57,.37,.43,11),(5.57,5.93,.43,.34,10),(5.93,6.13,.36,.1,0)]:
        rod((x,y,z),(x,y,t),r,c,10,R)
    for j in range(5):
        angle=j*2*pi/5
        rod((x+.35*cos(angle),y+.35*sin(angle),5.14),(x+.37*cos(angle),y+.37*sin(angle),5.96),.019,1,5)
# One atlas with original procedural grain and one mesh. UV islands deliberately reuse swatches.
mesh=bpy.data.meshes.new('HarborStall')
mesh.from_pydata(V,[],F)
mesh.update()
obj=bpy.data.objects.new('HarborStall',mesh)
scene.collection.objects.link(obj)
bpy.context.view_layer.objects.active=obj
obj.select_set(True)
uv=mesh.uv_layers.new(name='UVMap')
for f,c in zip(mesh.polygons,C):
    ix,iy=c%4,c//4
    axes=sorted(range(3),key=lambda k:abs(f.normal[k]))[:2]
    coords=[mesh.vertices[v].co for v in f.vertices]
    ranges=[(min(p[k] for p in coords),max(p[k] for p in coords)) for k in axes]
    for li,p in zip(f.loop_indices,coords):
        a,b=[(p[k]-lo)/max(hi-lo,.000001) for k,(lo,hi) in zip(axes,ranges)]
        uv.data[li].uv=((ix+.09+.82*a)/4,(iy+.09+.82*b)/4)
atlas=np.ones((512,512,4),dtype=np.float32)
Y,X=np.mgrid[:128,:128]
rng=np.random.default_rng(79)
for i,hexcolor in enumerate(palette):
    rgb=np.array([int(hexcolor[k:k+2],16) for k in (0,2,4)])/255.
    grain=.018*rng.normal(size=X.shape)
    if i<8:grain+=.036*np.sin(.42*X+1.3*np.sin(Y*.065)+.35*np.cos(X*.22))+.028*np.sin(X*.11+Y*.036)
    a,b=128*(i//4),128*(i%4)
    atlas[a:a+128,b:b+128,:3]=np.clip(rgb[None,None,:]*(1+grain[:,:,None]),0,1)
img=bpy.data.images.new('HarborAtlas',width=512,height=512,alpha=False)
img.pixels.foreach_set(atlas.ravel())
img.filepath_raw=str(out/'HarborAtlas.png')
img.file_format='PNG'
img.save()
img.pack()
mat=bpy.data.materials.new('HarborMatte')
mat.use_nodes=True
shader=mat.node_tree.nodes.get('Principled BSDF')
shader.inputs['Roughness'].default_value=.72
tex=mat.node_tree.nodes.new('ShaderNodeTexImage')
tex.image=img
mat.node_tree.links.new(tex.outputs['Color'],shader.inputs['Base Color'])
mesh.materials.append(mat)
# Bevel hard edges once while keeping UV samples inside the atlas swatches.
bpy.ops.object.modifier_add(type='BEVEL')
mod=obj.modifiers[-1]
mod.width=.026
mod.segments=1
mod.angle_limit=1.35
mod.use_clamp_overlap=True
bpy.ops.object.modifier_apply(modifier=mod.name)
obj.data.calc_loop_triangles()
count=len(obj.data.loop_triangles)
if count>19000:
    raise RuntimeError('Mesh over sample budget: '+str(count))
file=out/'HarborStall.glb'
assert 'FINISHED' in bpy.ops.export_scene.gltf(filepath=str(file),export_format='GLB',use_selection=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
# Studio-style product views. The floor, camera and lamps stay outside the GLB.
world=bpy.data.worlds.new('Sky')
scene.world=world
world.use_nodes=True
world.node_tree.nodes['Background'].inputs[0].default_value=(.65,.78,.9,1)
world.node_tree.nodes['Background'].inputs[1].default_value=.65
def aim(o,p):
    o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for xyz,energy,size,col in [((-4,-7,12),1550,8,(1,.83,.66)),((8,-4,8),860,7,(.8,.92,1)),((1,5,11),1650,5,(1,.8,.55))]:
    bpy.ops.object.light_add(type='AREA',location=xyz)
    l=bpy.context.object
    l.data.energy=energy
    l.data.shape='DISK'
    l.data.size=size
    l.data.color=col
    aim(l,(0,0,3))
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.01))
floor=bpy.context.object
floor.name='PreviewFloor'
m=bpy.data.materials.new('Backdrop')
m.diffuse_color=(.24,.39,.4,1)
floor.data.materials.append(m)
bpy.ops.object.camera_add(location=(10,-19,11))
cam=bpy.context.object
scene.camera=cam
cam.data.type='ORTHO'
cam.data.ortho_scale=12.9
scene.render.engine='CYCLES'
scene.cycles.samples=48
scene.cycles.use_denoising=False
scene.render.resolution_x=960
scene.render.resolution_y=840
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
bpy.ops.object.select_all(action='DESELECT')
obj.select_set(True)
bpy.context.view_layer.objects.active=obj
for label,pos in [('Front',(0,-20,6)),('Preview',(10,-19,11))]:
    cam.location=pos
    aim(cam,(0,0,3.79))
    scene.render.filepath=str(out/(label+'.png'))
    bpy.ops.render.render(write_still=True)
scene.render.filepath='//Preview.png'
bpy.ops.wm.save_as_mainfile(filepath=str(out/'HarborStall.blend'),compress=True)
print('BUILT',count, 'triangles')
