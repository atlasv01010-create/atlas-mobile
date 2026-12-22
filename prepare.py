# Normalize the existing desktop icon for Xcode at build time with Apple's sips.
from subprocess import run
from pathlib import Path
import tempfile
icon = Path('App/Assets.xcassets/AppIcon.appiconset/atlas.png')
with tempfile.TemporaryDirectory() as d:
    jpg = d + '/opaque.jpg'
    run(['sips','-z','1024','1024','-s','format','jpeg','-s','formatOptions','best',str(icon),'--out',jpg],check=True)
    run(['sips','-s','format','png',jpg,'--out',str(icon)],check=True)
