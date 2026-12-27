pkgname="horizon-launcher-bin"
gives="horizon-launcher"
pkgver="@VERSION@"
pkgdesc="Install, prepare and play Horizon"
arch=("amd64")
url="https://playhorizon.dev"
license=("LGPL-3.0-or-later" "MIT" "OFL-1.1")
maintainer=("rdbtCVS <87152661+rdbtCVS@users.noreply.github.com>")
depends=("libc6 (>= 2.35)" "libgcc-s1" "libudev1" "libxcb1" "libxkbcommon0" "libxkbcommon-x11-0" "libwayland-client0" "libvulkan1" "xdg-utils" "hicolor-icon-theme")
source=("@URL@" "@DESKTOP@" "@ICON@")
sha256sums=("@HASH@" "@DESKTOP_HASH@" "@ICON_HASH@")

package() {
  install -Dm755 horizon-launcher "${pkgdir}/usr/lib/horizon-launcher/horizon-launcher"
  install -Dm644 horizon-launcher.desktop -t "${pkgdir}/usr/share/applications/"
  install -Dm644 horizon.svg -t "${pkgdir}/usr/share/icons/hicolor/scalable/apps/"
  install -d "${pkgdir}/usr/bin"
  cat > "${pkgdir}/usr/bin/horizon-launcher" <<'WRAPPER'
@WRAPPER@
WRAPPER
  chmod 755 "${pkgdir}/usr/bin/horizon-launcher"
}
