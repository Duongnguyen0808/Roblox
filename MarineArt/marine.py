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
 loft([(x,y,0,h,w) for x,y,h,w in rows],c,n)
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
  for x,h,w in [(-.15,.139,.133),(-.035,.191,.164),(.09,.21,.18),(.225,.187,.16)]:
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
 eye(.21,.09,.157,.024,'352F23')
fishdata={
0:('D95019','FF9D39',.185,.097),1:('4C756E','DFE8E4',.074,.049),2:('285A70','E3ECE5',.093,.05),3:('32647F','DDE8E8',.104,.062),4:('687776','E4E1CD',.117,.085),5:('154693','437BC7',.237,.087),6:('E5AE09','FFDE41',.266,.075),7:('E4BB46','FBEDC9',.263,.077),8:('134985','459EE2',.205,.095),9:('877960','D6CAA4',.12,.11),10:('6B6639','CEB87E',.12,.077),11:('548485','DCE7DF',.047,.038),12:('355456','E1E4DE',.089,.051),13:('48664A','DCDACD',.069,.04),14:('2E717B','C6D6D6',.107,.06),
30:('173851','CBDBD6',.148,.106),31:('153858','C4D4DA',.139,.1),33:('943E2D','F1CFAC',.197,.129),34:('213D50','C5D3CE',.105,.06),35:('466C76','CDDAD6',.072,.055),36:('148778','65D4B7',.184,.099),37:('254883','4974B2',.248,.088),38:('DD3815','F5991D',.218,.078),39:('A73536','F7C7B8',.17,.089),40:('725537','BA9B72',.183,.129),41:('128486','ECD744',.146,.075),42:('194D68','C1D0CB',.088,.069),44:('144280','29A398',.161,.096),74:('5D5042','946B55',.214,.181),103:('143966','C2D1CA',.098,.07),104:('144570','DEDECE',.107,.067),112:('291D1C','583E33',.233,.17),113:('332425','67463C',.215,.12),116:('36483E','98B9B7',.153,.102),130:('444C50','938573',.21,.155)}
def tele(i):
 top,bot,H,W=fishdata[i];roundtail=i in (0,9,10,33,36,37,38,40,44,74,112,113,116,130)
 edge={5:'F3C52B',31:'FFCE24',36:'E7968F',38:'204FA0',41:'E8C22D',37:'ECD36A'}.get(i,top)
 def paint(x,y,z):
  v=skin(top,bot)(x,y,z)
  if i==0:
   a=min(abs(x-q-.015*sin(4*y)) for q in [-.235,.044,.249])
   if a<.054:return 'F6F2DF' if a<.036 else '271F1F'
  if i==5 and x<-.243:return 'FFCB25'
  if i==5 and abs(y-.33-.32*sin(8*x))<.23:return '111D38'
  if i==7 and (abs(x-.31+.053*y)<.033 or abs(x+.14)<.041):return '232320'
  if i in [14,35,38,9,10,41] and y>-.08 and cos(x*(48 if i==38 else 80)+1.9*y)>.49:return '252B36' if i==38 else mix(top,'121A23',.46)
  if i==33 and cos(58*x+2*y)>.15:return 'FAD9B3'
  if i==37 and sin(y*25-6*x)>.04:return 'E2BC3D'
  if i==44 and sin(x*35+4*sin(y*5))>.23:return 'ED8323'
  if i in [40,74,4] and random.random()<.13:return mix(top,'362726',.56)
  return v
 def rad(x):
  return .06+.95*max(0,1-((x-.096)/(.356 if x>.096 else .51))**2)**(.47 if i in [40,41,112,74,130] else .74)
 body([(x,.003,rad(x)*H,rad(x)*W) for x in np.linspace(-.33,.45,42)],paint,24)
 for s in [-1,1]:
  if roundtail:
   if s==1:loft([(-.48,0,0,.104,.002),(-.464,0,0,.132,.009),(-.441,0,0,.137,.012),(-.384,0,0,.094,.017),(-.287,0,0,.044,.021)],lambda x,y,z:edge if x<-.46 else top,18)
  else:fin((-.308,0,0),(-.34,s*.083,0),(-.464,s*(.214 if i in (30,31,103,104) else .153),0),.055,top,edge)
  span=.44 if i==42 else .17 if i==33 else .079
  fin((.172,-.014,s*W*.9),(.085,-.051,s*(W+span*.6)),(-.26 if i==42 else -.054,-.073,s*(W+span)),.046,top,edge)
  tube([(.235,H*.41,s*.84*W),(.192,0,s*W),(.22,-H*.59,s*.78*W)],[.001,.005,.001],'4A3835')
  tube([(.37,-.016,s*.55*W),(.414,-.021,s*.33*W),(.45,-.012,0)],[.001,.003,.001],'372123')
  if i in [112,113,35]:
   for j in range(6):
    x=.374+j*.012;z=s*W*(.55-.065*j)
    tube([(x,-.017,z),(x-.005,-.046,z)],[.004,.0006],'EBDCBC')
  if i in (30,31,14):
   for j in range(6):
    x=-.12-j*.03;y=s*H*rad(x);fin((x,y,0),(x-.01,y+.015*s,0),(x-.022,y+.02*s,0),.01,'CBAB32')
 if i in (33,74,103,10,37,6,7,40,130):
  for j in range(13):
   x=.212-.032*j;y=H*rad(x)*.91
   h=(.212 if i in (103,33) else .065)*(.72+.28*sin(j*.29))
   fin((x,y,0),(x-.045,y+h*.72,0),(x-.094,y+h,0),.014 if i in (33,74) else .066,top,edge)
 else:fin((.036,H*.9,0),(-.009,H+.112,0),(-.106,H+.129,0),.106,top,edge)
 fin((-.1,-H*.78,0),(-.15,-H-.027,0),(-.23,-H-.044,0),.065,top,edge)
 if i in (34,103,104):tube([(.375,.015,0),(.53,.02,0),(.88 if i==34 else .781,.026,0)],[.033,.016,.001],top,12)
 if i==103:
  for j in range(10):
   x=.14-j*.037
   fin((x,.058,0),(x-.019,.219,0),(x-.048,.285-.008*j,0),.056,'154980','2876AE')
 if i==112:
  tube([(.163,.194,0),(.25,.321,0),(.39,.34,0),(.51,.25,0)],[.012,.009,.006,.005],top);ball((.51,.25,0),(.024,)*3,'BDFFE8')
 eye(.319,H*.28,W*rad(.319)*.94,.024 if H<.145 else .036,'93DB45' if i==116 else 'CDAC65')
