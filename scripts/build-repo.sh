#!/bin/bash
# Signs the packages in IN and writes a signed rpm and apt repository.
# Usage: SIGNING_KEY="$(gpg --armor --export-secret-keys ...)" build-repo.sh IN OUT TAG
#
# OUT/release  files for the GitHub release: the packages, and for a stable version the apt lists (a flat
#              repository, read through .../releases/latest/download)
# OUT/apt-beta the apt lists of a beta. "latest" is always stable, so they go to the release "apt-beta",
#              which is overwritten by every beta, and name the packages TAG/FILE.
# OUT/pages    files for GitHub Pages: the rpm lists. They name the packages TAG/FILE, which exists below
#              .../releases/download, the second server in clash-of-bots.repo.
# The packages are too big for GitHub Pages, so only the lists go there.
set -euo pipefail
in=$1 out=$2 tag=$3
root=$(cd "$(dirname "$0")/.." && pwd)
public_key=${PUBLIC_KEY:-$root/public/clash-of-bots.asc}

GNUPGHOME=$(mktemp -d)
rpmdb=$(mktemp -d)
export GNUPGHOME
trap 'gpgconf --kill gpg-agent; rm -r "$GNUPGHOME" "$rpmdb"' EXIT
printf '%s\n' "$SIGNING_KEY" | gpg --batch --quiet --import
unset SIGNING_KEY

# Users trust the key in public/. Signing with any other key would lock them out.
fingerprint() { gpg --with-colons "$@" | awk -F: '/^fpr/ { print $10; exit }'; }
key=$(fingerprint --list-secret-keys)
published=$(fingerprint --show-keys "$public_key")
if [ "$key" != "$published" ]; then
    echo "the signing key $key is not the published key $published" >&2
    exit 1
fi

mkdir -p "$out/release" "$out/pages/rpm"
cp "$in"/*.rpm "$in"/*.deb "$out/release/"

# rpm: signed packages and signed lists
rpmsign --define "_gpg_name $key" --define "__gpg $(command -v gpg)" --addsign "$out"/release/*.rpm
rpm --dbpath "$rpmdb" --import "$public_key"
for f in "$out"/release/*.rpm; do
    result=$(rpm --dbpath "$rpmdb" --checksig "$f")
    echo "$result"
    [[ $result == *"signatures OK"* ]] || { echo "$f is not signed" >&2; exit 1; }
done
createrepo_c --quiet --location-prefix "$tag/" --outputdir "$out/pages/rpm" --excludes '*.deb' "$out/release"
gpg --batch --yes --armor --local-user "$key" --detach-sign "$out/pages/rpm/repodata/repomd.xml"
cp "$public_key" "$out/pages/rpm/repodata/repomd.xml.key"
gpg --verify "$out/pages/rpm/repodata/repomd.xml.asc" "$out/pages/rpm/repodata/repomd.xml"

# apt: the signature is on the list, which holds the checksum of every package
cd "$out/release"
suite=stable
if [[ $tag == *-* ]]; then
    suite=beta
    mkdir "../apt-beta"
    apt-ftparchive packages . | sed "s#^Filename: \./#Filename: $tag/#" > ../apt-beta/Packages
    cd ../apt-beta
else
    apt-ftparchive packages . > Packages
fi
gzip -9nk Packages
lists=$(mktemp -d)
cp Packages Packages.gz "$lists/"
apt-ftparchive -o APT::FTPArchive::Release::Origin="Clash Tools" \
    -o APT::FTPArchive::Release::Label="Clash of Bots" \
    -o APT::FTPArchive::Release::Suite=$suite \
    -o APT::FTPArchive::Release::Architectures=amd64 release "$lists" > Release
rm -r "$lists"
gpg --batch --yes --local-user "$key" --clearsign --output InRelease Release
gpg --batch --yes --armor --local-user "$key" --detach-sign --output Release.gpg Release
gpg --verify InRelease
