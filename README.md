# 🍺 Buy a Round — The Tavern Pot

A communal tavern pot on **Gno.land**: anyone can buy a round for the whole
tavern, and anyone can claim a cup while the pot lasts.

Built for the **Gnome Tavern Hackathon** (DoraHacks × Gno.land).

## How it works

- **Buy a round** — call `BuyRound("your shout")` and attach GNOT
  (`-send 5000000ugnot` buys 5 cups). Your coin goes into the pot, your
  shout is posted on the tavern wall, and you enter the Hall of Fame.
- **Claim a cup** — call `ClaimCup()` and 1 GNOT lands in your wallet,
  straight from the pot. One cup per address per round.
- **Rounds** — when the pot can no longer serve a full cup, the round
  closes (leftover dust carries over) and the next sponsor opens a new one.
- **Anti-abuse, by design**
  - One cup per address per round — nobody drains the pot solo.
  - A round's sponsor cannot drink its *first* cup — no buying a round
    and immediately pocketing it back.
  - Money functions require a direct user call (`IsUserCall`) paired with
    an `unsafe.OriginSend()` envelope check (the Gno security-guide
    pattern), so no intermediate realm can fake a payment.
  - Payouts run through a `BankerTypeRealmSend` banker out of the realm's
    own balance, balance-checked before paying.

The gnoweb page is the tavern itself: current round, pot size, cups left,
sponsors and their shouts, recently served guests, and the lifetime
**Hall of Fame**.

## Deployment (Onyx testnet)

| | |
|---|---|
| Realm | `gno.land/r/g1fg9cnylkaghm36n687qaa96j98apwl49yw3ed5/buyround` |
| Live page | https://onyx.testnets.gno.land/r/g1fg9cnylkaghm36n687qaa96j98apwl49yw3ed5/buyround |
| Network | Onyx (`onyx-1`), RPC `https://rpc.onyx.testnets.gno.land:443` |
| Toolchain | gno v1.8.1 |

**Status: deployed and live on Onyx.** Deploy tx
`zb9rcFQVLra07OOin5ZJdEtv9iATjLNp4GhFLCSHvvM=` (height 1687721).
Verified live on testnet with a full public session: round #1 was
sponsored 5 GNOT + 3 GNOT by two patrons, served all 8 cups to 8
different addresses (double-claim rejected on-chain), closed, and
round #2 opened automatically. See `demo/` for the video and
screenshots of the live realm.

## Play with it

```bash
PKG=gno.land/r/g1fg9cnylkaghm36n687qaa96j98apwl49yw3ed5/buyround
RPC=https://rpc.onyx.testnets.gno.land:443

# Buy a round (5 GNOT = 5 cups) and leave a shout
gnokey maketx call -pkgpath $PKG -func BuyRound \
  -args "First round is on me!" -send 5000000ugnot \
  -gas-fee 10000ugnot -gas-wanted 6000000 \
  -chainid onyx-1 -remote $RPC yourkey

# Claim your cup (1 GNOT)
gnokey maketx call -pkgpath $PKG -func ClaimCup \
  -gas-fee 10000ugnot -gas-wanted 6000000 \
  -chainid onyx-1 -remote $RPC yourkey
```

Or just open the live page and use the **Actions tab**.

## Run it locally

```bash
export PATH="$HOME/.gno/bin:$PATH"
export GNOROOT="$HOME/.gno/gno-1.8.1"   # gno v1.8.x release tree

gno test .        # 11 unit tests: state machine, rules, rendering
gnodev .          # local chain + gnoweb on http://localhost:8888
```

## Deploy to Onyx

```bash
# 1. Fund g1fg9cnylkaghm36n687qaa96j98apwl49yw3ed5 at https://faucet.gno.land (Onyx)
# 2. Then:
./deploy.sh       # addpkg -> wait for activation -> seed round #1
```

## Demo

- `demo/demo-video.mp4` — 1:50 walkthrough with narration: a live
  testnet BuyRound, a ClaimCup with before/after balances, the
  rejected double-claim, the tavern page and the history page.
- `demo/shot1-front-live.png` — the live tavern: round #2 pouring,
  the 8 guests served in round #1, Hall of Fame.
- `demo/shot2-terminal-buyround.png` / `demo/shot3-terminal-claim.png`
  — the actual gnokey session output from the live run.
- `demo/shot4-history-live.png` — past rounds: round #1, 8 GNOT
  sponsored, 8 cups served, pot empty.

## Layout

- `buyround.gno` — the realm: round/pot state machine, banker payouts,
  hall of fame, gnoweb `Render` (front page + history page).
- `buyround_test.gno` — unit tests for the state machine and rules.
- `deploy.sh` — one-click testnet deployment + smoke seed.

## License

MIT
