import numpy as np, trimesh as tm, json, pathlib, math, zipfile
ROOT=pathlib.Path(__file__).parent
# name | rarity | morphology | length | height radius | width radius | dorsal RGB | belly RGB | pattern
DATA='''Clownfish|Common|reef|2.4|.48|.28|ed781c|ffad45|clown
Anchovy|Common|fish|2.5|.24|.14|547e91|dce5e4|plain
Sardine|Common|fish|2.7|.34|.18|426e8b|d6e6e9|spots
Goldfish|Common|reef|2.3|.55|.33|e98b20|ffc85d|plain
Herring|Common|fish|2.8|.35|.2|456b89|d6e0e5|plain
Mullet|Common|fish|2.9|.36|.23|657b83|d9d8c7|stripe
Blue Tang|Common|reef|2.5|.67|.23|2459c5|376bdc|tang
Yellow Tang|Common|reef|2.3|.7|.21|e9ca25|ffe75b|plain
Butterflyfish|Common|reef|2.1|.65|.23|e9d244|f9f1cd|bars
Damselfish|Common|reef|2.2|.45|.23|1e65b2|7da8d6|plain
Bluefin Tuna|Rare|tuna|3.7|.55|.38|29495e|d5d9d8|plain
Yellowfin Tuna|Rare|tuna|3.8|.55|.35|31556d|d9dcd1|yellowfin
Pufferfish|Rare|puffer|2.2|.73|.65|a58b51|eee0b1|spots
Lionfish|Rare|lion|2.8|.52|.36|a64232|f4dbc4|bars
Swordfish|Rare|bill|4.0|.43|.3|3c596b|d0d8dd|plain
Mackerel|Rare|fish|3.0|.36|.23|35796e|dbe3d4|tiger
Salmon|Rare|fish|3.4|.45|.27|536f79|d4ceca|spots
Barracuda|Rare|fish|4.0|.32|.22|50686a|c9d8d5|bars
Parrotfish|Rare|reef|2.8|.56|.34|259d91|8dcf9e|bars
Angelfish|Rare|reef|2.5|.8|.23|214b88|e9c54e|bars
Stingray|Epic|ray|3.4|.19|1.45|776659|e3d6bd|spots
Manta Ray|Epic|manta|4.4|.22|2.2|263849|e6e8dd|plain
Moray Eel|Epic|eel|4.6|.35|.29|547044|b7ae69|spots
Electric Eel|Epic|eel|4.8|.31|.28|504b42|bcaa79|plain
Octopus|Epic|octopus|2.6|.65|.58|a34e40|d78f70|spots
Cuttlefish|Epic|squid|3.2|.47|.53|a68c6b|e3ceb2|bars
Flying Fish|Epic|fish|2.8|.3|.2|48799d|d8e7e6|plain
Seahorse|Epic|horse|2.5|.35|.23|b97b37|ebc48a|bars
Hammerhead Shark|Legendary|hammer|4.9|.55|.37|687980|d4dbd5|plain
Tiger Shark|Legendary|shark|5.0|.64|.45|64787b|e0dfd2|tiger
Mako Shark|Legendary|shark|4.7|.5|.32|254e79|e4e5de|plain
Thresher Shark|Legendary|thresher|4.8|.48|.34|526879|d9dedc|plain
Sawfish|Legendary|saw|4.5|.3|.7|747d6c|d7d6be|plain
Oarfish|Legendary|eel|5.6|.3|.12|b6bec8|e5e9e9|redfin
Giant Squid|Legendary|squid|4.2|.52|.46|9d4b4a|d49382|plain
Goblin Shark|Mythic|goblin|4.7|.46|.35|bc9693|e5c4bd|plain
Whale Shark|Mythic|shark|6.2|.8|.59|3f6174|e1e4d9|spots
Basking Shark|Mythic|shark|6.0|.78|.55|65665a|bdbbab|plain
Anglerfish|Mythic|angler|3.1|.8|.57|403943|786b60|plain
Colossal Squid|Mythic|squid|5.0|.68|.62|8c353b|d58b8b|plain
Humpback Whale|Mythic|whale|6.8|.88|.68|4c5864|cdd2d0|plain
Kraken|Sea God|octopus|5.2|1.15|.9|412d63|8b4f83|spots
Abyssal Sea Serpent|Sea God|serpent|8.0|.54|.48|193e54|448e9c|glow
Mosasaurus|Secret|reptile|7.2|.65|.55|456352|a9b39a|bars
Megalodon|Secret|shark|7.8|1.05|.78|485762|c6cbc6|plain
Dunkleosteus|Secret|armor|5.0|.83|.62|536369|a6aa9c|armor
Great White Shark|OG|shark|6.4|.88|.62|526779|f1f0e7|plain
Orca|OG|whale|6.6|.85|.62|17202a|f2f0e6|orca
Blue Whale|OG|whale|8.5|1.02|.76|536f87|a6b7c3|mottle
Leviathan|OG|serpent|9.0|.75|.65|17394a|387b83|glow'''
def rgb(h):return np.array([int(h[i:i+2],16) for i in (0,2,4)])
def mesh(v,f,c):
 m=tm.Trimesh(vertices=v,faces=f,process=False); m.visual.vertex_colors=np.c_[np.tile(c,(len(v),1)) if np.ndim(c)==1 else c,np.full(len(v),255)].astype('uint8'); return m

