#!/usr/bin/env bash
# Run only with the dedicated packaging key in an isolated GnuPG home.
set -euo pipefail
cd "$(dirname "$0")/out"
: "${GNUPGHOME:?Set a dedicated GnuPG home}" "${SIGNING_FINGERPRINT:?Set the full packaging fingerprint}"
gpg --batch --armor --export "$SIGNING_FINGERPRINT" > horizon.asc
test -s horizon.asc
key=(--batch --yes --local-user "$SIGNING_FINGERPRINT")
gpg "${key[@]}" --clearsign -o apt/InRelease apt/Release
gpg "${key[@]}" --armor --detach-sign -o apt/Release.gpg apt/Release
rpmsign --define "_gpg_name $SIGNING_FINGERPRINT" --define "__gpg /usr/bin/gpg" --addsign rpm/*.rpm
createrepo_c --quiet rpm
gpg "${key[@]}" --armor --detach-sign rpm/repodata/repomd.xml
sha256sum apt/*.deb rpm/*.rpm > packages.sha256
gpg "${key[@]}" --armor --detach-sign packages.sha256
gpg --verify apt/InRelease
gpg --verify rpm/repodata/repomd.xml.asc rpm/repodata/repomd.xml
db=$(mktemp -d "$GNUPGHOME/rpm.XXXXXX")
rpm --dbpath "$db" --import horizon.asc
rpm --dbpath "$db" --checksig rpm/*.rpm
