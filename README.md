# Horizon Linux packages

Packaging for the [official x86-64 Linux launcher](https://playhorizon.dev/download).
The launcher downloads game files separately. You need a Minecraft Java Edition account,
a Vulkan driver and, on conventional Linux systems, glibc 2.35 or later.
For Arch, use the existing [AUR package](https://aur.archlinux.org/packages/horizon-launcher-bin).

## Status

The DEB and RPM are built as [workflow artifacts](https://github.com/horizon-rust/linux-packages/actions/workflows/packages.yml).
The APT and RPM repositories require the signing and Pages setup below before use.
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

## Enable signed distribution

1. Confirm release approval and the packaging key custodian. Use a dedicated signing-only
   RSA key for unattended packaging. Keep an offline backup and revocation certificate.
   Never use Horizon's upstream release key. This workflow expects an unencrypted ASCII-armored
   secret key in a protected environment.
2. In Settings → Environments, restrict **linux-publishing** to main, add the required
   reviewers, set secret **LINUX_SIGNING_KEY** to that export and environment variable
   **LINUX_SIGNING_FINGERPRINT** to the full fingerprint. Publish the fingerprint independently.
3. In Settings → Pages choose GitHub Actions. The default project URL works without DNS.
   For packages.playhorizon.dev, verify the domain with GitHub first, configure a CNAME
   to horizon-rust.github.io and enable HTTPS.
4. Set the repository Actions variable **PUBLISH_LINUX** to **true** and run Linux packages
   manually on main. Approve the environment deployment. Check horizon.asc, apt/InRelease,
   rpm/repodata/repomd.xml.asc and the package signatures before advertising the feed.
   Each deployment replaces the prior snapshot. To retry or roll back, dispatch the workflow
   with the desired stable version and pause scheduled updates for a sustained rollback.

Use a flat APT source with the published /apt/ URL, suite ./ and Signed-By pointing to
the fingerprint-verified key. DNF uses /rpm/ with gpgcheck=1 and repo_gpgcheck=1.
Never disable signature checking to use a build artifact.

## Provenance

Desktop files, icons and licence notices are from
[Horizon](https://github.com/horizon-rust/horizon/tree/launcher@0.2.142).
No Mojang game data is included.