def longbody(i):
 top,bot={65:('494331','B09E50'),66:('1157A7','EBB731'),67:('494C51','A6AFA6'),109:('554F46','968674'),111:('96A9BC','E3EAF0'),114:('111927','34414B'),115:('231925','453342'),140:('18415E','63B4BB'),141:('315051','ACA97B'),148:('8A97B2','F1EFF1')}[i]
 oar=i in (111,148);h=.064 if oar else .046 if i!=141 else .07
 def curve(x):return .031*sin(9*x-.6)
 rows=[]
 for j in range(35):
  x=-.66+j*.034;v=(j/34)**.65
  if j>31:v*=1-(j-31)*.265
  if i==115 and 27<=j<=32:v*=2.6
  rows.append((x,curve(x),.002+h*v,.002+(.016 if oar else .045)*v))
 body(rows,skin(top,bot))
 for j in range(2,32,2):
  x,y,r,w=rows[j];col='E15339' if oar else 'F7C943' if i==66 else top
  fin((x,y+r*.85,0),(x-.032,y+r+.028,0),(x-.056,y+r+.027,0),.043,col)
 if oar or i in (140,141):
  for j in range(4):tube([(.34,.039,.003*j),(.276,.19,.012*j),(.086+j*.043,.215+j*.016,.014*j)],[.007,.005,.001],col)
 if i in (114,140):
  for s in [-1,1]:
   for x,y,r,w in rows[3:32:2]:ball((x,y-r*.36,s*w),(.005,)*3,'68F8DB',6,4)
 if i==109:
  for j in range(6):ball((.28-j*.018,.003,0),(.008,.053,.051),'724538',9,5)
 eye(.392,curve(.392)+.015,.038,.014)
