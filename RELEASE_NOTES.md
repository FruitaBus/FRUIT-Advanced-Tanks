# F.R.U.I.T Industries - Advanced Tanks Mod v.0.1.0

First public experimental bundled release of three F.R.U.I.T. Industries tanks, as an additive Zero-K mutator. Experimental integration build; not an official Zero-K release.

| Unit | Included version | Metal | HP | Speed | Factory |
|---|---|---:|---:|---:|---|
| Sabre | 0.1.0 | 245 | 1025 | 101 | Tank Foundry |
| Cyclops Mk II | 0.1.1 | 3300 | 16500 | 46 | Tank Foundry |
| Redoubt | 0.3.21 | 12000 | 26000 | 30 | Strider Hub |

- Sabre: 180 damage / 2.8 s / range 255; coaxial MG 4 x 8 / 1 s / range 190. Existing Blitz-derived prototype geometry retained; custom cannon/mantlet redesign deferred.
- Cyclops Mk II: stock-derived main cannon 1000.1 damage / 3.5 s / range 450; four-shell Overdrive, 90 s cooldown; 25% increased incoming qualifying rear-arc damage. Original v0.1.1 scaling and no slowing beam.
- Redoubt: HD armor and fixed track cavity from 0.3.21. Breach 1650 / 5 s / range 580; grounded siege 1200 per shell / 6 s per barrel / range 1500. 8-second grounding/retraction. Overdrive 6000 nominal salvo damage, 120 s cooldown. Pocket Merlin 1500 nominal salvo damage, 75 s cooldown. Afterburner +25% speed for 10 s, 120 s cooldown. Close-defense lasers retained.
- Combined the three additive unit registration hooks in isolated scopes. Stock unit definitions and all custom combat scripts, textures, models, and synced gadgets are preserved byte-for-byte (unit definitions are combined without changing their contents).
- Both Overdrive abilities now share one Alt+B dispatcher. Ready Redoubt is preferred in a mixed selection when its command is available; otherwise ready Mk II. Other Redoubt hotkeys and existing feedback widgets remain.
- One game archive, one dependency: Zero-K v1.14.10.3. Same archive for Windows and macOS; original native scaling support limitations remain on older engine versions.

## Source and attribution
The source archive includes the editable runtime tree, original registration hooks for comparison, tests, input SHA-256 manifest, deterministic build script and component notes. Run `python3 build.py` from extracted source to reproduce the SDZ; `lua tests/combined.lua` runs integration mocks from that directory (Lua 5.4 tested).

Original donor assets and scripts: Zero-K (https://github.com/ZeroK-RTS/Zero-K), including Blitz and Cyclops. Engine: Recoil (https://github.com/beyond-all-reason/RecoilEngine). Stock donor models are referenced via the dependency; Redoubt includes its own model and custom texture incorporating stock Cyclops artwork. Preserve upstream attribution and verify artwork redistribution terms before public redistribution. No claim of a new blanket asset license. See component release notes.

## Validation
Static and mocked checks passed. Individual builds have user playtest feedback, but no actual combined Recoil session was run here. The maintainer reports that the combined mod loads as intended on macOS. Full combat, mixed-selection and multiplayer testing remain open. Keep independent builds as backups.
