#!/usr/bin/env python3
"""Geometry-only Sabre refinement; standard-library Python 3.9+.
Original stock Blitz S3O is retrieved by exact Git blob SHA and verified.
All original mesh data is preserved except the gun sleeve and both barrels;
new armor geometry is appended to the original nose piece. Textures unchanged.
"""
import argparse, base64, hashlib, json, math, pathlib, struct, subprocess, tempfile, zipfile

ROOT=pathlib.Path(__file__).resolve().parent
BLOB='ac3ace5bdadac67e6bdc474051101d6062b2d2c8'
TEX=('corseal_1_512.dds','corseal_2_512.dds')
URL='https://api.github.com/repos/ZeroK-RTS/Zero-K/git/blobs/'+BLOB
INPUTS={
 'Sabre-v0.1.0.sdz':('c14a7b6831f8c34b8eff72ec258a908aa75584ba7eac5b2838eaac51dce6298e','Sabre-v0.1.1.sdz'),
 'FRUIT-Advanced-Tanks-v0.1.0.sdz':('91e8c51aeb3e69f0314a1c9b1ebc70cbdc7b1e0b70202884b1288703ac9e80d5','FRUIT-Advanced-Tanks-v0.1.1.sdz'),
}
EXPECTED={'main':(0,4,-3),'nose':(0,.375,12.016),'turret':(0,5.8,-4.579),'sleeve':(0,0,1.829),'barrel1':(-2.1,0,5.45),'barrel2':(2.1,0,5.45),'flare1':(0,0,9.894),'flare2':(0,0,9.894)}

def sha(b):return hashlib.sha256(b).hexdigest()
def git_sha(b):return hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest()
def get_stock(path=None):
    if path:
        b=pathlib.Path(path).read_bytes()
    else:
        cached=ROOT/'inputs'/'corseal.S3O'
        if cached.exists(): b=cached.read_bytes()
        else:
            print('Retrieving the verified stock Blitz model from Zero-K upstream...',flush=True)
            cmd=['curl','--fail','--silent','--show-error','--location','--connect-timeout','15','--max-time','90','-H','Accept: application/vnd.github+json',URL]
            try:
                try:
                    raw=subprocess.check_output(cmd)
                except subprocess.CalledProcessError:
                    raw=subprocess.check_output(['gh','api','repos/ZeroK-RTS/Zero-K/git/blobs/'+BLOB])
                obj=json.loads(raw); b=base64.b64decode(obj['content'])
            except (OSError,subprocess.CalledProcessError,ValueError,KeyError) as e:
                raise SystemExit('Could not retrieve the stock model. Connect to the internet or pass --stock-model /path/to/corseal.S3O. No old build was changed.') from e
            if git_sha(b)!=BLOB:raise SystemExit('Stock model hash mismatch; refusing to build.')
            cached.write_bytes(b)
    if git_sha(b)!=BLOB:raise SystemExit(f'Stock model hash mismatch: {git_sha(b)}; expected {BLOB}.')
    return b

def norm(a):
    l=math.sqrt(sum(x*x for x in a)); assert l>1e-8
    return tuple(x/l for x in a)
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def cross(a,b):return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def uv(rect,s,t):
    x,y,X,Y=rect
    return ((x+(X-x)*s+.5)/512,1-(y+(Y-y)*t+.5)/512)
# Literal stock atlas areas: original barrel strip, grey armor, machined trim,
# a dark mechanical plate and the black center of the stock circular recess.
STEEL=(241,125,332,163)
ARMOR=(421,241,503,282)
DARK=(397,62,438,96)
EDGE=(241,131,331,141)
BLACK=(216,82,220,86)

class Mesh:
    def __init__(self):self.v=[];self.i=[]
    def triangle(self,pts,tex,n=None):
        g=norm(cross(sub(pts[1],pts[0]),sub(pts[2],pts[0])))
        n=norm(n) if n else g
        if dot(g,n)<0:pts=[pts[0],pts[2],pts[1]];tex=[tex[0],tex[2],tex[1]]
        for p,t in zip(pts,tex):self.i.append(len(self.v));self.v.append((*p,*n,*t))
    def quad(self,pts,rect,n):
        t=[uv(rect,0,0),uv(rect,1,0),uv(rect,1,1),uv(rect,0,1)]
        self.triangle([pts[k] for k in (0,1,2)],[t[k] for k in (0,1,2)],n)
        self.triangle([pts[k] for k in (0,2,3)],[t[k] for k in (0,2,3)],n)
    def merge(self,other):
        start=len(self.v);self.v.extend(other.v);self.i.extend(x+start for x in other.i)

