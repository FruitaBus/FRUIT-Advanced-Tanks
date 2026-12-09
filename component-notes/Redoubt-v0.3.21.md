# Redoubt v0.3.21 — Inner Track Cleanup

Removed two mirrored static rectangular inner-track rails from the base mesh (12 triangles per rail). The rails spanned the entire track cavity and extended nearly to ground level. The surrounding hull, wheel hubs, animated track links, grounding legs, slides, feet and pads are unchanged. All remaining vertices, normals and UVs are unchanged. The v0.3.20 HD armor atlas, team-color mask and matte material map are byte-identical. All gameplay and collision settings remain unchanged.

Install the new SDZ in your normal Zero-K games folder. Move older Redoubt SDZs outside the active folder as backups. Select v0.3.21, spawn `/cheat` then `/give fruit_redoubt`. Check both track cavities in mobile mode and after grounding/retracting (Alt+G). Check movement and turning. Same SDZ for Windows and macOS; depends on Zero-K v1.14.10.3. Live Recoil testing pending.

Rebuild: `python build_v0321.py /path/to/Redoubt-v0.3.20.sdz` (numpy and Pillow). The source archive contains the complete editable runtime. Art provenance and redistribution caveats are unchanged from v0.3.20.
