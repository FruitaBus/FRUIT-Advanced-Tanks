-- S3O piece animation and shot sequencing. All time is simulation time.
local turret=piece('turret')
local up,lo=piece('upper_pitch','lower_pitch')
local ur,lr=piece('upper_recoil','lower_recoil')
local um,lm=piece('upper_muzzle','lower_muzzle')
local ly,lp,lf=piece('left_laser_yaw','left_laser_pitch','left_laser_muzzle')
local ry,rp,rf=piece('right_laser_yaw','right_laser_pitch','right_laser_muzzle')
local legs={piece('left_fore_leg'),piece('left_aft_leg'),piece('right_fore_leg'),piece('right_aft_leg')}
local feet={piece('left_fore_foot'),piece('left_aft_foot'),piece('right_fore_foot'),piece('right_aft_foot')}
local slides={piece('left_fore_slide'),piece('left_aft_slide'),piece('right_fore_slide'),piece('right_aft_slide')}
local pads={piece('left_fore_pad'),piece('left_aft_pad'),piece('right_fore_pad'),piece('right_aft_pad')}
local wheels={}; for _,s in ipairs({'left','right'}) do for i=1,9 do wheels[#wheels+1]=piece(s..'_wheel_'..i) end end
local rocketPods={piece('left_rocket_pod'),piece('right_rocket_pod')}
local rocketMuzzles={}
for i=1,4 do
 rocketMuzzles[#rocketMuzzles+1]=piece('left_rocket_muzzle_'..i)
 rocketMuzzles[#rocketMuzzles+1]=piece('right_rocket_muzzle_'..i)
end
local rocketShots=0
local mode, nextSlot, nextFrame=0,2,0
local barrageShots=0
local MAX_BARRAGE_SHOTS=8
local MIN_RANGE=200
local SIEGE_MIN_RANGE=350
local MODEL_SCALE=1.6
local lastHeavyAim=-1000
local idleCentered=false
local IDLE_RETURN_FRAMES=45
local function r(d) return math.rad(d) end
local function enabled(n)
 if n==8 then return mode==8 and rocketShots<8 end
 if n>=6 then return true end
 if mode==0 then return n==1 end
 if mode==2 then return n==nextSlot and Spring.GetGameFrame()>=nextFrame end
 if mode==4 then return barrageShots<MAX_BARRAGE_SHOTS and n==nextSlot and Spring.GetGameFrame()>=nextFrame end
 return false
end
function SetRedoubtMode(m)
 mode=m; idleCentered=false;lastHeavyAim=Spring.GetGameFrame(); nextSlot=(m==4 and 4 or 2);nextFrame=Spring.GetGameFrame()
 if m==4 then barrageShots=0 end
 if m==7 then
  rocketShots=0
  for _,p in ipairs(rocketPods) do Turn(p,x_axis,-r(25),r(45)) end
 elseif m==9 or m==0 then
  for _,p in ipairs(rocketPods) do Turn(p,x_axis,0,r(45)) end
 end
 -- Four stabilizers splay down/out; lowering translation puts feet near ground.
 if m==1 then
  for i,p in ipairs(legs) do local sign=i<=2 and -1 or 1; Turn(p,z_axis,r(sign*42),r(20));Move(slides[i],y_axis,-8.2*MODEL_SCALE,4*MODEL_SCALE);Move(feet[i],y_axis,-8.2*MODEL_SCALE,4*MODEL_SCALE);Turn(pads[i],z_axis,r(-sign*42),r(20)) end
  Turn(up,x_axis,-r(12),r(12));Turn(lo,x_axis,-r(8),r(12))
 elseif m==5 then
  for i,p in ipairs(legs) do Turn(p,z_axis,0,r(20));Move(slides[i],y_axis,0,4*MODEL_SCALE);Move(feet[i],y_axis,0,4*MODEL_SCALE);Turn(pads[i],z_axis,0,r(20)) end
  Turn(up,x_axis,0,r(20));Turn(lo,x_axis,0,r(20))
 elseif m==0 or m==6 then
  Turn(up,x_axis,0,r(25));Turn(lo,x_axis,0,r(25))
 end
end
-- Continuous, distance-driven track loops. S3O offsets are baked at phase zero.
local LINK_COUNT=64
local HALF_LENGTH,RADIUS,CENTER_Y=28.35*MODEL_SCALE,5.5*MODEL_SCALE,6.3*MODEL_SCALE
local STRAIGHT,ARC=2*HALF_LENGTH,math.pi*RADIUS
local LOOP=2*(STRAIGHT+ARC)
local PITCH=LOOP/LINK_COUNT
local SIG_TREADS=64
local function trackPose(s)
 s=s%LOOP
 if s<STRAIGHT then return CENTER_Y+RADIUS,-HALF_LENGTH+s,0 end
 s=s-STRAIGHT
 if s<ARC then local a=s/RADIUS;return CENTER_Y+RADIUS*math.cos(a),HALF_LENGTH+RADIUS*math.sin(a),a end
 s=s-ARC
 if s<STRAIGHT then return CENTER_Y-RADIUS,HALF_LENGTH-s,math.pi end
 local a=math.pi+(s-STRAIGHT)/RADIUS
 return CENTER_Y+RADIUS*math.cos(a),-HALF_LENGTH+RADIUS*math.sin(a),a
end
local tracks={{phase=0,links={},wheelAngle=0},{phase=0,links={},wheelAngle=0}}
for side,s in ipairs({'left','right'}) do
 for i=1,LINK_COUNT do
  local y,z,a=trackPose((i-1)*PITCH)
  tracks[side].links[i]={p=piece(s..'_track_link_'..string.format('%02d',i)),y=y,z=z,a=a}
 end
end
local function advanceTrack(side,d)
 if math.abs(d)<0.0001 then return end
 local t=tracks[side];t.phase=(t.phase+d)%LOOP
 for i,k in ipairs(t.links) do
  local y,z,a=trackPose((i-1)*PITCH+t.phase)
  -- Move is relative to original S3O pivot; turn is relative to baked link orientation.
  Move(k.p,y_axis,y-k.y);Move(k.p,z_axis,z-k.z);Turn(k.p,x_axis,(a-k.a)%(2*math.pi))
 end
 t.wheelAngle=(t.wheelAngle+d/(3.675*MODEL_SCALE))%(2*math.pi)
 for i=1,9 do Turn(wheels[(side-1)*9+i],x_axis,t.wheelAngle) end
end
local function trackStep(travel,turn)
 -- Positive heading turns toward +X; left tread travels further on right turns.
 advanceTrack(1,travel+25.725*MODEL_SCALE*turn)
 advanceTrack(2,travel-25.725*MODEL_SCALE*turn)
end
local function trackLoop()
 Signal(SIG_TREADS);SetSignalMask(SIG_TREADS)
 local x,_,z=Spring.GetUnitPosition(unitID);local h=Spring.GetUnitHeading(unitID)
 while true do
  Sleep(33)
  local nx,_,nz=Spring.GetUnitPosition(unitID);local nh=Spring.GetUnitHeading(unitID)
  if nx and x and nh and h then
   local dh=((nh-h+32768)%65536-32768)*2*math.pi/65536
   local mid=h*2*math.pi/65536+dh/2
   local dx,dz=nx-x,nz-z
   local travel=dx*math.sin(mid)+dz*math.cos(mid)
   -- No animation while braced, being built, or teleported.
   if mode==0 and dx*dx+dz*dz<100 and math.abs(dh)<0.5 then trackStep(travel,dh) end
  end
  x,z,h=nx,nz,nh
 end
end
local function returnTurret()
 Turn(turret,y_axis,0,r(40));Turn(up,x_axis,0,r(25));Turn(lo,x_axis,0,r(25))
 idleCentered=true
end
local function activeHeavyTarget(n,min,max)
 local kind,_,t=Spring.GetUnitWeaponTarget(unitID,n)
 local tx,tz
 if kind==1 and type(t)=='number' then
  if Spring.GetUnitIsDead and Spring.GetUnitIsDead(t) then return false end
  local x,_,z=Spring.GetUnitPosition(t);tx,tz=x,z
 elseif kind==2 and type(t)=='table' then tx,tz=t[1],t[3] end
 local x,_,z=Spring.GetUnitPosition(unitID)
 if not (x and z and tx and tz) then return false end
 local d=(x-tx)^2+(z-tz)^2
 return d>=min^2 and d<=max^2
end
local function idleStep()
 if mode~=0 and mode~=2 then return end
 local targeting=mode==0 and activeHeavyTarget(1,MIN_RANGE,580) or
  mode==2 and (activeHeavyTarget(2,SIEGE_MIN_RANGE,1500) or activeHeavyTarget(3,SIEGE_MIN_RANGE,1500))
 if targeting then idleCentered=false;return end
 if not idleCentered and Spring.GetGameFrame()-lastHeavyAim>=IDLE_RETURN_FRAMES then returnTurret() end
end
local function idleLoop()
 while true do Sleep(250);idleStep() end
end
function script.Create() StartThread(trackLoop);StartThread(idleLoop) end
-- Position sampling also catches reversing, pivot turns and deceleration.
function script.StartMoving() end
function script.StopMoving() end
local function gun(n)
 if n==2 or n==4 then return turret,up,um,ur end
 if n==6 then return ly,lp,lf,nil end
 if n==7 then return ry,rp,rf,nil end
 return turret,lo,lm,lr
end
function script.AimFromWeapon(n) if n==8 then return rocketPods[1] end; local _,p=gun(n);return p end
function script.QueryWeapon(n) if n==8 then return rocketMuzzles[math.min(rocketShots+1,8)] end; local _,_,m=gun(n);return m end
local function canAim(n)
 if n==8 then return mode==7 or (mode==8 and rocketShots<8) end
 if n>=6 then return true end
 if mode==0 then return n==1 end
 if mode==2 then return n==2 or n==3 end
 if mode==3 or mode==4 then return n==4 or n==5 end
 return false
end
function script.AimWeapon(n,heading,pitch)
 if not canAim(n) then return false end
 if n==8 then
  Turn(turret,y_axis,heading,r(90))
  for _,p in ipairs(rocketPods) do Turn(p,x_axis,-pitch,r(90)) end
  WaitForTurn(turret,y_axis);for _,p in ipairs(rocketPods) do WaitForTurn(p,x_axis) end
  return canAim(n)
 end
 local yaw,barrel=gun(n)
 if n<=5 then lastHeavyAim=Spring.GetGameFrame();idleCentered=false end
 local yawRate=n>=6 and 180 or ((mode==3 or mode==4) and 240 or 60)
 local pitchRate=n>=6 and 150 or ((mode==3 or mode==4) and 180 or 55)
 if mode==2 and n<=5 then yawRate=yawRate*1.15;pitchRate=pitchRate*1.15 end
 Turn(yaw,y_axis,heading,r(yawRate))
 Turn(barrel,x_axis,-pitch,r(pitchRate))
 -- The unused upper barrel follows the mobile gun at a relaxed travel rate.
 if n==1 then Turn(up,x_axis,-pitch,r(35)) end
 WaitForTurn(yaw,y_axis);WaitForTurn(barrel,x_axis)
 return canAim(n)
end
-- Last-line shot gate covers automatic targets, manual targets and attack-ground.
local function insideMinimum(n,targetID)
 local x,_,z=Spring.GetUnitPosition(unitID)
 local tx,tz
 if targetID and targetID>0 then
  local a,_,b=Spring.GetUnitPosition(targetID);tx,tz=a,b
 else
  local kind,_,p=Spring.GetUnitWeaponTarget(unitID,n)
  if kind==1 and type(p)=='number' then local a,_,b=Spring.GetUnitPosition(p);tx,tz=a,b
  elseif kind==2 and type(p)=='table' then tx,tz=p[1],p[3] end
 end
 -- Fail closed if an armed heavy weapon has no valid target position.
 local minimum=(n==2 or n==3) and SIEGE_MIN_RANGE or MIN_RANGE
 return not (x and z and tx and tz) or (x-tx)^2+(z-tz)^2<minimum^2
end
function script.BlockShot(n,targetID,userTarget)
 if not enabled(n) then return true end
 if (n<=5 or n==8) and insideMinimum(n,targetID) then return true end
 if n==8 then
  local kind,_,p=Spring.GetUnitWeaponTarget(unitID,n)
  local x=Spring.GetUnitRulesParam(unitID,'fruit_rocket_x');local z=Spring.GetUnitRulesParam(unitID,'fruit_rocket_z')
  return kind~=2 or type(p)~='table' or not x or not z or (p[1]-x)^2+(p[3]-z)^2>64
 end
 if mode==4 and n<=5 then
  local t=Spring.GetUnitRulesParam(unitID,'fruit_target_unit') or -1
  if t>=0 then return targetID~=t end
  local kind,_,p=Spring.GetUnitWeaponTarget(unitID,n)
  if kind~=2 or type(p)~='table' then return true end
  local x=Spring.GetUnitRulesParam(unitID,'fruit_target_x');local z=Spring.GetUnitRulesParam(unitID,'fruit_target_z')
  return not x or not z or (p[1]-x)^2+(p[3]-z)^2>64
 end
 return false
end
local function kick(p)
 Move(p,z_axis,-2.8*MODEL_SCALE,42*MODEL_SCALE); Sleep(85); Move(p,z_axis,0,11*MODEL_SCALE)
end
function script.FireWeapon(n)
 -- FireWeapon signals the start of an engine salvo. Count actual shots in Shot instead.
 if n==4 or n==5 or n==8 then return end
 local _,_,m,recoil=gun(n)
 if recoil then StartThread(kick,recoil);EmitSfx(m,1024) end
 if mode==2 and (n==2 or n==3) then
  nextSlot=n==2 and 3 or 2;nextFrame=Spring.GetGameFrame()+48
 end
end
function script.Shot(n)
 if n==8 then
  if mode==8 and rocketShots<8 then
   rocketShots=rocketShots+1
   Spring.SetUnitRulesParam(unitID,'fruit_rocket_shots',rocketShots,{allied=true,inlos=true})
  end
  return
 end
 if mode~=4 or (n~=4 and n~=5) then return end
 local _,_,m,recoil=gun(n)
 if recoil then StartThread(kick,recoil);EmitSfx(m,1024) end
 -- One real projectile per salvo, 4 paired volleys. 6 frames between barrels,
 -- 15 frames from lower barrel to the next upper barrel.
 if n~=nextSlot or barrageShots>=MAX_BARRAGE_SHOTS then return end
 barrageShots=barrageShots+1
 nextSlot=n==4 and 5 or 4
 nextFrame=Spring.GetGameFrame()+(n==4 and 6 or 15)
 Spring.SetUnitRulesParam(unitID,'fruit_barrage_shots',barrageShots,{allied=true,inlos=true})
end
-- The synced gadget prepares the next eligible weapon once, at its scheduled time.
function GetRedoubtBarrageSlot()
 if mode==4 and barrageShots<MAX_BARRAGE_SHOTS then return nextSlot,nextFrame,barrageShots end
end
function script.Killed() return 1 end