def large(i):
 whale=i in (119,120,121,122,123,124,126,131,132,133,134,136,144,145,146)
 col={90:'566C74',91:'56655D',92:'224D67',93:'365969',94:'907C54',95:'687771',96:'78807B',97:'727B79',98:'A39A55',100:'957654',101:'C3A46A',102:'756D5D',105:'C6807F',106:'344F5E',107:'61584B',108:'534B47',110:'524F49',119:'283940',120:'635E5A',121:'758391',122:'E0E4DA',123:'4A585F',124:'65706F',126:'988F7F',128:'3C4E56',129:'445749',131:'404A49',132:'2E4E60',133:'5C605F',134:'615446',135:'495C66',136:'111823',138:'133F50',144:'312F31',145:'20242B',146:'20232B'}[i]
 bot='F5EFE3' if i in (135,136,95,92) else 'C1C5BC'
 heavy=i in (97,106,107,108,110,119,120,124,128,135,144,145)
 H=.116 if heavy else .086;W=.097 if heavy else .073
 bulky=i in (106,107,108,120,122,126,144,145)
 def shape(x):
  if x<.15:return .15+.85*((x+.44)/.59)**.77
  return max(.008,1-((x-.15)/.355)**(4 if bulky else 1.65))**(.32 if bulky else .72)
 def paint(x,y,z):
  if i==91 and y>0 and sin(85*x+3*y)>.52:return '283636'
  if i in (101,106,121,124,145) and random.random()<.108:return '4F3924' if i in (101,121) else 'B7BFBA'
  if i==136:return '101924' if y>-.48 else 'F4F0DD'
  return skin(col,bot)(x,y,z)
 body([(x,0,H*shape(x),W*shape(x)) for x in np.linspace(-.44,.503,41)],paint,28)
 tip='14202A' if i==95 else 'F3E9D5' if i in (96,102) else col
 for s in [-1,1]:
  if whale:
   fin((-.412,0,0),(-.432,.008,s*.09),(-.55,.023,s*.18),.062,col,tip)
  else:fin((-.416,0,0),(-.449,.091*s,0),(-.94 if s>0 and i==93 else -.552,.228*s if s>0 else -.134,0),.048,col,tip)
  span=.31 if i==119 else .199
  fin((.194,-H*.31,s*W*.7),(.137,-.078,s*.15),(-.12 if i==119 else .024,-.112,s*span),.064,col,tip)
  if not whale or i in (131,132,134,129):fin((-.163,-.035,s*.041),(-.19,-.075,s*.074),(-.253,-.092,s*(.18 if i in (131,132,134,129) else .084)),.034,col)
  if not whale and i not in (129,138):
   for j in range(5):
    x=.191+.016*j;z=W*shape(x)
    tube([(x,H*.29,s*z*.96),(x-.004,0,s*z),(x,-H*.29,s*z*.96)],[.0006,.0023,.0006],'1F2324')
  if i==136:ball((.293,.031,s*.067),(.049,.018,.009),'F9F6EC')
  if i in [119,123]:
   for j in range(5):
    a=2+j*.19;tube([(x,cos(a)*H*shape(x),sin(a)*W*s*shape(x)) for x in np.linspace(.03,.445,9)],[.0014]*9,'57636A',5)
  path=[(x,-.028,s*W*shape(x)*.895) for x in np.linspace(.31,.446,9)]
  tube(path,[.0023]*9,'241C20')
  if i in (128,129,131,134,135,138):
   for x,y,z in path:tube([(x,y+.003,z),(x+.003,y-.009,z)],[.0045,.0004],'ECDDBA',6)
  if i==100:tube([(.418,-.019,s*.021),(.436,-.076,s*.028)],[.004,.001],col)
 if i not in (121,122,126,144,145,131,134):
  x=-.244 if i in (119,120,123) else -.12 if i in (100,101) else .008
  h=.25 if i==136 else .04 if x<-.2 else .112
  fin((x,H*shape(x)*.89,0),(x-.032,H*shape(x)+h*.87,0),(x-.092,H*shape(x)+h,0),.065,col,tip)
 if i==120:ball((.29,.029,0),(.21,.099,.096),col,24,12)
 if i==90:
  ball((.383,0,0),(.084,.04,.228),col,22,9);eye(.395,.008,.224,.013)
 else:eye(.33,H*.13,W*shape(.33),.009 if whale else .013,'785F42')
 if i in (94,105,121,129,131,132,134):
  length={94:.92,105:.664,121:1.03}.get(i,.639)
  tube([(.327,.02,0),(.48,.014,0),(length,.013,0)],[.047,.012 if i==121 else .031,.001 if i in (121,105) else .012],'E9D9B6' if i==121 else col,14)
  if i==94:
   for j in range(14):
    for s in [-1,1]:tube([(.5+j*.029,.015,0),(.51+j*.029,.015,s*.052)],[.005,.0002],'E6DCBC',5)
 if i in (106,107,108):ball((.481,-.015,0),(.019,.036,.065),'34292A')
