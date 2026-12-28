# Clash of Bots packages

The signed rpm and apt repositories of [Clash of Bots](https://github.com/Clash-Tools/Clash-of-Bots).
Add one of them once. After that, Clash of Bots updates with the rest of your system.

There is nothing to look at on the GitHub Pages address: it only serves files to package managers.
For Windows and the AppImage, use the [releases of the app](https://github.com/Clash-Tools/Clash-of-Bots/releases).

## Install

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

## Beta versions

Betas get new features first and can have more bugs. To get them, add the beta repository **as well as** the
one above. You then always have the newest version, beta or stable.

openSUSE Tumbleweed:

```bash
sudo zypper addrepo --refresh https://clash-tools.github.io/clash-of-bots-packages/clash-of-bots-beta.repo
sudo zypper update clash-of-bots
```

Fedora:

```bash
sudo dnf config-manager addrepo --from-repofile=https://clash-tools.github.io/clash-of-bots-packages/clash-of-bots-beta.repo
sudo dnf upgrade --refresh clash-of-bots
```

Debian and Ubuntu:

```bash
sudo curl -fsSL https://clash-tools.github.io/clash-of-bots-packages/clash-of-bots-beta.sources -o /etc/apt/sources.list.d/clash-of-bots-beta.sources
sudo apt update
sudo apt install clash-of-bots
```

To leave, remove the beta repository. The next stable version replaces the beta.

## How it works

`.github/workflows/update.yml` looks for a new stable or beta release of the app once an hour. When there is
one, it

1. downloads the rpm and the deb and compares their checksums,
2. signs the packages and the lists,
3. installs them on clean openSUSE, Fedora, Ubuntu and Debian systems, and stops if one of them fails,
4. publishes a release here with the packages and the apt lists, and puts the rpm lists on GitHub Pages,
5. installs again, from the public addresses.

To publish without waiting, start **Update** on the Actions page.

The packages are in the releases because they are too big for GitHub Pages. Do not delete old releases, or the
release `apt-beta`: a
computer with an old list still downloads from them.

## Signing key

The packages are signed with a GPG key that is used for nothing else. The secret half is the secret
`SIGNING_KEY` of the environment `release`. The public half is `public/clash-of-bots.asc`. The workflow stops
if they do not belong together.

`scripts/new-key.sh` made the key. It keeps the secret half in `~/.local/share/clash-of-bots-signing`.

Keep a backup of the secret key. With a new key, every user has to add the repository again.
