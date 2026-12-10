# DoraHacks submission: copy and paste

**Project name:** Signpost

**One-line description (vision):**
Your link-in-bio page on Gno.land: claim a handle in one transaction and get a page drawn entirely by gnoweb. It has your own gnome, your links, cheers, a guestbook, and GNOT tips that go straight to your wallet.

**Links:**
- GitHub: `https://github.com/<you>/signpost`
- Live deployment: https://onyx.testnets.gno.land/r/g1fvkz2u3a3w7cfj24sn5rcz5nqd8gjdlfdu2z33/signpost/v1
- Demo video: `https://youtu.be/<id>`

**Tags:** Social, Crypto / Web3, Gno.land

**Description (long):**

Signpost is a link-in-bio service that lives entirely on Gno.land. There is no frontend server: the realm's `Render()` draws every page as markdown with inline SVG, so gnoweb is the website.

- **One transaction to start:** `Register("ada", "Ada Lovelace")` and the page is live at `/r/…/signpost:ada`.
- **A gnome of your own:** each page gets a unique gnome avatar, one of 23,040, generated deterministically from a seed. Reroll it with any word.
- **Seven themes:** Tavern, Midnight, Meadow, Neon, Paper, Ocean and Rose.
- **Social on chain:**
  - Cheers: one per address per page.
  - A guestbook: rate-limited, and the owner can moderate it.
  - Tips: GNOT goes straight to the owner in the same transaction, and the realm never holds funds.
- **A name service for other realms:** `DisplayName(addr)` returns "@ada" instead of a g1 address, `AvatarOf(addr)` returns a gnome for any address, and `ProfileOf(handle)` returns the rest.
- **A reusable drawing kit:** `p/…/linkcard` holds no state and provides cards, buttons, gnomes, themes, safe-link checks and markdown escaping for any realm's `Render`.

Security was designed in from the start:
- Caller identity always comes from `cur.Previous()`, never from a parameter.
- Tips use an `OriginSend` banker and accept only direct wallet calls.
- All user text is escaped for markdown and SVG.
- Links are checked against `javascript:`, `data:` and markdown break-outs.
- Storage and rendering are bounded.
- Every action emits an event, so usage can be counted.

The repository includes a full test suite covering registration rules, link editing, cheers, guestbook limits and cooldowns, tip forwarding, ownership transfer, moderation, rendering and injection attempts. It also includes a deploy script that tests the code and publishes both packages under the deployer's namespace.

---

# Demo video script (2.5 minutes)

Record the screen with OBS, Loom or QuickTime at 1080p. Speak slowly. Show the browser, not code, for the first 90 seconds.

**0:00–0:15 · Hook**
> "Everyone on Gno.land has a g1 address and nowhere to send people. This is Signpost: your link-in-bio page, living entirely on chain."

Show: the Signpost home page (hero banner, stats, newest pages).

**0:15–0:45 · Claim a page**
> "I claim a handle with one transaction."

Click **Claim your page**, enter a handle and name, and sign with Adena. Open `signpost:<handle>`.
> "That's my page, drawn by gnoweb itself. No server. And that's my gnome: every page gets its own."

**0:45–1:10 · Make it mine**
> "I add my links and pick a theme."

Run `AddLink` twice (GitHub, X), then `SetTheme midnight`. Refresh.
> "Seven themes. And if I don't like my gnome, any word rerolls it."

Run `SetAvatar` with a word, then refresh.

**1:10–1:45 · The social part**

Switch to a second wallet. Open the page.
> "A visitor can cheer, sign the guestbook, or tip me."

Click Cheer, then Sign ("great page!"), then Tip 1 GNOT. Refresh: the counters went up, the guestbook shows the message, and the tip shows in Recent tips.
> "The tip went straight to my wallet in the same transaction. Signpost never holds funds."

Show the balance going up, using Adena or `gnokey query bank/balances`.

**1:45–2:10 · For builders**

Show the "For builders" section and `signpost:themes`.
> "Signpost is also a name service: any realm can import it to show @handles and gnomes instead of addresses. And the drawing kit is a separate package any realm can use."

**2:10–2:30 · Close**

Show the README security section and the passing tests (`gno test -v`).
> "Escaped text, safe links, bounded storage, full tests. Claim your page at the link below."
