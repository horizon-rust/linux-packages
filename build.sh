#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
version=$(python3 fetch.py "$@")
echo "Verified launcher $version"
rm -rf work/root work/rpm out
mkdir -p out/{apt,rpm} work/root/usr/lib/horizon-launcher
root=$PWD/work/root
tar -xzf work/horizon-launcher-linux-x86_64.tar.gz -O horizon-launcher > "$root/usr/lib/horizon-launcher/horizon-launcher"
chmod 755 "$root/usr/lib/horizon-launcher/horizon-launcher"
install -Dm755 assets/wrapper "$root/usr/bin/horizon-launcher"
desktop-file-validate assets/*.desktop
install -Dm644 assets/*.desktop -t "$root/usr/share/applications"
install -Dm644 assets/horizon.svg -t "$root/usr/share/icons/hicolor/scalable/apps"
install -Dm644 assets/licenses/* -t "$root/usr/share/doc/horizon-launcher"
cat > "$root/usr/share/doc/horizon-launcher/copyright" <<END
Horizon contributors. Licence texts in this directory.
Corresponding source: https://github.com/horizon-rust/horizon/tree/launcher@$version
END
mkdir "$root/DEBIAN"
cat > "$root/DEBIAN/control" <<END
Package: horizon-launcher
Version: $version-1
Architecture: amd64
Section: games
Priority: optional
Maintainer: Horizon packaging <87152661+rdbtCVS@users.noreply.github.com>
Homepage: https://playhorizon.dev
Depends: libc6 (>= 2.35), libgcc-s1, libudev1, libxkbcommon0, libxkbcommon-x11-0, libxcb1, libwayland-client0, libvulkan1, xdg-utils, hicolor-icon-theme
Suggests: gnome-keyring, openjdk-25-jdk
Description: Launcher for Horizon, a Rust implementation of Minecraft Java Edition
 Install, prepare and play Horizon. Game files are obtained separately.
END
dpkg-deb --root-owner-group --build "$root" out/apt/
rpmbuild -bb --define "_topdir $PWD/work/rpm" --define "payload $root" \
  --define "launcher_version $version" launcher.spec
cp work/rpm/RPMS/x86_64/*.rpm out/rpm/
(
  cd out/apt
  apt-ftparchive packages . > Packages
  gzip -n -c Packages > Packages.gz
  apt-ftparchive release . > ../Release
  mv ../Release .
)
createrepo_c --quiet out/rpm
cp work/{SHA256SUMS,SHA256SUMS.sig,version} out/
(cd out && sha256sum apt/*.deb rpm/*.rpm > packages.sha256)
python3 render.py
