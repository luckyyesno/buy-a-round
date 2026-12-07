#!/usr/bin/env bash
# Buy a Round — one-click deploy to the Onyx testnet.
#
# Prerequisite (ONE manual step, needs a human for the hCaptcha):
#   Fund the deploy address at https://faucet.gno.land (network: Onyx)
#     g1fg9cnylkaghm36n687qaa96j98apwl49yw3ed5
#   One faucet drip should cover deploy + seed; if the deploy runs out of
#   gas, top up once more and re-run this script.
#
# Env overrides:
#   PASSWORD_FILE  file containing the keybase password
#                  (default: ../work/keybase-password.txt, outside the repo)
#   KEY_NAME       gnokey key name (default: gnome-tavern-dev)
set -euo pipefail

export PATH="$HOME/.gno/bin:$PATH"
export GNOROOT="${GNOROOT:-$HOME/.gno/gno-1.8.1}"

ADDR="g1fg9cnylkaghm36n687qaa96j98apwl49yw3ed5"
PKG="gno.land/r/${ADDR}/buyround"
RPC="https://rpc.onyx.testnets.gno.land:443"
WEB="https://onyx.testnets.gno.land/r/${ADDR}/buyround"
KEY_NAME="${KEY_NAME:-gnome-tavern-dev}"
PASSWORD_FILE="${PASSWORD_FILE:-../work/keybase-password.txt}"
PW="$(cat "$PASSWORD_FILE")"

cd "$(dirname "$0")"

echo "== 1/4 balance check =="
BAL_LINE="$(gnokey query bank/balances/"$ADDR" -remote "$RPC" 2>&1 | tail -1)"
echo "    $BAL_LINE"
BAL="$(echo "$BAL_LINE" | grep -o '[0-9]*ugnot' | grep -o '[0-9]*' || true)"
if [ -z "${BAL:-}" ] || [ "$BAL" -lt 2000000 ]; then
  echo "!! Balance too low. Fund $ADDR at https://faucet.gno.land (Onyx) first, then re-run."
  exit 1
fi

echo "== 2/4 unit tests =="
gno test .

echo "== 3/4 deploy (addpkg) =="
printf '%s\n' "$PW" | gnokey maketx addpkg \
  -pkgpath "$PKG" -pkgdir . \
  -gas-fee 40000ugnot -gas-wanted 30000000 \
  -chainid onyx-1 -remote "$RPC" \
  --insecure-password-stdin "$KEY_NAME"

echo "== 4/4 wait for activation, then seed round #1 =="
for i in $(seq 1 12); do
  sleep 10
  if curl -fsS "$WEB" >/dev/null 2>&1; then
    echo "    realm page is live (try $i)"
    break
  fi
  echo "    not active yet (try $i) — if it stays down, check https://gpas.latest.testnets.gno.land"
done

printf '%s\n' "$PW" | gnokey maketx call \
  -pkgpath "$PKG" -func BuyRound \
  -args "First round is on me — welcome to the tavern!" \
  -send 5000000ugnot \
  -gas-fee 10000ugnot -gas-wanted 6000000 \
  -chainid onyx-1 -remote "$RPC" \
  --insecure-password-stdin "$KEY_NAME"

echo
echo "DONE. Tavern is open: $WEB"
