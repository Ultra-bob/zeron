#!/usr/bin/env bash
# Build and verify the custom "patched" Linux package. Optional label: scripts/package-patched.sh go -> zeron-<ver>-patched-go-linux-<arch>
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's/^version = "\([^"]*\)".*/\1/p' Cargo.toml | head -1)
arch=$(uname -m)
release="zeron-$version-linux-$arch"
label=${1:+-$1}
custom="zeron-$version-patched$label-linux-$arch"
export CARGO_PROFILE_RELEASE_LTO=false CARGO_BUILD_JOBS=8
export ZGX_VERSION="$version" ZGX_ENGINE="$PWD/target/release/zeron-engine"
ZERON_ENGINE_VERSION="$version" LUAU_CXXFLAGS=-DNDEBUG cargo build --release --locked -p zeron --bin zeron-engine
CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 scripts/package-linux.sh >target/contents.log
cd target/package
mv "$release.tar.gz" "$custom.tar.gz"
sha256sum "$custom.tar.gz" > "$custom.tar.gz.sha256"
sha256sum -c "$custom.tar.gz.sha256"
tmp=$(mktemp -d "$PWD/.check-XXXXXX")
trap 'rm -rf "$tmp"' EXIT
tar -xzf "$custom.tar.gz" -C "$tmp"
(
  export HOME="$tmp/home" XDG_DATA_HOME="$tmp/home/.local/share" XDG_CONFIG_HOME="$tmp/home/.config" XDG_CACHE_HOME="$tmp/home/.cache"
  unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
  mkdir -p "$HOME"
  "$tmp/$release/install.sh"
  bin="$HOME/.zeron/app/current"
  "$bin/zeron" --verify-package
  [[ "$("$bin/zeron" --version)" == "zeron $version" ]]
  [[ "$("$bin/zeron-engine" --version)" == "zeron-engine $version" ]]
  [[ "$("$bin/zeron-engine" --build-id)" == "$(git rev-parse --short=12 HEAD)."* ]]
  test -f "$bin/ui/app.luau"
  test ! -d "$bin/ui/tests"
  test -d "$bin/plugins-builtin"
)
test ! -e "$custom"
mv "$tmp/$release" "$custom"
"$custom/zeron" --version
"$custom/zeron-engine" --version
"$custom/zeron-engine" --build-id
du -h "$custom.tar.gz"
