# W36 — encriox has a site on GitHub Pages, built with Hugo, a privacy notice of its own, and a logo under CC BY-SA 4.0, which is its icon

*2026-12-07 · accepted on the user's word (below). **Answers W34's flags 6, 8 and 9**, and **amends W2**: the logo is
not MPL-2.0. Patches 0029, the logo as the app's icons, and 0030, the shortcuts' package. Published 2026-12-07,
once the user had read it. **Flagged for veto on eleven points** (below), **2 confirmed 2026-12-07**.*

#### What the user decided

- **No analytics of encriox's own** (W34, flags 6 and 7): "I don't want any analytics from Encriox myself, apart from
  Google Play install counts and stuff", and "Leave telemetry disabled.", then "Keep telemetry off by default."
- **A privacy notice of encriox's own, on GitHub** (W34, flags 6 and 8). The user first asked for Firefox's: "Can we
  just add Firefox's privacy policy, since we are saying this is actually "Encri-Enabled Firefox" and should be
  fully-compatible with the Mozilla ecosystem?" Told why not (decision 1), they answered: "Can we host encriox's
  privacy notice on github? I think the compatibility options and descriptions you produced are good."
- **A site**: "Let's put together a github site for encriox as well.", managed with Hugo ("Let's also use hugo for
  managing it."), and shown to them before it is pushed.
- **The logo and the icon are the user's artwork**, an ox on a globe: "We should use this image for the icon and
  Encriox's logo. It will be released under creative commons." **CC BY-SA 4.0**, chosen the same day from CC BY-SA,
  CC BY, CC BY-ND and CC0.

#### What was settled

1. **Mozilla's privacy notice is not encriox's.** A notice is its publisher's account of what it collects, and
   Mozilla's is of telemetry, accounts, Sync and crash reports, which encriox has off (W32, W33); Google Play expects
   one naming the developer on its listing. Nor may the product be called Firefox in whole or in part (`AGENTS.md`,
   hard constraint 3): "Encri-Enabled Firefox" describes it and does not name it. The site says encriox is *built
   from Firefox's source code* and *not made or endorsed by Mozilla*, with Mozilla's trademark line, and links
   Mozilla's notice for what Mozilla's services receive.
2. **The notice says what encriox collects, nothing, and what it contacts, as it is configured**: Remote Settings'
   lists, Safe Browsing's, a certificate's authority (W32, `scripts/check-servers`' list); translations' models,
   Firefox 161's on-device translation, at a first translation; addons.mozilla.org, from the add-ons manager and for
   the updates of those installed. Google Play's counts of installs and its crash reports are Google's, under its
   policy. What encriox no longer sends is listed, broken-site reports among it.
3. **The site is `site/`**, Hugo with no theme: a home page, the notice, three layouts, a stylesheet in the logo's ink
   and paper. `.github/workflows/site.yml` builds it with Hugo 0.131.0, Debian 13's, checked against the release's
   checksum, and deploys it to GitHub Pages, its actions pinned to commits as the companions' are: at
   https://syshlted.github.io/encriox/, Pages taking GitHub Actions as its source.
4. **The logo is `branding/encriox.svg`**, traced with potrace from the artwork, `branding/encriox-artwork.jpg`, kept
   beside it; the site mounts the SVG alone. **Both are CC BY-SA 4.0, by SystemHalted**, where W2 made every file
   MPL-2.0: W2 allowed an added file another licence, and the licence grants no right to the logo as a mark.
5. **Report broken site stays gone** (W34, flag 9). Its *Submit* sends Mozilla Glean's `broken-site-report` ping:
   the page's address, the user's description, the user agent, the languages, the add-ons, tracking protection's
   state and the origins it blocked, and the phone's graphics and memory. With Glean's uploads off (W32) it would
   send nothing and say it had. Its *Send more info* opens webcompat.com's form, filled in, which files a public
   issue on GitHub.
6. **Mozilla accounts and Sync stay off** (W33): the site does not claim encriox fits Mozilla's services.
7. **Patch 0029, the logo as the app's icons** (`ROADMAP.md`, item 6), written by `scripts/branding` from
   `branding/`: the launcher's adaptive icon, its foreground and monochrome layers the logo within the 66 dp a launcher
   always shows, on the artwork's paper, and on Fenix's purple in the debug build; `ic_firefox`, the logo wherever
   the app shows Firefox's, on a disc of its paper so that a dark theme does not hide its ink; the notification's
   small icon; the wordmark of the home screen and the unlock screens, the name traced from DejaVu Sans Bold, in the
   theme's text colour; and About's logo and wordmark. The debug and release channels' own drawables of the
   launcher and the logo are removed, and the release's colour behind its launcher icon, so that each takes
   `main`'s. **No choice of app icon**: Fenix's 25
   alternatives are Firefox's logos, and the picker is gone from Customize, from Settings' search, and from the deep
   link `settings_app_icon`. **No widget preview**: the four widgets' previews showed Firefox's logo, and the launcher
   shows the app's icon without one.
8. **What of Firefox's stays**: the icons of Fenix's nightly and beta channels, which encriox never builds, and the
   release's bitmaps of its launcher icon, which the adaptive icon takes the place of from Android 8, encriox's
   floor being 8.1; Fenix's 25 alternative icons, which the manifest's disabled launcher entries name, and which no
   screen offers; the release's other bitmaps of Firefox, its wordmarks and widget previews, now unused, are
   removed from the APK by its resource shrinking. Removing the bitmaps from the series would carry about 1.7 MB of them
   in the patch, as git keeps a deleted file's bytes.

#### Found and fixed

- **The pages built empty**: a layout beginning with the MPL notice, an HTML comment, was taken for a page of its own
  and not the base template's block, and minified to nothing. The notice is a template comment inside the block.
- **The launcher's shortcuts opened Firefox** (patch 0030): Fenix's static shortcuts, *New tab*, *New private tab*
  and *Passwords*, name their app's package, and patch 0008 changed the package but not them: the release's named
  `org.mozilla.firefox`, so that on a phone with Firefox, encriox's *New tab* opened a tab in Firefox, outside the
  vault; the debug build's named `org.mozilla.fenix.debug`, which the G6's shortcut service showed. Each names its
  own build's package.
- **The release's launcher icon was on Firefox's dark ink**, `photonInk80`, the release channel's own colour behind
  it, where the logo's ink hardly shows: found in the release build's resources, and the channel's colour removed.
- **W34 said Report broken site sends the page's address to webcompat.com**: it sends Mozilla more, and only *Send
  more info* reaches webcompat.com (decision 5; `amendments.md`).

#### Measured (2026-12-07)

- **The trace**, rendered at 512 pixels beside the artwork: the same lines and the ox's horn, eye and mouth, one path.
- **The site**: three pages built in 6 ms; every link within it reaches a file. **Not seen in a browser here**:
  headless Chromium's renderer crashes in this machine's sandbox, so the user reads it with `hugo server`.
- **The site published**: the push's run of the workflow built and deployed it in 35 seconds, and the home page, the
  notice, the logo and the stylesheet each answer 200 at https://syshlted.github.io/encriox/.
- **The icons**: the debug build, with patch 0029, in 4 minutes 33 seconds; in the G6's launcher, the logo on the
  debug build's purple, whole within LG's mask. **Not seen**: the logo and the wordmark inside the app, behind
  encri's unlock, which the G6's vault needs its owner for.
- **The shortcuts**, with patch 0030, built in 50 seconds: the G6's shortcut service lists *New tab* and *Passwords*
  as `com.systemhalted.encriox.debug`'s `IntentReceiverActivity`, where *New tab* was `org.mozilla.fenix.debug`'s.
- **The release type**, with patches 0029 and 0030, in 10 minutes, then 4 again with its colour removed: its three
  shortcuts name `com.systemhalted.encriox`, its launcher's colour is `#FCF8F0`, and resource shrinking left none of
  Firefox's wordmarks or widget previews in the APK, `aapt2`'s dump of its resources says.

#### Flagged for veto

1. **Report broken site stays gone**, as recommended: the user's "the compatibility options ... are good" was read as
   taking the recommendation, and not webcompat.com's link alone.
2. **The publisher is named SystemHalted**, in the notice and the logo's attribution. **Confirmed 2026-12-07**
   ("Systemhalted is correct."): it is the name on Google Play's listing.
3. **Questions about the notice go to GitHub's issues**, which are public; it gives no email address.
4. **Hugo is 0.131.0**, from 2024, so that the site builds here as on GitHub.
5. **The site is in English only.**
6. **On a dark page, the logo sits on a disc of its paper**: its ink would not show otherwise.
7. **The artwork is kept in the repository**, 2.1 MB, as what the logo was traced from.
8. **The wordmark is set in DejaVu Sans Bold**, a typeface chosen here, not by the user.
9. **The debug build's icon keeps Fenix's purple**, to tell it from the release's beside it.
10. **No choice of app icon at all**, rather than a picker offering the logo alone.
11. **Firefox's launcher bitmaps and alternative icons stay in the release**, unseen (decision 8).

#### Rejected

- **Mozilla's privacy notice as encriox's** (decision 1).
- **Pages from a branch**: it serves only the root or `docs/`, which holds the records; a `gh-pages` branch would keep
  the notice apart from the code it describes.
- **A Hugo theme**: a dependency for two pages.

#### Owed

- **The logo and the wordmark seen inside the app**, on the home screen, About and an unlock screen, light, dark
  and private, with the G6's owner to unlock.
- **`check-servers` on a phone with network** (W32): the notice says what encriox is configured to contact, not what
  was measured.
- **The other apps' notices**: Google Play asks one of every app, and only encriox's is written.