def octagon(w,lo,hi,c):
    return [(-w+c,lo),(w-c,lo),(w,lo+c),(w,hi-c),(w-c,hi),(-w+c,hi),(-w,hi-c),(-w,lo+c)]

def armor_loft(sections,body=ARMOR,front=DARK):
    # Each cross section is CCW in XY, looking along +Z. Faceted armor.
    m=Mesh(); rings=[[(x,y,z) for x,y in octagon(w,lo,hi,c)] for z,w,lo,hi,c in sections]
    for a,b in zip(rings,rings[1:]):
        for j in range(8):
            k=(j+1)%8;p=[a[j],a[k],b[k],b[j]]
            n=norm(cross(sub(p[1],p[0]),sub(p[2],p[0])))
            m.quad(p,body if j%2==0 else DARK,n)
    for ring,normal,tex in [(rings[0],(0,0,-1),DARK),(rings[-1],(0,0,1),front)]:
        x0=min(p[0] for p in ring);x1=max(p[0] for p in ring);y0=min(p[1] for p in ring);y1=max(p[1] for p in ring)
        center=((x0+x1)/2,(y0+y1)/2,ring[0][2]); project=lambda p:uv(tex,(p[0]-x0)/(x1-x0),(y1-p[1])/(y1-y0))
        for j in range(8):
            pts=[center,ring[j],ring[(j+1)%8]];m.triangle(pts,[project(p) for p in pts],normal)
    return m

def barrel(profile,inner,depth,facets,body=STEEL):
    # Turned barrel: stepped outer cylinder, machined muzzle ring, inward
    # facing bore and recessed back cap. No flat face across the muzzle opening.
    m=Mesh(); ang=[2*math.pi*i/facets for i in range(facets+1)]
    def ring(r,z):return [(r*math.cos(a),r*math.sin(a),z) for a in ang]
    for (z,r),(Z,R) in zip(profile,profile[1:]):
        a,b=ring(r,z),ring(R,Z)
        for j in range(facets):
            th=(ang[j]+ang[j+1])/2
            n=norm((math.cos(th),math.sin(th),-(R-r)/(Z-z)))
            m.quad([a[j],a[j+1],b[j+1],b[j]],body if Z-z>0.45 else EDGE,n)
    z,r=profile[-1];a,b=ring(r,z),ring(inner,z);back=ring(inner,z-depth)
    for j in range(facets):
        th=(ang[j]+ang[j+1])/2
        m.quad([a[j],a[j+1],b[j+1],b[j]],EDGE,(0,0,1))
        m.quad([b[j],b[j+1],back[j+1],back[j]],BLACK,(-math.cos(th),-math.sin(th),0))
        p=[(0,0,z-depth),back[j],back[j+1]];m.triangle(p,[uv(BLACK,.5,.5)]*3,(0,0,1))
    # rear end, hidden inside the mount
    a=ring(profile[0][1],profile[0][0]);z=profile[0][0]
    for j in range(facets):m.triangle([(0,0,z),a[j],a[j+1]],[uv(DARK,.5,.5)]*3,(0,0,-1))
    return m

def new_meshes():
    # Sleeve covers the original two mounting positions, then tapers into
    # the single centered gun assembly. Both gun pivots remain its children.
    sleeve=armor_loft([(-.40,3.08,-1.55,1.58,.40),(1.28,3.17,-1.66,1.68,.47),(4.68,2.08,-1.70,1.79,.38),(5.45,1.94,-1.64,1.73,.31)])
    # Additional low, broad frontal armor on the nose; preserves stock fans.
    # This shallow insert sits ahead of the nose's maximum forward extent.
    nose=armor_loft([(2.75,5.35,-1.62,-.32,.18),(3.18,5.42,-1.65,-.18,.20),(4.02,4.98,-1.38,-.37,.16)],ARMOR,DARK)
    main=barrel([(-.75,1.02),(.15,1.02),(.45,1.08),(2.0,1.08),(2.32,.86),(9.7,.76),(9.93,.89),(11.3,.89),(11.55,.81)],.54,1.12,12)
    mg=barrel([(-.55,.43),(.18,.43),(.42,.49),(1.42,.49),(1.65,.32),(4.5,.29),(4.72,.39),(5.05,.39),(5.18,.35)],.20,.58,10,STEEL)
    return {'sleeve':sleeve,'nose':nose,'barrel1':main,'barrel2':mg}

