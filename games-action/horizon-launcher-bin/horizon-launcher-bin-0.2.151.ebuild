EAPI=8
inherit desktop
DESCRIPTION="Install, prepare and play Horizon"
HOMEPAGE="https://playhorizon.dev"
SRC_URI="https://github.com/horizon-rust/horizon/releases/download/launcher@0.2.151/horizon-launcher-linux-x86_64.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}"
LICENSE="LGPL-3+ MIT OFL-1.1"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="strip mirror"
RDEPEND=">=sys-libs/glibc-2.35
    virtual/libudev
    x11-libs/libxcb
    x11-libs/libxkbcommon[X]
    dev-libs/wayland
    media-libs/vulkan-loader
    x11-misc/xdg-utils"

src_install() {
    exeinto /usr/lib/horizon-launcher
    doexe horizon-launcher
    newbin "${FILESDIR}/wrapper" horizon-launcher
    domenu "${FILESDIR}/horizon-launcher.desktop"
    doicon -s scalable "${FILESDIR}/horizon.svg"
    dodoc "${FILESDIR}"/licenses/*.txt
}
