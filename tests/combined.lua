local function donor(kind)
 return {weapons={{def='w'}},weapondefs={w={weapontype=kind,damage={default=100},range=300,reloadtime=2,customparams={}}}}
end
local function stock()
 local c=donor('Cannon');c.weapons[2]={def='slow'};c.weapondefs.slow={weapontype='BeamLaser'};c.weapondefs.w.damage.default=1000.1;c.weapondefs.w.reloadtime=3.5;c.weapondefs.w.range=450;c.health=12000;c.metalcost=2200;c.objectname='corgol_512.s3o';c.footprintx=4;c.footprintz=4;c.movementclass='TANK4';c.customparams={}
 local b=donor('LightningCannon');b.objectname='corseal.s3o';b.health=1300;b.metalcost=300;b.customparams={};b.footprintx=3;b.footprintz=3
 return {staticnuke={name='Trinity',metalcost=8000,health=5000,customparams={stockpiletime=180,stockpilecost=3240,is_nuke=true},script='staticnuke.lua',weapondefs={crblmssl={model='staticnuke_projectile.s3o',damage={default=11501},areaofeffect=1920,targetable=1}},featuredefs={dead={footprintx=6,footprintz=8}}},staticantinuke={script='staticantinuke.lua',weapondefs={amd_rocket={interceptor=1,interceptsolo=true,stockpile=false}},customparams={nuke_coverage=2500}},constructor={buildoptions={}},tankheavyassault=c,tankheavyraid=b,tankassault=donor('Cannon'),tankheavyarty=donor('Cannon'),tankcon=donor('LaserCannon'),striderarty=donor('MissileLauncher'),factorytank={buildoptions={'tankcon','tankraid','tankheavyraid','tankassault','tankheavyassault','tankarty'}},striderhub={buildoptions={'striderarty'}}}
end
local function equal(a,b)
 if type(a)~=type(b) then return false end
 if type(a)~='table' then return a==b end
 for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
 for k,v in pairs(b) do if not equal(v,a[k]) then return false end end
 return true
end

VFS={Include=function()return {'a','staticnuke','b'}end}
UnitDefs=stock();dofile('tests/tanks_v012.lua');local prev=UnitDefs
UnitDefs=stock();dofile('tests/ragnarok_v020.lua');local solo=UnitDefs
UnitDefs=stock();dofile('mod/gamedata/unitdefs_mod.lua')
for n,v in pairs(prev) do if n~='constructor' then assert(equal(v,UnitDefs[n]),n..' changed') end end
assert(equal(solo.fruit_ragnarok,UnitDefs.fruit_ragnarok));assert(equal(solo.constructor,UnitDefs.constructor));assert(UnitDefs.constructor.buildoptions[3]=='fruit_ragnarok');assert(UnitDefs.fruit_ragnarok.metalcost==20000);assert(UnitDefs.fruit_ragnarok.customparams.stockpilecost==9000)
print('PASS exact prior tank definitions, stock definitions, factory entries and solo Ragnarok definition preserved')
CMDTYPE={ICON=1,ICON_MAP=2,ICON_UNIT_OR_MAP=3}
local commands,actions={},{}
for _,n in ipairs({'fruit_redoubt_grounding','fruit_redoubt_overdrive','fruit_redoubt_rocket','fruit_redoubt_afterburner','fruit_cyclops_mkii_overdrive'}) do local c=dofile('mod/luarules/configs/modcommands/'..n..'.lua');assert(not commands[c.cmdID] and not actions[c.actionName]);commands[c.cmdID]=true;actions[c.actionName]=true end
print('PASS five distinct command IDs and actions')
UnitDefNames={fruit_redoubt={id=1},fruit_cyclops_mkii={id=2},fruit_sabre={id=3}};local selected={1};local rules={[1]={fruit_mode=0,fruit_cooldown_end=0},[2]={fruit_mkii_mode=0,fruit_mkii_ready=0},[3]={}};local active;local spectator=false;local available=true
Spring={GetSelectedUnits=function()return selected end,GetUnitDefID=function(id)return id end,GetGameFrame=function()return 100 end,GetUnitRulesParam=function(id,k)return rules[id][k] end,GetSpectatingState=function()return spectator end,GetCmdDescIndex=function(c)if available or c~=39862 then return c end end,SetActiveCommand=function(c)active=c end}
widget={};dofile('mod/luaui/widgets/gui_fruit_advanced_overdrive.lua');local function press()active=nil;return widget:KeyPress(98,{alt=true},false) end
assert(press() and active==39862);selected={2};assert(press() and active==39865);selected={1,2};assert(press() and active==39862);rules[1].fruit_mode=2;assert(press() and active==39865);rules[1].fruit_mode=0;rules[1].fruit_cooldown_end=200;assert(press() and active==39865);rules[2].fruit_mkii_ready=200;assert(press() and not active);rules[1].fruit_cooldown_end=0;rules[2].fruit_mkii_ready=0;available=false;assert(press() and active==39865);selected={3};assert(not press() and not active);selected={1};spectator=true;assert(not press() and not active);spectator=false;assert(not widget:KeyPress(98,{alt=true},true));assert(not widget:KeyPress(98,{alt=true,ctrl=true},false))
print('PASS shared Alt+B: individual types, mixed ready priority, cooldown, missing menu entry, unrelated unit, spectator and modifiers')
