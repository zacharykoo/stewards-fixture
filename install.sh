#!/usr/bin/env bash
set -euo pipefail

tools_dir="${XDG_DATA_HOME:-$HOME/.local/share}/ona-bb"
bin_dir="$HOME/.local/bin"
node_version=24.22.3
bb_version=0.51.0
runtime="$tools_dir/node-$node_version-bb-$bb_version"
mkdir -p "$tools_dir" "$bin_dir"
exec 9>"$tools_dir/install.lock"
flock 9

if [[ ! -x "$runtime/bin/bb-app" ]]; then
  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) arch=x64; checksum=4f2b175a6d53a5c617a80dba2676238a0688cef28c6da4eba35c7d844e66fcfb ;;
    Linux-aarch64|Linux-arm64) arch=arm64; checksum=6e51a2ada00f0011cc266f65d98922b403d7ad88f809ca2aa615a5fe1ce6e86c ;;
    *) echo "This installer supports Linux x64 and arm64." >&2; exit 1 ;;
  esac
  stage=$(mktemp -d "$tools_dir/install.XXXXXXXX")
  trap 'rm -rf -- "$stage"' EXIT
  archive="node-v$node_version-linux-$arch.tar.xz"
  curl --fail --show-error --silent --location --retry 2 \
    "https://nodejs.org/dist/v$node_version/$archive" -o "$stage/$archive"
  (cd "$stage" && printf '%s  %s\n' "$checksum" "$archive" | sha256sum --check --status)
  mkdir "$stage/runtime"
  tar -xJf "$stage/$archive" --strip-components=1 -C "$stage/runtime"
  PATH="$stage/runtime/bin:$PATH" "$stage/runtime/bin/npm" install \
    --global --prefix "$stage/runtime" --registry=https://registry.npmjs.org \
    --no-audit --no-fund "bb-app@$bb_version"
  mv "$stage/runtime" "$runtime"
fi

ln -sfnT "$runtime" "$tools_dir/current"
launcher=$(mktemp "$tools_dir/launcher.XXXXXXXX")
cat > "$launcher" <<'SH'
#!/bin/sh
runtime="${XDG_DATA_HOME:-$HOME/.local/share}/ona-bb/current/bin"
export PATH="$runtime:$PATH"
exec "$runtime/${0##*/}" "$@"
SH
chmod 755 "$launcher"
mv -f "$launcher" "$tools_dir/launcher"
for name in bb bb-app; do
  if [[ ! -e "$bin_dir/$name" && ! -L "$bin_dir/$name" ]]; then
    ln -s "$tools_dir/launcher" "$bin_dir/$name"
  fi
done
