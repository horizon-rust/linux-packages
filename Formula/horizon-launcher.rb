class HorizonLauncher < Formula
  desc "Install, prepare and play Horizon"
  homepage "https://playhorizon.dev"
  url "https://github.com/horizon-rust/horizon/releases/download/launcher@0.2.168/horizon-launcher-linux-x86_64.tar.gz"
  version "0.2.168"
  sha256 "e917b85261174e209c7c39d46e8306efddedb7463b9c4973317cc6c12b025637"
  license "LGPL-3.0-or-later"

  depends_on :linux
  depends_on arch: :x86_64
  depends_on "libxcb"
  depends_on "libxkbcommon"
  depends_on "vulkan-loader"
  depends_on "wayland"

  def install
    libexec.install "horizon-launcher"
    (bin/"horizon-launcher").write <<~EOS
      #!/bin/sh
      export HORIZON_LAUNCHER_NO_SELF_UPDATE=1
      export HORIZON_LAUNCHER_DESKTOP_EXEC="#{opt_bin}/horizon-launcher"
      exec "#{HOMEBREW_PREFIX}/lib/ld.so" --library-path "#{HOMEBREW_PREFIX}/lib:#{HOMEBREW_PREFIX}/opt/glibc/lib:/usr/lib/x86_64-linux-gnu:/usr/lib64:/usr/lib" "#{opt_libexec}/horizon-launcher" "$@"
    EOS
  end

  def caveats
    "Requires host glibc 2.35+, libudev, xdg-utils and a working Vulkan driver."
  end

  test do
    assert_match "Horizon", shell_output("#{bin}/horizon-launcher --help")
  end
end
