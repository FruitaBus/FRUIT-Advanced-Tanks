from pathlib import Path
import zipfile
root=Path(__file__).resolve().parent
with zipfile.ZipFile(root/"FRUIT-Advanced-Tanks-v0.2.0.sdz","w",zipfile.ZIP_DEFLATED) as z:
 for p in sorted((root/"mod").rglob("*")):
  if p.is_file(): z.write(p,p.relative_to(root/"mod").as_posix())
