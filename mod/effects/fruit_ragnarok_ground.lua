-- Original stylized RTS visual effects; independent of gameplay damage.
local function particles(texture,count,life,size,speed,gravity,colormap,rot,spread,growth)
 return {air=true,ground=true,water=true,underwater=true,class="CSimpleParticleSystem",count=1,properties={airdrag=0.97,alwaysvisible=true,texture=texture,numparticles=count,particlelife=life,particlelifespread=life*0.15,particlesize=size,particlesizespread=size*0.25,particlespeed=speed,particlespeedspread=speed*0.3,directional=false,emitrot=rot,emitrotspread=spread,emitvector="0, 1, 0",gravity=gravity,colormap=colormap,pos="0, 0, 0",sizegrowth=growth,sizemod=1}}
end
local function spawn(name,delay,pos,count)
 return {air=true,ground=true,water=true,underwater=true,class="CExpGenSpawner",count=count or 1,properties={delay=delay,dir="0, 1, 0",explosiongenerator="custom:"..name,pos=pos}}
end
local hot="1 0.9 0.55 0.95  1 0.38 0.08 0.8  0.25 0.12 0.06 0.65  0 0 0 0"
local smoke="0.24 0.17 0.13 0.8  0.35 0.32 0.29 0.8  0.25 0.24 0.23 0.5  0 0 0 0"
local dust="0.65 0.43 0.22 0.65  0.36 0.28 0.22 0.5  0 0 0 0"
return {
 fruit_ragnarok_ground={usedefaultexplosions=false,
  flash=particles("glow2",2,24,360,0,"0, 0, 0","1 0.98 0.8 0.95  1 0.45 0.12 0.7  0 0 0 0",0,0,15),
  shock={air=true,ground=true,water=true,class="CSpherePartSpawner",count=1,properties={alpha=0.35,alwaysvisible=true,color="1, 0.75, 0.4",expansionspeed=30,ttl=60}},
  dust=particles("smokesmall",120,115,35,27,"0, 0.02, 0",dust,88,5,5),
  stem=spawn("fruit_ragnarok_stem","0 i12","0, 0 i130, 0",7),
  crown=spawn("fruit_ragnarok_crown",58,"0, 1020, 0"),
  crown2=spawn("fruit_ragnarok_crown",85,"0, 1360, 0"),
 },
 fruit_ragnarok_stem={usedefaultexplosions=false,hot=particles("smoke",18,110,70,8,"0, 0.35, 0",hot,8,22,4),smoke=particles("smokesmall",24,230,90,5,"0, 0.14, 0",smoke,6,20,3)},
 fruit_ragnarok_crown={usedefaultexplosions=false,hot=particles("smoke",40,115,100,12,"0, 0.03, 0",hot,80,30,5),cap=particles("smokesmall",80,260,125,10,"0, 0.035, 0",smoke,90,22,4)}
}