def spiral(x,y,z,r,c):
 path=[];width=[]
 for j in range(74):
  a=j*.176;d=r*(.07+.93*(j/73)**2)
  path.append((x+d*cos(a),y+d*sin(a),z))
  width.append(.015+d*.35)
 tube(path,width,[c if j%5 else '7C4833' for j in range(74)],14)
def shell(i):
 c={17:'321736',18:'DFCEA7',21:'26364D',22:'A7A093',23:'C88056',24:'CD6856',25:'DAB281',26:'A39369',27:'E1D6C3',52:'99974F',54:'EAD6B7',149:'A89066'}[i]
 if i in (25,54,149):
  spiral(-.09,.07,0,.263,c)
  if i==149:return
  if i==25:ball((.03,-.19,0),(.4,.087,.149),'716341')
  for j in range(2 if i==25 else 16):
   a=2*pi*j/(2 if i==25 else 16);z=cos(a)*.078
   tube([(.155,-.054,z),(.301,-.055+sin(a)*.076,z),(.438+.043*sin(3*a),.067 if i==25 else -.124+sin(a)*.14,z*1.6)],[.019,.012,.004],'AE8060',6)
  return
 if i in (26,27):
  for j in range(4 if i==27 else 1):
   x=.219*cos(pi*j/2) if i==27 else 0;z=.199*sin(pi*j/2) if i==27 else 0;r=.179 if i==27 else .363
   tube([(x,-.15,z),(x,-.066,z),(x,.107,z),(x,.129,z)],[r,r*.92,r*.48,r*.31],[c,'89796A',c,'423731'],19)
   for k in range(12):
    a=k*pi/6;u=cos(a);v=sin(a)
    tube([(x+u*r,-.15,z+v*r),(x+u*r*.47,.11,z+v*r*.47)],[.014,.005],'ECE0C6')
  return
 h={17:.261,18:.043,21:.122,22:.093,23:.163,24:.087,52:.286}[i];w=.196 if i==21 else .347
 ball((0,0,0),(.389,h,w),c,32,18)
 if i==17:
  for j in range(240):
   a=j*2.39996;v=j/120-1;r=sqrt(1-v*v);p=A([.377*r*cos(a),h*v,.338*r*sin(a)])
   tube([p,p*random.uniform(1.22,1.65)],[.012,.0006],'572649',5)
 elif i==52:
  for j in range(18):
   a=j*pi/9;path=[]
   for q in range(32):
    t=q*.046+.135;u=a+.081*sin(q*.81+j)
    path.append((.39*sin(t)*cos(u),h*cos(t),w*sin(t)*sin(u)))
   tube(path,[.021]*32,'B3AC6D',7)
 else:
  for j in range(5 if i==18 else 25):
   a=2*pi*j/(5 if i==18 else 25);path=[]
   for k in range(14):
    t=k*.118
    path.append((.389*sin(t)*cos(a),h*cos(t)+.002,w*sin(t)*sin(a)))
   tube(path,[.009]*14,'F2DABA' if i!=21 else '485878',5)
  if i==24:
   for j in range(13):
    a=j*.24-1.45;ball((.367*cos(a),0,.347*sin(a)),(.057,.024,.05),'E79775',10,5)
  if i==22:
   for j in range(26):
    a=j*pi/13;ball((.358*cos(a),.017,.315*sin(a)),(.064,.023+random.random()*.017,.056),'BEB3A5',8,4)
