# Cyclops Mk II v0.1.1 — Cannon & Chassis Refinement

## Changes since v0.1.0
- Removed the auxiliary slowing beam definition and weapon slot from the Mk II only. Its purple beam was the likely source of the reported pre-fire effect; the exact cause has not been captured live.
- Overdrive now uses slot 2, mapped to the original primary turret, muzzle, recoil and stock cannon projectile. Same Redoubt-derived cannon CEG, explosion and sounds via the shared stock Cyclops donor; custom params use Redoubt's reaim_time=5. No laser or scripted pre-fire beam; Redoubt's distinct two-barrel volley timing is not copied.
- Same Redoubt command icon. Alt+B and progress/cooldown bars retained.
- Hide turret2, sleeve2, gun2 and firepoint2, including avoiding detached auxiliary debris in the death animation.
- Original Cyclops body subtree scaled 112% using native Recoil UnitScript.Scale; main turret scaled an additional 3.5%, sleeve an additional 2.5% (hierarchical scaling). Wheel and turret animations retained by design. Selection volume, tracks, outlines and runtime collision dimensions scaled with hull, as supported by engine APIs. Same TANK4 pathing footprint; original wreck asset is still used.
- Optional offline model builder: permanent resized S3O, auxiliary mesh geometry removed but empty named nodes preserved for script compatibility, graphite color texture with BC3 alpha blocks byte-identical, team-colored/mixed blocks left unchanged, original reflectivity/normal texture retained. This variant is not prebuilt here because the binary assets could be inspected through GitHub but not transferred into the build container. The builder validates exact Git object SHA-1 values for both upstream assets. It has not been visually validated and makes no new armor plate geometry.

## Unchanged
3,300 metal, 16,500 HP, speed 46, turn rate 380, sight 540, standard cannon 1,000.1 damage / 3.5s / range 450. Overdrive four stock shells, 1.5s brace, 1s minimum interval, 90s cooldown. Rear 90-degree arc +25% damage from ground attackers; aircraft, EMP and pure slowing effects excluded. Removal of the slowing beam is an intentional balance nerf; do not assume previous balance is still equivalent. Test before buffing health or reducing cost.

## Asset sources
Zero-K source: https://github.com/ZeroK-RTS/Zero-K (master, donor model and texture pinned by Git blob SHA in builder). `Objects3d/corgol_512.s3o`, `unittextures/corgol1_512.dds`, `unittextures/corgol2_512.dds`, `units/tankheavyassault.lua`, `scripts/tankheavyassault.lua`.
Recoil 2026.07.04 source: https://github.com/beyond-all-reason/RecoilEngine/tree/2026.07.04 (LuaUnitScript Scale API confirmed). Redoubt v0.3.12 local reference for weapon presentation and command icon. Runtime depends on original game assets; optional generated mesh and texture are derivatives of upstream art, so verify artwork licensing/attribution before redistribution.

## Validation limits
Static syntax, mock script/gadget/UI tests and archive checks only; no real Recoil execution here. Native piece scaling, visible proportions, collision alignment, firing appearance and timing require your in-game confirmation. Ready SDZ does not change the diffuse texture or add new armor polygons. Native scale may not be available in older Windows Recoil versions. Factory preview and build picture use the stock asset. Optional graphite builder is a separate test path, not a replacement required for gameplay. Do not distribute it as a tested public release yet.
