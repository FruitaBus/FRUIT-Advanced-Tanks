-- Additive mod: preserve the donor and all stock weapon/model assets.
local function copy(t)
 if type(t)~='table' then return t end
 local r={} for k,v in pairs(t) do r[k]=copy(v) end return r
end
local u=copy(assert(UnitDefs.tankheavyassault,'Cyclops donor missing'))
assert(u.weapons and #u.weapons==2,'Unexpected Cyclops weapon slots')
local slowKey=u.weapons[2].def
local key=u.weapons[1].def
local cannon=assert(u.weapondefs[key:lower()] or u.weapondefs[key],'Cyclops cannon missing')
assert(cannon.weapontype:lower()=='cannon','Unexpected primary weapon')
assert((cannon.burst or 1)==1 and (cannon.projectiles or 1)==1,'Unexpected donor salvo size')
u.name='Cyclops Mk II'
u.description='F.R.U.I.T. Industries - Advanced Armor Plated Cyclops'
u.metalcost=3300;u.energycost=3300;u.buildtime=3300
u.health=16500;u.speed=46;u.turnrate=380
u.script='fruit_cyclops_mkii.lua'
u.customparams=u.customparams or {};u.customparams.fruit_cyclops_mkii=1
-- Strip the auxiliary slowing beam from this variant only.
u.weapondefs[slowKey]=nil;u.weapondefs[slowKey:lower()]=nil;u.weapondefs[slowKey:upper()]=nil
u.weapons[2]=nil
-- Preserve stock cannon ballistics; match Redoubt's cannon-only presentation.
u.selectionvolumescales='107.52 107.52 107.52'
u.trackwidth=(u.trackwidth or 50)*1.12;u.trackoffset=(u.trackoffset or 8)*1.12
for _,k in ipairs({'outline_x','outline_y','outline_yoff'}) do
 if tonumber(u.customparams[k]) then u.customparams[k]=tonumber(u.customparams[k])*1.12 end
end
u.customparams.fruit_mkii_model_scale=1.12
local burst=copy(cannon)
burst.name='Overdrive Tankbuster Cannon';burst.reloadtime=1
burst.burst=1;burst.projectiles=1
burst.customparams={reaim_time=5}
burst.manualfire=false;burst.commandfire=false;burst.stockpile=false
burst.energypershot=0;burst.metalpershot=0
u.weapondefs.fruit_mkii_overdrive=burst
u.weapons[2]=copy(u.weapons[1]);u.weapons[2].def='fruit_mkii_overdrive'
UnitDefs.fruit_cyclops_mkii=u
local factory=assert(UnitDefs.factorytank,'Tank factory missing')
factory.buildoptions=factory.buildoptions or {}
local inserted=false
for i,name in ipairs(factory.buildoptions) do
 if name=='tankheavyassault' then table.insert(factory.buildoptions,i+1,'fruit_cyclops_mkii');inserted=true;break end
end
if not inserted then table.insert(factory.buildoptions,'fruit_cyclops_mkii') end
