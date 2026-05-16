#!/usr/bin/env bash
set -eu -o pipefail

# Download FiraCode v4 (last version with OTF files)
if [ ! -d 'fonts/fira/distr/otf' ]; then
  mkdir -p fonts/fira
  curl -fsSL 'https://github.com/tonsky/FiraCode/archive/refs/tags/4.tar.gz' \
    | tar -xz --strip-components=1 -C fonts/fira FiraCode-4/distr/otf
fi

# Download and unzip UbuntuSans Nerd Font (NF only — bigger icons, no Mono/Propo)
if [ ! -d 'fonts/UbuntuSansMonoNerdFont' ] || [ -z "$(ls -A 'fonts/UbuntuSansMonoNerdFont')" ]; then
  if [ ! -f UbuntuSans.zip ]; then
    UbuntuSansNerdFontUrl=$(curl -fsSL 'https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest' | jq -c '.assets[] | select(.name | contains("UbuntuSans.zip")) | .browser_download_url' | xargs)
    curl -fsSL "$UbuntuSansNerdFontUrl" -o UbuntuSans.zip
  fi

  unzip -d './fonts/UbuntuSansMonoNerdFont' -o UbuntuSans.zip 'UbuntuSansMonoNerdFont-*'
fi

# Make sure fontforge is installed, assumes macOS
if ! command -v fontforge >/dev/null; then
  brew install fontforge
fi

# Build 'da font
mkdir -p fonts/output
make

# Create .zip for release
zip fonts/LigaUbuntuSansMonoNerdFont.zip fonts/output/*
