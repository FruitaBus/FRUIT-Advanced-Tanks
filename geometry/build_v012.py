#!/usr/bin/env python3
"""Sabre 0.1.2: preserve stock Blitz chassis; new front turret and weapon geometry.
Input is either the original verified donor S3O or the reconstructed retained
geometry snapshot included with the source (sub-texel coordinate quantization).
"""
from pathlib import Path
import sys, math, struct, hashlib, json, zipfile
import geometry_lib as g
ROOT=Path(__file__).resolve().parent
BASE=ROOT.parent
# Stock corseal diffuse DDS pixel regions (top-left image coordinates).
# The connector was used to sample these exact regions: alpha zero throughout.
ARMOR=(42,125,171,142) # mean RGB 62,64,63
DARK=(398,66,435,94) # mean RGB 76,81,80
EDGE=(243,131,330,141) # mean RGB 154,152,151
BLACK=(216,82,220,86) # RGB 0,0,0
TRIM=(241,125,332,163)
g.ARMOR=ARMOR;g.DARK=DARK;g.EDGE=EDGE;g.BLACK=BLACK
# Explicit dark surface for all long barrel runs. Keep rings bright only.
def gun(profile,inner,depth,n):
 return g.barrel(profile,inner,depth,n,body=ARMOR)

def clip_turret(mesh,plane=1.45):
 # Separate the upper hatch from the original lower turret using position welds.
 p=list(range(len(mesh.v)))
 def root(i):
  while p[i]!=i:p[i]=p[p[i]];i=p[i]
  return i
 def join(a,b):p[root(a)]=root(b)
 pos={}
 for i,v in enumerate(mesh.v):
  k=tuple(round(x,3) for x in v[:3]);
  if k in pos:join(i,pos[k])
  else:pos[k]=i
 for a,b,c in zip(mesh.i[::3],mesh.i[1::3],mesh.i[2::3]):join(a,b);join(a,c)
 groups={}
 for k in range(0,len(mesh.i),3):groups.setdefault(root(mesh.i[k]),[]).append(mesh.i[k:k+3])
 assert sorted(map(len,groups.values()))==[91,102], [len(a) for a in groups.values()]
 out=g.Mesh();removed=0;clipped=0
 def add(tri):
  n=g.cross(g.sub(tri[1][:3],tri[0][:3]),g.sub(tri[2][:3],tri[0][:3]))
  if sum(x*x for x in n)<1e-13:return
  for v in tri:out.i.append(len(out.v));out.v.append(tuple(v))
 for ts in groups.values():
  hatch=min(mesh.v[i][1] for t in ts for i in t)>1.94
  for t in ts:
   vs=[mesh.v[i] for i in t]
   if hatch or max(v[2] for v in vs)<=plane:add(vs);continue
   if min(v[2] for v in vs)>plane:removed+=1;continue
   polygon=[]
   for a,b in zip(vs,vs[1:]+vs[:1]):
    ai=a[2]<=plane;bi=b[2]<=plane
    if ai:polygon.append(a)
    if ai!=bi:
     t=(plane-a[2])/(b[2]-a[2]);v=[a[j]+(b[j]-a[j])*t for j in range(8)];v[2]=plane;v[3:6]=g.norm(v[3:6]);polygon.append(tuple(v))
   for j in range(1,len(polygon)-1):add([polygon[0],polygon[j],polygon[j+1]])
   clipped+=1
 assert removed>0 and clipped>0
 return out,removed,clipped

