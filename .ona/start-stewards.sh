#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel)
case "$(git -C "$root" remote get-url origin)" in
  https://github.com/zacharykoo/stewards-fixture|https://github.com/zacharykoo/stewards-fixture.git|git@github.com:zacharykoo/stewards-fixture.git|ssh://git@github.com/zacharykoo/stewards-fixture.git) ;;
  *) echo "Stewards startup is configured only for zacharykoo/stewards-fixture." >&2; exit 1 ;;
esac

tools_dir="${XDG_DATA_HOME:-$HOME/.local/share}/ona-bb"
export BB_DATA_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/stewards-fixture"
export BB_SERVER_URL=http://127.0.0.1:48986
export BB_APP_URL=http://localhost:48986
export BB_HOST_DAEMON_PORT=48987
export BB_TELEMETRY=false
umask 077
mkdir -p "$BB_DATA_DIR"
exec 8>"$BB_DATA_DIR/ona-service.lock"
if ! flock -n 8; then
  echo "The fixture startup service is already running." >&2
  exit 1
fi
ready="$BB_DATA_DIR/ona-ready"
rm -f -- "$ready"
bash "$root/install.sh"
export PATH="$tools_dir/current/bin:$tools_dir/providers/bin:$PATH"
if ! command -v codex >/dev/null; then
  npm install --global --prefix "$tools_dir/providers" --registry=https://registry.npmjs.org \
    --no-audit --no-fund @openai/codex@0.172.0
fi

bb-app --data-dir "$BB_DATA_DIR" --server-bind-host 127.0.0.1 --server-port 48986 \
  --host-daemon-port "$BB_HOST_DAEMON_PORT" --no-in-app-updates 8>&- &
server=$!
cleanup() {
  rm -f -- "$ready"
  kill "$server" 2>/dev/null || true
  wait "$server" 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 0' INT TERM

machine_id=
for ((attempt=0; attempt<90; attempt++)); do
  kill -0 "$server"
  if machine_id=$(bb machine list --json 2>/dev/null | jq -er \
    'select(type == "array") | first(.[] | select(.type == "persistent" and .status == "connected") | .id)'); then
    break
  fi
  sleep 1
done
if [[ -z "$machine_id" ]]; then
  echo "The bb host daemon did not connect within 90 attempts." >&2
  exit 1
fi

source_ref=git:https://github.com/bitcomplete/bb-plugins.git@6336fb7382522c669c6b310fb50291dda760f6c7
for plugin in github-watcher stewards; do
  plugins=$(bb plugin list --json)
  if ! jq -e --arg id "$plugin" --arg source "$source_ref" \
    'any(.plugins[]; .id == $id and .source == $source)' <<< "$plugins" >/dev/null; then
    bb plugin install "$source_ref" --plugin "$plugin" --yes
    plugins=$(bb plugin list --json)
  fi
  if ! jq -e --arg id "$plugin" 'any(.plugins[]; .id == $id and .enabled)' <<< "$plugins" >/dev/null; then
    bb plugin enable "$plugin"
  fi
done

project_id=$(bb project list --json | jq -r --arg root "$root" --arg machine "$machine_id" \
  'first(.[] | select(any(.sources[]; .path == $root and .hostId == $machine)) | .id) // empty')
if [[ -z "$project_id" ]]; then
  project_id=$(bb project create --name "Stewards fixture" --root "$root" --machine "$machine_id" --json | jq -er '.id')
fi
touch "$ready"
printf 'Open %s/projects/%s in the Ona Browser.\n' "$BB_APP_URL" "$project_id"

if [[ ! -f "$BB_DATA_DIR/ona-enabled-$project_id" ]]; then
  echo "The project steward starts once Codex and the fixture owner's GitHub account are signed in."
  until codex login status >/dev/null 2>&1 &&
    login=$(gh api user --jq .login 2>/dev/null) &&
    jq -e --arg login "$login" 'any(.holders[$login][]?; . == "projectSteward")' \
      "$root/.bb/stewards/roles.json" >/dev/null; do
    kill -0 "$server"
    sleep 15
  done
  bb stewards enable --project "$project_id"
  touch "$BB_DATA_DIR/ona-enabled-$project_id"
fi
wait "$server"
