function widget:GetInfo()
 return {name='FRUIT Redoubt Controls',desc='Redoubt grounding, rocket and afterburner hotkeys; stock UI owns rendering',author='F.R.U.I.T.',layer=math.huge-1,enabled=true}
end
local def=UnitDefNames.fruit_redoubt
if not def then return false end
local GROUND,OVER,ROCKET,AFTER=39861,39862,39863,39864
local sp=Spring
local selected={}
local function refresh()
 selected={}
 for _,id in ipairs(sp.GetSelectedUnits()) do
  if sp.GetUnitDefID(id)==def.id then selected[#selected+1]=id end
 end
end
function widget:Initialize() refresh() end
function widget:SelectionChanged() refresh() end
-- The synced gadget remains authoritative. No custom click handlers or target picker.
local function status(id,frame,cmd)
 local m=sp.GetUnitRulesParam(id,'fruit_mode')
 if m==nil then return 'WAIT',false end
 local seconds=math.max(0,math.ceil(((sp.GetUnitRulesParam(id,'fruit_mode_end') or 0)-frame)/30))
 local cooldown=math.max(0,math.ceil(((sp.GetUnitRulesParam(id,'fruit_cooldown_end') or 0)-frame)/30))
 if cmd==AFTER then
  if m~=0 then return 'LOCKED',false end
  local cd=math.max(0,math.ceil(((sp.GetUnitRulesParam(id,'fruit_afterburner_cooldown_end') or 0)-frame)/30))
  return cd>0 and cd..'s' or 'READY',cd==0
 end
 if cmd==ROCKET then
  if m~=0 then return 'LOCKED',false end
  local cd=math.max(0,math.ceil(((sp.GetUnitRulesParam(id,'fruit_rocket_cooldown_end') or 0)-frame)/30))
  return cd>0 and cd..'s' or 'READY',cd==0
 end
 if cmd==GROUND then
  if m==0 then return 'MOBILE',true end
  if m==2 then return 'SIEGE',true end
  if m==1 then return 'DEP '..seconds..'s',false end
  if m==5 then return 'RET '..seconds..'s',false end
  return 'LOCKED',false
 end
 if m==3 then return 'BRACE '..seconds..'s',false end
 if m==4 then return 'FIRE '..seconds..'s',false end
 if m==6 then return 'REC '..seconds..'s',false end
 if m~=0 then return 'LOCKED',false end
 if cooldown>0 then return cooldown..'s',false end
 return 'READY',true
end
-- Native Integral Menu owns all rendering. This widget only handles hotkeys.
function widget:KeyPress(key,mods,isRepeat)
 if isRepeat or #selected==0 or not mods.alt or mods.ctrl or mods.shift or mods.meta then return false end
 if sp.GetSpectatingState() then return false end
 local cmd
 if key==103 or key==71 then cmd=GROUND elseif key==114 or key==82 then cmd=ROCKET elseif key==116 or key==84 then cmd=AFTER else return false end
 local frame=sp.GetGameFrame();local eligible={}
 for _,id in ipairs(selected) do
  local _,ready=status(id,frame,cmd)
  if ready then eligible[#eligible+1]=id end
 end
 if #eligible==0 then return true end
 if cmd==GROUND or cmd==AFTER then sp.GiveOrderToUnitArray(eligible,cmd,{},0)
 else
  local index=sp.GetCmdDescIndex(cmd)
  if index then sp.SetActiveCommand(index) end
 end
 return true
end
