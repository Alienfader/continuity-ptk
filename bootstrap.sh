#!/usr/bin/env sh
# Continuity PTK bootstrap — the only file you ever copy by hand.
# Usage: curl -fsSL <release-url>/bootstrap.sh | sh
# Env: PTK_REPO (owner/repo), PTK_VERSION (tag, default latest),
#      PTK_TARBALL (local path or URL override, used for pre-release testing)
set -eu

REPO="${PTK_REPO:-alienfader/continuity-ptk}"
VERSION="${PTK_VERSION:-latest}"
NODE_MIN=18

node_ok() {
  command -v node >/dev/null 2>&1 || return 1
  [ "$(node -p 'process.versions.node.split(".")[0]')" -ge "$NODE_MIN" ]
}

if ! node_ok; then
  echo "ptk-bootstrap: Node >= ${NODE_MIN} not found — installing LTS via nvm (user-level, no sudo)"
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash >/dev/null
  fi
  . "$NVM_DIR/nvm.sh"
  nvm install --lts >/dev/null
  nvm use --lts >/dev/null
  node_ok || { echo "ptk-bootstrap: Node install failed"; exit 1; }
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/continuity-ptk.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

if [ -n "${PTK_TARBALL:-}" ]; then
  SRC="$PTK_TARBALL"
elif [ "$VERSION" = "latest" ]; then
  SRC="https://github.com/$REPO/releases/latest/download/continuity-ptk.tar.gz"
else
  SRC="https://github.com/$REPO/releases/download/$VERSION/continuity-ptk.tar.gz"
fi

echo "ptk-bootstrap: fetching kit from $SRC"
case "$SRC" in
  http*) curl -fsSL "$SRC" | tar -xz -C "$WORK" ;;
  *)     tar -xzf "$SRC" -C "$WORK" ;;
esac

cd "$WORK/continuity-ptk"
set +e
node run-tests.js --heal "$@"
CODE=$?
set -e
exit "$CODE"
