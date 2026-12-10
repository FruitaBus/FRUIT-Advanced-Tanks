-- Combined additive mutators; each is scoped to its own function.
local function register_1()
-- Redoubt v0.3.21
-- Runs after Zero-K has loaded and lowercased its unit tables.
local function copy(t)
  if type(t) ~= 'table' then return t end
  local r = {}; for k,v in pairs(t) do r[k] = copy(v) end; return r
end
local function donor(name, kind)
  local u = assert(UnitDefs[name], 'Redoubt missing donor '..name)
  for _,w in ipairs(u.weapons or {}) do
    local d = u.weapondefs[string.lower(w.def or '')] or u.weapondefs[w.def]
    if d and string.lower(d.weapontype or '') == kind then return copy(d) end
  end
  error('Redoubt missing '..kind..' weapon in '..name)
end
local cyclops = assert(UnitDefs.tankheavyassault)
local ok,direct = pcall(donor,'tankheavyassault','cannon')
if not ok then direct=donor('tankassault','cannon') end
local ok2,siege = pcall(donor,'tankheavyarty','cannon')
if not ok2 then siege=donor('tankarty','cannon') end
local laser = donor('tankcon','lasercannon')
local function shell(d,name,range,reload,damage,arc)
  d = copy(d); d.name=name; d.range=range; d.reloadtime=reload
  d.burst=1; d.burstrate=0; d.projectiles=1; d.damage={default=damage,planes=damage}
  d.customparams={}; d.manualfire=false; d.commandfire=false; d.hightrajectory=arc; d.turret=true
  -- Balance pass: native dispersion and imperfect target leading, not scripted misses.
  d.weaponvelocity=520; d.mygravity=arc==1 and 0.09 or 0
  d.accuracy=arc==1 and 272 or 90; d.sprayangle=0; d.noexplode=false
  d.movingaccuracy=arc==1 and 272 or 150
  d.targetmoveerror=arc==1 and 0.765 or 0.65
  d.predictboost=arc==1 and 0.35 or 0.50
  d.areaofeffect=arc==1 and 104 or 48; d.impactonly=false; d.canattackground=true; d.avoidground=arc==1; d.noselfdamage=true
  return d
end
local land='LAND SINK TURRET SHIP SWIM FLOAT HOVER'
local air=land..' GUNSHIP FIXEDWING'
local u={name='Redoubt',description='F.R.U.I.T. Industries - Deployable Siege Fortress',
 objectname='fruit_redoubt.s3o',script='fruit_redoubt.lua',buildpic='fruit_redoubt.png',
 category='LAND',builder=false,canmove=true,canguard=true,canpatrol=true,canattack=true,
 health=26000,metalcost=12000,energycost=12000,buildtime=12000,
 speed=30,acceleration=0.075,brakerate=0.45,turnrate=190,turninplace=0,
 footprintx=cyclops.footprintx,footprintz=cyclops.footprintz,movementclass=cyclops.movementclass,
 maxslope=cyclops.maxslope,maxwaterdepth=cyclops.maxwaterdepth,sightdistance=693,
 collisionvolumetype='box',collisionvolumescales='107.2 67.2 112',collisionvolumeoffsets='0 30.4 0',
 leavetracks=true,tracktype='StdTank',trackwidth=104,trackstrength=10,trackstretch=1,trackoffset=12.8,
 icontype='tankheavyassault', noautofire=false,nochasecategory='FIXEDWING GUNSHIP SATELLITE SUB',
 explodeas=cyclops.explodeas,selfdestructas=cyclops.selfdestructas,
 customparams={soundok='tank_move',soundselect='tank_select',modelradius='68.8',selection_scale=1.1,aim_lookahead=100,bait_level_default=1,
   outline_x=288,outline_y=288,outline_yoff=35.2,fruit_redoubt=1,fruit_min_range=200,fruit_siege_min_range=350},
 weapons={},weapondefs={},sfxtypes={explosiongenerators={'custom:LARGE_MUZZLE_FLASH_FX'}}}
