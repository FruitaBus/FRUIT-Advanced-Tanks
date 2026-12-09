function widget:GetInfo() return {name='FRUIT Cyclops Mk II Controls',desc='Overhead Overdrive feedback',author='F.R.U.I.T.',layer=10,enabled=true} end
local def=UnitDefNames.fruit_cyclops_mkii
if not def then return false end
local sp=Spring
local OVER=39865
local function get(id,k) return sp.GetUnitRulesParam(id,'fruit_mkii_'..k) end
local function clamp(v) return math.min(1,math.max(0,v)) end
local function row(x,y,label,fraction)
 local width=math.max(150,gl.GetTextWidth(label)*12+14)
 local left=x-width/2;local right=x+width/2
 gl.Color(.045,.055,.065,.9);gl.Rect(left,y,right,y+23)
 gl.Color(.22,.23,.25,.95);gl.Rect(left+3,y+3,right-3,y+8)
 gl.Color(1,.62,.25,1);gl.Rect(left+3,y+3,left+3+(width-6)*clamp(fraction),y+8)
 gl.Color(1,1,1,1);gl.Text(label,x,y+10,12,'oc')
end
function widget:DrawScreen()
 if sp.IsGUIHidden and sp.IsGUIHidden() then return end
 local f=sp.GetGameFrame();local selected={}
 for _,id in ipairs(sp.GetSelectedUnits()) do selected[id]=true end
 local spec,full=sp.GetSpectatingState();local vsx,vsy=gl.GetViewSizes()
 for _,id in ipairs(sp.GetVisibleUnits(-1,nil,false) or {}) do
  if sp.GetUnitDefID(id)==def.id and ((spec and full) or sp.IsUnitAllied(id)) and not sp.GetUnitIsDead(id) then
   local m=get(id,'mode');local ready=get(id,'ready') or 0
   local x,y,z=sp.GetUnitViewPosition(id)
   if x and m then
    local sx,sy,sz=sp.WorldToScreenCoords(x,y+67.2,z)
    if sx and sz and sz>=0 and sz<=1 and sx>10 and sx<vsx-10 and sy>0 and sy<vsy then
     if m==1 then local remain=math.max(0,(get(id,'phase_end') or f)-f);row(sx,sy,string.format('Overdrive: bracing %.1fs',remain/30),remain/45)
     elseif m==2 then local n=math.min(4,get(id,'shots') or 0);row(sx,sy,'Overdrive: '..n..'/4 shells',n/4) end
     if selected[id] and ready>f then row(sx,sy+(m~=0 and 25 or 0),string.format('Overdrive cooldown %.1fs',(ready-f)/30),(ready-f)/2700) end
    end
   end
  end
 end
 gl.Color(1,1,1,1)
end
