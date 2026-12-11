# Signpost

**Your link-in-bio page, hung on Gno.land.**

Claim a handle and you get a hanging tavern sign: a gnome of your own, your name painted on wood, your links as the arms of a signpost, a guestbook, cheers, and a tip jar that pays GNOT straight into your wallet. Everything is drawn on chain by the realm's `Render()` and served by gnoweb. There is no website, no server and nothing to host.

| | |
|---|---|
| **Live (Onyx testnet)** | https://onyx.testnets.gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost/v1 |
| **Themes gallery** | https://onyx.testnets.gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost/v1:themes |
| **Home realm demo** | https://onyx.testnets.gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/home |
| **Demo video** | https://youtu.be/sHB8Ojm7NFI (4½ min: claim a page, edit it, cheer, tip, guestbook) |
| **Tests** | 25 unit tests + 3 filetests, run by CI on gno v1.8.1 ([workflow](.github/workflows/test.yml)) |

## For judges

| Criterion | Where to look |
|---|---|
| **Technical quality** | Three packages: a stateless drawing kit (`p/linkcard`), the app (`r/signpost`), and a home realm (`r/home`) that reuses both. Follows the core team's contract-review checklist: `cur.IsCurrent()` before every caller check, `IsUserCall` paired with `OriginSend`, no exported pointers into state, user text through `p/nt/markdown/sanitize/v0`. Filetests cover a realm trying to spend a wallet's tip and hostile input trying to inject links, forms or headings. |
| **Ecosystem fit** | Reads gno.land's own identity instead of inventing one: `r/sys/users` usernames get a ✓, and a handle that matches or *looks like* someone else's username (`leonard0` for `leonardo`) is refused, using the registry's own look-alike rules. New pages start from your `r/demo/profile` name and bio. |
| **User appeal** | Claim a handle, sign a guestbook and edit your page with forms right on the page (`<gno-form>`), no Actions tab needed. Seven themes, each with its own lettering. |
| **Creativity** | The page *is* a signpost: procedural wood grain seeded by your handle, iron chains, carved bevels, links as signpost arms. And gnoweb's `/u/<you>` page links to `r/<you>/home`, which almost nobody has: deploy the small home template there and your gno.land profile shows your sign. |
| **Docs & demo** | This README, doc comments written for gnoweb's source view, the filetests as executable examples, and the video above. |

## Try it

