# Clash of Bots downloads

- **Windows and AppImage:** take the file from the [newest release](https://github.com/Clash-Tools/clash-of-bots-packages/releases/latest).
- **openSUSE, Fedora, Debian and Ubuntu:** add the repository below once. After that, Clash of Bots updates with
  the rest of your system.

There is nothing to look at on the GitHub Pages address: it only serves files to package managers.

## Install on Linux

openSUSE Tumbleweed:

```bash
sudo zypper addrepo --refresh https://clash-tools.github.io/clash-of-bots-packages/clash-of-bots.repo
sudo zypper install clash-of-bots
```

Fedora:

```bash
sudo dnf config-manager addrepo --from-repofile=https://clash-tools.github.io/clash-of-bots-packages/clash-of-bots.repo
sudo dnf install clash-of-bots
```

Debian 13 and Ubuntu 24.04, or newer:

```bash
sudo install -d /etc/apt/keyrings
sudo curl -fsSL https://clash-tools.github.io/clash-of-bots-packages/clash-of-bots.asc -o /etc/apt/keyrings/clash-of-bots.asc
sudo curl -fsSL https://clash-tools.github.io/clash-of-bots-packages/clash-of-bots.sources -o /etc/apt/sources.list.d/clash-of-bots.sources
sudo apt update
sudo apt install clash-of-bots
```

zypper and dnf ask you to trust the signing key the first time.

## How it works

The **Update** workflow publishes a release that was put here as a draft. It

1. compares the checksums of all files,
2. signs the packages and the lists,
3. installs them on clean openSUSE, Fedora, Ubuntu and Debian systems, and stops if one of them fails,
4. makes the release public, and puts the rpm lists on GitHub Pages,
5. installs again, from the public addresses.

The packages are in the releases because they are too big for GitHub Pages. Do not delete old releases: a
computer with an old list still downloads from them.

## Signing key

The packages are signed with a GPG key that is used for nothing else. The secret half is the secret
`SIGNING_KEY` of the environment `release`. The public half is `public/clash-of-bots.asc`. The workflow stops
if they do not belong together.

`scripts/new-key.sh` made the key. It keeps the secret half in `~/.local/share/clash-of-bots-signing`.

Keep a backup of the secret key. With a new key, every user has to add the repository again.
