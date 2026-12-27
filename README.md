# Horizon Linux packages

Packaging for the [official x86-64 Linux launcher](https://playhorizon.dev/download).
The launcher downloads game files separately. You need a Minecraft Java Edition account,
a Vulkan driver and, on conventional Linux systems, glibc 2.35 or later.
For Arch, use the existing [AUR package](https://aur.archlinux.org/packages/horizon-launcher-bin).

## Status

The DEB and RPM are built as [workflow artifacts](https://github.com/horizon-rust/linux-packages/actions/workflows/packages.yml).
The signed APT and RPM feeds require an approved Pages deployment before use.
The Homebrew formula, Pacstall recipe, Gentoo overlay, Nix expression and development
Snap are experimental. They have not been accepted into upstream catalogs.
Full desktop, sign-in, native mod and game launch tests are still needed on each target.

## Build on Ubuntu 24.04

Install apt-utils, rpm, rpm2cpio, cpio, createrepo-c, desktop-file-utils, python3-cryptography,
python3-yaml, ruby, shellcheck and curl. From the repository root run

```sh
./build.sh                 # or ./build.sh 0.2.142
./check.sh
```

The build replaces the work/root, work/rpm and out directories and renders recipes in this
checkout. Edit templates instead of generated recipes. The scheduled workflow looks for
stable launcher tags every four hours and updates recipes when the version changes.
The game owns GitHub's latest release, so the resolver selects launcher tags separately.

The upstream Ed25519 public keys in release-keys.txt come from
[Horizon release keys](https://github.com/horizon-rust/horizon/blob/main/crates/horizon-release-sign/release-keys.txt).
Review key rotations separately. The build verifies the tag-bound signature over SHA256SUMS
and verifies both Linux assets. The DEB and RPM keep the tarball's executable unchanged.
The wrapper disables launcher self-update and points desktop registrations back to the wrapper.

## Testing experimental channels

From a checkout with the respective package manager installed, use the relevant command.

```sh
brew tap horizon-rust/linux-packages https://github.com/horizon-rust/linux-packages.git
brew install horizon-rust/linux-packages/horizon-launcher

nix-build default.nix
pacstall -I ./packages/horizon-launcher-bin/horizon-launcher-bin.pacscript
snapcraft pack
```

For Gentoo, use the repository root as a Git overlay named horizon-linux
and test games-action/horizon-launcher-bin on ~amd64. The Snap is a development
build. Test confinement, browser login, keyring access, graphics and game preparation
before requesting store publication.

## Signing and deployment

The [Linux packaging public key](horizon.asc) expires on 2028-12-26.
Verify the full fingerprint before trusting it.

```text
14A2 D81D BA3B F020 2711  57CC C1BC 7B68 3299 B4B5
```

Production deployments run from main and require approval in the linux-publishing
environment. Review the workflow, commit and selected upstream release before
approving. GitHub stores the dedicated signing key as LINUX_SIGNING_KEY and
its full fingerprint as LINUX_SIGNING_FINGERPRINT in that environment.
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