Open the [live realm](https://onyx.testnets.gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost/v1) with the [Adena](https://adena.app) wallet on Onyx (test GNOT from the [faucet](https://faucet.gno.land)):

1. **Claim your handle** with the form on the home page.
2. Open your page (`…/signpost/v1:<handle>`). At the bottom, **Owner tools** has forms to set your name, bio and theme, and to add links.
3. Visit a friend's page: **Cheer**, **Tip 1 GNOT**, or sign their guestbook with the form.

Or from a terminal:

```sh
R=gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost/v1
NET="-chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 -gas-fee 1000000ugnot -gas-wanted 30000000 -broadcast"

gnokey maketx call -pkgpath $R -func Register -args ada -args "Ada Lovelace" $NET mykey
gnokey maketx call -pkgpath $R -func AddLink  -args "My notes" -args https://ada.example $NET mykey
gnokey maketx call -pkgpath $R -func Tip      -args ada -args "great talk" -send 1000000ugnot $NET mykey
```

### Hang your sign on your gno.land profile

gnoweb's user page (`/u/<you>`) links to `gno.land/r/<you>/home`. [`r/home`](r/home/home.gno) is a tiny realm that shows its deployer's Signpost sign there, with working cheer, tip and guestbook buttons. It keeps no state, so editing your Signpost page updates it. `scripts/deploy.sh` deploys it for you.

## How it is built

```
p/linkcard/        stateless drawing kit, reusable by any realm
  card.gno           hanging signs, signpost arms, plaques (inline SVG)
  gnome.gno          23,040 deterministic gnome avatars from any seed
  theme.gno          7 themes, each with colours and a display typeface
  text.gno           escaping (built on the shared sanitizer), link checks
r/signpost/        the app
  store.gno          state, limits, validation
  signpost.gno       pages, links, cheers, guestbook, tips, ownership, name service, Embed
  identity.gno       r/sys/users and r/demo/profile integration
  render.gno         gnoweb pages and gnoweb components (forms, columns, buttons)
  filetests/         end-to-end scenarios with golden output
r/home/            your home realm, showing your sign
scripts/deploy.sh  test, rewrite paths to your namespace, publish all three
```

Everything on the page is gnoweb markdown plus `data:image/svg+xml` images; there is no raw HTML. The wood grain is an SVG `feTurbulence` filter stretched along the board and seeded from the handle, so every sign's planks differ and nothing is stored for it.

### Pages

| Path | What it shows |
|---|---|
| `signpost/v1` | Home: claim form, how it works, stats, newest and most-cheered signs |
| `signpost/v1:<handle>` | That person's sign, links, guestbook, tally, owner tools |
| `signpost/v1:directory?p=2` | Every page, newest first, 20 per page |
| `signpost/v1:themes` | All seven themes, with a sample sign and arm each |
| `signpost/v1:<free-handle>` | "Nobody has claimed @x yet", with a link to claim it |

### Use it from your realm

```go
import "gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost/v1"

signpost.DisplayName(addr)         // "@ada", or "g1jg8m…sqf5" when there is no page
signpost.AvatarOf(addr, 48)        // their gnome as a markdown image (every address gets one)
signpost.EmbedFor(addr)            // their whole sign, buttons pointing back to Signpost
p, ok := signpost.ProfileOf("ada") // a copy: name, bio, links, stats, gno.land username
```

The drawing kit holds no state:

```go
import "gno.land/p/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/linkcard/v1"

linkcard.Card(linkcard.Profile{Name: "Ada", Handle: "ada", Theme: "tavern"})
linkcard.Arm("Docs", "https://docs.gno.land", "ocean", 0)
linkcard.Gnome("any seed", 64, "alt text")
ok, reason := linkcard.CheckURL(userInput)
```

## Security

- **Callers.** Every state-changing function gets its caller through `callerOf(cur)`, which checks `cur.IsCurrent()` before reading `cur.Previous()`. No function accepts an address as "who is calling".
- **Tips.** `Tip` forwards the coins attached to the call to the page owner in the same transaction, using an `OriginSend` banker. `OriginSend` is only trusted together with `IsUserCall()`. A filetest shows a realm calling `Tip` with a wallet's coins being refused. The realm never holds funds.
- **Rendering.** User text goes through `p/nt/markdown/sanitize/v0` (which also strips bidi and zero-width characters), plus escaping of `|` and `:`. Text inside SVG is XML-escaped. Form values are HTML-escaped. Links must be `https://`, `http://`, `mailto:` or a gno.land path, and characters that could close a markdown link are refused.
- **Identity.** A handle matching someone else's `r/sys/users` name, or a look-alike of it, is refused at registration and on transfer.
- **Bounds.** 12 links, the newest 50 guestbook messages and 10 tip records per page, length limits on every text field, a 3-block guestbook cooldown per signer, and ranking that scans at most 2,000 pages.
- **Moderation.** The deployer can hide a page from public lists. Hidden pages stay reachable and say so. Hiding cannot edit, delete or move funds.
- **Events** for every action: `Register`, `Update`, `Cheer`, `Sign`, `Tip`, `Transfer`, `Release`.

## Numbers

Measured on Onyx while deploying v1:

| Package | Gas to deploy |
|---|---|
| `linkcard/v1` | 42.6M |
| `signpost/v1` | 85.4M |
| `home` | 5.3M |

## Honest limits

- Packages on Gno can't be replaced, so each release lives at a new path (`signpost/v1`). Pages don't carry over from the first deployment.
- The fonts are system font stacks: an SVG inside an image cannot load web fonts, so lettering varies a little between operating systems.
- gnoweb draws a frame around every linked image, so the arms are separate boards rather than one continuous post.
- A filetest can't act as a real wallet sending coins, so the tip transfer itself is covered by a unit test (`TestTip`) rather than a filetest.

## Run it locally

```sh
# gno, gnokey and gnodev: https://docs.gno.land/builders/install
gno test ./p/linkcard ./r/signpost ./r/home       # unit tests and filetests
gnodev local -paths gno.land/r/signpost/signpost  # local chain + gnoweb on :8888
```

## Deploy

```sh
gnokey add signpost                          # once; test GNOT at https://faucet.gno.land
./scripts/deploy.sh signpost onyx v1         # tests, rewrites paths to your namespace, publishes
```

Already-published packages are skipped, so a failed run can simply be repeated.

## Roadmap

- Verified links: prove a GitHub or X account by posting your `g1…` address there.
- Badges from other realms, such as GnoBuilders quest badges.
- Mainnet.

## License

MIT
