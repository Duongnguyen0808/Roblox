import marine as m
from marine import *
def field(w,h,seed):
 rng=np.random.default_rng(seed)
 y,x=np.mgrid[0:h,0:w];u=x/w;v=y/h
 def noise(n):
  a=rng.normal(size=(n+1,n*3+1))
  X=u*n*3;Y=v*n;ix=X.astype(int);iy=Y.astype(int)
  tx=X-ix;ty=Y-iy
  return (a[iy,ix]*(1-tx)+a[iy,ix+1]*tx)*(1-ty)+(a[iy+1,ix]*(1-tx)+a[iy+1,ix+1]*tx)*ty
 n=noise(6)*.44+noise(15)*.38+noise(35)*.28
 grain=rng.normal(size=(h,w))
 t=v+.018*n+.003*grain+.038*np.sin(8*u)
 def grad(stops):
  return np.stack([np.interp(t,[a for a,b in stops],[rgb(b)[k] for a,b in stops]) for k in range(3)],2)
 def spots(count,lo,hi):
  z=np.zeros((h,w))
  for j in range(count):
   x0,y0=rng.integers(0,w),rng.integers(0,h);r=rng.uniform(lo,hi);d=int(2*r+1)
   a,b=slice(max(0,y0-d),y0+d+1),slice(max(0,x0-d),x0+d+1)
   z[a,b]=np.maximum(z[a,b],np.clip((1-((x[a,b]-x0)/r)**2-((y[a,b]-y0)/r)**2)*2.4,0,1))
  return z
 if seed==0:
  c=grad([(0,'123C58'),(.27,'25597B'),(.45,'477C96'),(.56,'76A0AD'),(.605,'C2D0CA'),(.79,'E7EBE0'),(1,'D6DBD6')])
  delta=grain*3+n*5+np.exp(-((t-.46)*120)**2)*11
 if seed==1:
  c=grad([(0,'334D61'),(.32,'486A81'),(.53,'608399'),(.72,'9AB0B7'),(1,'C3CFC6')])
  delta=(noise(9)*9+n*14+grain*3+spots(640,1,7)*12)*(1-.8*v)
 if seed==2:
  c=grad([(0,'6F5623'),(.37,'AB842D'),(.58,'DEA340'),(.68,'F1D18B'),(.81,'F3EACC'),(1,'FFF2D5')])
  delta=n*10+grain*4+(spots(165,1,5)*81-spots(90,2,7)*40)*(v<.64)
 if seed==3:
  c=grad([(0,'39452F'),(.4,'616238'),(.75,'887343'),(1,'AF8B5C')])
  t2=np.abs(u-.5)
  delta=grain*7+noise(19)*9+n*13+spots(460,1,3)*24-30*np.exp(-((v-.33-.18*np.cos(u*12)+.021*n)*85)**2)-23*np.exp(-((t2-.095-.15*v+.007*n)*105)**2)
 return np.clip(c+delta[:,:,None],0,255).astype('uint8')
import numpy as np, math, json, sys, struct,zlib,os,random
from math import sin,cos,pi,sqrt
os.chdir(os.path.dirname(os.path.abspath(__file__)))
ids=json.load(open('ids.json'))
A=np.array
def png(a):
 def chunk(k,v):return struct.pack('>I',len(v))+k+v+struct.pack('>I',zlib.crc32(k+v))
 h,w,_=a.shape
 return b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(b'\0'+r.tobytes() for r in a)))+chunk(b'IEND',b'')
def rgb(c):return A(list(bytes.fromhex(c)),float)
def mix(a,b,f):return rgb(a)*(1-f)+rgb(b)*f
def add(p,c):
 pts.append(p);colors.append(rgb(c) if isinstance(c,str) else c)
