---
paths:
  - "site/**"
  - "branding/**"
  - "scripts/branding"
  - ".github/**"
---

# encriox's site and logo — component brief

`site/` is encriox's site, built with Hugo and published on GitHub Pages at https://syshlted.github.io/encriox/ by
`.github/workflows/site.yml`, on a push to `master` that changes it or the logo (W36). It has two pages, the home page
and the privacy notice (`content/`), three layouts of its own and no theme. `branding/` is the logo: the user's
artwork, `encriox.svg` traced from it, which the site mounts as its only file from there, and
`encriox-wordmark.svg`, the name; `scripts/branding` writes both into a checkout as the app's icons (patch 0029).
This brief is level 1; full records are in `docs/decisions/`.

## Rules that hold here

- **The logo is CC BY-SA 4.0, by SystemHalted; everything else here is MPL-2.0** (W2, amended by W36). A new file of
  the site's code begins with Exhibit A's notice; the pages, as the docs, do not.
- **The privacy notice says what the browser contacts**, and changes with it: a patch that turns a service on or off,
  or a host `scripts/check-servers` keeps, changes `content/privacy.md` and its date in the same commit (W36).
- **Never write "Firefox" as encriox's name**, nor anything suggesting Mozilla made it (`AGENTS.md`, hard constraint
  3): *built from Firefox's source code*, with the footer's line that Mozilla neither made nor endorses it.
- **Read it here before it is pushed**: `hugo server --source site`. A push to `master` publishes it.
- **Hugo is Debian 13's, 0.131.0**, and the workflow installs that release, its package checked against its
  checksum: a change of version changes both.
- **The app's icons are written, not drawn**: a change to the logo is `scripts/branding <checkout>` again, then patch
  0029 written out; never edit its drawables by hand.

## Traps already paid for

- **A layout that uses the base template must begin with `{{ define "main" }}`**: one beginning with the MPL notice as
  an HTML comment was taken as a page of its own, and the minified pages came out empty. The notice is a template
  comment inside the block (W36).
- **Compose's `painterResource` draws vectors and bitmaps alone**: an inset or a layer list for `ic_firefox` or the
  wordmark would end the screen that draws it, so each is a vector of its own, the logo's path in each.
- **Headless Chromium's renderer crashes in this machine's sandbox**, so the site is not seen here but by the user.

## Decisions

| | Why it matters here |
|---|---|
| W2 | MPL-2.0, but the logo (amended by W36) |
| W18 | encriox is published on Google Play alone |
| W32, W33, W34 | What reaches Mozilla, which the privacy notice says |
| W36 | The site, its privacy notice, the logo and its licence |
