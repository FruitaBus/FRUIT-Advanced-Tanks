#!/usr/bin/env python3
"""Build a deterministic SDZ from the editable runtime tree."""
from pathlib import Path
import zipfile, sys
root=Path(__file__).resolve().parent
out=Path(sys.argv[1]) if len(sys.argv)>1 else root/'FRUIT-Advanced-Tanks-v0.1.0.sdz'
with zipfile.ZipFile(out,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for p in sorted((root/'mod').rglob('*')):
        if p.is_file():
            info=zipfile.ZipInfo(p.relative_to(root/'mod').as_posix(),(2026,12,9,0,0,0))
            info.compress_type=zipfile.ZIP_DEFLATED
            info.external_attr=0o100644<<16
            z.writestr(info,p.read_bytes(),compresslevel=9)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
print(out)