def loft(rows,c,n=20):
 # rings from tail to nose, y vertical
 start=len(pts)
 for i,(x,y,z,h,w) in enumerate(rows):
  for j in range(n):
   a=2*pi*j/n
   add((x,y+h*cos(a),z+w*sin(a)),c(x,cos(a),sin(a)) if callable(c) else c)
   if i:
    u=start+i*n+j;v=start+i*n+(j+1)%n
    faces.extend([(u-n,v-n,u),(v-n,v,u)])
 for i in range(1,n-1):
  a=start+(len(rows)-1)*n
  faces.extend([(start,start+i+1,start+i),(a,a+i,a+i+1)])
def ball(p,r,c,n=12,k=8):
 x,y,z=p;u,v,w=r
 loft([(x-u*cos(pi*j/k),y,z,v*max(.003,sin(pi*j/k)),w*max(.003,sin(pi*j/k))) for j in range(k+1)],c,n)
def norm(v):return v/max(1e-9,np.linalg.norm(v))
def tube(path,r,c,n=7):
 start=len(pts);old=None
 for i,p in enumerate(path):
  axis=norm(A(path[min(i+1,len(path)-1)])-A(path[max(0,i-1)]))
  if old is None:old=A([0.,1.,0.]) if abs(axis[1])<.92 else A([0.,0.,1.])
  b=norm(np.cross(axis,old));a=np.cross(b,axis);old=a
  for j in range(n):
   angle=j*2*pi/n
   add(A(p)+r[i]*(a*cos(angle)+b*sin(angle)),c[i] if isinstance(c,list) else c)
   if i:
    u=start+i*n+j;v=start+i*n+(j+1)%n
    faces.extend([(u-n,v-n,u),(v-n,v,u)])
 for i in range(1,n-1):
  a=start+(len(path)-1)*n;faces.extend([(start,start+i+1,start+i),(a,a+i,a+i+1)])
def fin(root,mid,tip,w,c,end=None):
 # swept foil with a rounded leading edge, thin trailing edge
 path=[]
 for j in range(8):
  t=j/7
  path.append(A(root)*(1-t)**2+2*t*(1-t)*A(mid)+A(tip)*t*t)
 d=norm(path[-1]-path[0]);side=norm(np.cross(d,[1.,0.,0.]));start=len(pts)
 for i,p in enumerate(path):
  t=i/7;chord=w*(1-.985*t**1.6)
  for j in range(10):
   a=2*pi*j/10
   add(p+A([cos(a)*chord,0,0])+side*chord*.145*sin(a),mix(c,end or c,max(0,(t-.66)*3)))
   if i:
    u=start+i*10+j;v=start+i*10+(j+1)%10;faces.extend([(u-10,v-10,u),(v-10,v,u)])
def eye(x,y,z,r,iris='BD9953'):
 for s in [-1,1]:
  for dx,dy,dz,k,col in [(0,0,0,1.09,'142130'),(0,0,.24,.93,iris),(.04,0,.45,.64,'07111A'),(.24,.29,.72,.18,'FAFFFE')]:
   ball((x+dx*r,y+dy*r,s*(z+dz*r)),(r*k,r*k,r*k*.53),col,12,6)
def body(rows,c,n=24):
 global basecount,bodyuv
 a=A(rows);src=np.vstack([a[0],a,a[-1]]);refined=[]
 for k in range(len(a)-1):
  q,b,d,e=src[k:k+4]
  for t in (0,.25,.5,.75):
   refined.append(b+.5*t*(d-q+t*(2*q-5*b+4*d-e+t*(-q+3*b-3*d+e))))
 a=A(refined+[a[-1]])
 loft([(x,y,0,h,w) for x,y,h,w in a],c,n)
 basecount=len(pts)
 bodyuv=A([((x-a[0,0])/(a[-1,0]-a[0,0]),abs(j*2/n-1)*-1+1) for x,y,h,w in a for j in range(n)])
 if id=='shore_crab':
  bodyuv=A([((z/.68)+.5,(x+.27)/.51) for x,y,z in pts])

def skin(top,bottom):
 def paint(x,y,z):
  f=min(1,max(0,(.1-y)*1.45))
  return mix(top,bottom,f)*(.93+.07*y+random.uniform(-.032,.032))
 return paint
