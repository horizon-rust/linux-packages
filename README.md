# Horizon Linux Packages

Linux distribution packaging for the [official x86-64 Horizon launcher](https://playhorizon.dev/download).

[Website](https://playhorizon.dev) · [Download](https://playhorizon.dev/download) · [Docs](https://playhorizon.dev/docs/) · [Horizon](https://github.com/horizon-rust/horizon) · [Mods](https://playhorizon.dev/mods)

## Requirements

- **Architecture:** x86-64 Linux
- **Graphics:** a working Vulkan driver
- **System library:** glibc 2.35 or later on conventional Linux distributions
- **Account:** a Minecraft: Java Edition account (the launcher downloads game files separately; no Mojang data is included)

For **Arch Linux**, use the existing [AUR package (`horizon-launcher-bin`)](https://aur.archlinux.org/packages/horizon-launcher-bin).

---

## Install on Linux

After installing, launch with `horizon-launcher` (or `flatpak run dev.playhorizon.Horizon` for Flatpak).

### Debian & Ubuntu (APT)

Run in a writable directory with `curl` installed. This downloads the signing key to `horizon.asc` and verifies its SHA-256 before adding the repository:

```sh
curl -fsSL https://horizon-rust.github.io/linux-packages/horizon.asc -o horizon.asc &&
echo 'fc6f00de00faa205d7b51966baab95fd3317faad4685798610e3ae78141f50cd  horizon.asc' | sha256sum -c - &&
sudo install -Dm644 horizon.asc /etc/apt/keyrings/horizon.asc &&
echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/horizon.asc] https://horizon-rust.github.io/linux-packages/apt/ ./' | sudo tee /etc/apt/sources.list.d/horizon.list &&
sudo apt update &&
sudo apt install horizon-launcher
```

### Fedora (DNF)

```sh
curl -fsSL https://horizon-rust.github.io/linux-packages/horizon.asc -o horizon.asc &&
echo 'fc6f00de00faa205d7b51966baab95fd3317faad4685798610e3ae78141f50cd  horizon.asc' | sha256sum -c - &&
sudo install -Dm644 horizon.asc /etc/pki/rpm-gpg/horizon.asc &&
echo '[horizon]
name=Horizon
baseurl=https://horizon-rust.github.io/linux-packages/rpm/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=file:///etc/pki/rpm-gpg/horizon.asc' | sudo tee /etc/yum.repos.d/horizon.repo &&
sudo dnf install horizon-launcher
```

### Flatpak

Flathub supplies the Freedesktop runtime; Horizon signs and hosts the application repository separately:

```sh
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remote-add --user --if-not-exists horizon https://horizon-rust.github.io/linux-packages/horizon.flatpakrepo
flatpak install --user horizon dev.playhorizon.Horizon
flatpak run dev.playhorizon.Horizon
```

Updates arrive through your desktop software center or `flatpak update`. If you already use FlatPark, check the current origin with `flatpak info --show-origin dev.playhorizon.Horizon` before changing remotes. The Flatpak sandbox has no general home directory access; gamepad access, external world imports, sign-in, and gameplay still need testing.

### Snap

```sh
sudo snap install horizon-launcher
```

### Other project-hosted packages

This repository also acts as a Homebrew tap, Gentoo overlay, and source for Nix and Pacstall:

- **Homebrew:**
  ```sh
  brew tap horizon-rust/linux-packages https://github.com/horizon-rust/linux-packages.git
  brew install horizon-rust/linux-packages/horizon-launcher
  ```
- **Nix** (from a clone of this repository's root directory):
  ```sh
  nix-build default.nix
  ```
- **Pacstall:**
  ```sh
  pacstall -A https://github.com/horizon-rust/linux-packages/tree/main
  pacstall -I horizon-launcher-bin
  ```
- **Gentoo:** add `https://github.com/horizon-rust/linux-packages.git` as a Git overlay named `horizon-linux` and test `games-action/horizon-launcher-bin` on `~amd64`.

---

## Package status

The DEB and RPM packages are built as [workflow artifacts](https://github.com/horizon-rust/linux-packages/actions/workflows/packages.yml), and the signed APT, RPM, and Flatpak feeds are hosted on GitHub Pages.

| Target | Current verification status |
| --- | --- |
| **APT** (Debian 13, Ubuntu 24.04) | Launcher CLI tested |
| **RPM** (Fedora 44) | Launcher CLI tested |
| **Homebrew & Pacstall** | Launcher CLI tested |
| **Snap** | Strict Snap build; CLI verified on disposable runner |
| **Flatpak** | Signed repo hosted; sandboxed desktop/gamepad/world-import testing needed |
| **Nix** | Build passed |
| **Gentoo** | Install tested without dependency resolution |

Full desktop, sign-in, native mod, and game launch tests are still needed on each target.

---

## Building locally (Ubuntu 24.04)

Install the build dependencies:

```sh
sudo apt install apt-utils rpm rpm2cpio cpio createrepo-c desktop-file-utils \
  python3-cryptography python3-yaml ruby shellcheck curl
```

From the repository root:

```sh
./build.sh                 # or ./build.sh 0.2.142
./check.sh
```

Notes:
- `./build.sh` replaces `work/root`, `work/rpm`, and `out`, and renders recipes in this checkout. **Edit files in `templates/` instead of generated recipes.**
- Default manual and scheduled runs refresh recipes after publishing. The schedule checks for stable launcher tags every four hours and updates recipes when the version changes (the game owns GitHub's latest release, so the resolver selects launcher tags separately).
- Upstream Ed25519 public keys in `release-keys.txt` come from [Horizon release keys](https://github.com/horizon-rust/horizon/blob/main/crates/horizon-release-sign/release-keys.txt) — review key rotations separately.
- The build verifies the tag-bound signature over `SHA256SUMS` and verifies both Linux assets. DEB and RPM keep the tarball's executable unchanged; the wrapper disables launcher self-update and points desktop registrations back to the wrapper.

---

## Maintainer operations

### Signing & deployment

The [Linux packaging public key](horizon.asc) expires on **2028-12-26**. Verify the full fingerprint before trusting it:

```text
14A2 D81D BA3B F020 2711  57CC C1BC 7B68 3299 B4B5
```

- **Environments:** both `linux-updates` and `linux-publishing` are restricted to `main`.
  - Signed updates from `main` use `linux-updates` without a prompt when the packaging inputs match `APPROVED_PACKAGING_SHA256` and the latest stable version has not decreased.
  - Explicit version overrides, rollbacks, and changes to packaging inputs use `linux-publishing` with required review. After reviewing code changes, refresh `APPROVED_PACKAGING_SHA256` using the digest command in the workflow.
- **Keys:** GitHub stores the dedicated signing key in `LINUX_SIGNING_KEY` and its full fingerprint in `LINUX_SIGNING_FINGERPRINT` in each environment. Keep an offline backup and the revocation certificate. Rotate before expiry and update the public key, environment, and consumer trust stores. **Do not use Horizon's upstream release keys for package signing.**
- **Pausing & rollbacks:** set the repository variable `PUBLISH_LINUX` to `false` to pause publishing. To retry, run the *Linux packages* workflow manually on `main` (each deployment replaces the previous snapshot). For a rollback, pause scheduled updates and dispatch the workflow with the desired stable launcher version.
- **Post-publish verification:** after approval, check the [published key](https://horizon-rust.github.io/linux-packages/horizon.asc), [APT metadata](https://horizon-rust.github.io/linux-packages/apt/InRelease), [RPM metadata signature](https://horizon-rust.github.io/linux-packages/rpm/repodata/repomd.xml.asc), and package signatures before advertising the feed.
- **Consumer verification:** use a flat APT source with `/apt/`, suite `./`, and `Signed-By` pointing to the fingerprint-verified key. DNF uses `/rpm/` with `gpgcheck=1` and `repo_gpgcheck=1`. Never disable signature checking to use a build artifact.

### Snap Store

When `PUBLISH_SNAP` is enabled, signed feed deployment is followed by a strict Snap build from the same verified release. The workflow installs the artifact on a disposable runner and checks the launcher CLI (not sign-in or gameplay) before publishing the same revision to `stable` and `edge`. Updates are delivered by `snapd`.

Keep `SNAPCRAFT_STORE_CREDENTIALS` scoped to `horizon-launcher` on `stable` and `edge`, and renew before expiry. To retry a failed upload, dispatch *Linux packages* without a version override.

## Provenance

Desktop files, icons, and licence notices are from [Horizon (`launcher@0.2.142`)](https://github.com/horizon-rust/horizon/tree/launcher@0.2.142). No Mojang game data is included.
