-- Stock Blitz (corseal.S3O) chassis, with the two existing barrels repurposed.
-- Piece offsets verified against upstream model blob ac3ace5bdadac67e6bdc474051101d6062b2d2c8.
include 'constants.lua'
include 'trackControl.lua'
local main,turret,sleeve,barrel1,flare1,barrel2,flare2=piece('main','turret','sleeve','barrel1','flare1','barrel2','flare2')
local tracks={piece('tracks1','tracks2','tracks3','tracks4')}
local TURRET_SPEED=math.rad(500)
local GUN_SPEED=math.rad(150)
local SIG_AIM,SIG_TRACK,SIG_MAIN_RECOIL,SIG_MG_RECOIL=1,2,4,8
local aligned=false
local headingNow,pitchNow=0,0
local function angularDifference(a,b) return math.abs((a-b+math.pi)%(2*math.pi)-math.pi) end
local function Restore()
 Sleep(3000)
 aligned=false
 Turn(turret,y_axis,0,TURRET_SPEED/2)
 Turn(sleeve,x_axis,0,GUN_SPEED/2)
end
function script.Create()
 -- S3O original barrel origins relative to sleeve: (-2.1,0,5.45) and (2.1,0,5.45).
 -- UnitScript.Move destinations are offsets from those original positions.
 local scale=(Spring.UnitScript and Spring.UnitScript.Scale) or Scale
 if scale then
  Move(barrel1,x_axis,2.1); Move(barrel1,y_axis,0.95)
  Move(barrel2,x_axis,-2.1); Move(barrel2,y_axis,-0.85)
  scale(barrel1,1.40); scale(barrel2,0.55)
 else
  -- Older engines: preserve nonintersecting stock side-by-side barrels.
  Spring.Echo('[Sabre] Piece scaling unavailable; using original Blitz barrel geometry.')
 end
 Show(tracks[1]); for i=2,4 do Hide(tracks[i]) end
 InitiailizeTrackControl({wheels={
  large={piece('wheels2','wheels3','wheels4','wheels5','wheels6')},
  small={piece('wheels1','wheels7')},
 },tracks=tracks,signal=SIG_TRACK,smallSpeed=math.rad(960),smallAccel=math.rad(400),smallDecel=math.rad(600),largeSpeed=math.rad(600),largeAccel=math.rad(200),largeDecel=math.rad(300),trackPeriod=30})
 moving=false
 while select(5,Spring.GetUnitHealth(unitID))<1 do Sleep(250) end
 StartThread(GG.Script.SmokeUnit,unitID,{main,turret})
 -- No stock Blitz AnimationControl thread: removes its idle lightning sparks.
end
function script.StartMoving() StartThread(TrackControlStartMoving) end
function script.StopMoving() moving=false; TrackControlStopMoving() end
function script.AimFromWeapon(n) return turret end
function script.QueryWeapon(n) return n==2 and flare2 or flare1 end
function script.AimWeapon(n,h,p)
 -- Main weapon is the only turret driver. Coax follows its target via slaveTo.
 if n==2 then
  return aligned and angularDifference(h,headingNow)<0.12 and angularDifference(p,pitchNow)<0.18
 end
 Signal(SIG_AIM); SetSignalMask(SIG_AIM)
 aligned=false
 Turn(turret,y_axis,h,TURRET_SPEED); Turn(sleeve,x_axis,-p,GUN_SPEED)
 WaitForTurn(turret,y_axis); WaitForTurn(sleeve,x_axis)
 headingNow,pitchNow=h,p; aligned=true
 StartThread(function() SetSignalMask(SIG_AIM); Restore() end)
 return true
end
function script.BlockShot(n,targetID,userTarget) return n==2 and not aligned or false end
local function Recoil(n)
 local barrel,signal,travel,speed
 if n==1 then barrel,signal,travel,speed=barrel1,SIG_MAIN_RECOIL,2.2,18
 else barrel,signal,travel,speed=barrel2,SIG_MG_RECOIL,0.25,12 end
 Signal(signal); SetSignalMask(signal)
 Move(barrel,z_axis,-travel,speed*3); Sleep(n==1 and 110 or 25)
 Move(barrel,z_axis,0,speed)
end
function script.Shot(n)
 EmitSfx(n==2 and flare2 or flare1,n==2 and 1025 or 1024)
 StartThread(Recoil,n)
end
function script.Killed(recentDamage,maxHealth)
 local severity=recentDamage/maxHealth
 Explode(main,SFX.NONE); Explode(turret,SFX.NONE)
 if severity<=0.25 then return 1 end
 local fx=SFX.FALL+SFX.SMOKE+SFX.FIRE
 Explode(barrel1,fx)
 if severity<=0.5 then return 1 end
 Explode(barrel2,fx); Explode(tracks[1],SFX.SHATTER+SFX.SMOKE+SFX.FIRE)
 for i=2,4 do Hide(tracks[i]) end
 return 2
end
