# Signpost

**Your link-in-bio page, on Gno.land.**

One transaction gives you a page at `/r/<namespace>/signpost:<your-handle>`, drawn directly by gnoweb. It shows:
- a themed card with **a gnome of your own**
- your links as buttons
- cheers
- a guestbook
- a tip jar that pays GNOT **straight into your wallet**

There is no server, no frontend to host and no database. The realm's `Render()` is the website.

> **Live on the Onyx testnet:** https://onyx.testnets.gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost
> **Demo video:** _(link added after recording)_

---

## Why

Every builder in this ecosystem has a `g1…` address and nowhere to point people. Link-in-bio pages are one of the most shared things on the web, and gnoweb already turns realms into pages. Signpost puts the two together.

- **For people:** a page you own, a handle people can remember, and a tip jar.
- **For builders:** a name service. Import the realm and show `@ada` and her gnome instead of `g1jg8m…sqf5`.

## Try it in 60 seconds

Every step works from the realm's **Actions** tab in gnoweb with the [Adena](https://adena.app) wallet, or with `gnokey`:

| Step | Function | Example |
|---|---|---|
| Claim a handle | `Register(handle, name)` | `Register("ada", "Ada Lovelace")` |
| Say who you are | `SetProfile(name, bio, theme)` | `SetProfile("Ada", "First programmer", "midnight")` |
| Add links | `AddLink(label, url)` | `AddLink("Blog", "https://ada.example")` |
| Change your gnome | `SetAvatar(seed)` | `SetAvatar("lucky")`: any word gives a new gnome |
| Visit a friend | open `…/signpost:bob` | |
| Cheer them | `Cheer(handle)` | one cheer per address per page |
| Sign their guestbook | `Sign(handle, message)` | up to 140 characters |
| Tip them | `Tip(handle, note)` + attach GNOT | at least 0.001 GNOT, sent to the owner in the same transaction |

With `gnokey`:

```sh
gnokey maketx call -pkgpath gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost -func Register \
  -args ada -args "Ada Lovelace" \
  -gas-fee 1000000ugnot -gas-wanted 20000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 -broadcast mykey

gnokey maketx call -pkgpath gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost -func Tip \
  -args ada -args "great talk" -send 1000000ugnot \
  -gas-fee 1000000ugnot -gas-wanted 20000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 -broadcast mykey
```

## What's in the repo

```
p/linkcard/   stateless drawing kit, reusable by any realm
  card.gno      profile cards, link buttons, theme swatches (inline SVG)
  gnome.gno     23,040 deterministic gnome avatars from any seed
  theme.gno     7 themes: tavern, midnight, meadow, neon, paper, ocean, rose
  text.gno      markdown/XML escaping, link checks, GNOT formatting
r/signpost/   the app
  store.gno     state, limits, validation
  signpost.gno  public functions: pages, links, cheers, guestbook, tips, ownership
  render.gno    gnoweb pages: home, profile, directory, themes
scripts/deploy.sh  test + deploy both packages under your address
```

### Pages

| Path | What it shows |
|---|---|
| `signpost` | Home: claim a page, live stats, newest pages, most cheered |
| `signpost:<handle>` | That person's page |
| `signpost:directory?p=2` | Every page, newest first, 20 per page |
| `signpost:themes` | Gallery of all themes |
| `signpost:<free-handle>` | "Nobody has claimed @x yet": one click to claim it |

### Use it from your realm

```go
import "gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost"

signpost.DisplayName(addr)        // "@ada", or "g1jg8m…sqf5" when there is no page
signpost.AvatarOf(addr, 48)       // markdown image of their gnome (every address gets one)
signpost.HandleOf(addr)           // "ada" or ""
signpost.OwnerOf("ada")           // address
p, ok := signpost.ProfileOf("ada") // copy of name, bio, links, theme and stats
```

Or just the drawing kit, which holds no state:

```go
import "gno.land/p/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/linkcard"

linkcard.Gnome("any seed", 64, "alt text")                 // avatar image
linkcard.Card(linkcard.Profile{Name: "Ada", Handle: "ada"}) // profile card
linkcard.Button("Docs", "https://docs.gno.land", "ocean")   // link button
ok, reason := linkcard.CheckURL(userInput)                  // safe-link check
safe := linkcard.EscapeMarkdown(userInput)                  // safe text for Render
```

## Design and security notes

- **Caller identity always comes from `cur.Previous().Address()`.** No function takes an address as "who is calling", which closes threat class 2 (designation forgery) in [`gno-security.md`](https://github.com/gnolang/gno/blob/master/docs/resources/gno-security.md).
- **Tips are forwarded in the same call** with an `OriginSend` banker, which can only move the coins attached to that message. `Tip` only accepts direct wallet calls (`IsUserCall`), so another realm cannot replay someone's payment. The realm never holds funds, so there is nothing to drain.
- **No markdown or SVG injection.**
  - Every user string is escaped before `Render` prints it: markdown specials, HTML, and line breaks.
  - Card and button text is XML-escaped inside the SVG.
  - Links must be `https://`, `http://`, `mailto:` or a gno.land path, and characters that could close a markdown link are refused. Tests cover `javascript:`, `data:` and `)[x](…)` break-outs.
- **Bounded storage and rendering.**
  - Links: at most 12.
  - Guestbook: the newest 50 messages per page.
  - Tips: the newest 10 tip records.
  - Ranking: scans at most 2,000 pages.
  - Text fields have character limits.
  - Guestbook signing has a 3-block cooldown per signer per page.
- **Read-only getters return copies** (`ProfileOf`), never pointers into realm state.
- **Moderation is light.** The deployer can hide a page from public lists (`SetHidden`). Hidden pages stay reachable and say they were hidden. Hiding cannot edit or delete a page, and it can't touch funds.
- **Every action emits an event**: `Register`, `Update`, `Cheer`, `Sign`, `Tip`, `Transfer`, `Release`. Indexers and dashboards can count usage from them.

## Run it locally

```sh
# install gno, gnokey, gnodev: https://docs.gno.land/builders/install
gno test ./p/linkcard ./r/signpost -v     # unit tests
gnodev ./p/linkcard ./r/signpost          # local chain + gnoweb on http://localhost:8888
```

Open `http://localhost:8888/r/signpost/signpost`. gnodev funds your local keys, so you can register right away.

## Deploy

```sh
gnokey add signpost                     # once; get test GNOT at https://faucet.gno.land
./scripts/deploy.sh signpost onyx       # tests, rewrites paths to your g1 namespace, publishes both packages
```

## Roadmap

- **Verified links:** prove a GitHub or X account by posting your `g1…` address there.
- A tiny web editor with Adena for people who never open the Actions tab.
- Badges from other realms ("shipped on Gno", "Gnome Tavern builder").
- Mainnet deployment.

## License

MIT