def predator(whale=False):
 top='3F6070' if whale else '255174'
 bot='B6CBD0' if whale else 'E2E9E4'
 if whale:
  rows=[(-.46,0,.012,.022),(-.38,0,.028,.026),(-.26,0,.046,.042),(-.1,0,.075,.065),(.07,0,.092,.083),(.2,0,.091,.09),(.31,-.006,.076,.086),(.42,-.006,.05,.068),(.48,-.005,.03,.042),(.5,-.004,.006,.01)]
 else:
  rows=[(-.4,0,.016,.015),(-.34,0,.022,.019),(-.21,0,.042,.036),(-.05,0,.065,.055),(.125,0,.079,.066),(.24,.001,.074,.062),(.33,0,.059,.053),(.395,.002,.042,.04),(.455,.009,.022,.024),(.51,.012,.002,.003)]
 body(rows,skin(top,bot),32)
 for s in [-1,1]:
  if whale:
   fin((-.42,0,0),(-.405,.018,s*.09),(-.53,.033,s*.149),.063,top)
   fin((.215,-.024,s*.067),(.164,-.066,s*.131),(.066,-.088,s*.181),.033,top,'849DA8')
   for j in range(6):
    path=[]
    for x,y,h,w in rows[4:9]:
     a=1.86+j*.18;path.append((x,y+h*cos(a),s*(w*sin(a)+.0008)))
    tube(path,[.0008]*5,'658188',5)
   tube([(.25,-.012,s*.09),(.32,-.006,s*.086),(.415,-.003,s*.071),(.48,-.002,s*.045),(.50,0,0)],[.002]*5,'233746')
  else:
   fin((.185,-.024,s*.047),(.145,-.057,s*.16),(-.028,-.083,s*.26),.058,top,'183C52')
   fin((-.156,-.03,s*.025),(-.18,-.045,s*.055),(-.22,-.047,s*.076),.025,top)
   for j in range(5):
    x=.205+j*.013;z=.066-j*.00075
    tube([(x,.022,s*(z-.004)),(x-.006,0,s*z),(x-.003,-.022,s*(z-.003))],[.0007,.0024,.0006],'172F3D')
   tube([(.335,-.028,s*.047),(.36,-.031,s*.038),(.39,-.028,s*.031),(.42,-.023,s*.016),(.43,-.02,0)],[.0008,.003,.003,.002,.001],'29232A')
   for j in range(7):
    x=.355+j*.008
    tube([(x,-.029+j*.0007,s*(.041-.0026*j)),(x,-.032+j*.0007,s*(.041-.0026*j))],[.0016,.0002],'E8E0CC',5)
 if whale:
  fin((-.235,.046,0),(-.24,.071,0),(-.282,.083,0),.031,top)
  eye(.262,.002,.09,.007,'5D5341')
 else:
  fin((-.005,.061,0),(-.008,.131,0),(-.078,.172,0),.056,top)
  fin((-.286,.027,0),(-.29,.043,0),(-.317,.05,0),.018,top)
  fin((-.385,.002,0),(-.431,.08,0),(-.553,.188,0),.046,top)
  fin((-.387,0,0),(-.421,-.058,0),(-.489,-.092,0),.038,top)
  eye(.363,.011,.048,.012,'68888B')
def puff():
 top='9D762B';bottom='F6EBCA'
 body([(-.34,0,.045,.036),(-.26,0,.073,.087),(-.15,0,.139,.133),(-.035,0,.191,.164),(.09,0,.21,.18),(.225,0,.187,.16),(.32,0,.14,.121),(.39,.006,.087,.08),(.433,.013,.031,.04)],skin(top,bottom),28)
 for s in [-1,1]:
  fin((-.31,0,0),(-.4,s*.065,0),(-.48,s*.11,0),.058,'997132','E2B658')
  fin((-.16,s*.12,0),(-.2,s*.19,0),(-.26,s*.20,0),.047,'B18E4F','F4D788')
  fin((.132,0,s*.152),(.088,.001,s*.226),(.014,-.034,s*.235),.04,'D4A644','F4DB92')
  for x,h,w in []:
   for j in range(6):
    a=.16+j*.31+x*.5
    ball((x,h*cos(a),s*w*sin(a)),(.011,.009,.01),'F6EBC4',7,4)
  ball((.423,.012+s*.014,0),(.019,.015,.046),'B38A55')
 eye(.272,.074,.127,.036)
