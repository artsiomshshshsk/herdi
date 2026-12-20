#!/bin/sh
# Installs Herdi (Herdi.app + ~/.local/bin/herdi), and herdi-core if not installed yet:
#
#   curl -fsSL https://raw.githubusercontent.com/artsiomshshshsk/herdi/master/distribution/install.sh | sh
#
set -eu

repo=${HERDI_REPO:-artsiomshshshsk/herdi}
core_repo=${HERDI_CORE_REPO:-artsiomshshshsk/herdi-core}
releases=${HERDI_RELEASES_URL:-https://github.com/$repo/releases}
bin="$HOME/.local/bin"

say() { printf '%s\n' "$*"; }
fail() { say "herdi: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || fail "needs $1"; }
need curl
need tar

case "$(uname -s)" in
  Linux) os=linux ;;
  Darwin) os=macos ;;
  *) fail "no build for $(uname -s)" ;;
esac
case "$(uname -m)" in
  x86_64 | amd64) arch=x86_64 ;;
  arm64 | aarch64) arch=aarch64 ;;
  *) fail "no build for $(uname -m)" ;;
esac
if [ "$os" = macos ] && [ "$arch" = x86_64 ]; then
  if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ] ||
     [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || true)" = 1 ]; then
    arch=aarch64
  fi
fi
target="$os-$arch"

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if [ -n "${HERDI_VERSION:-}" ]; then
  manifest="$releases/download/v${HERDI_VERSION#v}/manifest.json"
else
  manifest="$releases/latest/download/manifest.json"
fi
curl -fsSL "$manifest" -o "$tmp/latest.json" || fail "cannot reach $manifest"
flat=$(tr -d '\n ' < "$tmp/latest.json")
entry=$(printf '%s' "$flat" | sed -n "s/.*\"$target\":{\([^}]*\)}.*/\1/p")
url=$(printf '%s' "$entry" | sed -n 's/.*"url":"\([^"]*\)".*/\1/p')
want=$(printf '%s' "$entry" | sed -n 's/.*"sha256":"\([^"]*\)".*/\1/p')
version=$(printf '%s' "$flat" | sed -n 's/.*"version":"\([^"]*\)".*/\1/p')
core_min=$(printf '%s' "$flat" | sed -n 's/.*"core_min":"\([^"]*\)".*/\1/p')
[ -n "$url" ] && [ -n "$want" ] || fail "no build for $target yet"

say "Installing Herdi ${version:-} for $target..."
curl -fsSL "$url" -o "$tmp/app.tar.gz" || fail "download failed: $url"
[ "$(sha256 "$tmp/app.tar.gz")" = "$want" ] || fail "download checksum mismatch; try again"
tar -xzf "$tmp/app.tar.gz" -C "$tmp"
mkdir -p "$bin"

if [ "$os" = linux ]; then
  data=${XDG_DATA_HOME:-$HOME/.local/share}
  home="$data/herdi"
  mkdir -p "$data"
  rm -rf "$home.new"
  mv "$tmp/herdi" "$home.new"
  rm -rf "$home"
  mv "$home.new" "$home"
  ln -sfn "$home/herdi" "$bin/herdi"
  mkdir -p "$data/applications" "$data/icons/hicolor/scalable/apps"
  cp "$home/herdi.svg" "$data/icons/hicolor/scalable/apps/herdi.svg"
  cat > "$data/applications/herdi.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Herdi
Comment=Zero-telemetry terminals and coding agents workspace
Exec=$bin/herdi
Icon=herdi
Terminal=false
Categories=Development;
StartupWMClass=herdi
EOF
else
  apps="$HOME/Applications"
  app="$apps/Herdi.app"
  mkdir -p "$apps"
  signed=false
  if signature=$(/usr/bin/codesign -dvv "$tmp/Herdi.app" 2>&1); then
    if printf '%s\n' "$signature" | grep -q '^Authority=Developer ID Application:'; then
      signed=true
    fi
  fi
  if [ "$signed" = true ]; then
    /usr/bin/codesign --verify --deep --strict "$tmp/Herdi.app" || fail "invalid app signature"
  else
    /usr/libexec/PlistBuddy -c "Add :LSEnvironment:PATH string $bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin" "$tmp/Herdi.app/Contents/Info.plist" 2>/dev/null || \
      /usr/libexec/PlistBuddy -c "Set :LSEnvironment:PATH $bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin" "$tmp/Herdi.app/Contents/Info.plist"
    /usr/bin/codesign --force --sign - "$tmp/Herdi.app" >/dev/null 2>&1
  fi
  rm -rf "$app"
  mv "$tmp/Herdi.app" "$app"
  ln -sfn "$app/Contents/MacOS/Herdi" "$bin/herdi"
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app" 2>/dev/null || true
fi

core_bin=""
if [ -x "$bin/herdi-core" ]; then
  core_bin="$bin/herdi-core"
elif command -v herdi-core >/dev/null 2>&1; then
  core_bin=$(command -v herdi-core)
fi
have_core=""
if [ -n "$core_bin" ]; then
  have_core=$("$core_bin" --version 2>/dev/null | awk '{print $2}' || true)
fi
if [ -z "$have_core" ] || { [ -n "$core_min" ] && [ "$have_core" != "$core_min" ]; }; then
  curl -fsSL "https://raw.githubusercontent.com/$core_repo/master/distribution/install.sh" | HERDI_INSTALL_DIR="$bin" HERDI_CORE_REPO="$core_repo" sh || say "herdi-core didn't install yet; Herdi will offer to install it on first launch."
fi

say "Herdi is installed. Open Herdi.app from ~/Applications (or Spotlight), or run: herdi"
case ":$PATH:" in
  *":$bin:"*) ;;
  *) say "Add $bin to your PATH to use herdi and hdi from a terminal." ;;
esac
