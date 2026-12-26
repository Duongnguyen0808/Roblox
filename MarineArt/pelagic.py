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

def smooth(a,steps):
 a=A(a,float);b=np.vstack((a[0],a,a[-1]));rows=[]
 for j in range(len(a)-1):
  p,q,r,s=b[j:j+4]
  for k in range(steps):
   t=k/steps;rows.append(q+.5*t*(r-p+t*(2*p-5*q+4*r-s+t*(-p+3*q-3*r+s))))
 return A(rows+[a[-1]])
def rings(grid):
 st=len(pts);n=len(grid[0])
 for i,row in enumerate(grid):
  for j,(p,u,v) in enumerate(row):
   pts.append(p);colors.append([u/1024,v/1024])
   if i:
    a=st+(i-1)*n+j;b=st+(i-1)*n+(j+1)%n
    faces.extend([(a,b,a+n),(b,b+n,a+n)])
 for j in range(1,n-1):
  last=st+(len(grid)-1)*n
  faces.extend([(st,st+j+1,st+j),(last,last+j,last+j+1)])
def shark():
 # Tail stock, trunk, shoulder, jaw, rostrum: x, centre, dorsal height, ventral depth, beam
 rows=smooth([[-.399,.012,.003,.004,.003],[-.375,.009,.014,.014,.009],[-.339,.004,.017,.017,.014],[-.292,0,.021,.021,.018],[-.22,-.002,.031,.03,.026],[-.139,-.002,.043,.044,.035],[-.039,0,.055,.056,.045],[.072,.002,.063,.066,.052],[.16,.002,.066,.065,.054],[.219,.003,.064,.06,.052],[.274,.004,.058,.055,.05],[.32,.005,.05,.05,.046],[.359,.006,.042,.042,.041],[.39,.007,.035,.037,.036],[.411,.008,.030,.03,.031],[.429,.009,.023,.02,.026],[.451,.011,.016,.013,.019],[.475,.011,.009,.008,.011],[.492,.01,.0035,.003,.0045],[.496,.009,.0006,.0006,.0007]],4)
 grid=[]
 for x,y,h,d,w in rows:
  row=[]
  for j in range(48):
   a=2*pi*j/48;u=cos(a);v=sin(a)
   # flatter under the jaw, soft lateral keel and a recess for the orbit
   yy=y+u*(h if u>=0 else d)
   zz=w*v*(1+.035*np.exp(-((u-.014)/.17)**2))
   zz*=1-.073*np.exp(-((x-.369)/.016)**2-((yy-.009)/.015)**2)
   if x>.332 and u<0: yy+=.0028*np.exp(-((x-.412)/.012)**2)*u
   row.append(((x,yy,zz),12+(x+.4)/.9*1000,12+min(j,48-j)/24*484))
  grid.append(row)
 rings(grid)
 # Foil contours: span, leading and trailing coordinates, camber axis, thickness.
 def foil(stations,kind,sgn,mode=0):
  grid=[];r=smooth(stations,3)
  for k,(span,lead,trail,y,th) in enumerate(r):
   row=[];t=k/(len(r)-1)
   for j in range(18):
    angle=2*pi*j/18;u=cos(angle);v=sin(angle)
    x=(lead+trail)/2+max(.0004,lead-trail)*u*.5
    z=th*v*(1+.24*u)
    if kind=='side':p=(x,y+sgn*z,sgn*span)
    else:p=(x,sgn*span,y-sgn*z)
    row.append((p,14+(.5+.5*u)*992,523+min(1,t)*197+(78 if mode and v*sgn<0 else 0)))
   grid.append(row)
  rings(grid)
 foil([(.045,.058,-.084,0,.011),(.059,.051,-.083,0,.01),(.071,.046,-.057,0,.009),(.093,.029,-.044,0,.007),(.122,.001,-.041,0,.005),(.144,-.026,-.043,0,.0026),(.149,-.038,-.041,0,.0004)],'vertical',1)
 foil([(.009,-.232,-.284,0,.004),(.03,-.244,-.265,0,.003),(.043,-.264,-.266,0,.0004)],'vertical',1)
 foil([(.01,-.245,-.302,0,.004),(.026,-.259,-.283,0,.0025),(.039,-.279,-.281,0,.0003)],'vertical',-1)
 foil([(-.004,-.333,-.423,0,.008),(.016,-.342,-.412,0,.011),(.036,-.37,-.426,0,.009),(.063,-.397,-.445,0,.007),(.103,-.443,-.479,0,.005),(.14,-.494,-.512,0,.003),(.146,-.503,-.51,0,.002),(.151,-.51,-.531,0,.002),(.17,-.542,-.558,0,.0015),(.179,-.565,-.568,0,.0002)],'vertical',1)
 foil([(-.011,-.351,-.411,0,.008),(.009,-.354,-.412,0,.009),(.042,-.39,-.429,0,.006),(.077,-.437,-.461,0,.004),(.099,-.479,-.482,0,.0003)],'vertical',-1)
 for s in (-1,1):
  foil([(.028,.242,.096,-.019,.011),(.054,.224,.113,-.022,.01),(.082,.209,.109,-.029,.008),(.129,.182,.088,-.043,.0068),(.18,.143,.065,-.058,.0052),(.223,.095,.042,-.066,.0037),(.255,.05,.019,-.065,.002),(.277,.003,.001,-.056,.0003)],'side',s,1)
  foil([(.012,-.101,-.182,-.031,.006),(.034,-.116,-.17,-.04,.006),(.061,-.15,-.184,-.049,.003),(.073,-.181,-.184,-.05,.0004)],'side',s,1)
  # Elliptical eye cap follows the slope of the head
  eye=[]
  for i in range(11):
   a=pi*i/10;row=[]
   for j in range(20):
    q=2*pi*j/20;u=-cos(a);v=sin(a)*cos(q);h=sin(a)*sin(q)
    row.append(((.369+u*.0126,.009+v*.0111,s*(.0392+h*.0053-u*.002)),160+u*88,910-v*88))
   if s<0:row.reverse()
   eye.append(row)
  rings(eye)