def crab():
 top='545B36';joint='826540'
 body([(-.255,0,.014,.13),(-.2,0,.065,.226),(-.08,0,.107,.285),(.068,0,.109,.322),(.175,.005,.077,.271),(.219,0,.043,.175),(.222,0,.027,.04)],skin(top,'BEA679'),28)
 for s in [-1,1]:
  for j in range(4):
   x=.088-j*.089;u=.21-j*.133
   path=[(x,-.037,s*.148),(u,-.035,s*.34),(u+.018,.017,s*(.44-j*.016)),(u-.05,-.067,s*.515),(u-.094,-.173,s*.54)]
   tube(path,[.037,.033,.024,.018,.002],[top,joint,top,'A58854','30251A'],9)
   ball(path[2],(.026,.027,.026),'87754C',8,5)
  for j in range(5):
   x=.05+.028*j;z=.31-j*.012
   tube([(x,.024,s*z),(x+.045,.025,s*(z+.031))],[.021,.001],top)
  tube([(.126,-.032,s*.174),(.247,-.04,s*.34),(.354,.012,s*.295)],[.05,.062,.053],joint,10)
  ball((.369,.02,s*.237),(.091,.067,.104),'857348')
  for f in [-1,1]:
   tube([(.402,.02+f*.028,s*.21),(.46,.025+f*.043,s*.15),(.486,.019+f*.01,s*.093)],[.042,.022,.003],[joint,'C19C62','30281B'],9)
  tube([(.154,.04,s*.133),(.21,.088,s*.157)],[.023,.017],top)
 eye(.21,.09,.157,.03,'352F23')
