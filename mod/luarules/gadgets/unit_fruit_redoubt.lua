function gadget:GetInfo()
 return {name='FRUIT Redoubt controls',desc='Grounding, Overdrive, Pocket Merlin and Afterburner',author='F.R.U.I.T.',layer=5,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return end
local def=UnitDefNames.fruit_redoubt
if not def then return end
local GROUND,OVER,ROCKET,AFTER=39861,39862,39863,39864
local AFTER_DURATION,AFTER_COOLDOWN=300,3600
local GROUND_DURATION=240 -- 8 seconds at 30 simulation frames per second
local M,DEPLOY,SIEGE,WARM,BURST,RETRACT,RECOVER=0,1,2,3,4,5,6
local RWARM,RFIRE,RREC=7,8,9
local states={};local access={allied=true,inlos=true}
local sp=Spring
local MIN_RANGE=200
local SIEGE_MIN_RANGE=350
local function set(id,k,v) sp.SetUnitRulesParam(id,k,v,access) end
local function edit(id,cmd,values) local i=sp.FindUnitCmdDesc(id,cmd);if i then sp.EditUnitCmdDesc(id,i,values) end end
local function ranges(id,m)
 -- Prevent the engine AI from treating dormant artillery as the mobile engagement range.
 if not sp.SetUnitWeaponState or not def.weapons or not WeaponDefs then return end
 local maxRange=0
 for n,w in ipairs(def.weapons) do
  local active=(n==6 or n==7) or (n==8 and (m==RWARM or m==RFIRE)) or (m==M and n==1) or (m==SIEGE and (n==2 or n==3)) or ((m==WARM or m==BURST) and (n==4 or n==5))
  local wd=WeaponDefs[w.weaponDef];local range=active and wd.range or 1
  sp.SetUnitWeaponState(id,n,{range=range});maxRange=math.max(maxRange,range)
 end
 if sp.SetUnitMaxRange then sp.SetUnitMaxRange(id,maxRange) end
end
local function updateSpeed(id,s)
 local boosted=s.mode==M and s.afterEnd>sp.GetGameFrame()
 set(id,'selfMoveSpeedChange',s.mode==M and (boosted and 1.25 or 1) or 0)
 -- Stock Zero-K multiplies turn speed by selfMoveSpeedChange too; keep base turn rate.
 set(id,'selfTurnSpeedChange',boosted and 0.8 or 1)
 GG.UpdateUnitAttributes(id)
end
local function editAfter(id,s,f)
 local active=s.afterEnd>f
 local seconds=math.ceil(math.max(0,(active and s.afterEnd or s.afterReady)-f)/30)
 edit(id,AFTER,{name=active and ('Boost '..seconds..'s') or (seconds>0 and ('Afterburner '..seconds..'s') or 'Afterburner'),disabled=s.mode~=M or f<s.afterReady})
end
local function mode(id,s,m,deadline)
 s.mode=m;s.deadline=deadline;set(id,'fruit_mode',m);set(id,'fruit_mode_end',deadline or 0);set(id,'fruit_mode_start',sp.GetGameFrame())
 if m~=M and s.afterEnd>0 then s.afterEnd=0;set(id,'fruit_afterburner_end',0) end
 updateSpeed(id,s);editAfter(id,s,sp.GetGameFrame())
 ranges(id,m)
 local env=sp.UnitScript.GetScriptEnv(id)
 if env and env.SetRedoubtMode then sp.UnitScript.CallAsUnit(id,env.SetRedoubtMode,m) end
 edit(id,GROUND,{name=(m==SIEGE and 'Undeploy' or 'Grounding'),disabled=(m~=M and m~=SIEGE)})
 edit(id,OVER,{disabled=m~=M or sp.GetGameFrame()<s.ready})
 edit(id,ROCKET,{disabled=m~=M or sp.GetGameFrame()<s.rocketReady})
end
local function setup(id)
 if states[id] then return end
 local s={mode=M,ready=0,rocketReady=0,afterEnd=0,afterReady=0};states[id]=s
 sp.InsertUnitCmdDesc(id,{id=GROUND,type=CMDTYPE.ICON,name='Grounding',action='fruitground',texture='LuaUI/Images/commands/fruit/grounding.png',tooltip='Grounding Protocol (Alt+G): Deploy or retract in 8 seconds. While grounded, movement is locked and both artillery cannons alternate at range 350-1500. Defensive lasers remain active.'})
 sp.InsertUnitCmdDesc(id,{id=OVER,type=CMDTYPE.ICON_UNIT_OR_MAP,name='Overdrive',action='fruitoverdrive',texture='LuaUI/Images/commands/fruit/overdrive.png',cursor='Attack',tooltip='Overdrive Barrage (Alt+B): Select an enemy or ground at range 200-580. Brace 2s, fire four rapid twin-cannon volleys, 750 damage per shell (8s maximum), recover 2s, then 120s cooldown. Available in Mobile mode only.'})
 sp.InsertUnitCmdDesc(id,{id=ROCKET,type=CMDTYPE.ICON_MAP,name='Rocket Salvo',action='fruitrocket',texture='LuaUI/Images/commands/fruit/rocket.png',cursor='Attack',tooltip='Pocket Merlin: Select ground at range 200-1050. Brace 2.5s, launch eight saturation rockets, recover 1.5s. Independent 75s cooldown. Mobile only. Alt+R.'})
 sp.InsertUnitCmdDesc(id,{id=AFTER,type=CMDTYPE.ICON,name='Afterburner',action='fruitafterburner',texture='LuaUI/Images/commands/fruit/afterburner.png',tooltip='Afterburner (Alt+T): +25% maximum speed for 10 seconds. 120s cooldown from activation. Mobile only; preserves movement orders. Bracing cancels the boost.'})
 mode(id,s,M,nil);set(id,'fruit_cooldown_end',0);set(id,'fruit_rocket_cooldown_end',0);set(id,'fruit_afterburner_end',0);set(id,'fruit_afterburner_cooldown_end',0)
end
-- Filter automatic cannon targets before aiming. BlockShot also checks manual fire.
function gadget:AllowWeaponTarget(attackerID,targetID,weaponNum,weaponDefID,priority)
 if sp.GetUnitDefID(attackerID)==def.id and (weaponNum<=5 or weaponNum==8) then
  local x,_,z=sp.GetUnitPosition(attackerID)
  local tx,_,tz=sp.GetUnitPosition(targetID)
  local minimum=(weaponNum==2 or weaponNum==3) and SIEGE_MIN_RANGE or MIN_RANGE
  if x and tx and (x-tx)^2+(z-tz)^2<minimum^2 then return false,priority end
 end
 return true,priority
end
function gadget:Initialize()
 if Script then
  local watch=Script.SetWatchAllowTarget or Script.SetWatchWeapon
  if watch then for n,w in ipairs(def.weapons) do if n<=5 or n==8 then watch(w.weaponDef,true) end end end
 end
 assert(GG.UpdateUnitAttributes, "Redoubt requires Zero-K attribute gadget")
 gadgetHandler:RegisterCMDID(GROUND);gadgetHandler:RegisterCMDID(OVER);gadgetHandler:RegisterCMDID(ROCKET);gadgetHandler:RegisterCMDID(AFTER)
 for _,id in ipairs(sp.GetAllUnits()) do if sp.GetUnitDefID(id)==def.id then local _,_,_,_,b=sp.GetUnitHealth(id);if b==1 then setup(id) end end end
end
function gadget:UnitFinished(id,d) if d==def.id then setup(id) end end
function gadget:UnitDestroyed(id) states[id]=nil end
local blocked={[CMD.MOVE]=true,[CMD.PATROL]=true,[CMD.FIGHT]=true,[CMD.GUARD]=true,[31109]=true,[31110]=true}
-- Reject queued/inserted commands while immobilized as well. A next-frame
-- STOP avoids issuing a nested command during AllowCommand processing.
local function beginStationary(id,s,m,deadline)
 s.pendingStop=sp.GetGameFrame()+1
 set(id,'fruit_action_start',sp.GetGameFrame())
 mode(id,s,m,deadline)
end
local function prepareBarrage(id,s,f)
 -- Arm each scheduled shot once, using the same reloadState setter as Zero-K.
 -- Keep native engine range, aim, line-of-fire and stun checks intact.
 local shots=sp.GetUnitRulesParam(id,'fruit_barrage_shots') or 0
 if shots>=8 then return true end
 local slot=shots%2==0 and 4 or 5
 local env=sp.UnitScript.GetScriptEnv(id)
 if not env or not env.GetRedoubtBarrageSlot then return false end
 local expected,due,index=sp.UnitScript.CallAsUnit(id,env.GetRedoubtBarrageSlot)
 if expected==slot and index==shots and due and f>=due and s.armedShot~=shots then
  local stunned=sp.GetUnitIsStunned and sp.GetUnitIsStunned(id)
  local reloadMult=sp.GetUnitRulesParam(id,'totalReloadSpeedChange') or 1
  if not stunned and reloadMult>=1 and sp.SetUnitWeaponState then
   sp.SetUnitWeaponState(id,slot,'reloadState',f)
   s.armedShot=shots
  end
 end
 return false
end
-- Recoil builds differ on the optional dontForceTarget argument. Prefer the
-- implemented short form, and only fall back when the API rejects that form.
-- Check actual weapon target before retrying; never bypass normal weapon checks.
local function sameTarget(id,slot,p)
 local kind,user,t=sp.GetUnitWeaponTarget(id,slot)
 if #p==1 then return kind==1 and user and t==p[1] end
 return kind==2 and user and type(t)=='table' and t[1] and t[3]
   and (t[1]-p[1])^2+(t[3]-p[3])^2<=64
end
local targetStyle
local function assignTarget(id,slot,p)
 if sameTarget(id,slot,p) then return true end
 local function attempt(long)
  if #p==1 then
   if long then return pcall(sp.SetUnitTarget,id,p[1],false,true,false,slot) end
   return pcall(sp.SetUnitTarget,id,p[1],false,true,slot)
  end
  if long then return pcall(sp.SetUnitTarget,id,p[1],p[2],p[3],false,true,false,slot) end
  return pcall(sp.SetUnitTarget,id,p[1],p[2],p[3],false,true,slot)
 end
 local ok,ret=attempt(targetStyle=='long')
 if ok and sameTarget(id,slot,p) then targetStyle=targetStyle or 'short';return true end
 if not targetStyle then
  -- Old API variants may accept the call without using its weapon slot.
  local ok2,ret2=attempt(true)
  if ok2 and sameTarget(id,slot,p) then targetStyle='long';return true end
  if not ok2 and not ok then return false end
 end
 return sameTarget(id,slot,p) or false
end
local function target(id,s)
 for n=4,5 do assignTarget(id,n,s.target) end
end
local function rocketTarget(id,s)
 if s.rocketTarget then return assignTarget(id,8,s.rocketTarget) end
end
local function diagnostic(id,label,slots,shots)
 local pieces={}
 for _,n in ipairs(slots) do
  local kind,user,p=sp.GetUnitWeaponTarget(id,n)
  local desc=type(p)=='table' and table.concat(p,',') or tostring(p)
  local ok,can=pcall(sp.GetUnitWeaponCanFire,id,n)
  pieces[#pieces+1]='slot '..n..' kind='..tostring(kind)..' user='..tostring(user)..' target='..desc..' canFire='..tostring(ok and can)
 end
 sp.Echo('[FRUIT Redoubt] '..label..' unit='..id..' shots='..shots..' API='..tostring(targetStyle)..' '..table.concat(pieces,'; '))
end
function gadget:AllowCommand(id,d,team,cmd,p,opts)
 if d~=def.id then return true end
 local s=states[id];if not s then return cmd~=GROUND and cmd~=OVER and cmd~=ROCKET and cmd~=AFTER end
 local f=sp.GetGameFrame()
 if cmd==AFTER then
  if s.mode~=M or f<s.afterReady or (sp.GetUnitIsStunned and sp.GetUnitIsStunned(id)) then return false end
  s.afterEnd=f+AFTER_DURATION;s.afterReady=f+AFTER_COOLDOWN
  set(id,'fruit_afterburner_end',s.afterEnd);set(id,'fruit_afterburner_cooldown_end',s.afterReady)
  updateSpeed(id,s);editAfter(id,s,f);return false
 elseif cmd==GROUND then
  if s.mode==M then beginStationary(id,s,DEPLOY,f+GROUND_DURATION)
  elseif s.mode==SIEGE then beginStationary(id,s,RETRACT,f+GROUND_DURATION) end
  return false
 elseif cmd==ROCKET then
  if s.mode~=M or f<s.rocketReady or #p~=3 then return false end
  local tx,tz=p[1],p[3]
  if type(tx)~='number' or type(tz)~='number' or tx~=tx or tz~=tz or tx<0 or tz<0 or tx>Game.mapSizeX or tz>Game.mapSizeZ then return false end
  local x,_,z=sp.GetUnitPosition(id)
  if not x or (x-tx)^2+(z-tz)^2>1050^2 or (x-tx)^2+(z-tz)^2<MIN_RANGE^2 then return false end
  local ty=sp.GetGroundHeight(tx,tz)
  s.rocketTarget={tx,ty,tz};s.rocketStarted=false;s.rocketArmed=false
  set(id,'fruit_rocket_x',tx);set(id,'fruit_rocket_z',tz);set(id,'fruit_rocket_shots',0);set(id,'fruit_rocket_started',0)
  beginStationary(id,s,RWARM,f+75);return false
 elseif cmd==OVER then
  if s.mode~=M or f<s.ready or (#p~=1 and #p~=3) then return false end
  local x,y,z=sp.GetUnitPosition(id);local tx,ty,tz
  if #p==1 then
   if not sp.ValidUnitID(p[1]) or sp.GetUnitIsDead(p[1]) or sp.AreTeamsAllied(team,sp.GetUnitTeam(p[1])) then return false end
   local targetDef=UnitDefs[sp.GetUnitDefID(p[1])]
   if targetDef and targetDef.canFly then return false end
   tx,ty,tz=sp.GetUnitPosition(p[1])
  else tx,ty,tz=p[1],p[2],p[3] end
  if not x or not tx or not tz or (x-tx)^2+(z-tz)^2>580^2 or (x-tx)^2+(z-tz)^2<MIN_RANGE^2 then return false end
  set(id,'fruit_barrage_shots',0);s.armedShot=nil;s.lastPos={tx,ty,tz};s.target={}; for i=1,#p do s.target[i]=p[i] end;set(id,'fruit_target_unit',#p==1 and p[1] or -1);set(id,'fruit_target_x',tx);set(id,'fruit_target_z',tz)
  beginStationary(id,s,WARM,f+60);return false
 end
 local effective=cmd==CMD.INSERT and p[2] or cmd
 if s.mode~=M and (blocked[effective] or effective==CMD.INSERT) then return false end
 if (s.mode==WARM or s.mode==BURST or s.mode==RECOVER or s.mode==RWARM or s.mode==RFIRE or s.mode==RREC) and effective==CMD.ATTACK then return false end
 return true
end
-- Cosmetic exhaust only. CEG visibility follows engine LOS; never affects gameplay.
local function exhaust(id)
 if not sp.SpawnCEG or not sp.GetUnitDirection then return end
 local x,y,z=sp.GetUnitPosition(id)
 local fx,fy,fz=sp.GetUnitDirection(id)
 if not (x and fx and fz) then return end
 local len=math.sqrt(fx*fx+fz*fz)
 if len<0.001 then return end
 fx,fz=fx/len,fz/len
 -- Model front is +Z. Two outlets on the rear deck, independent of turret yaw.
 for _,side in ipairs({-1,1}) do
  sp.SpawnCEG('fruit_redoubt_exhaust',x-44*fx+side*22*fz,y+27,z-44*fz-side*22*fx,-fx,0.30,-fz)
 end
end
function gadget:GameFrame(f)
 for id,s in pairs(states) do
  if s.pendingStop and f>=s.pendingStop then
   s.pendingStop=nil
   sp.GiveOrderToUnit(id,CMD.STOP,{},0)
   -- STOP clears the old attack target as well as movement. Assign the new
   -- ability target only afterwards, not in the AllowCommand callback.
   if s.mode==WARM then target(id,s) elseif s.mode==RWARM then rocketTarget(id,s) end
  end
  if s.afterEnd>0 and f>=s.afterEnd then
   s.afterEnd=0;set(id,'fruit_afterburner_end',0);updateSpeed(id,s);editAfter(id,s,f)
  end
  if s.mode==M and s.afterEnd>f and f%6==0 then exhaust(id) end
  if f%30==0 or f==s.afterReady then editAfter(id,s,f) end
  if s.mode==RWARM or s.mode==RFIRE then
   if f%5==0 then rocketTarget(id,s) end
   if s.mode==RFIRE then
    if not s.rocketArmed and rocketTarget(id,s) then
     local stunned=sp.GetUnitIsStunned and sp.GetUnitIsStunned(id)
     local mult=sp.GetUnitRulesParam(id,'totalReloadSpeedChange') or 1
     if not stunned and mult>=1 then sp.SetUnitWeaponState(id,8,'reloadState',f);s.rocketArmed=true end
    end
    local shots=sp.GetUnitRulesParam(id,'fruit_rocket_shots') or 0
    if shots>0 and not s.rocketStarted then
     s.rocketStarted=true;set(id,'fruit_rocket_started',1)
     -- Once a native salvo begins, give it time to finish even if aiming took longer.
     s.deadline=f+120;set(id,'fruit_mode_end',s.deadline);set(id,'fruit_mode_start',f)
    end
    if shots>=8 then mode(id,s,RREC,f+45) end
   end
  end
  if s.mode==WARM or s.mode==BURST then
   local lost=#s.target==1 and (not sp.ValidUnitID(s.target[1]) or sp.GetUnitIsDead(s.target[1]))
   if lost and s.lastPos then
    s.target=s.lastPos;set(id,'fruit_target_unit',-1);set(id,'fruit_target_x',s.target[1]);set(id,'fruit_target_z',s.target[3]);target(id,s)
   elseif f%5==0 then
    if #s.target==1 then
     local x,y,z=sp.GetUnitPosition(s.target[1]);if x then s.lastPos={x,y,z} end
    end
    target(id,s)
   end
  end
  if s.mode==BURST and prepareBarrage(id,s,f) then
   mode(id,s,RECOVER,f+60)
  end
  if s.deadline and f>=s.deadline then
   if s.mode==RWARM then mode(id,s,RFIRE,f+240);rocketTarget(id,s)
   elseif s.mode==RFIRE then
    diagnostic(id,'Rocket timeout',{8},sp.GetUnitRulesParam(id,'fruit_rocket_shots') or 0)
    mode(id,s,RREC,f+45)
   elseif s.mode==RREC then
    s.rocketReady=f+2250;set(id,'fruit_rocket_cooldown_end',s.rocketReady)
    sp.SetUnitTarget(id,nil);s.rocketTarget=nil;mode(id,s,M,nil)
   elseif s.mode==DEPLOY then mode(id,s,SIEGE,nil)
   elseif s.mode==RETRACT then mode(id,s,M,nil)
   elseif s.mode==WARM then
    mode(id,s,BURST,f+240)
    target(id,s)
    prepareBarrage(id,s,f)
   elseif s.mode==BURST then
    diagnostic(id,'Overdrive timeout',{4,5},sp.GetUnitRulesParam(id,'fruit_barrage_shots') or 0)
    mode(id,s,RECOVER,f+60)
   elseif s.mode==RECOVER then s.ready=f+3600;set(id,'fruit_cooldown_end',s.ready);sp.SetUnitTarget(id,nil);s.target=nil;mode(id,s,M,nil) end
  end
  if s.mode==M and s.ready==f then edit(id,OVER,{disabled=false}) end
  if s.mode==M and s.rocketReady==f then edit(id,ROCKET,{disabled=false}) end
 end
end
