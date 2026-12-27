"""Resolve stable launcher tags and verify the upstream signed checksums."""
import base64
import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

repo = "horizon-rust/horizon"
work = Path("work")
work.mkdir(exist_ok=True)


def download(url, path):
    subprocess.run(["curl", "-fsSL", "--retry", "3", "--proto", "=https",
                    "-o", str(path), url], check=True)


def latest():
    for page in range(1, 11):
        path = work / "releases.json"
        endpoint = f"repos/{repo}/releases?per_page=100&page={page}"
        if os.environ.get("GH_TOKEN"):
            with path.open("wb") as output:
                subprocess.run(["gh", "api", endpoint], stdout=output, check=True)
        else:
            download(f"https://api.github.com/{endpoint}", path)
        releases = json.loads(path.read_bytes())
        for release in releases:
            if not release["draft"] and not release["prerelease"]:
                match = re.fullmatch(r"launcher@(\d+\.\d+\.\d+)", release["tag_name"])
                if match:
                    return match[1]
        if len(releases) < 100:
            break
    raise SystemExit("No stable launcher release found")


def verify(message, signatures):
    for key in Path("release-keys.txt").read_text().splitlines():
        public = Ed25519PublicKey.from_public_bytes(base64.b64decode(key, validate=True))
        for signature in signatures.splitlines():
            try:
                public.verify(base64.b64decode(signature, validate=True), message)
                return
            except InvalidSignature:
                continue
    raise SystemExit("Untrusted launcher signature")


version = sys.argv[1] if len(sys.argv) > 1 else latest()
if not re.fullmatch(r"\d+\.\d+\.\d+", version):
    raise SystemExit("Expected a stable X.Y.Z launcher version")
tag = "launcher@" + version
base = f"https://github.com/{repo}/releases/download/{tag}/"
for filename in ("SHA256SUMS", "SHA256SUMS.sig"):
    download(base + filename, work / filename)
sums = (work / "SHA256SUMS").read_bytes()
verify(f"horizon release {tag}\n".encode() + sums, (work / "SHA256SUMS.sig").read_bytes())
for suffix in ("tar.gz", "AppImage"):
    name = "horizon-launcher-linux-x86_64." + suffix
    [digest] = re.findall(r"^([a-f0-9]{64})  " + re.escape(name) + "$", sums.decode(), re.M)
    path = work / name
    if not path.exists() or hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        download(base + name, path)
    if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        raise SystemExit(f"Checksum mismatch for {name}")
(work / "version").write_text(version + "\n")
print(version)
