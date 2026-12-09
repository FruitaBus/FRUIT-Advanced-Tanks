function widget:GetInfo()
 return {name='FRUIT Redoubt Feedback',desc='Overhead ability timers and positional tank movement audio',author='F.R.U.I.T.',layer=10,enabled=true}
end
local def=UnitDefNames.fruit_redoubt
if not def then return false end
local sp=Spring
local phase={
 [1]={'Grounding: deploying',240,{0.54,0.78,0.98}},
 [5]={'Grounding: retracting',240,{0.54,0.78,0.98}},
 [3]={'Overdrive: bracing',60,{1,0.62,0.25}},
 [4]={'Overdrive: firing',240,{1,0.62,0.25},'fruit_barrage_shots'},
 [6]={'Overdrive: recovering',60,{1,0.62,0.25}},
 [7]={'Pocket Merlin: bracing',75,{0.78,0.62,1}},
 [8]={'Pocket Merlin: firing',240,{0.78,0.62,1},'fruit_rocket_shots'},
 [9]={'Pocket Merlin: recovering',45,{0.78,0.62,1}},
}
local cooldowns={
 {'Overdrive','fruit_cooldown_end',3600,{1,0.62,0.25}},
 {'Pocket Merlin','fruit_rocket_cooldown_end',2250,{0.78,0.62,1}},
 {'Afterburner','fruit_afterburner_cooldown_end',3600,{0.45,0.9,0.65}},
}
local function get(id,k) return sp.GetUnitRulesParam(id,k) end
local function clamp(v) return math.min(1,math.max(0,v)) end
local function timeText(n) return string.format('%.1fs',math.max(0,n)/30) end
local function row(label,finish,start,f,color)
 return {label=label..'  '..timeText(finish-f),fraction=clamp((finish-f)/math.max(1,finish-start)),color=color}
end
local function rows(id,f,selected)
 local result={};local m=get(id,'fruit_mode');if m==nil then return result end
 local p=phase[m];local deadline=get(id,'fruit_mode_end') or 0
 if p and deadline>f then
  local label=p[1]
  -- Count real shots, and estimate the maximum time through all remaining phases.
  -- The rocket deadline may be extended once firing begins, just as in the synced gadget.
  if p[4] then label=label..' '..math.min(8,get(id,p[4]) or 0)..'/8' end
  local extra=0
  if m==3 then extra=240+60 elseif m==4 then extra=60
  elseif m==7 then extra=240+120+45
  elseif m==8 then extra=45+((get(id,'fruit_rocket_started') or 0)==0 and 120 or 0) end
  local uncertain=m==3 or m==4 or m==7 or m==8
  local finish=deadline+extra
  local r=row(label,finish,get(id,'fruit_action_start') or get(id,'fruit_mode_start') or deadline-p[2],f,p[3])
  if uncertain then r.label=label..'  up to '..timeText(finish-f) end
  result[#result+1]=r
 end
 local boost=get(id,'fruit_afterburner_end') or 0
 if boost>f then result[#result+1]=row('Afterburner: active',boost,boost-300,f,{0.45,0.9,0.65}) end
 -- Active actions always shown. Only selected units show lengthy recharge bars.
 if selected then
  for _,c in ipairs(cooldowns) do
   local finish=get(id,c[2]) or 0
   if finish>f and not (c[1]=='Afterburner' and boost>f) then
    result[#result+1]=row(c[1]..': cooldown',finish,finish-c[3],f,c[4])
   end
  end
 end
 return result
end
local function friendly(id)
 local spectating,fullView=sp.GetSpectatingState()
 return (spectating and fullView) or sp.IsUnitAllied(id)
end
local function visibleRedoubts()
 local found={}
 for _,id in ipairs(sp.GetVisibleUnits(-1,nil,false) or {}) do
  if sp.GetUnitDefID(id)==def.id and not sp.GetUnitIsDead(id) then found[#found+1]=id end
 end
 return found
end
local function drawRow(x,y,r)
 local width=math.max(150,gl.GetTextWidth(r.label)*12+14)
 local left=x-width/2;local right=x+width/2
 gl.Color(0.045,0.055,0.065,0.9);gl.Rect(left,y,right,y+23)
 gl.Color(0.22,0.23,0.25,0.95);gl.Rect(left+3,y+3,right-3,y+8)
 local c=r.color;gl.Color(c[1],c[2],c[3],1)
 gl.Rect(left+3,y+3,left+3+(width-6)*r.fraction,y+8)
 gl.Color(1,1,1,1);gl.Text(r.label,x,y+10,12,'oc')
end
function widget:DrawScreen()
 if sp.IsGUIHidden and sp.IsGUIHidden() then return end
 local f=sp.GetGameFrame();local selected={}
 for _,id in ipairs(sp.GetSelectedUnits()) do selected[id]=true end
 local vsx,vsy=gl.GetViewSizes()
 for _,id in ipairs(visibleRedoubts()) do
  if friendly(id) then
   local r=rows(id,f,selected[id])
   if #r>0 then
    local x,y,z=sp.GetUnitViewPosition(id)
    if x then
     local sx,sy,sz=sp.WorldToScreenCoords(x,y+94,z)
     if sx and sz and sz>=0 and sz<=1 and sx>10 and sx<vsx-10 and sy>0 and sy<vsy then
      -- Active action is the closest row to the unit; additional rows stack upward.
      for i,v in ipairs(r) do drawRow(sx,sy+(i-1)*25,v) end
     end
    end
   end
  end
 end
 gl.Color(1,1,1,1)
end
-- Stock tank replies are configured on the UnitDef. This is supplemental
-- positional movement rumble, not a persistent looping audio source.
-- Use only actually visible units, cap simultaneous voices, and never play while paused.
local rumble='sounds/reply/rumble2.wav'
local audioAvailable=false
local nextAudio={}
local lastFrame=-1
function widget:Initialize() audioAvailable=VFS.FileExists(rumble) end
function widget:GameFrame(f)
 if not audioAvailable or f%15~=0 or f==lastFrame then return end
 lastFrame=f
 local cx,cy,cz=sp.GetCameraPosition();if not cx then return end
 local candidates={};local present={}
 for _,id in ipairs(visibleRedoubts()) do
  present[id]=true
  local x,y,z=sp.GetUnitPosition(id)
  local vx,vy,vz=sp.GetUnitVelocity(id)
  if x and vx and vz and (vx*vx+vz*vz)>0.04 then
   local d=(cx-x)^2+(cy-y)^2+(cz-z)^2
   if d<1800^2 and f>=(nextAudio[id] or 0) then
    candidates[#candidates+1]={id=id,x=x,y=y,z=z,d=d,boost=(get(id,'fruit_afterburner_end') or 0)>f}
   end
  end
 end
 for id in pairs(nextAudio) do if not present[id] then nextAudio[id]=nil end end
 table.sort(candidates,function(a,b)return a.d<b.d end)
 for i=1,math.min(#candidates,4) do
  local v=candidates[i]
  sp.PlaySoundFile(rumble,v.boost and 0.28 or 0.16,v.x,v.y,v.z,0,0,0,'sfx')
  nextAudio[v.id]=f+75
 end
end