class S3O:
    def __init__(self,b):
        self.b=bytearray(b);self.p={}; self.parent={}
        if len(b)<52 or b[:12]!=b'Spring unit\0':raise ValueError('Not a Spring S3O model')
        self.read(self.i(36),None)
    def i(self,o):return struct.unpack_from('<i',self.b,o)[0]
    def s(self,o):return bytes(self.b[o:self.b.index(0,o)]).decode('ascii')
    def read(self,o,parent):
        if not 0<o<=len(self.b)-52:raise ValueError('Invalid piece pointer')
        name=self.s(self.i(o));assert name not in self.p
        self.p[name]=o;self.parent[name]=parent
        for k in range(self.i(o+4)):self.read(self.i(self.i(o+8)+4*k),name)
    def tex(self):return tuple(self.s(self.i(o)) for o in (44,48))
    def offset(self,name):return struct.unpack_from('<3f',self.b,self.p[name]+40)
    def set_offset(self,name,xyz):struct.pack_into('<3f',self.b,self.p[name]+40,*xyz)
    def mesh(self,name):
        o=self.p[name];n,vo=self.i(o+12),self.i(o+16);k,io=self.i(o+28),self.i(o+32)
        m=Mesh();m.v=[struct.unpack_from('<8f',self.b,vo+32*j) for j in range(n)];m.i=[self.i(io+4*j) for j in range(k)]
        if n:assert self.i(o+24)==0
        assert all(0<=i<n for i in m.i)
        return m
    def append(self,buf):
        self.b.extend(b'\0'*((-len(self.b))%4));p=len(self.b);self.b.extend(buf);return p
    def set_mesh(self,name,m):
        vo=self.append(b''.join(struct.pack('<8f',*v) for v in m.v));io=self.append(struct.pack('<'+'i'*len(m.i),*m.i));o=self.p[name]
        struct.pack_into('<2i',self.b,o+12,len(m.v),vo)
        struct.pack_into('<3i',self.b,o+24,0,len(m.i),io)

def validate_mesh(m):
    assert len(m.i)%3==0 and len(m.v)>0
    assert all(math.isfinite(x) for v in m.v for x in v)
    assert all(0<=v[6]<=1 and 0<=v[7]<=1 for v in m.v)
    for k in range(0,len(m.i),3):
        a,b,c=[m.v[i] for i in m.i[k:k+3]];g=cross(sub(b[:3],a[:3]),sub(c[:3],a[:3]));assert dot(g,a[3:6])>1e-7

