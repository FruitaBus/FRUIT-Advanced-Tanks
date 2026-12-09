function widget:GetInfo()
 return {name='FRUIT Advanced Tanks Overdrive',desc='Shared Alt+B for Redoubt and Cyclops Mk II',author='F.R.U.I.T.',layer=10,enabled=true}
end
local sp=Spring
local red=UnitDefNames.fruit_redoubt
local mk=UnitDefNames.fruit_cyclops_mkii
local RED,MK=39862,39865
function widget:KeyPress(key,mods,isRepeat)
 if isRepeat or (key~=98 and key~=66) or not mods.alt or mods.ctrl or mods.shift or mods.meta or sp.GetSpectatingState() then return false end
 local f=sp.GetGameFrame()
 local any,redReady,mkReady=false,false,false
 for _,id in ipairs(sp.GetSelectedUnits()) do
  local d=sp.GetUnitDefID(id)
  if red and d==red.id then
   any=true
   if sp.GetUnitRulesParam(id,'fruit_mode')==0 and f>=(sp.GetUnitRulesParam(id,'fruit_cooldown_end') or 0) then redReady=true end
  elseif mk and d==mk.id then
   any=true
   if sp.GetUnitRulesParam(id,'fruit_mkii_mode')==0 and f>=(sp.GetUnitRulesParam(id,'fruit_mkii_ready') or math.huge) then mkReady=true end
  end
 end
 -- Mixed groups prefer a ready Redoubt, then a ready Mk II. Use the
 -- native command buttons or separate selections to choose explicitly.
 if redReady then local i=sp.GetCmdDescIndex(RED);if i then sp.SetActiveCommand(i);return true end end
 if mkReady then local i=sp.GetCmdDescIndex(MK);if i then sp.SetActiveCommand(i);return true end end
 return any
end