def star(i):
 c={19:'D86837',87:'804463',88:'AE633C',89:'845535'}[i];count={19:5,87:14,88:10,89:5}[i]
 ball((0,0,0),(.145,.064,.145),c)
 for j in range(count):
  a=j*2*pi/count;v=A([cos(a),0,sin(a)]);side=A([-sin(a),0,cos(a)])
  path=[v*.105*k+side*.032*sin(k*1.36)+A([0,.019*sin(k),0]) for k in range(6)]
  tube(path,[.102,.096,.079,.057,.034,.003] if i==19 else [.044,.043,.038,.029,.022,.005],c,10)
  for k in range(1,10):
   p=v*.049*k+side*.032*sin(k*.68)
   if i==19:ball(p+[0,.101-.009*k,0],(.013,)*3,'E8B471',7,4)
   else:
    for s in [-1,1]:
     d=side*s*(.104 if i==89 else .052)
     tube([p,p+d*.52+[0,.049,0],p+d+v*.048+[0,.13 if i==87 else .018,0]],[.013,.008,.001],'EFAC65' if i==87 else c,6)
def animal(i):
 if i in [20,83,84,85,86]:
  c={20:'604532',83:'805395',84:'3268B4',85:'C62724',86:'594938'}[i]
  ball((0,0,0),(.43,.105,.129),c,18,12)
  for s in [-1,1]:
   for j in range(14):
    x=j*.05-.325
    if i==84:
     if j%5==0:
      for k in range(7):tube([(x,.014,s*.074),(x-.04,.053,s*.182),(x-.18+.028*k,.045,s*(.266+.014*k))],[.022,.014,.002],['507DC1','D6DFDD','153AAE'])
    elif i==20:ball((x,.079,s*.045),(.018,.038,.016),'856244',8,4)
    else:fin((x,.015,s*.069),(x,.151,s*.143),(x-.032,.088+.075*sin(j),s*.22),.063,c,'E9B947' if i!=86 else '75683C')
   if i!=20:tube([(.294,.058,.051*s),(.329,.173,.063*s),(.365,.19,.068*s)],[.023,.017,.004],c)
 elif i in (43,73):
  c='BD882B' if i==43 else '89933B'
  path=[(-.25+.119*cos(j*.37),-.261+.119*sin(j*.37),0) for j in range(16)]+[(-.09,-.247,0),(-.005,-.156,0),(.051,.012,0),(-.011,.204,0),(.083,.343,0),(.173,.332,0),(.311,.255,0)]
  tube(path,[.007+j*.002 for j in range(16)]+[.05,.073,.113,.054,.072,.049,.029],c,14)
  eye(.122,.348,.052,.016)
  for j in range(10):
   x=.003-.013*j;y=.21-.052*j
   fin((x,y,0),(x-.104,y+.028,0),(x-(.24 if i==73 else .114),y+.103,0),.027,c,'DAB44B')
 elif i in (50,51,53):
  if i==50:
   tube([(0,-.241,0),(0,.023,0)],[.17,.20],'AA4436',22)
   for j in range(48):
    a=j*2.4;v=A([cos(a),0,sin(a)]);tube([v*.163,v*.191+[0,.14,0],v*random.uniform(.13,.34)+[0,random.uniform(.23,.37),0]],[.019,.014,.008],['B35843','D4877A','EFC8A5'])
  else:
   c='DF7446' if i==51 else 'A63556'
   tube([(0,-.385,0),(0,.37,0)],[.038,.006],c)
   for s in [-1,1]:
    for j in range(18):
     y=-.29+j*.034;x=s*(.14 if i==51 else .369)*sin((j+1)*.16)**.67
     tube([(0,y,0),(x*.6,y+.036,.014),(x,y+.093,0)],[.014,.01,.003],c)
     if i==53:
      for q in range(2,7):tube([(x*q/7,y+.014*q,0),(x*q/7+.04*s,y+.174,0)],[.006,.002],'C95062',5)
