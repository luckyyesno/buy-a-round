# DoraHacks BUIDL submission — copy draft (Gnome Tavern)

> Field names below follow the mirrored rule summary; re-check each field
> on the real form at submission time (the DoraHacks page itself returns
> 405 to scrapers, fields not yet verified first-hand).

- **Project name:** Buy a Round — Tavern Pot
  *(no "Gno" prefix, per the rules)*
- **Tagline:** A communal tavern pot on Gno.land — buy a round for
  everyone, claim a cup while it lasts.
- **Live deployment (Onyx testnet):**
  https://onyx.testnets.gno.land/r/g1fg9cnylkaghm36n687qaa96j98apwl49yw3ed5/buyround
- **Source code:** https://github.com/luckyyesno/buy-a-round
  *(repo prepared locally; goes public as soon as it is created/pushed)*
- **Demo video:** `demo/demo-video.mp4` in the repo (1:50, narrated;
  raw link after push:
  https://raw.githubusercontent.com/luckyyesno/buy-a-round/main/demo/demo-video.mp4)

## Description

Buy a Round is a single-realm dApp that turns the oldest tavern ritual —
"this one's on me" — into an on-chain public good.

**How it works.** Anyone sponsors a round by sending GNOT into the
tavern pot with a shout for the wall. While the pot holds at least one
cup (1 GNOT), any other address can claim exactly one cup per round.
When the pot runs dry, the next sponsor opens a new round; leftover dust
carries over. Every sponsor is recorded on a lifetime Hall of Fame, and
every round is archived on a history page — all rendered by the realm
itself on gnoweb.

**Why it's a real Gno component, not a counter.** Sponsorships and cups
are real native-token flows through the realm's own balance
(`BankerTypeRealmSend`), guarded by the security-guide pattern for
payable calls: direct user call (`IsUserCall`) + `unsafe.OriginSend()`
envelope verification. The state machine enforces the tavern's rules:
one cup per address per round, and a sponsor can't drink the first cup
of their own round.

**Tech.** One realm (~330 lines of Gno, v1.8 API), 11 unit tests for the
state machine and rules, and an end-to-end local-chain verification
(buy → claim → double-claim rejected → sponsor claim, with balance
deltas). Deployed on the Onyx testnet under the builder's own address
namespace.

## Checklist before submitting

- [x] deploy.sh run; live page shows seeded rounds (round #1 completed
  on testnet, round #2 open)
- [ ] GitHub repo public; README renders; no keys/mnemonics anywhere
  (local repo committed + secret-scanned; push pending repo creation)
- [x] Demo video recorded (DEMO.md) — in repo under demo/; link above
- [ ] Form fields re-checked on the real DoraHacks page
- [ ] Submit by 2026-12-17 (deadline: 2026-12-18 01:00 UTC)
