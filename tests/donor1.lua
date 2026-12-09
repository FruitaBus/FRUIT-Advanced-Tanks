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
