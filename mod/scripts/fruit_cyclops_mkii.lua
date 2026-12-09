-- Reuse the original Cyclops script; preserve the main turret, recoil and track animation.
include 'tankheavyassault.lua'
local aimFrom,query,aim,block,shot=script.AimFromWeapon,script.QueryWeapon,script.AimWeapon,script.BlockShot,script.Shot
local fire=script.FireWeapon
local create=script.Create
local body, turret, sleeve, barrel = piece('body','turret1','sleeve1','barrel1')
local auxTurret,auxSleeve,auxGun,auxMuzzle=piece('turret2','sleeve2','gun2','firepoint2')
local MODEL_SCALE=1.12
-- The body is the parent of the moving turrets and tracks. Scale, rather than
-- locking a piece matrix, retains every stock child animation. Recoil 2026.07.04
-- exposes UnitScript.Scale; use a graceful fallback for older engines.
function script.Create()
 Hide(auxTurret);Hide(auxSleeve);Hide(auxGun);Hide(auxMuzzle)
 local scale=Spring.UnitScript and Spring.UnitScript.Scale
 if scale then
  scale(body,MODEL_SCALE)
  scale(turret,1.035)
  scale(sleeve,1.025)
  Spring.SetUnitRulesParam(unitID,'fruit_mkii_visual_scale',MODEL_SCALE,{allied=true,inlos=true})
 else
  Spring.Echo('[Cyclops Mk II] UnitScript.Scale unavailable; using stock-size chassis.')
 end
 return create()
end
-- Do not throw detached auxiliary-gun pieces on destruction.
function script.Killed(recentDamage,maxHealth)
 local severity=recentDamage/maxHealth
 if severity<0.25 then Explode(turret,SFX.SMOKE);return 1 end
 if severity<0.5 then
  Explode(barrel,SFX.FALL);Explode(sleeve,SFX.FALL);Explode(turret,SFX.SHATTER);Explode(body,SFX.SMOKE);return 1
 end
 local fx=SFX.FALL+SFX.SMOKE+SFX.FIRE+SFX.EXPLODE_ON_HIT
 Explode(barrel,fx);Explode(sleeve,fx);Explode(turret,severity<1 and SFX.SHATTER or fx)
 if severity>=1 then Explode(body,SFX.SHATTER) end
 return 2
end
local sp=Spring
local mode=0
local fired=0
local nextFrame=0
local function allowed(n)
 if n==1 then return mode==0 end
 return n==2 and mode==2 and fired<4
end
function SetCyclopsMkIIMode(m)
 mode=m
 if m==1 then fired=0;nextFrame=0 end
end
function script.AimFromWeapon(n) return aimFrom(n==2 and 1 or n) end
function script.QueryWeapon(n) return query(n==2 and 1 or n) end
function script.AimWeapon(n,h,p)
 if not allowed(n) and not (n==2 and mode==1) then return false end
 local ok=aim(n==2 and 1 or n,h,p)
 return ok and (allowed(n) or (n==2 and mode==1))
end
function script.BlockShot(n,targetID,userTarget)
 if not allowed(n) then return true end
 if n~=2 then return block and block(n,targetID,userTarget) or false end
 if sp.GetGameFrame()<nextFrame then return true end
 local kind,_,target=sp.GetUnitWeaponTarget(unitID,2)
 local t=sp.GetUnitRulesParam(unitID,'fruit_mkii_target_unit') or -1
 if t>=0 then return targetID~=t or kind~=1 or target~=t end
 local x=sp.GetUnitRulesParam(unitID,'fruit_mkii_target_x')
 local z=sp.GetUnitRulesParam(unitID,'fruit_mkii_target_z')
 return kind~=2 or type(target)~='table' or not x or not z or not target[1] or not target[3] or (target[1]-x)^2+(target[3]-z)^2>64
end
if fire then function script.FireWeapon(n) if allowed(n) then return fire(n==2 and 1 or n) end end end
function script.Shot(n)
 if n==2 then
  if mode~=2 or fired>=4 then return end
  fired=fired+1;nextFrame=sp.GetGameFrame()+30
  sp.SetUnitRulesParam(unitID,'fruit_mkii_shots',fired,{allied=true,inlos=true})
  return shot(1)
 end
 return shot(n)
end
