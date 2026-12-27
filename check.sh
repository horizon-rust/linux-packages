#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
version=$(cat work/version)
(cd out && sha256sum -c packages.sha256)
test "$(dpkg-deb -f out/apt/*.deb Version)" = "$version-1"
test "$(rpm -qp --queryformat '%{VERSION}-%{RELEASE}' out/rpm/*.rpm)" = "$version-1"
rm -rf work/check
mkdir -p work/check/{rpm,deb,pacstall}
dpkg-deb -x out/apt/*.deb work/check/deb
rpm2cpio out/rpm/*.rpm | (cd work/check/rpm && cpio --quiet -id)
diff -r --exclude=.build-id work/check/{deb,rpm}/usr
tar -xzf work/horizon-launcher-linux-x86_64.tar.gz -C work/check/pacstall
cmp work/check/pacstall/horizon-launcher work/check/deb/usr/lib/horizon-launcher/horizon-launcher
(
  export pkgdir=$PWD/work/check/pacstall/install
  declare -a source sha256sums
  # shellcheck disable=SC1091
  source packages/horizon-launcher-bin/horizon-launcher-bin.pacscript
  cp assets/{horizon-launcher.desktop,horizon.svg} work/check/pacstall/
  cd work/check/pacstall
  for i in "${!source[@]}"; do
    file=${source[$i]##*/}
    if [[ $i = 0 ]]; then file="../../$file"; fi
    echo "${sha256sums[$i]}  $file" | sha256sum -c -
  done
  package
  cmp "$pkgdir/usr/bin/horizon-launcher" ../../../assets/wrapper
  cmp "$pkgdir/usr/lib/horizon-launcher/horizon-launcher" horizon-launcher
)
ruby -c Formula/horizon-launcher.rb
bash -n games-action/horizon-launcher-bin/*.ebuild
python3 -c 'import yaml; yaml.safe_load(open("snap/snapcraft.yaml"))'
for file in out/apt/Packages out/apt/Release out/rpm/repodata/repomd.xml; do test -s "$file"; done
