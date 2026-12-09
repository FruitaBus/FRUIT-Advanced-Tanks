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