def refine(stock):
    old=S3O(stock);new=S3O(stock);assert old.tex()==TEX
    for n,xyz in EXPECTED.items():assert all(abs(a-b)<.002 for a,b in zip(old.offset(n),xyz)),(n,old.offset(n),xyz)
    assert len(old.p)==29
    for p,parent in [('sleeve','turret'),('barrel1','sleeve'),('barrel2','sleeve'),('flare1','barrel1'),('flare2','barrel2'),('nose','main')]:assert old.parent[p]==parent
    meshes=new_meshes()
    for m in meshes.values():validate_mesh(m)
    for n,m in meshes.items():
        if n=='nose':
            orig=old.mesh(n);orig.merge(m);m=orig
        new.set_mesh(n,m)
    new.set_offset('barrel1',(0,.68,5.02));new.set_offset('barrel2',(0,-1.10,5.02))
    new.set_offset('flare1',(0,0,11.65));new.set_offset('flare2',(0,0,5.28))
    # Keep gameplay radius/height/header untouched; preserve original hierarchy.
    result=bytes(new.b);chk=S3O(result);assert chk.tex()==old.tex();assert chk.parent==old.parent
    for n in old.p:
        a,b=old.mesh(n),chk.mesh(n)
        if n not in meshes:assert a.v==b.v and a.i==b.i
        if n not in ('barrel1','barrel2','flare1','flare2'):assert old.offset(n)==chk.offset(n)
    a,b=old.mesh('nose'),chk.mesh('nose');assert b.v[:len(a.v)]==a.v and b.i[:len(a.i)]==a.i
    for n in ('sleeve','barrel1','barrel2'):validate_mesh(chk.mesh(n))
    assert abs(chk.offset('barrel1')[0])<1e-6 and abs(chk.offset('barrel2')[0])<1e-6
    assert chk.offset('flare1')[2]>max(v[2] for v in chk.mesh('barrel1').v)
    assert chk.offset('flare2')[2]>max(v[2] for v in chk.mesh('barrel2').v)
    return result, {n:{'triangles':len(chk.mesh(n).i)//3,'vertices':len(chk.mesh(n).v)} for n in meshes}

def read_archive(path):
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None and len(z.namelist())==len(set(z.namelist()))
        return {n:z.read(n) for n in z.namelist() if not n.endswith('/')}

def patch_archive(data,model):
    result=dict(data);p='gamedata/unitdefs_mod.lua';s=result[p].decode()
    old="u.script='fruit_sabre.lua'";assert s.count(old)==1
    result[p]=s.replace(old,old+"\nu.objectname='fruit_sabre.s3o'",1).encode()
    p='scripts/fruit_sabre.lua';s=result[p].decode()
    start=s.index(' -- S3O original barrel origins');end=s.index(' Show(tracks[1]);',start)
    s=s[:start]+' -- Fixed geometry and muzzle positions are authored in fruit_sabre.s3o.\n'+s[end:]
    s=s.replace('-- Stock Blitz (corseal.S3O) chassis, with the two existing barrels repurposed.','-- Sabre-specific S3O: original Blitz chassis, custom mantlet and two purpose-built weapons.')
    result[p]=s.encode();assert 'scale(barrel' not in s and 'Move(barrel1,x_axis' not in s
    p='modinfo.lua';s=result[p].decode();assert '0.1.0' in s;result[p]=s.replace('0.1.0','0.1.1').encode()
    result['objects3d/fruit_sabre.s3o']=model
    assert {n for n in data if data[n]!=result[n]}=={'modinfo.lua','gamedata/unitdefs_mod.lua','scripts/fruit_sabre.lua'}
    assert set(result)-set(data)=={'objects3d/fruit_sabre.s3o'}
    return result

def zip_bytes(path,entries):
    with zipfile.ZipFile(path,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for n,b in sorted(entries.items()):
            info=zipfile.ZipInfo(n,(2026,12,10,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED;z.writestr(info,b)
    assert read_archive(path)==entries

def build(stock,out):
    model,report=refine(stock);out.mkdir(parents=True,exist_ok=True)
    for source,(digest,target) in INPUTS.items():
        path=ROOT/'inputs'/source;assert sha(path.read_bytes())==digest,source
        data=read_archive(path);result=patch_archive(data,model);zip_bytes(out/target,result)
        print('Created',out/target,flush=True)
        # Runtime source archive uses mod/ prefix and includes the generator and notes.
        src={f'mod/{n}':b for n,b in result.items()};src['build.py']=pathlib.Path(__file__).read_bytes();src['RELEASE_NOTES.md']=(ROOT/'RELEASE_NOTES.md').read_bytes()
        zip_bytes(out/target.replace('.sdz','-Source.zip'),src)
    files=sorted(out.glob('*.sdz'))+sorted(out.glob('*-Source.zip'))
    (out/'SHA256SUMS.txt').write_text(''.join(f'{sha(p.read_bytes())}  {p.name}\n' for p in files))
    (out/'VALIDATION.json').write_text(json.dumps({'stock_git_blob_sha1':git_sha(stock),'textures':TEX,'new_model_sha256':sha(model),'mesh_statistics':report,'unchanged_gameplay':True,'live_engine_test':False},indent=2)+'\n')
    print('Verified model hierarchy, UV bounds, normals, gun muzzle positions, original piece data, archive integrity and unchanged non-Sabre files.',flush=True)

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--stock-model',type=pathlib.Path);parser.add_argument('--output',type=pathlib.Path,default=ROOT/'dist');args=parser.parse_args();build(get_stock(args.stock_model),args.output)
if __name__=='__main__':main()