def tube(points,ry,rz,colors,n=28):
 p=np.array(points); v=[]; f=[]; cs=[]
 for i,q in enumerate(p):
  tangent=p[min(i+1,len(p)-1)]-p[max(i-1,0)]; tangent/=np.linalg.norm(tangent); side=np.cross([0,0,1],tangent)
  if np.linalg.norm(side)<.01:side=np.cross([0,1,0],tangent)
  side/=np.linalg.norm(side); up=np.cross(tangent,side)
  for j in range(n):
   a=j*2*np.pi/n; v.append(q+side*ry[i]*np.cos(a)+up*rz[i]*np.sin(a)); cs.append(colors(i,j,a) if callable(colors) else colors)
 for i in range(len(p)-1):
  for j in range(n):
   a=i*n+j;b=i*n+(j+1)%n;c=b+n;d=a+n;f.extend([(a,b,c),(a,c,d)])
 f.extend([(0,j+1,j) for j in range(1,n-1)]); k=(len(p)-1)*n; f.extend([(k,k+j,k+j+1) for j in range(1,n-1)])
 m=mesh(v,f,np.array(cs)); m.fix_normals(); return m

def fin(poly,col,th=.035):
 p=np.array(poly,float); center=p.mean(axis=0); normal=np.cross(p[1]-p[0],p[2]-p[0]); normal/=max(np.linalg.norm(normal),1e-8); n=len(p); v=np.vstack([p,center+normal*th,center-normal*th]); f=[]
 for i in range(n): f.extend([(i,(i+1)%n,n),((i+1)%n,i,n+1)])
 m=mesh(v,f,col);m.fix_normals();return m

def ball(pos,scale,col):
 m=tm.creation.icosphere(subdivisions=2);m.apply_scale(scale);m.apply_translation(pos);m.visual.vertex_colors=np.tile([*col,255],(len(m.vertices),1));return m

