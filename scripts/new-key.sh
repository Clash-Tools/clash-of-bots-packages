#!/bin/bash
# Makes the GPG key that signs the packages. Run it once, on your own computer.
# The key is separate from your own GPG and SSH keys. The secret half goes to the GitHub secret SIGNING_KEY
# and stays in KEY_HOME, which is the only backup. Nothing prints it.
set -euo pipefail
cd "$(dirname "$0")/.."
export GNUPGHOME=${KEY_HOME:-$HOME/.local/share/clash-of-bots-signing}
if [ -e "$GNUPGHOME" ]; then
    echo "$GNUPGHOME exists already. A new key would lock out everybody who uses the repository." >&2
    exit 1
fi
mkdir -m 700 -p "$GNUPGHOME"
gpg --batch --quiet --passphrase '' --quick-generate-key \
    "Clash of Bots package signing <clash-tools@users.noreply.github.com>" rsa4096 sign 5y
gpg --armor --export > public/clash-of-bots.asc
gpg --armor --export-secret-keys | gh secret set SIGNING_KEY --env release --repo Clash-Tools/clash-of-bots-packages
gpgconf --kill gpg-agent
gpg --show-keys public/clash-of-bots.asc
echo "Done. Back up $GNUPGHOME, then commit public/clash-of-bots.asc."
