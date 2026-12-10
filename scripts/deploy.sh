#!/usr/bin/env bash
# Deploy Signpost to a Gno.land network under your address namespace.
#
#   ./scripts/deploy.sh <gnokey-key-name> [network]
#
# network: onyx (default, the current testnet) or local (gnodev on :26657).
# It copies both packages to build/, rewrites their import paths from the
# development namespace to gno.land/{p,r}/<your g1 address>/..., runs the
# tests, then publishes linkcard and the signpost realm. gnokey asks for
# your key's password for each transaction.
set -euo pipefail

KEY="${1:?usage: deploy.sh <gnokey-key-name> [onyx|local]}"
NET="${2:-onyx}"

case "$NET" in
  onyx)  REMOTE="https://rpc.onyx.testnets.gno.land:443"; CHAINID="onyx-1"; WEB="https://onyx.testnets.gno.land" ;;
  local) REMOTE="http://127.0.0.1:26657";               CHAINID="dev";    WEB="http://127.0.0.1:8888" ;;
  *) echo "unknown network: $NET (use onyx or local)"; exit 1 ;;
esac

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ADDR="$(gnokey list | awk -v k="$KEY" '$2==k {for(i=1;i<=NF;i++) if($i=="addr:") print $(i+1)}')"
if [ -z "$ADDR" ]; then
  echo "no gnokey key called '$KEY'. Create one with: gnokey add $KEY"; exit 1
fi

P_PATH="gno.land/p/$ADDR/linkcard"
R_PATH="gno.land/r/$ADDR/signpost"
echo "Deploying as $ADDR to $NET"
echo "  $P_PATH"
echo "  $R_PATH"

BUILD="$ROOT/build"
rm -rf "$BUILD" && mkdir -p "$BUILD"
cp -R "$ROOT/p/linkcard" "$BUILD/linkcard"
cp -R "$ROOT/r/signpost" "$BUILD/signpost"
# Rewrite the development paths to the real namespace.
find "$BUILD" -type f \( -name '*.gno' -o -name 'gnomod.toml' \) -print0 | xargs -0 sed -i.bak \
  -e "s#gno.land/p/signpost/linkcard#$P_PATH#g" \
  -e "s#gno.land/r/signpost/signpost#$R_PATH#g"
find "$BUILD" -name '*.bak' -delete

echo "Running tests..."
(cd "$BUILD" && gno test ./linkcard ./signpost)

BAL="$(gnokey query "bank/balances/$ADDR" -remote "$REMOTE" | sed -n 's/^data: //p')"
echo "Balance: ${BAL:-unknown}"

# exists reports whether a package is already on chain (packages cannot be
# overwritten, so a second run skips the ones already published).
exists() {
  local hex
  hex="$(printf %s "$1" | xxd -p | tr -d '\n')"
  curl -sS -m 30 "${REMOTE%:443}/abci_query?path=%22vm/qfile%22&data=0x$hex" |
    python3 -I -c 'import sys,json; r=json.load(sys.stdin)["result"]["response"]["ResponseBase"]; sys.exit(0 if not r.get("Error") else 1)'
}

# Deploying the realm costs about 65M gas; 1000 gas costs 1ugnot.
publish() {
  if exists "$1"; then
    echo "  already published, skipping"
    return
  fi
  gnokey maketx addpkg \
    -pkgpath "$1" -pkgdir "$2" \
    -gas-fee 200000ugnot -gas-wanted 150000000 -max-deposit 20000000ugnot \
    -broadcast -chainid "$CHAINID" -remote "$REMOTE" \
    "$KEY"
}

echo "Publishing linkcard..."
publish "$P_PATH" "$BUILD/linkcard"
echo "Publishing signpost..."
publish "$R_PATH" "$BUILD/signpost"

echo
echo "Live at: $WEB/r/$ADDR/signpost"
