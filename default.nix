{ pkgs ? import <nixpkgs> { } }:
let
  pin = builtins.fromJSON (builtins.readFile ./launcher.json);
  launcher = pkgs.runCommand "horizon-launcher-unwrapped-${pin.version}" {
    src = pkgs.fetchurl { inherit (pin) url hash; };
  } ''
    mkdir -p "$out/bin"
    tar -xzf "$src" -C "$out/bin" horizon-launcher
  '';
in
pkgs.buildFHSEnv {
  pname = "horizon-launcher";
  inherit (pin) version;
  targetPkgs = p: with p; [
    vulkan-loader libglvnd wayland libxkbcommon libx11 libxcb libxcursor
    libxext libxi libxrandr libxrender libxxf86vm udev udev.dev alsa-lib
    alsa-lib.dev fontconfig freetype dbus xdg-utils procps zlib libxtst
    gcc glibc.dev pkg-config
  ];
  profile = ''
    export HORIZON_LAUNCHER_NO_SELF_UPDATE=1
    export HORIZON_LAUNCHER_DESKTOP_EXEC=horizon-launcher
  '';
  runScript = "${launcher}/bin/horizon-launcher";
  extraInstallCommands = ''
    install -Dm644 ${./assets/horizon-launcher.desktop} "$out/share/applications/horizon-launcher.desktop"
    install -Dm644 ${./assets/horizon.svg} "$out/share/icons/hicolor/scalable/apps/horizon.svg"
  '';
  meta = {
    homepage = "https://playhorizon.dev";
    description = "Official prebuilt Horizon launcher";
    mainProgram = "horizon-launcher";
    platforms = [ "x86_64-linux" ];
    license = pkgs.lib.licenses.lgpl3Plus;
  };
}