def drifter(i):
 c={45:'B1C8E3',46:'B0D9D6',47:'D99766',48:'427EC9',49:'7BA4BB',142:'B75733',143:'6A83CC',147:'C4886B'}[i]
 if i==147:
  for j in range(33):
   x=-.55+.033*j
   ball((x,.084,.023*sin(j)),(.039,.04,.033),c,9,5)
   tube([(x,.084,0),(x-.041,-.024,.054*sin(j)),(x-.168,-.078-.09*sin(j)**2,0)],[.007,.005,.001],'E4D8B3')
  return
 w=.16 if i==46 else .273
 ball((0,.104,0),(w,.051 if i in (48,143) else .254 if i==49 else .14,w),c,24,14)
 if i==143:fin((0,.123,0),(.016,.267,0),(.135,.246,0),.213,'5464DA','B86AC2')
 if i==46:tube([(0,-.05,0),(0,.174,0)],[.19,.18],c,4)
 if i==45:
  for j in range(4):ball((.093*cos(j*pi/2),.224,.093*sin(j*pi/2)),(.041,.012,.041),'D8B9E2',9,5)
 if i==49:
  for j in range(8):
   a=j*pi/4;tube([(.273*cos(a)*sin(k*.15),.104+.254*cos(k*.15),.273*sin(a)*sin(k*.15)) for k in range(22)],[.007]*22,'ACF0E5')
  return
 n=46 if i==142 else 16 if i==46 else 28
 for j in range(n):
  a=2*pi*j/n;length=(.214 if i in (45,48) else .683 if i in (142,46,143) else .477)*random.uniform(.57,1.18)
  path=[]
  for k in range(14):
   t=k/13;r=w*(.91-.54*t) if i!=48 else w*(.85+t)
   path.append((r*cos(a)+.034*sin(11*t+j)-t*.14,.063-length*t,r*sin(a)+.024*sin(12*t+j)))
  tube(path,[.012-.011*k/14 for k in range(14)],'EBD8B2' if j%3==0 else c,6)
def ceph(i):
 c={55:'927358',56:'D59C89',68:'9E4228',69:'BD8940',70:'91304B',71:'762429',72:'CA8290',117:'943F34',118:'8D3B36',139:'622236'}[i]
 squid=i in [55,56,70,117,118]
 if squid:
  body([(-.51,0,.008,.008),(-.387,0,.086,.083),(-.23,0,.115,.11),(-.08,0,.118,.109),(.032,0,.095,.089)],skin(c,'F2D5B9'))
  for s in [-1,1]:fin((-.31,0,s*.057),(-.355,.022,s*.18),(-.459,.022,s*.207),.186 if i in (55,70) else .109,c,'E9B891')
 else:ball((-.155,.102,0),(.217,.19,.173),c,18,12)
 ball((.047,0,0),(.124,.104,.119),c)
 eye(.088,.034,.109,.043,'DCA252')
 if i in (117,118):
  for s in [-1,1]:
   tube([(.132,0,.05*s),(.48,-.03,.08*s),(.84,-.112,.15*s),(1.12,-.16,.095*s)],[.021,.013,.009,.021],c)
   if i==118:ball((.039,.052,.127*s),(.061,.064,.036),'152235')
 if i==71:
  for j in range(8):
   a=j*pi/4;v=A([cos(a),0,sin(a)])
   tube([(0,0,0),v*.17+[0,-.084,0],v*.36+[0,-.15,0]],[.124,.095,.009],'671821')
 if i==139:
  for s in [-1,1]:tube([(.012,0,s*.164),(-.28,-.17,s*.258),(-.58,.019,s*.242),(-.56,.218,s*.291),(-.46,.184,s*.316)],[.06,.05,.034,.018,.005],c)
 if i==72:
  for s in [-1,1]:ball((-.117,.191,s*.173),(.098,.094,.065),'C17583')
 for j in range(8+2*int(squid)):
  a=j*pi*.25;path=[]
  for k in range(14):
   t=k/13;r=(.248 if squid else .468)*t
   if squid:p=(.102+t*(.648 if j>=8 else .34),(.069+.092*t)*cos(a)+.041*sin(t*6+j),(.074+.084*t)*sin(a))
   else:p=(.048+r*cos(a),-.01-.223*t+.053*sin(t*7+j),(.077+r)*sin(a))
   path.append(p)
  tube(path,[((.028 if squid else .057)*(1-k/14)**.8) for k in range(14)],c,8)
  for k in range(2,12,2):
   p=A(path[k]);p[1]-=(.02 if squid else .044)*(1-k/14)
   ball(p,(.011,)*3,'194AD1' if i==69 else 'EDBB9F',6,4)
 if i==69:
  for j in range(28):
   a=j*2.4;y=j/14-1;r=sqrt(1-y*y);p=(-.155+.217*r*cos(a),.102+.19*y,.173*r*sin(a));ball(p,(.023,)*3,'1857C7',8,4)
