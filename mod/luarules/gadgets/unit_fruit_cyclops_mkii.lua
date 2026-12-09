function gadget:GetInfo() return {name='FRUIT Cyclops Mk II',desc='Overdrive and rear armor',author='F.R.U.I.T.',layer=5,enabled=true} end
if not gadgetHandler:IsSyncedCode() then return end
local def=UnitDefNames.fruit_cyclops_mkii
if not def then return end
local sp=Spring
local OVER=39865
local WARM,WINDOW,COOLDOWN=45,240,2700
local MODEL_SCALE=1.12
local states={};local access={allied=true,inlos=true}
local function set(id,k,v) sp.SetUnitRulesParam(id,'fruit_mkii_'..k,v,access) end
local function edit(id,s,f)
 local i=sp.FindUnitCmdDesc(id,OVER);if not i then return end
 local remaining=math.max(0,math.ceil((s.ready-f)/30))
 local name=s.mode==1 and 'Bracing' or s.mode==2 and 'Overdrive' or remaining>0 and ('Overdrive '..remaining..'s') or 'Overdrive'
 sp.EditUnitCmdDesc(id,i,{name=name,disabled=s.mode~=0 or remaining>0})
end
local function order(id,s,cmd,p)
 s.internal=true;sp.GiveOrderToUnit(id,cmd,p,0);s.internal=false
end
local function mode(id,s,m,endFrame)
 s.mode=m;s.deadline=endFrame or 0
 set(id,'mode',m);set(id,'phase_end',s.deadline);set(id,'phase_start',sp.GetGameFrame())
 sp.SetUnitRulesParam(id,'selfMoveSpeedChange',m==0 and 1 or 0,access)
 GG.UpdateUnitAttributes(id)
 local env=sp.UnitScript.GetScriptEnv(id)
 if env and env.SetCyclopsMkIIMode then sp.UnitScript.CallAsUnit(id,env.SetCyclopsMkIIMode,m) end
 edit(id,s,sp.GetGameFrame())
end
local function finish(id,s,f)
 -- No free ordinary shell on completion. Respect any longer existing reload.
 local reload=sp.GetUnitWeaponState(id,1,'reloadState') or f
 local mult=math.max(0.01,sp.GetUnitRulesParam(id,'totalReloadSpeedChange') or 1)
 local base=WeaponDefs[def.weapons[1].weaponDef].reload
 sp.SetUnitWeaponState(id,1,'reloadState',math.max(reload,f+math.ceil(base*30/mult)))
 mode(id,s,0);s.target=nil;s.pendingStop=false;order(id,s,CMD.STOP,{})
end
local function resizeCollision(id)
 if sp.GetUnitRulesParam(id,'fruit_mkii_collision_scaled')==1 or sp.GetUnitRulesParam(id,'fruit_mkii_visual_scale')~=MODEL_SCALE then return end
 if not (sp.GetUnitCollisionVolumeData and sp.SetUnitCollisionVolumeData and sp.GetUnitRadius and sp.GetUnitHeight and sp.SetUnitRadiusAndHeight) then return end
 local x,y,z,ox,oy,oz,vt,tt,axis=sp.GetUnitCollisionVolumeData(id)
 local radius,height=sp.GetUnitRadius(id),sp.GetUnitHeight(id)
 if not (x and y and z and ox and oy and oz and vt and tt and axis and radius and height) then return end
 sp.SetUnitCollisionVolumeData(id,x*MODEL_SCALE,y*MODEL_SCALE,z*MODEL_SCALE,ox*MODEL_SCALE,oy*MODEL_SCALE,oz*MODEL_SCALE,vt,tt,axis)
 sp.SetUnitRadiusAndHeight(id,radius*MODEL_SCALE,height*MODEL_SCALE)
 set(id,'collision_scaled',1)
end
local function setup(id)
 if states[id] then return end
 local s={mode=0,ready=0};states[id]=s
 resizeCollision(id)
 set(id,'mode',0);set(id,'ready',0);set(id,'shots',0);set(id,'phase_end',0)
 sp.InsertUnitCmdDesc(id,{id=OVER,type=CMDTYPE.ICON_UNIT_OR_MAP,name='Overdrive',action='fruitmkiioverdrive',cursor='Attack',texture='LuaUI/Images/commands/fruit/mkii_overdrive.png',tooltip='Alt+B: target within 450. 1.5s brace, four stock shells at 1s intervals, 90s cooldown. STOP cancels.'})
