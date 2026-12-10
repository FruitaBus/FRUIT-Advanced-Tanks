function gadget:GetInfo()
 return {name='FRUIT Ragnarok Interceptor Visuals',desc='Visual-only exhaust for native interceptors tracking Ragnarok',author='FRUIT Industries',layer=1,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end
local rag=UnitDefNames.fruit_ragnarok
if not rag then return false end
local carrier=rag.weapons[1].weaponDef
local anti,active={},{}
for id,w in pairs(WeaponDefs) do if w.interceptor and w.interceptor>0 then anti[id]=true end end
function gadget:Initialize()
 for id in pairs(anti) do Script.SetWatchProjectile(id,true) end
end
local function draw(id,owner)
 local typ,target=Spring.GetProjectileTarget(id)
 if typ~=112 or Spring.GetProjectileDefID(target)~=carrier then return end
 local x,y,z=Spring.GetProjectilePosition(id)
 local dx,dy,dz=Spring.GetProjectileVelocity(id)
 if not x and owner then x,y,z=Spring.GetUnitPosition(owner); if x then y=y+40 end end
 if not x then return end
 local len=dx and math.sqrt(dx*dx+dy*dy+dz*dz) or 0
 if len>0.001 then dx,dy,dz=dx/len,dy/len,dz/len else dx,dy,dz=0,1,0 end
 Spring.SpawnCEG('tactrail',x,y,z,dx,dy,dz)
end
function gadget:ProjectileCreated(id,owner,wd) if anti[wd] then active[id]=owner or false; draw(id,owner) end end
function gadget:ProjectileDestroyed(id) active[id]=nil end
function gadget:GameFrame(n)
 if n%3~=0 then return end
 for id,owner in pairs(active) do
  if Spring.GetProjectilePosition(id) then draw(id,owner) else active[id]=nil end
 end
end
