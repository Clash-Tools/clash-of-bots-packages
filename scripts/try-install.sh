#!/bin/sh
# Installs Clash of Bots from the published repository, the way the README says, and checks the version.
# Usage: try-install.sh VERSION [BASE_URL]    as root in a clean openSUSE, Fedora, Debian or Ubuntu
set -eu
version=$1
base=${2:-https://clash-tools.github.io/clash-of-bots-packages}
# A beta comes from the beta repository. Its packages are called 0.7.0~beta.1, which sorts before 0.7.0.
case "$version" in
*-*) repo=clash-of-bots-beta ;;
*) repo=clash-of-bots ;;
esac
version=$(echo "$version" | sed 's/-/~/')
. /etc/os-release
case "$ID" in
opensuse*)
    zypper -n addrepo --refresh "$base/$repo.repo"
    zypper -n --gpg-auto-import-keys refresh "$repo"
    zypper -n install --no-recommends clash-of-bots
    rpm -q clash-of-bots | grep -F -- "-$version-" ;;
fedora)
    dnf -y -q config-manager addrepo --from-repofile="$base/$repo.repo"
    dnf -y -q --setopt=install_weak_deps=False install clash-of-bots
    rpm -q clash-of-bots | grep -F -- "-$version-" ;;
debian | ubuntu)
    export DEBIAN_FRONTEND=noninteractive
    apt-get -qq update && apt-get -qq install -y --no-install-recommends ca-certificates curl >/dev/null
    install -d /etc/apt/keyrings
    curl -fsSL "$base/clash-of-bots.asc" -o /etc/apt/keyrings/clash-of-bots.asc
    curl -fsSL "$base/$repo.sources" -o "/etc/apt/sources.list.d/$repo.sources"
    apt-get -qq update
    apt-get -qq install -y --no-install-recommends clash-of-bots >/dev/null
    dpkg-query -W -f '${Version}\n' clash-of-bots | grep -xF "$version" ;;
*) echo "no test for $ID" >&2; exit 1 ;;
esac
echo "installed $version on $PRETTY_NAME"
