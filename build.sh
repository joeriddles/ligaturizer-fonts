#!/usr/bin/env bash
set -eu -o pipefail

# Usage: ./build.sh [ubuntu|bricolage]. Builds both by default.
FONT="${1:-}"
case "$FONT" in
  ''|ubuntu|bricolage) ;;
  *) echo "Unknown font: $FONT" >&2; exit 1 ;;
esac

# git module init
if [ "$( ls -A 'fonts/fira' | wc -l | xargs )" -eq 0 ]; then
  git submodule update --init
fi

# Download and unzip UbuntuSans Nerd Font
if [ "$FONT" != bricolage ] && [ -z "$(ls -A 'fonts/UbuntuSansMonoNerdFont' )" ]; then

  if [ ! -f UbuntuSans.zip ]; then
    UbuntuSansNerdFontUrl=$(curl -fsSL 'https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest' | jq -c '.assets[] | select(.name | contains("UbuntuSans.zip")) | .browser_download_url' | xargs)
    curl -fsSL "$UbuntuSansNerdFontUrl" -o UbuntuSans.zip
  fi

  unzip -d './fonts/UbuntuSansMonoNerdFont' -o UbuntuSans.zip
fi

# Download the static Bricolage Grotesque fonts
BRICOLAGE_COMMIT=84745e5b96261ae5f8c6c856e262fe78d1d6efdd
BRICOLAGE_URL="https://raw.githubusercontent.com/ateliertriay/bricolage/$BRICOLAGE_COMMIT"
if [ "$FONT" != ubuntu ]; then
  mkdir -p fonts/BricolageGrotesque
  for file in OFL.txt fonts/ttf/BricolageGrotesque-{ExtraLight,Light,Regular,Medium,SemiBold,Bold,ExtraBold}.ttf; do
    dest="fonts/BricolageGrotesque/$(basename "$file")"
    if [ ! -f "$dest" ]; then
      curl -fsSL "$BRICOLAGE_URL/$file" -o "$dest.part"
      mv "$dest.part" "$dest"
    fi
  done
fi

# Make sure fontforge is installed, assumes macOS
if ! command -v fontforge >/dev/null; then
  brew install fontforge
fi

# Build 'da font
make FONT="$FONT"

# Create .zip for release
if [ "$FONT" != bricolage ]; then
  zip fonts/UbuntuSansMonoNerdFont.zip fonts/UbuntuSansMonoNerdFont/**
fi
if [ "$FONT" != ubuntu ]; then
  rm -f fonts/LigaBricolageGrotesque.zip
  zip -j fonts/LigaBricolageGrotesque.zip fonts/output/LigaBricolageGrotesque-*.ttf fonts/BricolageGrotesque/OFL.txt
fi
