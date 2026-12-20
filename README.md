# garage-buddy-site

The public web pages for **Garage Buddy** — deliberately a separate repo from
the iOS app.

**Why separate:** the app repo's `main` triggers an Xcode Cloud build on every
push. Keeping the website here means editing a paragraph of copy doesn't burn a
five-minute iOS build (and an app fix doesn't redeploy the website).

## Pages

| Path | File | Used for |
|---|---|---|
| `/` | `site/index.html` | Landing page |
| `/features` | `site/features.html` | Full feature documentation, hand-written from the app code |
| `/release-notes` | `site/release-notes.html` | Version history — **generated**, don't hand-edit |
| `/privacy` | `site/privacy.html` | **App Store "Privacy Policy URL"** (required) |
| `/support` | `site/support.html` | **App Store "Support URL"** (required) |
| `/terms` | `site/terms.html` | Terms of service |

Both required URLs are checked by App Review, so they must stay reachable.

## Release notes are generated — don't hand-edit

`site/release-notes.html` is built from `CHANGELOG.md` in the **app** repo
(`~/Projects/garage-buddy`), which is the source of truth. **Re-run after every
release**, as part of the same commit that bumps the version:

```sh
python3 scripts/gen_release_notes.py            # reads ../garage-buddy/CHANGELOG.md
python3 scripts/gen_release_notes.py --changelog /elsewhere/CHANGELOG.md
```

Versions below `1.0.0` were TestFlight-only, so they're folded behind a
disclosure rather than leading the page — see `COLLAPSE_BELOW` in the script.

The script implements only the markdown subset the changelog actually uses
(`## [version] - date`, `### Category`, bullets with continuation lines, nested
bullets, `**bold**`, `` `code` ``, links). That's deliberate: there's no
markdown library on the machine, and one page doesn't justify a dependency. If
the changelog starts using new syntax, extend `inline()` — anything unhandled
is HTML-escaped and passes through as literal text rather than breaking.

`scripts/gen_release_notes.py` is duplicated in
[`workout-buddy-site`](https://github.com/shuffman/workout-buddy-site) with a
different config block, for the same reason `style.css` is: two self-contained
repos beat a shared package for something this small.

## The features page is hand-written — check it on feature releases

`site/features.html` documents every feature, written by reading the app's
screens and models (last checked against **1.10.1**, and garage-buddy-web as of its 1.9.1 parity work). Unlike the release notes
it isn't generated, so it drifts: when a release adds, removes or renames
something user-visible, update the matching section. UI labels in bold are
quoted from the app, so a renamed button is worth a grep here.

Features that need the user's own AI key are marked with `<span class="tag">AI
key</span>` — a text label, not a colour.

## The odometer hero

`site/odometer.js` draws the landing page's opening element: an odometer whose
drums roll and settle right-to-left, the ones place spinning longest. The app's
first move is photographing an odometer and reading the number off it, so the
page opens with that rather than with a paragraph.

The reading (`087421`) is **illustrative, not real data**. Reduced-motion users
get the settled reading immediately with no roll.

## Screenshots are captured from sample data — never by hand

`site/shots/*.webp` come from `scripts/capture_screenshots.sh`, which builds the
iOS app, launches it in a dedicated simulator ("GB Site Shots") with
`-seedSampleData`, and captures the web app's `?demo=1` fleet with headless
Chrome. Re-run it after a release that changes what those screens look like:

```sh
scripts/capture_screenshots.sh
APP_REPO=/path/to/garage-buddy scripts/capture_screenshots.sh   # a branch/worktree
```

**Sample data only.** The Mac App Store listing once shipped a real garage
because a capture picked up live data. Before committing, look at every image:
the phone shots must show the ten sample cars (Daily Civic … Old Accord), the
web shots the demo fleet (The wagon, 2019 Toyota Tacoma, Commuter).

The app-side launch arguments the script needs — a deterministic
`-seedSampleData`, `-openCar <name>` and `-quickActionLog` — were added on the
app repo's `screenshot-open-car` branch (2026-09-16). Until that is merged,
point `APP_REPO` at a checkout of it.

Known quirks, both from how the demo runs rather than the pages:
- The Reports shot shows a **Syncing** chip: `-seedReports` queues uploads a
  seeded run never sends. It's used on the features page only, not the landing
  page.
- Web demo car `car-0` ("The wagon") has a deliberate odometer typo, so the
  script looks up the Tacoma by name instead.

Phone shots are published at 600px wide, web shots at 1280px, as WebP (~20–40
KB each). Markup is a `ul.shots` with `shots--phone` or `shots--wide`; alt text
is not optional.

## Privacy policy is generated — don't hand-edit

`site/privacy.html` is generated from `PRIVACY.md` in the **app** repo
(`~/Projects/garage-buddy`), which is the source of truth and covers the app
*and* `web.garage-buddy.app`. Change `PRIVACY.md`, then:

```sh
python3 scripts/gen_privacy.py            # reads ../garage-buddy/PRIVACY.md
```

and commit both. The script shares `inline()` and the nav with
`gen_release_notes.py`. Until 2026-09-16 there was no script — the page had
been converted once by hand and was two months behind the policy.

## Serving

`site/` is served by **Cloudflare Pages**, project `garage-buddy-site`
(also at `garage-buddy-site.pages.dev`). Moved there from GitHub Pages and
Railway on 2026-12-20 (hosting migration step 2).

**Every push to `main` deploys** through `.github/workflows/deploy.yml`, which
runs `wrangler pages deploy site`. It uses two repo secrets:
`CLOUDFLARE_API_TOKEN`, an account token limited to *Pages: Write* (named
"garage-buddy-site GitHub deploy" under Account API tokens), and
`CLOUDFLARE_ACCOUNT_ID`. To deploy from a laptop instead, run `./deploy.sh`.

Pages behaviour worth knowing:

- Clean URLs need no configuration: `/privacy` serves `privacy.html`, and
  `/privacy.html` redirects (308) to `/privacy`.
- `site/404.html` is the not-found page. Without it, Pages would answer every
  unknown path with the home page and a 200.
- `site/_headers` sets `X-Content-Type-Options`, `X-Frame-Options` and
  `Referrer-Policy` on every response. These came from the old Railway
  `Caddyfile`; GitHub Pages could not set them.

Rollback: in the Cloudflare dashboard, Pages → garage-buddy-site → Deployments,
roll back to an earlier deployment.

## Domains

All three names are custom domains on the Pages project and serve the same
site.

| Domain | DNS | Notes |
|---|---|---|
| `garagebuddy.carbuddynetwork.com` | Cloudflare zone `carbuddynetwork.com`, proxied `CNAME` to `garage-buddy-site.pages.dev` | Added 2026-12-20 |
| `garage-buddy.app`, `www.garage-buddy.app` | Cloudflare zone `garage-buddy.app`, proxied `CNAME`s to `garage-buddy-site.pages.dev` | The App Store privacy and support URLs from version 1.4.1 on |
| `garagebuddy.fulgent.org` | DreamHost, `CNAME` to `garage-buddy-site.pages.dev` | The privacy and support URLs of the version on sale (1.3.0). Keep it until a version with other URLs is approved |

The `garage-buddy.app` records are **proxied** (orange cloud). Proxying
lets Cloudflare's edge answer with the zone's Universal SSL certificate
(`garage-buddy.app` and `*.garage-buddy.app`) from the first request, which
matters because `.app` is on the HSTS preload list: browsers refuse plain
HTTP, so any gap in certificates makes the site unreachable. (Under GitHub
Pages the records had to be DNS-only; that rule no longer applies.) The
GitHub-era records are saved in
`~/Backups/garage-buddy-app-dns-2026-12-20.json`.

Cloudflare's Email Obfuscation would rewrite the `mailto:` links (the support
page is the App Store Support URL) into script-decoded links that show
"[email protected]" without JavaScript. It is off in the `garage-buddy.app`
zone, but on in `carbuddynetwork.com`, which other sites share. So every page
body is wrapped in `<!--email_off-->` … `<!--/email_off-->`, which Cloudflare
honours on any zone. `gen_privacy.py` and `gen_release_notes.py` emit the same
markers; keep them in any new page.

`web.garage-buddy.app` is the separate web app (`garage-buddy-web` Pages
project), not this site.
