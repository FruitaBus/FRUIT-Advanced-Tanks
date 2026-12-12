# F.R.U.I.T. Industries — Advanced Tanks

Advanced Tanks is the sole actively maintained F.R.U.I.T. Industries mod project going forward. The standalone Cyclops Mk II, Sabre/Redoubt and Ragnarok projects are legacy development history; do not install standalone packages alongside Advanced Tanks.

## Consolidated release status

The local v0.4.2 build contains Sabre, Cyclops Mk II, Redoubt, Ragnarok, Last Resort and Orthrus, and targets Zero-K v1.14.12.5. Its archive has passed integrity checks; full gameplay and cross-platform regression testing remain pending. The v0.4.2 release assets and matching runtime source have not yet been uploaded to this repository. The current main-branch runtime is an older v0.2.1 compatibility backport, not v0.4.2. Existing release downloads are historical and may require obsolete Zero-K versions.

## Installation (for the matching consolidated release)

Close Zero-K, remove older F.R.U.I.T. SDZ/SDD packages from the active games directory, place the consolidated SDZ in that directory, and select it from the technical mod list in skirmish. Do not extract the SDZ or install the source ZIP as a separate mod. Use the Zero-K version declared in modinfo.lua. On Steam for Windows, use Manage > Browse local files to find the games directory.

## Maintenance

Use one version number and one explicit Zero-K dependency for the consolidated project. On base-game updates, confirm the installed game version, update the dependency, rebuild the SDZ and matching source ZIP, regenerate SHA256 checksums, and test all units and abilities before publishing. Do not claim multiplayer compatibility without testing.

Historical v0.2.0 notes remain in RELEASE_NOTES.md and Git history. Original assets, attribution and licensing requirements must be reviewed before public distribution.