-- Slot 1 mobile, 2 upper siege, 3 lower siege, 4 upper overdrive,
-- 5 lower overdrive, 6-7 defensive lasers. Mode gating is in the unit script.
local function add(key,def,cat)
 u.weapondefs[key]=def; u.weapons[#u.weapons+1]={def=key,onlytargetcategory=cat}
end
add('breach',shell(direct,'Breach Cannon',580,5,1650,0),land)
add('upper_siege',shell(siege,'Upper Siege Cannon',1500,6,1200,1),land)
add('lower_siege',shell(siege,'Lower Siege Cannon',1500,6,1200,1),land)
local function overdrive(name)
 local d=shell(direct,name,580,0.2333333333,750,0)
 -- Explicitly remove inherited firing constraints from the donor for this ability only.
 d.burst=1; d.burstrate=0.0333333333; d.projectiles=1
 d.energypershot=0; d.metalpershot=0; d.stockpile=false
 d.customparams.reaim_time=5
 -- Overdrive trades precision for volume; preserve the four-volley scheduler.
 d.accuracy=160; d.movingaccuracy=160
 d.targetmoveerror=1.0; d.predictboost=0.35; d.weaponvelocity=500
 return d
end
add('upper_overdrive',overdrive('Upper Overdrive'),land..' UNARMED')
add('lower_overdrive',overdrive('Lower Overdrive'),land..' UNARMED')
add('mini_laser',laser,air); add('mini_laser',copy(laser),air)
-- Slot 8: reduced Merlin saturation battery, only armed during the ability.
local rocket=donor('striderarty','missilelauncher')
rocket.name='Pocket Merlin Rocket Battery'; rocket.range=1050; rocket.reloadtime=8
rocket.burst=8; rocket.burstrate=0.30; rocket.projectiles=1
rocket.damage={default=187.5,planes=187.5}; rocket.areaofeffect=100
rocket.tracks=false; rocket.turret=true; rocket.manualfire=false; rocket.commandfire=false
rocket.canattackground=true; rocket.stockpile=false; rocket.energypershot=0; rocket.metalpershot=0
add('pocket_merlin',rocket,land)
-- Reuse an existing debris asset as a placeholder wreck, not the living tank.
u.corpse='DEAD';u.featuredefs={dead={blocking=true,footprintx=u.footprintx,footprintz=u.footprintz,object='debris4x4a.s3o',metal=4800,damage=26000}}
UnitDefs.fruit_redoubt=u
local hub=assert(UnitDefs.striderhub); hub.buildoptions=hub.buildoptions or {};hub.buildoptions[#hub.buildoptions+1]='fruit_redoubt'

end
register_1()

local function register_2()
-- Cyclops Mk II v0.1.1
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

end
register_2()

local function register_3()
-- Sabre v0.1.0
-- Additive mutator, loaded before Zero-K's normal unitdefs_post processing.
local function copy(t)
 if type(t) ~= 'table' then return t end
 local r = {}; for k,v in pairs(t) do r[k]=copy(v) end; return r
end
local u=copy(assert(UnitDefs.tankheavyraid,'Sabre: Blitz donor missing'))
assert(u.objectname and u.objectname:lower()=='corseal.s3o','Sabre: unexpected Blitz model')
u.name='Sabre'
u.description='F.R.U.I.T. Industries - Assault Support Tank'
u.metalcost=245; u.energycost=245; u.buildtime=245
u.health=1025; u.speed=101; u.turnrate=1060; u.sightdistance=580
u.script='fruit_sabre.lua'
u.objectname='fruit_sabre_v012.s3o'
u.customparams=u.customparams or {}; u.customparams.fruit_sabre=1
-- No inherited EMP weapon, sparks, fire or ability effects.
u.sfxtypes={explosiongenerators={'custom:LARGE_MUZZLE_FLASH_FX','custom:flashmuzzle1'}}
local ground='LAND SINK TURRET SHIP SWIM FLOAT HOVER'
u.weapons={
 {def='SABRE_CANNON',onlytargetcategory=ground},
 {def='SABRE_MG',onlytargetcategory=ground,slaveto=1},
}
u.weapondefs={
 sabre_cannon={
  name='Assault Cannon',weapontype='Cannon',turret=true,
  damage={default=180},range=255,reloadtime=2.8,burst=1,projectiles=1,
  areaofeffect=24,weaponvelocity=650,accuracy=100,tolerance=5000,
  avoidfriendly=true,avoidfeature=true,noselfdamage=true,
  craterboost=0,cratermult=0,impulseboost=0,impulsefactor=0.4,
  interceptedbyshieldtype=1,cegtag='medium_plasma_trail',
  explosiongenerator='custom:DEFAULT',soundstart='weapon/cannon/cannon_fire5',
  soundhit='weapon/cannon/reaper_hit',soundstartvolume=4,
  customparams={light_color='1.2 0.8 0.4',light_radius=160},
 },
 sabre_mg={
  name='Coaxial Pulse Machine Gun',weapontype='Cannon',turret=true,
  damage={default=8},range=190,reloadtime=1.0,burst=4,burstrate=0.08,projectiles=1,
  areaofeffect=8,impactonly=true,weaponvelocity=650,sprayangle=420,accuracy=100,tolerance=5000,
  avoidfriendly=true,avoidfeature=true,noselfdamage=true,
  craterboost=0,cratermult=0,impulseboost=0,impulsefactor=0.1,interceptedbyshieldtype=1,
  rgbcolor='1 0.95 0.4',colormap='1 0.95 0.4 1  1 0.95 0.4 1  0 0 0 0.01  1 0.7 0.2 1',
  alphadecay=0.1,intensity=0.7,separation=1.5,size=1.3,sizedecay=0,stages=10,
  explosiongenerator='custom:FLASHPLOSION',soundstart='weapon/emg',soundstartvolume=2,
  customparams={light_camera_height=1200,light_color='0.8 0.76 0.38',light_radius=80},
 },
}
UnitDefs.fruit_sabre=u
local factory=assert(UnitDefs.factorytank,'Sabre: Tank Foundry missing')
factory.buildoptions=factory.buildoptions or {}
for _,n in ipairs(factory.buildoptions) do if n=='fruit_sabre' then return end end
for i,n in ipairs(factory.buildoptions) do
 if n=='tankheavyraid' then table.insert(factory.buildoptions,i,'fruit_sabre'); return end
end
table.insert(factory.buildoptions,'fruit_sabre')

end
register_3()

local function register_ragnarok()
-- Development-only: independent clone; never modify vanilla Trinity.
local function copy(t)
 if type(t) ~= 'table' then return t end
 local r = {}; for k,v in pairs(t) do r[k]=copy(v) end; return r
end
local u=copy(assert(UnitDefs.staticnuke,'Ragnarok: Trinity donor missing'))
u.name='Ragnarok'
u.description='Advanced Strategic Launcher, Drains 30 m/s, 5 minute stockpile, 3-hit missile'
u.metalcost=20000; u.energycost=20000; u.buildtime=20000; u.health=12000
u.objectname='fruit_ragnarok.s3o'
u.buildpic='fruit_ragnarok.png'
u.collisionvolumescales='110 44 134'; u.collisionvolumeoffsets='0 22 0'
u.footprintx=7; u.footprintz=9; u.yardmap=string.rep('o',63)
u.buildinggrounddecalsizex=11; u.buildinggrounddecalsizey=12
u.customparams=u.customparams or {}
u.customparams.fruit_ragnarok_dev=nil
-- Keep native stockpile command/UI and stockpile-change callbacks. One second is
-- a nonzero metadata value for compatibility with ZK's stockpile cost division.
u.customparams.stockpiletime=300; u.customparams.stockpilecost=9000
local w=assert(u.weapondefs.crblmssl,'Ragnarok: Trinity weapon missing')
w.name='Ragnarok Strategic Missile'
w.model='fruit_ragnarok_projectile.s3o'
-- Non-damaging carrier: the gadget applies the full blast only on impact.
w.damage={default=0}; w.areaofeffect=2
w.craterboost=0; w.cratermult=0; w.impulseboost=0; w.impulsefactor=0
w.noexplode=true; w.explosiongenerator='custom:NONE'
w.soundhit=''
w.customparams=w.customparams or {}
w.customparams.fruit_ragnarok_carrier=1
w.customparams.light_radius=0
u.customparams.fruit_ragnarok_blast_damage=35000
u.customparams.fruit_ragnarok_blast_radius=1800
u.customparams.fruit_ragnarok_intercepts=3
w.edgeeffectiveness=0.3; w.reloadtime=10
-- Native interceptors target the carrier; synced gadget counts their hits.
w.targetable=1; w.stockpile=true; w.stockpiletime=100000; w.commandfire=true
if u.featuredefs and u.featuredefs.dead then u.featuredefs.dead.footprintx=7; u.featuredefs.dead.footprintz=9 end
UnitDefs.fruit_ragnarok=u
-- Preserve Zero-K's normal constructor options, adding only Ragnarok.
local base=VFS.Include('gamedata/buildoptions.lua')
for _,def in pairs(UnitDefs) do
 local opts=def.buildoptions
 if opts then
  local donor=(#opts==0) and base or opts
  for i,n in ipairs(donor) do
   if n=='staticnuke' then
    local list=copy(donor); table.insert(list,i+1,'fruit_ragnarok'); def.buildoptions=list; break
   end
  end
 end
end


end
register_ragnarok()