def refine(stock):
 old=g.S3O(stock);new=g.S3O(stock);assert old.tex()==g.TEX and len(old.p)==29
 for n,xyz in g.EXPECTED.items():assert all(abs(a-b)<.002 for a,b in zip(old.offset(n),xyz)),n
 # The rear body and hatch are retained. A broad static front wedge replaces the old emitter face.
 turret,removed,clipped=clip_turret(old.mesh('turret'))
 front=g.armor_loft([(1.42,4.37,-2.05,1.88,.50),(2.30,4.42,-2.10,1.91,.58),(3.50,3.96,-1.87,1.65,.59)],ARMOR,DARK)
 g.validate_mesh(front);turret.merge(front)
 # Pitching sleeve/mantlet: wider throughout than v0.1.1, tall enough to seat both guns.
 sleeve=g.armor_loft([(-.50,3.46,-1.82,1.80,.58),(.60,3.83,-1.99,2.03,.60),(2.55,3.62,-2.04,2.01,.65),(4.40,3.16,-1.95,1.94,.59),(4.85,2.91,-1.82,1.81,.46)],ARMOR,DARK)
 # Integrated MG cradle, broad at rear and tapered at front, attached to pitching mount.
 cradle=g.armor_loft([(3.90,1.01,-1.81,-.46,.20),(4.70,.94,-1.75,-.51,.22),(5.46,.72,-1.58,-.67,.16)],DARK,ARMOR)
 sleeve.merge(cradle)
 # Main cannon: a beefier breech, long dark tapered tube, small machined collar and real bore.
 main=gun([(-1.15,1.04),(.25,1.04),(.52,1.16),(1.70,1.16),(2.05,.90),(8.55,.72),(8.85,.85),(9.58,.85),(9.90,.78)],.53,1.18,12)
 # Short light support barrel, entirely centered below the main gun.
 mg=gun([(-.45,.38),(.35,.38),(.56,.42),(1.10,.42),(1.30,.28),(3.15,.25),(3.38,.36),(3.75,.36),(3.95,.32)],.18,.55,10)
 # Modest broad front insert, preserving original fan and nose geometry.
 addnose=g.armor_loft([(2.70,5.2,-1.70,-.40,.25),(3.32,5.32,-1.68,-.30,.25),(4.12,4.82,-1.43,-.49,.20)],ARMOR,DARK)
 nose=old.mesh('nose');nose.merge(addnose)
 for m in (sleeve,main,mg,addnose):g.validate_mesh(m)
 meshes={'turret':turret,'sleeve':sleeve,'barrel1':main,'barrel2':mg,'nose':nose}
 for n,m in meshes.items():new.set_mesh(n,m)
 new.set_offset('barrel1',(0,.84,4.48));new.set_offset('barrel2',(0,-1.11,5.05))
 new.set_offset('flare1',(0,0,10.03));new.set_offset('flare2',(0,0,4.08))
 result=bytes(new.b);chk=g.S3O(result);assert chk.tex()==old.tex() and chk.parent==old.parent
 for n in old.p:
  if n not in meshes:
   a,b=old.mesh(n),chk.mesh(n);assert a.v==b.v and a.i==b.i
  if n not in ('barrel1','barrel2','flare1','flare2'):assert old.offset(n)==chk.offset(n)
  m=chk.mesh(n);assert all(math.isfinite(x) for v in m.v for x in v)
  assert all(-.00002<=v[6]<=1.00002 and -.00002<=v[7]<=1.00002 for v in m.v)
 for n in ('sleeve','barrel1','barrel2'):g.validate_mesh(chk.mesh(n))
 # Verify both barrels remain centered and do not intersect each other throughout recoil.
 a,b=chk.offset('barrel1'),chk.offset('barrel2');assert a[0]==b[0]==0
 assert a[1]-b[1]>1.16+.42
 for bn,fn in [('barrel1','flare1'),('barrel2','flare2')]:assert chk.offset(fn)[2]>max(v[2] for v in chk.mesh(bn).v)
 return result,{'old_turret_triangles_removed':removed,'old_turret_triangles_clipped':clipped,'model_pieces':len(chk.p),'model_triangles':sum(len(chk.mesh(n).i)//3 for n in chk.p),'new_parts':{n:len(chk.mesh(n).i)//3 for n in meshes},'textures':chk.tex(),'barrel_offsets':{n:chk.offset(n) for n in ('barrel1','barrel2','flare1','flare2')}}

def patch(data,model):
 out=g.patch_archive(data,model)
 out['modinfo.lua']=out['modinfo.lua'].replace(b'0.1.1',b'0.1.2')
 # Same internal mod ID, but use a unique model filename for cache separation.
 out['gamedata/unitdefs_mod.lua']=out['gamedata/unitdefs_mod.lua'].replace(b"u.objectname='fruit_sabre.s3o'",b"u.objectname='fruit_sabre_v012.s3o'")
 out['scripts/fruit_sabre.lua']=out['scripts/fruit_sabre.lua'].replace(b'fruit_sabre.s3o',b'fruit_sabre_v012.s3o')
 out['objects3d/fruit_sabre_v012.s3o']=out.pop('objects3d/fruit_sabre.s3o')
 assert {n for n in data if data[n]!=out[n]}=={'modinfo.lua','gamedata/unitdefs_mod.lua','scripts/fruit_sabre.lua'}
 assert set(out)-set(data)=={'objects3d/fruit_sabre_v012.s3o'}
 # Restore statements exactly and compare definitions; gameplay is unchanged.
 assert out['gamedata/unitdefs_mod.lua'].replace(b"\nu.objectname='fruit_sabre_v012.s3o'",b'')==data['gamedata/unitdefs_mod.lua']
 return out

def main():
 import argparse
 ap=argparse.ArgumentParser();ap.add_argument('--stock-model',type=Path,default=ROOT/'stock_retained_geometry.s3o');ap.add_argument('--standalone',type=Path,default=BASE/'Sabre-v0.1.0.sdz');ap.add_argument('--bundle',type=Path,default=BASE/'FRUIT-Advanced-Tanks-v0.1.0.sdz');ap.add_argument('--output',type=Path,default=BASE);args=ap.parse_args()
 stock=args.stock_model.read_bytes();model,report=refine(stock)
 report.update({'stock_original_blob':'ac3ace5bdadac67e6bdc474051101d6062b2d2c8','retained_geometry_quantization':{'position_max_error_per_axis_elmos':1/65536,'normal_max_error_per_axis':1/8192,'uv_max_error_per_axis':1/131072},'stock_snapshot_sha256':g.sha(stock),'model_sha256':g.sha(model),'live_engine_test':False})
 args.output.mkdir(exist_ok=True,parents=True)
 (ROOT/'fruit_sabre_v012.s3o').write_bytes(model)
 for path,name in [(args.standalone,'Sabre-v0.1.2'),(args.bundle,'FRUIT-Advanced-Tanks-v0.1.2')]:
  data=g.read_archive(path);out=patch(data,model);g.zip_bytes(args.output/(name+'.sdz'),out)
  src={'mod/'+k:v for k,v in out.items()};src.update({f'geometry/{k}':(ROOT/k).read_bytes() for k in ['build_v012.py','geometry_lib.py','stock_retained_geometry.s3o','donor-transfer.bin']});g.zip_bytes(args.output/(name+'-Source.zip'),src)
  print('verified',name,len(out),'entries',g.sha((args.output/(name+'.sdz')).read_bytes()))
 (ROOT/'VALIDATION.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
