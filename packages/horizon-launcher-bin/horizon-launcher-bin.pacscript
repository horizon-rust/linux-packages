pkgname="horizon-launcher-bin"
gives="horizon-launcher"
pkgver="0.2.181"
pkgdesc="Install, prepare and play Horizon"
arch=("amd64")
url="https://playhorizon.dev"
license=("LGPL-3.0-or-later" "MIT" "OFL-1.1")
maintainer=("rdbtCVS <87152661+rdbtCVS@users.noreply.github.com>")
depends=("libc6>=2.35" "libgcc-s1" "libudev1" "libxcb1" "libxkbcommon0" "libxkbcommon-x11-0" "libwayland-client0" "libvulkan1" "xdg-utils" "hicolor-icon-theme")
source=("https://github.com/horizon-rust/horizon/releases/download/launcher%400.2.181/horizon-launcher-linux-x86_64.tar.gz" "https://raw.githubusercontent.com/horizon-rust/horizon/launcher%400.2.181/packaging/linux/horizon-launcher.desktop" "https://raw.githubusercontent.com/horizon-rust/horizon/launcher%400.2.181/packaging/icons/hicolor/scalable/apps/horizon.svg")
sha256sums=("2fea75772c6bd7dd6cdcf101ccb52e0e5e76ee61788dd7bf045ca771a00072d8" "5eae71e2917033db6841a604ec9a061386b279fd37cc978c12a2a0a0a2c555b4" "2a8c0871ae8a1fc4d3be47c8ce187ee5411d9553da241411ddd7e75c61373eb3")

package() {
  install -Dm755 horizon-launcher "${pkgdir}/usr/lib/horizon-launcher/horizon-launcher"
  install -Dm644 horizon-launcher.desktop -t "${pkgdir}/usr/share/applications/"
  install -Dm644 horizon.svg -t "${pkgdir}/usr/share/icons/hicolor/scalable/apps/"
  install -d "${pkgdir}/usr/bin"
  cat > "${pkgdir}/usr/bin/horizon-launcher" <<'WRAPPER'
#!/bin/sh
export HORIZON_LAUNCHER_NO_SELF_UPDATE=1
export HORIZON_LAUNCHER_DESKTOP_EXEC=/usr/bin/horizon-launcher
exec /usr/lib/horizon-launcher/horizon-launcher "$@"
WRAPPER
  chmod 755 "${pkgdir}/usr/bin/horizon-launcher"
}
