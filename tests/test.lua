-- Standalone deterministic mock; does not simulate the native physics engine.
local file=assert(arg[1]); gadget={}; gadgetHandler={IsSyncedCode=function() return true end,RemoveGadget=function() error('missing API') end}
UnitDefNames={fruit_ragnarok={weapons={{weaponDef=1}}},staticnuke={weapons={{weaponDef=2}}}}
WeaponDefs={{id=1,interceptor=0},{id=2,interceptor=0,explosionSpeed=50},{id=3,interceptor=1}}
Game={armorTypes={[0]='default',[1]='heavy',heavy=1}}
local projectiles,blasts,logs,unreserved,fx,groundFX={},{},{},{},{},{}
Spring={
 GetProjectilePosition=function(id) local p=projectiles[id]; if p then return p.x,p.y,p.z end end,
 GetProjectileTarget=function(id) local p=projectiles[id]; if p then return p.typ,p.target end end,
 Echo=function(s) logs[#logs+1]=s end,
 DeleteProjectile=function(id) projectiles[id]=nil; gadget:ProjectileDestroyed(id) end,
 SetProjectileIsIntercepted=function(id,state) assert(state==false); unreserved[id]=(unreserved[id] or 0)+1 end,
 GetGroundHeight=function() return 0 end,
 ValidUnitID=function() return true end,GetUnitIsDead=function() return false end,
 SpawnCEG=function(name,x,y,z,dx,dy,dz,radius) local list=name=='fruit_ragnarok_ground' and groundFX or fx; list[#list+1]={name=name,x=x,y=y,z=z,radius=radius} end,
 SpawnExplosion=function(x,y,z,dx,dy,dz,args) blasts[#blasts+1]={x=x,y=y,z=z,args=args} end,
}
Script={SetWatchProjectile=function() end,SetWatchExplosion=function() end}
assert(loadfile(file))(); gadget:Initialize()
local frame=0
local function tick() frame=frame+1; gadget:GameFrame(frame) end
local function launch(id) projectiles[id]={x=100,y=500,z=100,typ=103,target={1000,0,1000}}; gadget:ProjectileCreated(id,10,1) end
local function collide(id,x,y,z) assert(gadget:Explosion(1,x,y,z,10,id)) end
local function anti(id,target) projectiles[id]={x=100,y=500,z=100,typ=112,target=target}; gadget:ProjectileCreated(id,20,3); collide(target,100,500,100); assert(not gadget:Explosion(3,100,500,100,20,id)); projectiles[id]=nil; gadget:ProjectileDestroyed(id) end
local function ground(id) collide(id,1000,0,1000); tick() end
launch(100); tick(); anti(201,100); tick(); assert(projectiles[100] and unreserved[100]==1 and #blasts==0); anti(202,100); tick(); assert(projectiles[100] and unreserved[100]==2 and #blasts==0); anti(203,100); tick(); assert(not projectiles[100] and #blasts==0 and #fx==1 and fx[1].name=='ANTINUKE' and fx[1].y==500)
launch(101); tick(); anti(204,101); tick(); ground(101); assert(not projectiles[101] and #blasts==1 and blasts[1].args.damages[0]==35000 and blasts[1].args.damages[1]==35000 and blasts[1].args.damageAreaOfEffect==1800)
launch(102); tick(); ground(102); assert(#blasts==2 and not projectiles[102]); tick(); assert(#blasts==2)
launch(103); tick(); anti(205,103); anti(206,103); anti(207,103); tick(); assert(not projectiles[103] and #blasts==2 and #fx==2)
launch(104); tick(); collide(104,100,500,100); tick(); assert(not projectiles[104] and #blasts==2)
launch(105); tick(); anti(208,105); gadget:ProjectileDestroyed(105); projectiles[105]=nil; tick(); assert(#blasts==2)
launch(106); tick(); anti(209,106); tick(); anti(210,106); tick(); ground(106); assert(#blasts==3 and not projectiles[106])
assert(not gadget:Explosion(2,1000,0,1000,10,999)); assert(#blasts==3)
assert(#fx==2 and #groundFX==3) -- exactly once for every resolved impact or interception
for _,v in ipairs(groundFX) do assert(v.radius==1800 and v.y==0) end
print('PASS: custom ground CEG once per impact, never on aerial interception.')
print('PASS: exactly one aerial CEG per completed interception and no damaging payload.')
print('PASS: first/second survive; third cancels; 0/1/2 hit impacts; three same-frame; unmatched air collision; early native removal; unrelated weapon ignored; exactly-once payload.')
for _,s in ipairs(logs) do print(s) end
