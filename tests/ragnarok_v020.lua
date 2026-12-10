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

