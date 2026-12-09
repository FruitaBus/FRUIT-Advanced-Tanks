-- Original cosmetic CEG using Zero-K's existing smoke texture. No new binary assets.
return {
 fruit_redoubt_exhaust = {
  usedefaultexplosions = false,
  smoke = {
   air=true, ground=true, water=true, underwater=false,
   class='CSimpleParticleSystem', count=1,
   properties={
    airdrag=0.91,
    colormap='0.24 0.23 0.21 0.32   0.29 0.28 0.27 0.24   0.37 0.36 0.35 0.12   0.42 0.41 0.40 0.0',
    directional=true, emitrot=12, emitrotspread=22, emitvector='dir',
    gravity='0, 0.055, 0', numparticles=2, particlelife=30,
    particlelifespread=12, particlesize=5, particlesizespread=3,
    particlespeed=3, particlespeedspread=1.4,
    sizegrowth=0.55, sizemod=1, texture='new_dirta',
    useairlos=true, alwaysvisible=false,
   },
  },
 },
}
