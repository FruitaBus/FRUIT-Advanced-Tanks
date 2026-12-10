function gadget:GetInfo()
 return {name='FRUIT Ragnarok Interception', desc='Experimental three-hit carrier and impact payload', author='FRUIT Industries', layer=1, enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end
local ud=UnitDefNames.fruit_ragnarok
local trinity=UnitDefNames.staticnuke
if not ud or not trinity then return false end
local carrier=ud.weapons[1].weaponDef
local visual=trinity.weapons[1].weaponDef
local anti={}
for id,wd in pairs(WeaponDefs) do
 if wd.interceptor and wd.interceptor>0 then anti[id]=true end
end
local missiles, pending, interceptors = {}, {}, {}
local frame=0
local function say(id,msg)
 Spring.Echo('[Ragnarok] projectile '..id..': '..msg)
end
local function snapshot(id,owner)
 local x,y,z=Spring.GetProjectilePosition(id)
 local typ,t=Spring.GetProjectileTarget(id)
 if x and typ==103 and type(t)=='table' then
  return {owner=owner, hits=0, target=t, born=frame}
 end
end
function gadget:Initialize()
 if not Spring.SpawnExplosion or not Spring.SetProjectileIsIntercepted or not Spring.DeleteProjectile then
  Spring.Echo('[Ragnarok] Required Recoil APIs missing; carrier remains harmless.')
  gadgetHandler:RemoveGadget(self); return
 end
 Script.SetWatchProjectile(carrier,true)
 Script.SetWatchExplosion(carrier,true)
 for id in pairs(anti) do
  Script.SetWatchProjectile(id,true)
  Script.SetWatchExplosion(id,true)
 end
end
function gadget:ProjectileCreated(id,owner,weapon)
 if weapon==carrier then
  -- Target may be finalized after creation. Capture on the next game frame if needed.
  missiles[id]=snapshot(id,owner) or {owner=owner,hits=0,born=frame}
  say(id,'launched; integrity 3/3')
 elseif anti[weapon] then
  local typ,target=Spring.GetProjectileTarget(id)
  interceptors[id]=(typ==112 and target) or false
 end
end
function gadget:Explosion_GetWantedWeaponDef()
 local r={carrier}; for id in pairs(anti) do r[#r+1]=id end; table.sort(r); return r
end
function gadget:Explosion(w,x,y,z,owner,id)
 if w==carrier then
  local m=missiles[id]
  if m then
   local p=pending[id]
   if not p then p={x=x,y=y,z=z,hits={},frame=frame}; pending[id]=p end
   -- Keep the most recent collision location for ground impact classification.
   p.x,p.y,p.z=x,y,z
  end
  return true -- suppress carrier graphics, not damage (carrier damage is zero)
 elseif anti[w] then
  local typ,target=Spring.GetProjectileTarget(id)
  if typ~=112 then target=interceptors[id] end
  -- Recoil collides the target first, then the interceptor. Require both events.
  local p=target and pending[target]
  if p and missiles[target] and p.frame==frame then p.hits[id]=true end
 end
 return false -- leave normal interception effects alone
end
function gadget:ProjectileDestroyed(id)
 interceptors[id]=nil
 if missiles[id] then
  -- A collision may be delivered before the destroy notification. Keep it until resolved.
  if pending[id] then missiles[id].dead=true else missiles[id]=nil end
 end
end
local function payload(id,m,p)
 local owner=m.owner
 local args={weaponDef=visual, damages={ [0]=35000, craterMult=6, craterBoost=6, impulseBoost=0.5, impulseFactor=0.2 }, damageAreaOfEffect=1800, craterAreaOfEffect=1800, edgeEffectiveness=0.3, explosionSpeed=WeaponDefs[visual].explosionSpeed or 100, gfxMod=1, damageGround=true, ignoreOwner=false}
 -- Explicit uniform damage for every armor class; SpawnExplosion defaults to 1 otherwise.
 for k,v in pairs(Game.armorTypes or {}) do
  if type(k)=='number' then args.damages[k]=35000 end
  if type(v)=='number' then args.damages[v]=35000 end
 end
 if owner and Spring.ValidUnitID(owner) and not Spring.GetUnitIsDead(owner) then args.owner=owner end
 Spring.SpawnExplosion(p.x,p.y,p.z,0,1,0,args)
 Spring.SpawnCEG('fruit_ragnarok_ground',p.x,p.y,p.z,0,1,0,1800)
 say(id,'impact; full blast applied once')
end
local function finish(id)
 missiles[id]=nil; pending[id]=nil
 Spring.DeleteProjectile(id)
end
function gadget:GameFrame(n)
 frame=n
 -- Refresh target associations for in-flight native interceptors.
 for id in pairs(interceptors) do
  local typ,target=Spring.GetProjectileTarget(id)
  if typ==112 then interceptors[id]=target end
 end
 local ids={}; for id in pairs(missiles) do ids[#ids+1]=id end; table.sort(ids)
 for _,id in ipairs(ids) do
  local m=missiles[id]
  local p=pending[id]
  local x,y,z=Spring.GetProjectilePosition(id)
  if not m.target and x then
   local typ,t=Spring.GetProjectileTarget(id)
   if typ==103 then m.target=t end
  end
  if p then
   pending[id]=nil
   local hits=0; for _ in pairs(p.hits) do hits=hits+1 end
   if hits>0 then
    m.hits=m.hits+hits
    if m.hits>=3 then
     say(id,'integrity 0/3; intercepted, no payload')
     -- Pure visual: use the existing Zero-K aerial intercept CEG exactly once.
     -- Do not call SpawnExplosion, which would apply gameplay damage.
     Spring.SpawnCEG('ANTINUKE',p.x,p.y,p.z,0,1,0,1800)
     if GG and GG.CustomExplosionLight then
      GG.CustomExplosionLight('gadget_nuke_intercepted_distortion',p.x,p.y,p.z,m.owner)
     end
     finish(id)
    elseif m.dead or not x then
     say(id,'engine removed carrier early; no payload (test failure)')
     finish(id)
    else
     say(id,'interception survived; integrity '..(3-m.hits)..'/3')
     -- Permit another native interception instead of leaving the target marked reserved.
     Spring.SetProjectileIsIntercepted(id,false)
    end
   else
    local ground=math.max(0,Spring.GetGroundHeight(p.x,p.z))
    local t=m.target
    local nearTarget=t and ((p.x-t[1])^2+(p.z-t[3])^2<400^2)
    if p.y<=ground+100 or (nearTarget and p.y<=math.max(ground,t[2])+200) then
     -- Remove before payload to avoid recursive/duplicate carrier processing.
     finish(id); payload(id,m,p)
    else
     say(id,'unmatched airborne collision; no payload (test failure)')
     finish(id)
    end
   end
  elseif m.dead or not x or n-m.born>6000 then
   finish(id)
  end
 end
end