def export(batch,filename):
 global pts,faces,colors,id
 D=dict(asset={'version':'2.0'},scene=0,scenes=[{'nodes':[]}],nodes=[],skins=[],meshes=[],materials=[],accessors=[],bufferViews=[],images=[],textures=[])
 buf=bytearray()
 def view(data):
  while len(buf)%4:buf.append(0)
  D['bufferViews'].append(dict(buffer=0,byteOffset=len(buf),byteLength=len(data)));buf.extend(data);return len(D['bufferViews'])-1
 def acc(a,kind='VEC3',ctype=5126):
  a=A(a,dtype={5126:'<f4',5123:'<u2'}[ctype]);entry=dict(bufferView=view(a.tobytes()),componentType=ctype,count=len(a),type=kind)
  if kind=='VEC3':entry.update(min=a.min(0).tolist(),max=a.max(0).tolist())
  D['accessors'].append(entry);return len(D['accessors'])-1
 def node(**kw):D['nodes'].append(kw);return len(D['nodes'])-1
 atlas=np.zeros((512,512,3),np.uint8)
 for i in range(4096):atlas[(i//64)*8:(i//64+1)*8,(i%64)*8:(i%64+1)*8]=[(i>>8)*17,(i>>4&15)*17,(i&15)*17]
 atlas=np.vstack((atlas,*[field(512,248,i) for i in range(4)],np.zeros((544,512,3),np.uint8)))
 D['images'].append(dict(bufferView=view(png(atlas)),mimeType='image/png',name='MarinePalette'))
 D['textures'].append(dict(source=0))
 for num,id in enumerate(batch):
  random.seed(id);pts=[];colors=[];faces=[]
  if id=='blue_shark':predator()
  elif id=='blue_whale':predator(True)
  elif id=='shore_crab':crab()
  elif id=='pufferfish':puff()
  else:species(id)
  p=A(pts,dtype=float);p-=.5*(p.min(0)+p.max(0));f=A(faces);col=A(colors)
  print(id,len(f),np.round(np.ptp(p,axis=0),3))
  assert len(f)<=20000
  n=np.zeros_like(p);a,b,c=p[f].transpose(1,0,2);fn=np.cross(b-a,c-a)
  for i in range(3):np.add.at(n,f[:,i],fn)
  n/=np.maximum(1e-10,np.linalg.norm(n,axis=1)[:,None])
  q=np.clip(np.round(col[f].mean(1)/17),0,15).astype(int)@A([256,16,1])
  pair,idx=np.unique(np.column_stack((f.ravel(),np.repeat(q,3))),axis=0,return_inverse=True)
  pts=p[pair[:,0]];normals=n[pair[:,0]];k=pair[:,1]
  uv=np.column_stack(((k%64+.5)/64,(k//64+.5)/64))
  uv[:,1]*=.25
  mask=pair[:,0]<basecount
  uv[mask]=(np.clip(bodyuv[pair[mask,0]],0,1)*A([502,238])+A([5,517+248*num]))/A([512,2048])
  bones=[0,-.145,-.28,-.398]
  def name(j):return id+'_Spine'+str(j)
  joints=[node(name=name(j),translation=[x-(bones[j-1] if j else 0),0,0]) for j,x in enumerate(bones)]
  for j in range(3):D['nodes'][joints[j]]['children']=[joints[j+1]]
  mat=np.tile(np.eye(4),(4,1,1));mat[:,3,0]=-A(bones)
  D['skins'].append(dict(joints=joints,inverseBindMatrices=acc(mat.reshape(4,16),'MAT4'),skeleton=joints[0]))
  t=np.interp(-pts[:,0],-A(bones),np.arange(4));j=np.minimum(2,t.astype(int));z=np.zeros(len(j))
  index=ids.index(id)
  if index in [60,61,62,63,64,125,127]:t=np.clip((abs(pts[:,2])/max(abs(pts[:,2]))-.21)*3.7,0,3)
  if index in [45,46,47,48,49,142,143,147]:t=np.clip(1.45-pts[:,1]*3/np.ptp(pts[:,1]),0,3)
  if index in [55,56,68,69,70,71,72,117,118,139]:t=np.clip((pts[:,0]/np.ptp(pts[:,0])+.02)*6,0,3)
  j=np.minimum(2,t.astype(int))
  attrs=dict(POSITION=acc(pts),NORMAL=acc(normals),TEXCOORD_0=acc(uv,'VEC2'),JOINTS_0=acc(np.column_stack((j,j+1,z,z)),'VEC4',5123),WEIGHTS_0=acc(np.column_stack((1-t+j,t-j,z,z)),'VEC4'))
  D['materials'].append(dict(name=id+'_skin',doubleSided=True,pbrMetallicRoughness=dict(baseColorTexture={'index':0},metallicFactor=0,roughnessFactor=.62)))
  D['meshes'].append(dict(name=id,primitives=[dict(attributes=attrs,indices=acc(idx.ravel(),'SCALAR',5123),material=num)]))
  mesh=node(name=id,mesh=num,skin=num)
  D['scenes'][0]['nodes'].append(node(name='Rig_'+id,children=[mesh,joints[0]],translation=[num%5*1.6,0,num//5*1.6]))
 while len(buf)%4:buf.append(0)
 D['buffers']=[dict(byteLength=len(buf))]
 meta=json.dumps(D,separators=(',',':')).encode()
 meta+=b' '*(-len(meta)%4)
 with open(filename+'.glb','wb') as file:file.write(struct.pack('<4sIIII',b'glTF',2,28+len(meta)+len(buf),len(meta),0x4E4F534A)+meta+struct.pack('<II',len(buf),0x004E4942)+buf)
first=['blue_shark','blue_whale','pufferfish','shore_crab']
export(first,'CoastRefined')
