# F.R.U.I.T Industries - Advanced Tanks Mod

An unofficial additive tank expansion for Zero-K. The first experimental bundled release (v.0.1.0) includes Sabre v0.1.0, Cyclops Mk II v0.1.1 and Redoubt v0.3.21.

| Unit | Metal | HP | Factory |
|---|---:|---:|---|
| Sabre | 245 | 1,025 | Tank Foundry |
| Cyclops Mk II | 3,300 | 16,500 | Tank Foundry |
| Redoubt | 12,000 | 26,000 | Strider Hub |

## Install
Download the SDZ from [Releases](https://github.com/FruitaBus/FRUIT-Advanced-Tanks/releases), put it in your Zero-K games folder, and select the Advanced Tanks Mod. Requires Zero-K v1.14.10.3. The same archive is intended for Windows and macOS. Do not combine with separate unit mutators. See START_HERE.txt.

## Build and test
`python3 build.py` builds the SDZ from `mod/`. `lua tests/combined.lua` runs the Lua integration mocks. See VALIDATION.txt and RELEASE_NOTES.md for limits. Maintainer reports successful loading on macOS; full combat and multiplayer testing pending.

## Attribution
Unofficial community project; not affiliated with the Zero-K developers. See component-notes, RELEASE_NOTES.md and ATTRIBUTION.md. Original donor assets and code come from Zero-K and Recoil. No blanket license is asserted over inherited artwork; verify rights before publishing the draft.
