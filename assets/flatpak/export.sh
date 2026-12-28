#!/usr/bin/env bash
# Assemble the Flatpak directly from the verified DEB without downloading an SDK.
set -euo pipefail
cd "$(dirname "$0")/../.."
id=dev.playhorizon.Horizon
stage=$(mktemp -d "${RUNNER_TEMP:-$PWD/work}/flatpak.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
dpkg-deb -x out/apt/*.deb "$stage/root"
app=$stage/app
mkdir -p "$app/var"
cat > "$app/metadata" <<END
[Application]
name=$id
runtime=org.freedesktop.Platform/x86_64/26.08
sdk=org.freedesktop.Sdk/x86_64/26.08
END
install -Dm755 "$stage/root/usr/lib/horizon-launcher/horizon-launcher" "$app/files/bin/horizon-launcher"
install -Dm644 assets/flatpak/fonts.conf "$app/files/etc/fonts/fonts.conf"
share=$app/files/share
install -Dm644 assets/horizon.svg "$share/icons/hicolor/scalable/apps/$id.svg"
install -Dm644 "assets/flatpak/$id.metainfo.xml" "$share/metainfo/$id.metainfo.xml"
install -Dm644 assets/horizon-launcher.desktop "$share/applications/$id.desktop"
sed -i "s/^Icon=.*/Icon=$id/" "$share/applications/$id.desktop"
cp -r "$stage/root/usr/share/doc" "$share/"
appstreamcli compose --no-net --prefix=/ --origin="$id" --result-root="$app/files" --data-dir="$share/app-info/xmls" --icons-dir="$share/app-info/icons" "$app/files"
flatpak build-finish --command=horizon-launcher --share=network --share=ipc \
  --socket=wayland --socket=fallback-x11 --socket=pulseaudio --device=dri \
  --env=FONTCONFIG_FILE=/app/etc/fonts/fonts.conf --env=HORIZON_LAUNCHER_NO_SELF_UPDATE=1 "$app"
sign=(--gpg-sign="${SIGNING_FINGERPRINT:?}" --gpg-homedir="${GNUPGHOME:?}")
flatpak build-export "${sign[@]}" out/flatpak "$app" stable
flatpak build-update-repo "${sign[@]}" --title=Horizon out/flatpak
cat > out/horizon.flatpakrepo <<END
[Flatpak Repo]
Title=Horizon
Url=https://horizon-rust.github.io/linux-packages/flatpak/
Homepage=https://playhorizon.dev
DefaultBranch=stable
GPGKey=$(gpg --batch --export "$SIGNING_FINGERPRINT" | base64 -w0)
END
