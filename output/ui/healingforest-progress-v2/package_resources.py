from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
root=Path(__file__).resolve().parents[3]
out=Path(__file__).resolve().parent
asset_dir=root/'Assets/Vulcanus/MyAssets/UI/HealingForest/Progress'
files=list(asset_dir.glob('*.png'))+list((out/'svg').glob('*.svg'))
files += [out/'preview.html',out/'resource-manifest.json',out/'progress-resources.png']
with ZipFile(out/'healingforest-progress-ui.zip','w',ZIP_DEFLATED) as archive:
 for file in files: archive.write(file,file.relative_to(root))
print(f'Packaged {len(files)} files: {out / "healingforest-progress-ui.zip"}')
