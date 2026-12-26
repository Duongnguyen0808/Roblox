import marine as m; from PIL import Image
import numpy as np,sys,json,struct
from math import sin,cos
items=[]
for fname in sys.argv[1:]:
 data=open(fname+'.glb','rb').read()
 size=struct.unpack_from('<I',data,12)[0]
 d=json.loads(data[20:20+size])
 def arr(i):
  a=d['accessors'][i];b=d['bufferViews'][a['bufferView']]
  return np.frombuffer(data,offset=28+size+b.get('byteOffset',0),count=b['byteLength']//(4 if a['componentType']==5126 else 2),dtype='<f4' if a['componentType']==5126 else '<u2')
 for mesh in d['meshes']:
  q=mesh['primitives'][0];attrs=q['attributes']
  p=arr(attrs['POSITION']).reshape(-1,3);f=arr(q['indices']).reshape(-1,3)
  uv=arr(attrs['TEXCOORD_0']).reshape(-1,2)
  assert np.isfinite(p).all() and len(f)<=20000 and f.max()<len(p)
  k=np.floor(uv*64).astype(int)@np.array([1,64]);rgb=np.stack([k>>8,k>>4&15,k&15],1)*17
  rgb=np.asarray(Image.open('SharkSkin.png'))[(uv[:,1]*1024).astype(int),(uv[:,0]*1024).astype(int)];items.append((mesh['name'],p,f,rgb))
W=900;H=380;cols=1
img=np.full((H*((len(items)+cols-1)//cols),W*cols,3),[70,114,135],np.uint8)
for idx,(name,p,f,rgb) in enumerate(items):
 view=img[(idx//cols)*H:(idx//cols+1)*H,(idx%cols)*W:(idx%cols+1)*W]
 c=-.68 if 'crab' in name or 'ray' in name or 'manta' in name else -.16
 pts=p@np.array([[.99,0,.14],[0,-cos(c),sin(c)],[-.14,-sin(c),cos(c)]])
 pts*=min((W-9)/np.ptp(pts[:,0]),(H-9)/np.ptp(pts[:,1]));pts+=np.array([W/2,H/2,0])
 z=np.full((H,W),-1000.)
 tri=pts[f]
 normal=np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0])
 color=(rgb[f].mean(1)*(.68+.36*abs(normal@np.array([.2,-.7,.67]))/np.maximum(1e-12,np.linalg.norm(normal,axis=1)))[:,None]).clip(0,255).astype(np.uint8)
 lo=np.ceil(tri.min(1)).astype(int);hi=np.floor(tri.max(1)).astype(int)
 for j in np.where((lo[:,0]<=hi[:,0])&(lo[:,1]<=hi[:,1])&(abs(normal[:,2])>1e-9))[0]:
  a,b,d=tri[j];X,Y=b-a,d-a
  for y in range(max(lo[j,1],0),min(hi[j,1]+1,H)):
   for x in range(max(lo[j,0],0),min(hi[j,0]+1,W)):
    u=((x-a[0])*Y[1]-(y-a[1])*Y[0])/normal[j,2];v=((y-a[1])*X[0]-(x-a[0])*X[1])/normal[j,2]
    if u<0 or v<0 or u+v>1:continue
    depth=a[2]+u*X[2]+v*Y[2]
    if depth>z[y,x]:z[y,x]=depth;view[y,x]=color[j]
open(sys.argv[1]+'Detail.png','wb').write(m.png(img))

