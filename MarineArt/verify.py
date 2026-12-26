import pathlib,json,struct,csv,os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
with open('Assets.csv',encoding='utf-8-sig') as f: assets={r['id']:r for r in csv.DictReader(f)}
assert len(assets)==150
seen=set()
for path in pathlib.Path('.').glob('*.glb'):
 if path.stem=='Coast': continue
 b=path.read_bytes()
 doc=json.loads(b[20:20+struct.unpack_from('<I',b,12)[0]])
 for mesh in doc['meshes']:
  name=mesh['name']
  row=assets[name]
  q=mesh['primitives'][0]
  expected=doc['accessors'][q['indices']]['count']//3
  assert int(row['triangles'])==expected,(name,expected,row['triangles'])
  pos=doc['accessors'][q['attributes']['POSITION']]
  for i,k in enumerate(['x','y','z']):
   assert abs(float(row[k])-(pos['max'][i]-pos['min'][i]))<.002,(name,k)
  assert int(row['bones'])>=2 and int(row['uv'])>0 and row['texture']!=''
  seen.add(name)
print(len(seen),'models verified')
