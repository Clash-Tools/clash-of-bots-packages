#!/bin/bash
# Installs a repository made by build-repo.sh on clean systems, before anybody else can get it.
# Usage: test-staged.sh OUT VERSION    needs docker
set -euo pipefail
out=$(cd "$1" && pwd) version=$2
root=$(cd "$(dirname "$0")/.." && pwd)
public_key=${PUBLIC_KEY:-$root/public/clash-of-bots.asc}
name=staged-$$
logs=$(mktemp -d)

cleanup() {
    docker rm -f "$name-server" >/dev/null 2>&1 || true
    docker network rm "$name" >/dev/null 2>&1 || true
}
trap cleanup EXIT

# The published settings, with the addresses of the test server
for f in clash-of-bots{,-beta}.{repo,sources}; do
    sed -e 's#https://clash-tools.github.io/clash-of-bots-packages#http://server:8000/pages#' \
        -e 's#https://github.com/Clash-Tools/clash-of-bots-packages/releases/#http://server:8000/gh/#' \
        "$root/public/$f" > "$out/pages/$f"
done
cp "$public_key" "$out/pages/clash-of-bots.asc"

[ ! -d "$out/apt-beta" ] || mv "$out/pages/rpm" "$out/pages/rpm-beta"

docker network create "$name" >/dev/null
docker run -d --name "$name-server" --network "$name" --network-alias server \
    -v "$out:/srv:ro" -v "$root/scripts:/scripts:ro" python:3.13-alpine python /scripts/serve-staged.py /srv >/dev/null
for try in $(seq 30); do
    docker exec "$name-server" wget -q -O /dev/null http://127.0.0.1:8000/pages/clash-of-bots.repo 2>/dev/null && break
    [ "$try" -lt 30 ] || { echo "the test server does not start" >&2; exit 1; }
    sleep 1
done

declare -A jobs
for image in registry.opensuse.org/opensuse/tumbleweed:latest fedora:latest ubuntu:24.04 debian:stable-slim; do
    log=$logs/${image//[^a-z0-9]/-}.log
    docker run --rm --network "$name" -v "$root/scripts:/scripts:ro" "$image" \
        sh /scripts/try-install.sh "$version" http://server:8000/pages > "$log" 2>&1 &
    jobs[$!]=$log
done
failed=0
for pid in "${!jobs[@]}"; do
    if wait "$pid"; then tail -n 1 "${jobs[$pid]}"; else
        failed=1
        echo "--- FAILED: ${jobs[$pid]##*/}"
        tail -n 30 "${jobs[$pid]}"
    fi
done
[ ! -d "$out/apt-beta" ] || mv "$out/pages/rpm-beta" "$out/pages/rpm"
rm -r "$logs"
exit "$failed"
