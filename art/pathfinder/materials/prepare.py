"""Rebuild the two CC0 material sets. Python 3, ImageMagick 6, curl."""
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

here=Path(__file__).resolve().parent
out=here.parents[2]/"game/pathfinder/cloth"
out.mkdir(exist_ok=True)
manifest=json.loads((here/"sources.json").read_text())
with tempfile.TemporaryDirectory() as tmp:
    for filename, asset in manifest.items():
        source=Path(tmp)/filename
        if not asset["url"].startswith("https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/"):
            raise ValueError(filename)
        subprocess.run(["curl","-fsSL","--retry","2","-o",source,asset["url"]],check=True)
        if hashlib.md5(source.read_bytes()).hexdigest()!=asset["md5"]:
            raise ValueError("Provider checksum mismatch for "+filename)
        base="linen" if filename.startswith("rough_linen") else "leather"
        channel="arm" if "_arm_" in filename else "normal" if "_nor_gl_" in filename else "color"
        # Keep the provider's OpenGL axes and packed occlusion/roughness.
        cmd=["convert",source,"-filter","Lanczos","-resize","512x512","-strip","-sampling-factor","4:4:4","-quality","92"]
        subprocess.run(cmd+[out/(base+"_"+channel+".jpg")],check=True)