end
function gadget:Initialize()
 assert(GG.UpdateUnitAttributes,'Cyclops Mk II requires Zero-K attribute gadget')
 gadgetHandler:RegisterCMDID(OVER)
 for _,id in ipairs(sp.GetAllUnits()) do if sp.GetUnitDefID(id)==def.id then local _,_,_,_,b=sp.GetUnitHealth(id);if b==1 then setup(id) end end end
end
function gadget:UnitFinished(id,d) if d==def.id then setup(id) end end
function gadget:UnitDestroyed(id) states[id]=nil end
local function position(p)
 if #p==1 then
  if not sp.ValidUnitID(p[1]) or sp.GetUnitIsDead(p[1]) then return end
  return sp.GetUnitPosition(p[1])
 elseif #p==3 then return p[1],p[2],p[3] end
end
local function validTarget(id,p)
 if #p==1 then
  if p[1]==id then return false end
  local d=sp.GetUnitDefID(p[1]);local t=sp.GetUnitTeam(p[1]);local own=sp.GetUnitTeam(id)
  if not d or not t or sp.AreTeamsAllied(own,t) then return false end
 elseif #p==3 then
  for i=1,3 do if type(p[i])~='number' or p[i]~=p[i] or math.abs(p[i])==math.huge then return false end end
  if p[1]<0 or p[3]<0 or p[1]>Game.mapSizeX or p[3]>Game.mapSizeZ then return false end
 else return false end
 local x,_,z=sp.GetUnitPosition(id);local tx,_,tz=position(p)
 return x and tx and (x-tx)^2+(z-tz)^2<=450^2
end
function gadget:AllowCommand(id,d,team,cmd,p,opts)
 if d~=def.id then return true end
 local s=states[id]
 if not s then return cmd~=OVER end
 if s.internal then return true end
 local f=sp.GetGameFrame()
 if cmd==OVER then
  if s.mode~=0 or f<s.ready or sp.GetUnitIsStunned(id) or not validTarget(id,p) then return false end
  s.target={unpack(p)};s.ready=f+COOLDOWN;s.pendingStop=true
  set(id,'ready',s.ready);set(id,'shots',0)
  set(id,'target_unit',#p==1 and p[1] or -1)
  if #p==3 then set(id,'target_x',p[1]);set(id,'target_z',p[3]) end
  mode(id,s,1,f+WARM)
  return false
 end
 if s.mode~=0 then
  if cmd==CMD.STOP then s.cancel=true end
  -- Reject movement/attack/insert orders during commitment; allow stock state toggles.
  if cmd==CMD.FIRE_STATE or cmd==CMD.MOVE_STATE or cmd==CMD.ONOFF then return true end
  return false
 end
 return true
end
function gadget:GameFrame(f)
 for id,s in pairs(states) do
  if f%30==0 then resizeCollision(id) end
  if s.mode~=0 then
   if s.cancel then s.cancel=false;finish(id,s,f)
   elseif s.pendingStop then s.pendingStop=false;order(id,s,CMD.STOP,{});order(id,s,CMD.ATTACK,s.target)
   elseif not validTarget(id,s.target) then finish(id,s,f)
   elseif s.mode==1 and f>=s.deadline then mode(id,s,2,f+WINDOW)
   elseif s.mode==2 and ((sp.GetUnitRulesParam(id,'fruit_mkii_shots') or 0)>=4 or f>=s.deadline) then finish(id,s,f) end
  end
  if f%30==0 or s.ready==f then edit(id,s,f) end
 end
end
-- Direction is the hull forward vector relative to the attacker's position at damage time.
-- No modifier for aircraft, self/environmental damage, pure slow or paralysis.
function gadget:UnitPreDamaged(id,d,team,damage,paralyzer,weapon,projectile,attacker,attackerDef,attackerTeam)
 if d~=def.id or damage<=0 or paralyzer or not attacker or attacker==id then return damage end
 local a=UnitDefs[attackerDef or -1];local w=WeaponDefs[weapon or -1]
 if not a or a.canFly or not w or tonumber((w.customParams or {}).timeslow_onlyslow)==1 then return damage end
 local x,_,z=sp.GetUnitPosition(id);local ax,_,az=sp.GetUnitPosition(attacker)
 local fx,_,fz=sp.GetUnitDirection(id)
 if not x or not ax or not fx then return damage end
 local dx,dz=ax-x,az-z;local len=math.sqrt(dx*dx+dz*dz);local fl=math.sqrt(fx*fx+fz*fz)
 if len>0.001 and fl>0.001 and (dx*fx+dz*fz)/(len*fl)<=-0.7071067811865476 then return damage*1.25 end
 return damage
end
