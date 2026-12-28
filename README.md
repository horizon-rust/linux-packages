# Horizon Linux packages

Packaging for the [official x86-64 Linux launcher](https://playhorizon.dev/download).
The launcher downloads game files separately. You need a Minecraft Java Edition account,
a Vulkan driver and, on conventional Linux systems, glibc 2.35 or later.
For Arch, use the existing [AUR package](https://aur.archlinux.org/packages/horizon-launcher-bin).

## Install on Linux

Choose your distribution below. Run the commands in a writable directory with
curl installed. They download the signing key to `horizon.asc` and verify it
before adding the repository. Start the launcher with `horizon-launcher`.

### Debian and Ubuntu

```sh
curl -fsSL https://horizon-rust.github.io/linux-packages/horizon.asc -o horizon.asc &&
echo 'fc6f00de00faa205d7b51966baab95fd3317faad4685798610e3ae78141f50cd  horizon.asc' | sha256sum -c - &&
sudo install -Dm644 horizon.asc /etc/apt/keyrings/horizon.asc &&
echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/horizon.asc] https://horizon-rust.github.io/linux-packages/apt/ ./' | sudo tee /etc/apt/sources.list.d/horizon.list &&
sudo apt update &&
sudo apt install horizon-launcher
```

### Fedora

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

## Status

The DEB and RPM are built as [workflow artifacts](https://github.com/horizon-rust/linux-packages/actions/workflows/packages.yml).
The signed APT and RPM feeds are hosted on GitHub Pages.
This repository doubles as a Homebrew tap, Gentoo overlay and source for Nix and
Pacstall. These are project-hosted packages. The development Snap is experimental.
The launcher CLI ran on Debian 13, Ubuntu 24.04, Fedora 44, Homebrew and Pacstall.
Gentoo installation was tested without dependency resolution. The Nix build passed.
Full desktop, sign-in, native mod and game launch tests are still needed on each target.

## Build on Ubuntu 24.04

Install apt-utils, rpm, rpm2cpio, cpio, createrepo-c, desktop-file-utils, python3-cryptography,
python3-yaml, ruby, shellcheck and curl. From the repository root run

```sh
./build.sh                 # or ./build.sh 0.2.142
./check.sh
```

The build replaces the work/root, work/rpm and out directories and renders recipes in this
checkout. Edit templates instead of generated recipes. Default manual runs and scheduled runs refresh recipes after publishing. The schedule looks for
stable launcher tags every four hours and updates recipes when the version changes.
The game owns GitHub's latest release, so the resolver selects launcher tags separately.

The upstream Ed25519 public keys in release-keys.txt come from
[Horizon release keys](https://github.com/horizon-rust/horizon/blob/main/crates/horizon-release-sign/release-keys.txt).
Review key rotations separately. The build verifies the tag-bound signature over SHA256SUMS
and verifies both Linux assets. The DEB and RPM keep the tarball's executable unchanged.
The wrapper disables launcher self-update and points desktop registrations back to the wrapper.

## Project-hosted packages

Use the commands for your package manager. For Nix or Snap, first
clone this repository and change into its root directory.

```sh
brew tap horizon-rust/linux-packages https://github.com/horizon-rust/linux-packages.git
brew install horizon-rust/linux-packages/horizon-launcher

nix-build default.nix
pacstall -A https://github.com/horizon-rust/linux-packages/tree/main
pacstall -I horizon-launcher-bin
snapcraft pack
```

For Gentoo, use https://github.com/horizon-rust/linux-packages.git as a Git overlay named horizon-linux
and test games-action/horizon-launcher-bin on ~amd64. The Snap is a development
build. Test confinement, browser login, keyring access, graphics and game preparation
before requesting store publication.

## Signing and deployment

The [Linux packaging public key](horizon.asc) expires on 2028-12-26.
Verify the full fingerprint before trusting it.

```text
14A2 D81D BA3B F020 2711  57CC C1BC 7B68 3299 B4B5
```

Signed updates from main use linux-updates without a prompt when the packaging
inputs match APPROVED_PACKAGING_SHA256 and the latest stable version has not
decreased. Explicit version overrides, rollbacks and changes to the packaging
inputs use linux-publishing with required review. After reviewing code changes,
refresh the repository variable with the digest command in the workflow.
Both environments are restricted to main. Review the workflow, commit and selected upstream release before
approving. GitHub stores the dedicated signing key as LINUX_SIGNING_KEY and
its full fingerprint as LINUX_SIGNING_FINGERPRINT in each environment.
Keep a separate offline backup and the revocation certificate. Rotate the key
before expiry and update the public key, environment and consumer trust stores.
Do not use Horizon's upstream release keys for package signing.

Set the repository variable PUBLISH_LINUX to false to pause publishing.
To retry, run Linux packages manually on main. Each deployment replaces the
previous snapshot. For a rollback, pause scheduled updates and dispatch the workflow
with the desired stable launcher version.

After approval, check the [published key](https://horizon-rust.github.io/linux-packages/horizon.asc),
[APT metadata](https://horizon-rust.github.io/linux-packages/apt/InRelease),
[RPM metadata signature](https://horizon-rust.github.io/linux-packages/rpm/repodata/repomd.xml.asc)
and package signatures before advertising the feed.

Use a flat APT source with the published /apt/ URL, suite ./ and Signed-By pointing to
the fingerprint-verified key. DNF uses /rpm/ with gpgcheck=1 and repo_gpgcheck=1.
Never disable signature checking to use a build artifact.

## Provenance

Desktop files, icons and licence notices are from
[Horizon](https://github.com/horizon-rust/horizon/tree/launcher@0.2.142).
No Mojang game data is included.

## Snap Store

With SNAP_EDGE enabled, after the signed feed deploys the workflow builds the strict development
Snap from the same verified recipe and saves it as horizon-snap. To opt in to
edge releases, register horizon-launcher, set SNAPCRAFT_STORE_CREDENTIALS
as an Actions secret scoped to this snap and edge, then set the SNAP_EDGE
repository variable to true and run Linux packages without a version override.
Review the first installation before enabling any stable release channel.

## Horizon Flatpak repository

Install the x86-64 build with Flatpak. Flathub supplies the Freedesktop
runtime. Horizon signs and hosts the application separately.

```sh
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remote-add --user --if-not-exists horizon https://horizon-rust.github.io/linux-packages/horizon.flatpakrepo
flatpak install --user horizon dev.playhorizon.Horizon
flatpak run dev.playhorizon.Horizon
```

Updates arrive through the desktop software center or `flatpak update`.
If you already use FlatPark, check the current origin with
`flatpak info --show-origin dev.playhorizon.Horizon` before changing remotes.
The sandbox has no general home directory access. Gamepad access, external
world imports, sign-in and gameplay still need testing.