def create(row):
 name,rar,k,L,H,W,top,belly,pat=row.split('|');L,H,W=map(float,(L,H,W));top=rgb(top);belly=rgb(belly); parts={};rng=np.random.default_rng(42)
 def add(n,m):parts[n]=m
 t=np.linspace(0,1,65); x=L*(.5-t); profile=np.interp(t,[0,.035,.12,.25,.4,.55,.72,.88,1],[.035,.38,.75,1,.98,.83,.52,.2,.105]);
 if k in ('puffer','angler','octopus'):profile=np.maximum(.018,np.sin(np.pi*t)**.65)
 if k in ('eel','serpent'):profile=np.interp(t,[0,.04,.13,.35,.7,1],[.12,.8,1,.83,.52,.04])
 if k in ('ray','manta','saw'):profile=np.interp(t,[0,.08,.25,.48,.7,1],[.04,.35,1,.8,.35,.05])
 if k in ('whale','shark','hammer','thresher','goblin','reptile'):profile=np.interp(t,[0,.04,.14,.28,.43,.63,.85,1],[.08,.56,.86,1,.91,.64,.23,.12])
 y=np.zeros_like(t);z=np.zeros_like(t)
 if k in ('eel','serpent'):y=.12*L*np.sin(t*2*np.pi)*t
 if k=='horse': x=.45*L*np.sin(t*np.pi*1.4);z=L*(.55-t);y*=0;profile=np.interp(t,[0,.1,.3,.5,.75,1],[.2,.8,1,.55,.3,.05])
 def color(i,j,a):
  u=t[i]; s=np.sin(a); mix=np.clip((s+.35)*1.3,0,1); c=belly*(1-mix)+top*mix
  if pat=='clown' and any(abs(u-b)<.045 for b in [.23,.52,.83]):c=np.array([245,244,229]) if all(abs(u-b)<.033 or abs(u-b)>.045 for b in [.23,.52,.83]) else np.array([30,32,30])
  if pat in ('bars','tiger') and np.cos(u*(62 if pat=='bars' else 85)+.7*np.cos(a))>.57 and (pat=='bars' or s>-.1):c=c*.53 if pat=='tiger' else (c*.22+belly*.78 if k=='lion' else c*.55)
  if pat=='spots' and s>-.15 and (np.sin(i*1.9+j*.9)+np.cos(j*1.8-i*.32)>1.45):c=belly if name=='Whale Shark' else c*.48
  if pat=='tang' and .2<u<.8 and s>.03:c=c*.38
  if pat=='orca' and .12<u<.32 and abs(s)<.35:c=belly
  if pat=='orca' and s<-.48:c=belly
  if pat=='glow' and s>.1 and (i%7==0 or j%9==0):c=np.array([62,177,185])
  if pat=='mottle':c=c*(.93+.12*np.sin(i*2+j*3))
  return np.clip(c*(.98+.025*np.sin(i*1.9+j*2.7)),0,255)
 add('Body',tube(np.c_[x,y,z],W*profile,H*profile,color,40))
 def F(n,pts,c=top,th=.045):add(n,fin(pts,c,th))
 if k not in ('octopus','squid','horse','eel','serpent','ray','manta','saw'):
  end=-L*.5; h=H*(1.5 if k in ('tuna','shark','hammer','thresher','goblin','bill') else 1.15); span=L*.19
  if k=='whale' or k=='reptile':
   for s in (-1,1):F('Tail_'+str(s),[(end+.12,0,0),(end-.18,s*W*.5,0),(end-span*.85,s*W*2.1,.03),(end-span*1.1,s*W*1.1,0),(end-span*.65,0,0)])
  else:
   F('Tail',[(end+.12,0,0),(end-span*.45,0,h*(2 if k=='thresher' else 1)),(end-span,0,h*.8),(end-span*.55,0,0),(end-span,0,-h*.8),(end-span*.38,0,-h),(end-.02,0,-H*.1)])
  d=H*(1.8 if name=='Orca' else 1.15 if k in ('shark','hammer','thresher','goblin','lion') else .65)
  F('Dorsal',[(L*.17,0,H*.75),(L*.04,0,H+d),(-L*.16,0,H*.85),(-L*.27,0,H*.55)],rgb('d3423d') if pat=='redfin' else top)
  for s in (-1,1):
   w=W*(3.1 if name in ('Flying Fish','Humpback Whale') else 1.9)
   F('Pectoral_'+str(s),[(L*.2,s*W*.7,-H*.12),(L*.06,s*w,-H*.37),(-L*.18,s*w*.78,-H*.48),(-L*.05,s*W*.85,-H*.3)])
   F('Pelvic_'+str(s),[(-L*.12,s*W*.5,-H*.5),(-L*.28,s*W*1.3,-H*.85),(-L*.3,s*W*.45,-H*.37)])
  if k=='tuna':
   for i in range(5):
    xx=-L*(.25+i*.045);zz=H*(.42-i*.06); F('Finlet'+str(i),[(xx+.06,0,zz),(xx-.04,0,zz+.13),(xx-.1,0,zz)],rgb('d6b632'))
 if k in ('ray','manta','saw'):
  for s in (-1,1):F('Wing_'+str(s),[(L*.3,s*W*.25,0),(L*.12,s*W*.9,.04),(-L*.12,s*W*1.5,.12),(-L*.32,s*W*.65,0),(-L*.4,s*W*.1,0)],top,.08)
  tt=np.linspace(0,1,32);add('Tail',tube(np.c_[-L*.48-tt*L*.65,.1*np.sin(tt*4),-.09*tt],.1*(1-tt)+.008,.07*(1-tt)+.008,top,12))
 if k in ('eel','serpent'):
  for i in range(5,54,3):
   a=x[i];b=y[i];h=H*profile[i];F('Spine_'+str(i),[(a+.12,b,h*.8),(a-.13,b,h+(H*.65 if k=='serpent' else H*.35)),(a-.26,b,h*.7)],rgb('c94e4e') if pat=='redfin' else top)
 if k in ('octopus','squid'):
  for j in range(8 if k=='octopus' else 10):
   a=j*2*np.pi/(8 if k=='octopus' else 10); tt=np.linspace(0,1,32); start=-L*.22; rr=(.3+tt*.8)*W; ll=L*(.95 if k=='octopus' or j<8 else 1.35);p=np.c_[start-tt*ll,np.cos(a)*rr+np.sin(tt*5+j)*.12, np.sin(a)*rr-.3*np.sin(tt*np.pi)];r=(.22 if k=='octopus' else .15)*H*(1-tt)**.8+.009;add('Tentacle_'+str(j),tube(p,r,r,top,14))
  if k=='squid':
   for s in (-1,1):F('MantleFin'+str(s),[(L*.43,0,0),(L*.23,s*W*1.9,0),(-L*.13,s*W*.7,0)])
 if k in ('bill','saw','goblin','horse'):
  xx=L*.48;zz=0 if k!='horse' else L*.42; ll=L*(.42 if k=='bill' else .3 if k=='saw' else .18);add('Snout',tube([[xx,0,zz],[xx+ll*.4,0,zz],[xx+ll,0,zz-.04]],[W*.22,W*.12,.008],[H*.13,H*.08,.008],top,20))
  if k=='saw':
   for j in range(8):
    for s in (-1,1):a=xx+j*ll/9;F('SawTooth'+str(j)+str(s),[(a,s*W*.1,0),(a+.07,s*W*.43,0),(a+.12,s*W*.1,0)],belly,.015)
 if k=='hammer':add('HammerHead',tube([[L*.39,-W*2.4,0],[L*.43,-W,0],[L*.43,W,0],[L*.39,W*2.4,0]],[.09,.24,.24,.09],[.09,.16,.16,.09],top,24))
 if k=='lion':
  for j in range(11):
   a=L*(.26-j*.043);h=H*(.85+ .75*np.sin((j+1)*np.pi/13));F('DorsalSpine'+str(j),[(a+.045,0,H*.6),(a-.09,0,h+.4),(a-.055,0,H*.55)],rgb('e7d0b0'),.012)
  for s in (-1,1):
   for j in range(8):F('Fan'+str(s)+str(j),[(L*.15,s*W*.7,0),(L*.05-j*.065,s*W*(1.7+j*.13),H*(.6-j*.15)),(-L*.08,s*W*.8,-H*.3)],top if j%2 else belly,.012)
 if k=='angler':
  p=[[L*.28,0,H*.55],[L*.35,0,H*1.3],[L*.62,0,H*1.5],[L*.73,0,H*.95]];add('LureStem',tube(p,[.04]*4,[.04]*4,top,12));add('Lure',ball(p[-1],[.13]*3,rgb('e8e7a0')))
 if k=='puffer':
  for j in range(35):
   a=rng.uniform(0,2*np.pi);u=rng.uniform(.12,.78); i=int(u*64); q=np.array([x[i],W*profile[i]*np.cos(a),H*profile[i]*np.sin(a)]);d=np.array([0,np.cos(a),np.sin(a)]);add('Spine'+str(j),tube([q,q+d*.12],[.045,.003],[.045,.003],top,8))
 if k=='serpent':
  for s in (-1,1):F('Horn'+str(s),[(L*.34,s*W*.45,H*.45),(L*.17,s*W*.9,H*1.9),(L*.23,s*W*.7,H*.5)],rgb('87a6a3'))
 # eyes on either side of head; small anatomically placed rather than cartoon spheres
 idx=8 if k not in ('octopus','squid') else 20; ex=x[idx];ez=H*profile[idx]*.23;ey=W*profile[idx]*.96
 if k=='horse':ez=z[idx];
 if k=='hammer':ey=W*2.35;ex=L*.39;ez=.03
 if k in ('ray','manta','saw'):ey=W*.32;ez=H*.75;ex=L*.24
 r=max(.045,min(.15,H*.15));
 for s in (-1,1):
  add('Eye_'+str(s),ball([ex,s*ey,ez],[r,r*.55,r],rgb('c8a76c') if k not in ('whale','shark') else rgb('657078')));add('Pupil_'+str(s),ball([ex+.015,s*(ey+r*.43),ez],[r*.57,r*.25,r*.62],rgb('10161c')))
 scene=tm.Scene()
 for n,m in parts.items():scene.add_geometry(m,node_name=n,geom_name=n)
 slug=name.lower().replace(' ','_'); dest=ROOT/'models'/f'{slug}.glb';scene.export(dest)
 return {'id':slug,'name':name,'rarity':rar,'profile':k,'file':f'models/{slug}.glb','vertices':sum(len(m.vertices) for m in parts.values()),'triangles':sum(len(m.faces) for m in parts.values()),'axis':'head +X, up +Z','animation':'not rigged'}
if __name__=='__main__':
 (ROOT/'models').mkdir(exist_ok=True); manifest=[create(r) for r in DATA.splitlines()];(ROOT/'manifest.json').write_text(json.dumps(manifest,indent=2));print(len(manifest))