def crust(i):
 c={15:'BA6740',28:'E29C8B',29:'DA7A6A',57:'174D9D',58:'258D6E',59:'A35233',75:'574632',76:'C47542',77:'A33A24',78:'5D3F58',79:'6C6839',80:'735143',81:'A25448',82:'AA9081'}[i]
 if i==75:
  ball((.132,0,0),(.262,.119,.321),c,24,14);ball((-.148,0,0),(.184,.079,.222),'594835',17,10)
  tube([(-.267,0,0),(-.764,.021,0)],[.023,.001],c)
  for s in [-1,1]:
   for j in range(6):tube([(-.068-.036*j,0,s*.16),(-.13-.037*j,0,s*(.27-j*.011))],[.024,.001],c)
  eye(.181,.092,.149,.017);return
 if i in (28,29,57,58,59,82):
  ball((.117,0,0),(.186,.111,.108),c,18,10)
  for j in range(8):
   x=.034-j*.053;y=-.154*(j/7)**2 if i in (28,29) else 0
   ball((x,y,0),(.067,.104-j*.006,(.197 if i==82 else .101)-.005*j),c,13,8)
  for s in [-1,1]:
   for j in range(7):
    x=.159-j*.055
    tube([(x,-.025,.078*s),(x+.026,-.071,.151*s),(x-.093,-.176,.137*s)],[.016,.009,.001],c)
   tube([(.228,.055,.054*s),(.362,.128,.103*s),(.653 if i==59 else .49,.191,.263*s)],[.009,.006,.0005],'AA7846')
   if i in (57,58):
    tube([(.179,0,.071*s),(.264,-.068,s*.169),(.329,0,s*.146)],[.037,.052,.026],c)
    ball((.379,0,.143*s),(.091,.057,.053),c if i==57 else 'E36931')
    for d in [-1,1]:tube([(.404,.023*d,.144*s),(.5,.046*d,.13*s),(.534,.008*d,.121*s)],[.033,.016,.002],c)
   if i!=82:fin((-.31,y,s*.016),(-.407,y,s*.071),(-.478,y+.027,s*.109),.069,c)
  eye(.269,.062,.067,.03 if i!=58 else .046,'7ECBBD' if i==58 else '302931')
  return
 crab()
 for j,(x,y,z) in enumerate(pts):
  if x<.2 and abs(z)>.32:
   factor={76:2.15,77:1.52,78:1.16,81:.87}.get(i,1)
   pts[j]=(x*factor,y*factor,z+math.copysign((abs(z)-.32)*(factor-1),z))
  elif x>.292 and (i==80 or i==81):
   pts[j]=(.29+(x-.29)*(1.59 if z>0 else .69),y*(1.66 if z>0 else .73),z)
  if abs(z)>.20 or x<.169:colors[j]=mix(c,'E2B583',random.random()*.22)
 if i in (77,76,79):
  for side in [-1,1]:
   for j in range(4):
    x=.088-j*.089;u=.21-j*.133
    tube([(x,-.037,side*.148),(u,-.035,side*.34),(u*(2.15 if i==76 else 1.52 if i==77 else 1),-.035,side*.36)],[.037,.031,.026],c)
 if i==15:spiral(-.252,.153,0,.24,'B8926A')
 if i in (77,79):
  for j in range(29):
   x=random.uniform(-.19,.158);z=random.uniform(-.2,.2)
   tube([(x,.061,z),(x+.011,.161+random.random()*.064,z+.029)],[.021,.001],c if i==77 else '548042')
 if i==78:ball((-.219,.033,0),(.183,.117,.182),c)
