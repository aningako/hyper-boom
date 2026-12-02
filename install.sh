#!/usr/bin/env bash
# hyper-boom installer for linux / mac - made by aning
#   curl -fsSL https://github.com/aningako/hyper-boom/releases/latest/download/install.sh | bash

set -e

# everything lives in main() so bash reads the whole file before running it (safe with curl | bash)
main() {
repo='https://github.com/aningako/hyper-boom/releases/latest/download'
ver='3.4.1'
rel="https://github.com/vercel/hyper/releases/download/v$ver"

say()  { printf '\033[32m[hyper-boom]\033[0m %s\n' "$*"; }
warn() { printf '\033[33m[hyper-boom]\033[0m %s\n' "$*"; }

have_hyper() {
  [ -x /opt/Hyper/hyper ] || [ -d /Applications/Hyper.app ] || [ -d "$HOME/Applications/Hyper.app" ] ||
    ls "$HOME"/Applications/Hyper*.AppImage >/dev/null 2>&1 || command -v hyper >/dev/null 2>&1
}

sudo_() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo "$@"; fi; }

# need hyper first
if have_hyper; then
  :
elif [ "$(uname)" = Darwin ]; then
  if command -v brew >/dev/null; then
    say 'installing Hyper with brew...'
    brew install --cask hyper </dev/null
  else
    warn 'no brew here, grab Hyper from https://hyper.is then run this again'; exit 1
  fi
else
  arch=$(uname -m)
  tmp=$(mktemp -d)
  if command -v apt-get >/dev/null; then
    deb=$([ "$arch" = aarch64 ] && echo "hyper_${ver}_arm64.deb" || echo "hyper_${ver}_amd64.deb")
    say "installing Hyper ($deb)..."
    curl -fsSL -o "$tmp/$deb" "$rel/$deb"
    sudo_ apt-get install -y "$tmp/$deb" </dev/null
  elif command -v dnf >/dev/null || command -v zypper >/dev/null; then
    rpm=$([ "$arch" = aarch64 ] && echo "hyper-${ver}.aarch64.rpm" || echo "hyper-${ver}.x86_64.rpm")
    say "installing Hyper ($rpm)..."
    curl -fsSL -o "$tmp/$rpm" "$rel/$rpm"
    if command -v dnf >/dev/null; then sudo_ dnf install -y "$tmp/$rpm" </dev/null; else sudo_ zypper --non-interactive install --allow-unsigned-rpm "$tmp/$rpm" </dev/null; fi
  else
    img=$([ "$arch" = aarch64 ] && echo "Hyper-${ver}-arm64.AppImage" || echo "Hyper-${ver}.AppImage")
    say "no apt/dnf, getting the AppImage into ~/Applications..."
    mkdir -p "$HOME/Applications"
    curl -fsSL -o "$HOME/Applications/$img" "$rel/$img"
    chmod +x "$HOME/Applications/$img"
  fi
  rm -rf "$tmp"
fi

# hyper keeps its stuff in $XDG_CONFIG_HOME/hyper if that's set, otherwise straight in ~
cfgdir=${XDG_CONFIG_HOME:+$XDG_CONFIG_HOME/hyper}
cfgdir=${cfgdir:-$HOME}
dir="$cfgdir/.hyper_plugins/local/hyper-boom"
mkdir -p "$dir"

# plugin files (use the local copy if you ran it from a clone)
here=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)
for f in index.js package.json; do
  if [ -n "$here" ] && [ -f "$here/$f" ] && [ -f "$here/install.sh" ]; then
    cp "$here/$f" "$dir/$f"
  else
    curl -fsSL -o "$dir/$f" "$repo/$f"
  fi
done
say "plugin -> $dir"

# turn it on in .hyper.js
cfg="$cfgdir/.hyper.js"
if [ ! -f "$cfg" ]; then
  cat > "$cfg" <<'EOF'
module.exports = {
  config: {
    fontSize: 14,
    fontFamily: 'Menlo, "DejaVu Sans Mono", "Ubuntu Mono", monospace',
    cursorColor: '#00FF5F',
    cursorShape: 'BLOCK',
    cursorBlink: true,
    backgroundColor: '#000000',
    foregroundColor: '#D3D7CF',
    padding: '10px 14px',
  },
  plugins: [],
  localPlugins: ['hyper-boom'],
  keymaps: {},
};
EOF
  say 'made a new .hyper.js with hyper-boom on'
elif grep -q "['\"]hyper-boom['\"]" "$cfg"; then
  say 'already on in .hyper.js'
elif grep -q 'localPlugins[[:space:]]*:[[:space:]]*\[' "$cfg"; then
  cp "$cfg" "$cfg.bak"
  perl -0pi -e "s/(localPlugins\s*:\s*\[\s*)/\$1'hyper-boom', /; s/'hyper-boom', \]/'hyper-boom']/" "$cfg"
  say 'added to .hyper.js (old one saved as .hyper.js.bak)'
else
  warn "couldn't find localPlugins in $cfg, add this yourself:  localPlugins: ['hyper-boom'],"
fi
if grep -q "['\"]hyperpower['\"]" "$cfg"; then
  warn 'heads up: hyperpower is on too, remove it or you get double sparks'
fi

say 'done. open Hyper and start typing (no sparks? close it fully and open it once more)'
say 'type  wow    -> rainbow / green'
say 'type  shake  -> screen shake on / off'
say 'type  boom   -> sparks off / on'
}

main "$@"
