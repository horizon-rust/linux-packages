"""Render pinned channel recipes after fetch.py verifies the Linux assets."""
import base64
import hashlib
import json
import shutil
from pathlib import Path

version = Path("work/version").read_text().strip()
archive = Path("work/horizon-launcher-linux-x86_64.tar.gz")
data = archive.read_bytes()
digest = hashlib.sha256(data)
url = f"https://github.com/horizon-rust/horizon/releases/download/launcher@{version}/{archive.name}"
raw = f"https://raw.githubusercontent.com/horizon-rust/horizon/launcher@{version}/packaging/"
values = {
    "VERSION": version, "URL": url, "HASH": digest.hexdigest(),
    "WRAPPER": Path("assets/wrapper").read_text().rstrip(),
    "DESKTOP": raw + "linux/horizon-launcher.desktop",
    "ICON": raw + "icons/hicolor/scalable/apps/horizon.svg",
    "DESKTOP_HASH": hashlib.sha256(Path("assets/horizon-launcher.desktop").read_bytes()).hexdigest(),
    "ICON_HASH": hashlib.sha256(Path("assets/horizon.svg").read_bytes()).hexdigest(),
}


def render(template, output):
    body = Path("templates", template).read_text()
    for name, value in values.items():
        body = body.replace(f"@{name}@", value)
    if template.endswith(".pacscript"):
        # Pacstall treats a literal @ as an extraction destination.
        body = body.replace("launcher@" + version, "launcher%40" + version)
    path = Path(output)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(body)


render("horizon-launcher.rb", "Formula/horizon-launcher.rb")
render("horizon-launcher-bin.pacscript", "packages/horizon-launcher-bin/horizon-launcher-bin.pacscript")
render("snapcraft.yaml", "snap/snapcraft.yaml")
gui = Path("snap/gui")
gui.mkdir(exist_ok=True)
shutil.copyfile("assets/horizon.svg", gui / "horizon.svg")
(gui / "horizon-launcher.desktop").write_text(Path("assets/horizon-launcher.desktop").read_text()
                                             .replace("Icon=horizon", "Icon=${SNAP}/meta/gui/horizon.svg"))
pin = {"version": version, "url": url, "hash": "sha256-" + base64.b64encode(digest.digest()).decode()}
Path("launcher.json").write_text(json.dumps(pin, indent=2) + "\n")
package = Path("games-action/horizon-launcher-bin")
for old in package.glob("horizon-launcher-bin-*.ebuild"):
    old.unlink()
name = f"horizon-launcher-bin-{version}"
render("launcher.ebuild", package / (name + ".ebuild"))
shutil.copytree("assets", package / "files", dirs_exist_ok=True)
(package / "Manifest").write_text(f"DIST {name}.tar.gz {len(data)} BLAKE2B {hashlib.blake2b(data).hexdigest()} SHA512 {hashlib.sha512(data).hexdigest()}\n")