def maps():
 rng=np.random.default_rng(1067)
 y,x=np.mgrid[0:1024,0:1024].astype(float)
 grain=rng.normal(size=x.shape)
 def noise(step):
  grid=rng.normal(size=(1024//step+2,1024//step+2))
  a=(x/step).astype(int);b=(y/step).astype(int)
  i=x/step-a;j=y/step-b
  return (grid[b,a]*(1-i)+grid[b,a+1]*i)*(1-j)+(grid[b+1,a]*(1-i)+grid[b+1,a+1]*i)*j
 cloud=noise(42)*.54+noise(18)*.26+noise(7)*.19
 def grad(t,stops):
  return np.stack([np.interp(t,[a for a,b in stops],[rgb(b)[j] for a,b in stops]) for j in range(3)],2)
 def mask(t,w):return np.exp(-(t/w)**2)
 X=(x-12)*.0009-.4
 V=(y-12)/484
 border=.58+.024*np.sin(X*12)+.048*mask(X-.38,.11)-.02*mask(X-.15,.048)
 T=V-border+.59+.008*cloud+.0018*grain
 table=[(0,'102A42'),(.21,'133651'),(.37,'215077'),(.455,'326D93'),(.526,'5186A3'),(.566,'7CA2B5'),(.594,'AEC3C7'),(.614,'D0DBD8'),(.73,'E4E7DC'),(1,'D7DDD2')]
 body=grad(T,table)
 h=grain*1.1
 light=cloud*6+grain*2.8
 line=V-(.454+.019*np.sin(9*X)+.012*np.cos(13*X))
 light+=mask(line,.0027)*6*(X<.218)
 # shadow and reflected light along each branchial slit
 for j in range(5):
  u=(V-.49)/(.122-.007*j)
  z=X-(.233+j*.012+.004*u*u-.0015*u)
  fade=np.clip((1-u**2)*3,0,1)
  light-=fade*(mask(z,.0013)*84+mask(z,.004)*25)
  light+=fade*mask(z-.002,.0018)*29
  h-=mask(z,.002)*fade*23
 # Crescent mouth turning under the pointed snout
 dist=X-(.338+.085*(1-np.exp(-6.9*np.maximum(V-.64,0))))
 fade=np.clip((V-.63)*48,0,1)
 light-=fade*(mask(dist,.0022)*138+mask(dist,.005)*38)
 light+=mask(dist-.004,.0026)*fade*15
 h-=mask(dist,.0028)*fade*18
 light-=mask(X-.441,.005)*mask(V-.72,.024)*130
 light-=mask(X-.37,.016)*mask(V-.474,.094)*36
 light+=mask(X-.37,.014)*mask(V-.385,.018)*18
 # sensory pores and subtle healed scratches
 for j in range(86):
  cx=int(rng.uniform(898,993));cy=int(rng.uniform(238,415))
  light[cy:cy+2,cx:cx+2]-=rng.uniform(14,46)
 for j in range(18):
  cx=int(rng.uniform(130,674));cy=int(rng.uniform(116,279))
  for k in range(int(rng.uniform(5,27))):
   light[cy+k//3,cx+k]+=rng.uniform(5,18)
 base=body+light[:,:,None]
 rough=183+cloud*10+grain*5
 fin=(y>=508)&(y<812)
 span=np.clip((y-523)/197,0,1)
 fc=grad(span,[(0,'316689'),(.25,'25516A'),(.85,'1A3C57'),(1,'142B40')])
 base[fin]=fc[fin]+(cloud*6+grain*3+mask(x-995,41)*18+mask(x-19,19)*16)[fin,None]
 rad=np.sqrt(((x-160)/88)**2+((y-910)/88)**2)
 angle=np.arctan2(y-910,x-160)
 ec=grad(rad,[(0,'030C13'),(.46,'061320'),(.49,'5C726F'),(.68,'889184'),(.75,'2A3E42'),(.83,'0A202B'),(.94,'172F42'),(1,'48667B')])
 ec+=(mask(rad-.61,.105)*(np.sin(66*angle)*14+grain*6))[:,:,None]
 ec+=(mask(x-184,14)*mask(y-882,8)*184+mask(x-194,4)*mask(y-876,4)*63)[:,:,None]
 eye=y>=812
 base[eye]=ec[eye];rough[eye]=np.clip(54+rad[eye]*41,58,145);h[eye]=0
 dy,dx=np.gradient(h)
 normal=np.stack([-dx*.049,dy*.049,np.ones_like(dx)],2)
 normal/=np.linalg.norm(normal,axis=2)[:,:,None]
 orm=np.stack([np.full_like(x,255),rough,np.zeros_like(x)],2)
 return [np.clip(m,0,255).astype('uint8') for m in (base,(normal+1)*127.5,orm)]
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
 for i,tex in enumerate(maps()):
  name=['SharkSkin','Denticles','SkinRoughness'][i]
  data=png(tex);open(name+'.png','wb').write(data)
  D['images'].append(dict(bufferView=view(data),mimeType='image/png',name=name))
  D['textures'].append(dict(source=i))
 for num,id in enumerate(batch):
  random.seed(id);pts=[];colors=[];faces=[]
  shark()
  p=A(pts,dtype=float);p-=.5*(p.min(0)+p.max(0));f=A(faces);col=A(colors)
  print(id,len(f),np.round(np.ptp(p,axis=0),3))
  assert len(f)<=20000
  n=np.zeros_like(p);a,b,c=p[f].transpose(1,0,2);fn=np.cross(b-a,c-a)
  for i in range(3):np.add.at(n,f[:,i],fn)
  n/=np.maximum(1e-10,np.linalg.norm(n,axis=1)[:,None])
  pts=p;uv=col;idx=f.ravel();normals=n
  assert np.isfinite(n).all() and uv.min()>=0 and uv.max()<=1 and np.linalg.norm(n,axis=1).min()>.97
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
  D['materials'].append(dict(name=id+'_skin',normalTexture={'index':1,'scale':.78},doubleSided=True,pbrMetallicRoughness=dict(baseColorTexture={'index':0},metallicFactor=0,roughnessFactor=1,metallicRoughnessTexture={'index':2})))
  D['meshes'].append(dict(name=id,primitives=[dict(attributes=attrs,indices=acc(idx.ravel(),'SCALAR',5123),material=num)]))
  mesh=node(name=id,mesh=num,skin=num)
  D['scenes'][0]['nodes'].append(node(name='Rig_'+id,children=[mesh,joints[0]],translation=[num%5*1.6,0,num//5*1.6]))
 while len(buf)%4:buf.append(0)
 D['buffers']=[dict(byteLength=len(buf))]
 meta=json.dumps(D,separators=(',',':')).encode()
 meta+=b' '*(-len(meta)%4)
 with open(filename+'.glb','wb') as file:file.write(struct.pack('<4sIIII',b'glTF',2,28+len(meta)+len(buf),len(meta),0x4E4F534A)+meta+struct.pack('<II',len(buf),0x004E4942)+buf)
export(['blue_shark'],'PelagicBlue')