def ray(i):
 c={60:'695E4B',61:'263846',62:'2A4054',63:'846D50',64:'4C4F51',125:'353E43',127:'162839'}[i]
 if i==125:
  ball((-.04,0,0),(.35,.13,.258),c,24,14)
  for j in range(-3,4):
   path=[(-.04+.35*cos(t),.13*sin(t)*sqrt(1-(j*.27)**2),.258*j*.27*sin(t)) for t in np.linspace(.04,3.1,15)]
   tube(path,[.009]*15,'646A69')
  ball((.329,.004,0),(.125,.088,.094),c)
  eye(.389,.026,.08,.017)
  for s in [-1,1]:
   fin((.178,0,s*.148),(.151,-.074,s*.364),(-.096,-.109,s*.536),.083,c,'999681')
   fin((-.234,0,s*.116),(-.296,-.04,s*.216),(-.392,-.053,s*.257),.055,c)
  return
 manta=i in (61,127)
 span=.732 if manta else .54 if i in (62,63) else .374
 ball((.067,0,0),(.293,.071,.318 if i==64 else .145),skin(c,'D8D4BE'),24,12)
 for s in [-1,1]:
  for j in range(1):
   fin((.087,0,s*.06),(.138,.005,s*span*.66),(-.063,.102 if manta else .043,s*span),.265,c,'3F4546')
   if manta:
    tube([(.223,0,.112*s),(.36,-.015,.133*s),(.417,.012,.094*s)],[.038,.026,.006],c,10)
  if i==62:
   for j in range(12):
    ball((.081+.058*sin(j*3.74),.04,s*(.131+.014*j)),(.009,)*3,'EEE7D8',7,4)
 tube([(-.096,0,0),(-.289,0,0),(-.529,.013,.022),(-.817,.066,.025)],[.041,.013,.008,.001],c,9)
 eye(.246,.044,.082,.019)
def other(i):
 if i in [17,18,21,22,23,24,25,26,27,52,54,149]:shell(i)
 elif i in [19,87,88,89]:star(i)
 elif i in [20,43,50,51,53,73,83,84,85,86]:animal(i)
 elif i in [45,46,47,48,49,142,143,147]:drifter(i)
 elif i in [55,56,68,69,70,71,72,117,118,139]:ceph(i)
 elif i in [60,61,62,63,64,125,127]:ray(i)
 else:crust(i)
def species(id):
 i=ids.index(id)
 if i in fishdata:tele(i)
 elif i in [65,66,67,109,111,114,115,140,141,148]:longbody(i)
 elif 90<=i<=110 or 119<=i<=138 and i not in (125,127) or i in (144,145,146):large(i)
 else:other(i)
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
if __name__=='__main__':
 batches={'Shoal':list(fishdata)[:16],'Reef':list(fishdata)[16:],'Deep':[65,66,67,109,111,114,115,140,141,148],'Sharks':[i for i in range(90,111) if i not in (99,103,104,109)],'Giants':[i for i in range(119,139) if i not in (125,127,130,137)]+[144,145,146]}
 special=set([ids.index(x) for x in first]+sum(batches.values(),[]))
 rest=[i for i in range(150) if i not in special]
 for k in range(0,len(rest),14):batches['Lagoon'+str(1+k//14)]=rest[k:k+14]
 for name,nums in batches.items():
  if name in sys.argv:export([ids[i] for i in nums],name)
 print(rest)
