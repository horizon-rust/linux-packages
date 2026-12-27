Name: horizon-launcher
Version: %{launcher_version}
Release: 1
Summary: Launcher for Horizon, a Rust implementation of Minecraft Java Edition
License: LGPL-3.0-or-later AND MIT AND OFL-1.1
URL: https://playhorizon.dev
ExclusiveArch: x86_64
Requires: libwayland-client.so.0()(64bit), libvulkan.so.1()(64bit), xdg-utils, hicolor-icon-theme

# Preserve the exact executable covered by the upstream signature.
%global debug_package %{nil}
%global __os_install_post %{nil}

%description
Install, prepare and play Horizon with an existing Minecraft Java Edition account.
Game files are obtained separately.

%install
mkdir -p %{buildroot}
cp -a "%{payload}/usr" %{buildroot}/

%files
/usr/bin/horizon-launcher
/usr/lib/horizon-launcher
/usr/share/applications/horizon-launcher.desktop
/usr/share/applications/horizon.desktop
/usr/share/icons/hicolor/scalable/apps/horizon.svg
%license /usr/share/doc/horizon-launcher
