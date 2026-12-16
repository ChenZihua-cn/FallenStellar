"""Build the Windows portable zip. The SDK, profiles, saves and keys stay local."""
import argparse
import hashlib
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

from build import ROOT, compile_swf


def package():
    files = ["开始游戏.cmd", "build/FallenStellar.swf", "README.md", "FallenStellar-app.xml",
             "scripts/chat_bridge.py", "assets/data/characters.json", "docs/API-reference.md",
             "docs/asset-creation-guide.md", "docs/design-philosophy.md", "docs/project-documentation.md",
             ".tools/ruffle/ruffle.exe", ".tools/ruffle/LICENSE.md", ".tools/ruffle/README.md"]
    for name in files:
        if not (ROOT / name).is_file():
            raise SystemExit(f"Missing {name}. See README.md.")
    dest = ROOT / "delivery/FallenStellar-Windows-x64.zip"
    dest.parent.mkdir(exist_ok=True)
    with ZipFile(dest, "w", compression=ZIP_DEFLATED, compresslevel=7) as archive:
        for name in files:
            archive.write(ROOT / name, "FallenStellar/" + name)
    with ZipFile(dest) as archive:
        broken = archive.testzip()
        if broken:
            raise SystemExit(f"CRC failed for {broken}")
    print(dest, hashlib.sha256(dest.read_bytes()).hexdigest())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--no-build", action="store_true", help="Use the current build/FallenStellar.swf")
    if not parser.parse_args().no_build:
        compile_swf()
    package()
