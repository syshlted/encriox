---
paths:
  - "firefox-release"
  - "patches/**"
  - "scripts/fetch"
  - "scripts/build"
  - "scripts/follow"
  - "scripts/test-follow"
  - "scripts/mozconfig"
  - "scripts/ci/**"
  - "scripts/release/**"
  - "scripts/check-*"
  - "config/**"
  - "LICENSE"
---

# encriox's own build — component brief

encriox itself, as against the spikes: `firefox-release` names the Firefox release it is built on, the tag and its
commit (W9); `patches/` is its series on that tag; `scripts/fetch` makes a shallow checkout of the tag with the series
committed on a branch of its own, `encriox`; and `scripts/build` compiles it with `scripts/mozconfig`, Gecko and
application-services' megazord from the checkout, then Fenix against them, debug or encriox's own release type, with
encri-api's client from source (W26, W30), for arm64, or for the ABI `ENCRIOX_TARGET` names in an objdir of its own,
x86_64 for Waydroid (W37). `config/encri-api.pin` names the encri-api commit it is built against, and
`scripts/ci/encri-api` puts a checkout there or says whether it is, as the companions' does. `scripts/check-plaintext`,
`scripts/check-servers`, `scripts/check-rekey` and `scripts/check-lease` are encriox's own checks, on a phone, of a
debuggable build (W32, W34, W35), and `scripts/build test` runs the series' unit tests. `scripts/follow` follows each
Firefox release: the series rebased onto the newest tag, which `firefox-release` then names, written out, built and
tested, stopping at the first thing it cannot do, and taken up again there (W9, W34); `scripts/test-follow` tests it.
`scripts/release/kit.sh` builds the release, its APK and its Play bundle, from a clean commit and packs them into a
kit for the key machine, whose `sign.sh` and `compare-builds.py` are Encri Images' (W37); `config/release-certificates`
names the three certificates it keeps a signature by. `LICENSE` is here too.
This brief is level 1; full records are in `docs/decisions/`.

## What the series holds

Thirty-five patches on Firefox 161.0 (W30, W32, W33, W34, W36, W37): stage 3's sealing, encriox's build type and package, its Gecko
prefs, the spikes' patches that are encriox's, rewritten without the gate, its name, and what the spikes left:

| Patch | What it carries | From the spikes |
|---|---|---|
| 0001 | obfsvfs in sql-support: each page sealed with AES-256-GCM, the key by a handle, a check of the key | stage 3's 0001, 0005, 0008 (W21, W24) |
| 0002 | a sealed open in places, the logins and autofill, with their Kotlin bindings | stage 3's 0002 |
| 0003 | a database key for Android Components' places, logins and autofill stores | stage 3's 0003, on the release |
| 0004 | SQLite's recovery compiled into the megazord, and `sqlite_dbpage` in its SQLite | stage 3's 0010 (W25) |
| 0005 | obfsvfs's check and repair of a sealed database, with W28's two fixes | stage 3's 0011, 0016's repair |
| 0006 | places carrying the check and the repair to Kotlin, for all three databases | stage 3's 0012, 0016's places |
| 0007 | Fenix's StrictMode listener ignoring LG's resource preloading, which killed the debug build | stage 1's 0004 |
| 0008 | Fenix's release type encriox's, `com.systemhalted.encriox`, with no `sharedUserId`; debug `….debug` | none (W8, W30) |
| 0009 | QuotaManager recording an origin's encryption | stage 2's 0001 (W13) |
| 0010 | SQLite encryption on by default, unlocked, so the launch guard and the session agree | stage 2's 0002, 0004 |
| 0011 | Lockstore's other switches, a private tab's media in memory, no login offered from a private tab | stage 2's config |
| 0012 | the embedder's secret for the profile's keys, every store following it, Lockstore's log truncated | stage 2's 0005, 0007, 0009 (W14) |
| 0013 | encri-api's client from source into Fenix; minSdk 27 | stage 1's 0001, stage 2's 0003 |
| 0014 | `.encriox.key` in the vault, the unlock at start, Gecko's secret, the close at a lock, the foreground service, stopped where Android starts it again (W33), the lease renewed while it holds the keys (W35) | stage 1's 0010, 0016; stage 2's 0006, 0010, 0012; stage 3's 0019 |
| 0015 | the logins' and the cards' keys sealed with encriox's key, and the stores' wait on themselves fixed | stage 1's 0015, 0017 to 0019 |
| 0016 | places', the logins' and autofill's database keys, and the prompt at start | stage 3's 0004, 0013 to 0017 |
| 0017 | downloads into the vault, whole or not at all | stage 1's 0003, 0008, 0020 |
| 0018 | a private tab's thumbnail in memory | stage 1's 0013, 0014 |
| 0019 | encriox's name in Fenix and in Gecko's unofficial brand | none (W30) |
| 0020 | the About screen's Firefox release and source, and that encriox is not Mozilla's | none (W9, W18, W32) |
| 0021 | a vault's key that does not open the profile stops the browser, and a new profile, asked twice | none (W32) |
| 0022 | Mozilla's services off, but Remote Settings' lists and Safe Browsing | none (W32) |
| 0023 | the tabs sealed, every thumbnail and icon, the downloads list and service workers in memory | stage 1's 0013 (W32) |
| 0024 | `SealedRoom`: eight Room databases of pages in memory, sealed whole on disk; the crash reporter's in memory; *Listen to Page* off | none (W33) |
| 0025 | Firefox accounts and Sync off: the sign-in's screen closes, and every way into it is gone | none (W33) |
| 0026 | the strings that name Firefox as the app say encriox, in every locale | none (W34) |
| 0027 | Mozilla's screens gone: Page summaries, Report broken site, Firefox Suggest, Data collection and the rest | none (W34) |
| 0028 | a sealed store's key changed at the user's word, at the next start: obfsvfs's `rekey` and Settings' row | none (W34) |
| 0029 | encriox's logo as its icons, from `scripts/branding`: the launcher's, the app's logo and wordmark, the notification's; no choice of icon, no widget previews of Firefox's | none (W36) |
| 0030 | the launcher's shortcuts name each build's own package, not Firefox's, which opened Firefox | none (W36) |
| 0031 | encriox's own privacy notice in About, and the onboarding's first card its welcome, with the notice alone | none (W37) |
| 0032 | a run that builds a bundle keeps it and its one APK to the ABI Gecko is built for | none (W37) |
| 0033 | the release's version name the one `scripts/build` gives, *161.0-1*, not Gecko's *161.0-release* | none (W37) |
| 0034 | the Merino manifest read without its icons, so that no site's icon comes from Mozilla's image CDN | none (W37) |
| 0035 | Nimbus's features task reads the FML files its manifest includes, so that a change to one is built | none (W37) |

**The gate stays in the spikes**, with the loopback server, every tab private, the benches and the StrictMode that
never kills. **What is still Fenix's**: ~~its icons and wordmark~~ the icons of channels encriox does not build,
nightly's and beta's, and the release's bitmaps of its launcher icon, which the adaptive icon takes the place of
from Android 8 (W36).

## Rules that hold here

- **The patches are the source**, as the spikes' are. Commit on the checkout's `encriox` branch and write them out
  again, then commit them here; never edit a `.patch` by hand:

  ```sh
  git -C <checkout> format-patch -o "$PWD/patches" --no-numbered --zero-commit FIREFOX_161_0_RELEASE..encriox
  ```

- **One change to a patch** (W9, flag 1): a spike's patch and the fixes measured after it are carried as one, and the
  message names the spike's patches it carries. The spikes keep their own series, which their measurements ran.
- **Every prefix of the series builds**: `scripts/build` at each, the release alone included (W26).
- **`firefox-release` is the one place the release is named** (W9): what says which release encriox is built on reads
  it, and `build` refuses a checkout not built on its commit.
- **A new file begins with Exhibit A's notice** (W2), the scripts and the mozconfig included, in `#` comments.
- **The checkout, its objdir `obj-encriox`, and mach's state** go on the drive for large builds, the state beside the
  checkout, which the spikes' checkout shares (W7).
- **obfsvfs's own tests run on this machine** with the spike's harness, which takes any checkout:
  `scripts/spike/stage-3/check-obfsvfs-host <checkout>`.

## Traps already paid for

- **A change to a vendored crate's file needs its checksum changed too**, in the crate's `.cargo-checksum.json`, or
  cargo refuses the crate: the rename of 2026-11-25 changed a comment in libsqlite3-sys's `build.rs`, and every
  prefix from 0004 failed to build until W28. `sha256sum` the file and write its entry; never empty `files`.
- **`build` warns when the checkout is not `patches/`** (W28): a series written since, or a change not committed.
  Building a prefix warns too, as it should.
- **A build from another environment configures again**, and may compile all of Gecko again: `config.status` older
  than the objdir's `.mozconfig.json`, which keeps the last build's environment, made W28's first prefix take 60
  minutes on an objdir already built.
- **AGP's incremental merge of Java resources fails once Fenix's classpath changes**, *Unknown file: com/sun/jna/
  darwin-x86-64/libjnidispatch.jnilib*, though the file merged before: encri-client's coming did it at 0013 (W30).
  `build` removes the merge's state before each Gradle run.
- **`format-patch` with a tag alone writes up to HEAD**, which a prefix's build leaves detached: name the branch
  (above), or `patches/` holds part of the series (W30).
- **`fetch` reads `patches/` only once its clone is done**, minutes in: a series written meanwhile is the one it
  applies (W26).
- **Cargo takes a vendored crate as it was built last, by its version alone** (W25): an objdir built before patch 0004
  needs libsqlite3-sys's build removed, or its SQLite has no `sqlite_dbpage` and every repair fails, as
  `scripts/spike/stage-3/README.md` says.
- **Stage 1's patches change the logins' and autofill's stores in Android Components**, and stage 3's patch 0003 was
  made on them: carried onto the release, its hunks took a three-way apply, the same lines added (W26).
- **Fenix's debug build is killed on the G6 at its first start**, by its own StrictMode listener, for a read of the
  disk in LG's framework, before any of Fenix's code runs: patch 0007, stage 1's 0004, ignores LG's two methods (W4,
  W26). Its log says `StrictMode violation suppressed` for each since.
- **Fenix compiles with `-Werror`**: a parameter or a value a patch leaves unused fails the build; keep a caller's
  parameter with `@Suppress("UNUSED_PARAMETER")` and a line saying why, rather than changing Fenix's callers.
- **Android Components' `CrashReporter` requires a service**: given none, it ends the app at its start (W32).
- **Android 9 starts a foreground service again after its process ends**, for all its `START_NOT_STICKY`, and the app
  with it: stop the service before ending the process (W32).
- **Android's open helper opens a database it migrated again**, which in memory is empty: `SealedRoom` migrates an
  image in the transaction that loads it, or the open loads and migrates it without end (W33).
- **Room 2.8 opens its database by name**, and refuses an in-memory helper, whose name is null: `SealedRoom`'s answers
  to the name Room asks for (W33).
- **`Context.getDatabasePath` reads the disk**, and the components build their databases on the main thread, where the
  debug build's StrictMode ends the app: `SealedRoom` finds its files when it first uses them (W33).
- **`adb shell` hands its words to the phone's shell**: a URL with `&` is quoted again for it (W33).
- **obfsvfs shows SQLite a new, empty file as a sealed database's header**, its page size and reserved bytes fixed:
  `VACUUM INTO` cannot write it, and says *out of memory*; SQLite's backup can (W34).
- **A change to a component's UDL fails Fenix's build** until its Kotlin bindings, checked into Firefox's tree, are
  generated again, after a build: `OBJDIR=<checkout>/obj-encriox scripts/spike/stage-3/bindings <checkout>` (W34).
- **A full log buffer loses the busiest app's lines first**, the browser's, *chatty … expire*: a check that reads the
  log empties it before a start (W34).
- **`fetch` commits each patch in the checkout, signed**: without the key at hand, `follow` stops at the first (W34).
- **Fenix's AGP and encri-api's must be one**: patch 0013 builds encri-api inside Fenix's Gradle build, and AGP refuses
  two of its versions there, *Using multiple versions of the Android Gradle plugin*; 162's Fenix has 9.5.1 (W34).
- **uiautomator finds no window at times**, *null root node*, for seconds on 162's History: a check reads again, up to
  eight times (W34).
- **Firefox's root build sets every project's `ext.versionName`**, Gecko's version and channel, which hides a
  `-PversionName` from `project.property`: Fenix's release read *161.0-release* until patch 0033 read the start
  parameter's (W37).
- **Android Components' icons take a popular site's icon from Mozilla's image CDN**, from the Merino manifest Fenix
  ships, before the site's own, and its home shows popular sites with them: no service of Mozilla's is asked, so
  turning them off missed it, and `check-servers` found it (W37, patch 0034).
- **Nimbus's features task read only `nimbus.fml.yaml`**, not `onboarding.fml.yaml`, which it includes: a change to
  the onboarding's cards was never generated, and the release showed Mozilla's terms card for encriox's (W37, patch
  0035). A debug build shows no onboarding: what a card says is seen in a release.
- **Fenix's version code is read once in a Gradle daemon's life**, the hour of its first configuration: two releases
  from one daemon carry one code, which Play takes once. The release runs in a daemon of its own (W37).
- **The S9's and Waydroid's vaults do not open with the passphrases on file** (2026-12-07): their owner unlocks, and
  a check runs with `PASSPHRASES` empty, typing nothing and waiting five minutes. On Waydroid, Back after typing
  closes encri, and Keepass2Android's autofill suggestion hides encri's window from uiautomator (W37).
- **Gradle keeps the objdir mach named**, in the checkout's `.gradle/mach-environment-cache`, keyed on the mozconfig's
  text alone: an arm64 build after an `ENCRIOX_TARGET` one went to that one's objdir. `build` removes it (W37).
- **A Gradle run with a bundle in it builds no APK per ABI**: Fenix turns its ABI splits off for the whole run, and
  stores native libraries uncompressed, so its one APK is about twice the size of an ABI's (W37).
- **The G6 has no network**, nor the S9, since 2026-12-04 17:05: the hotspot turns both away at association,
  *status_code=1*, and never sees their authentication, while the A20, the S24 and bigtab01 join; a restart of the
  hotspot and a reboot of the S9 changed nothing (2026-12-07). `check-servers` refuses a phone with no network; `check-plaintext` serves its page
  through `adb reverse`, and needs none.
- **mach makes a virtualenv for each new checkout**, and Firefox 160's requirements ask for pyyaml 6.0.3 under a
  6.0.4 constraint: pip's *ResolutionImpossible* heads the first build's log, and mach goes on without pyyaml's native
  loader. It is harmless.

## Measured, not assumed

- **The series on 161.0** (W30): a clone of 11 minutes; 160's seven patches applied with `git am`, unchanged, in 41
  seconds; the release alone built in 80 minutes, then every prefix in 1 to 10; the tip on the G6 opened through
  encri's consent and made its three databases sealed.
- **`fetch` took 17 minutes** from GitHub, a 1.0 GB pack, and the checkout is 6.1 GB; **the first build 80 minutes**,
  73 of them mach's, Gecko and the megazord, and 7 Gradle's, for an objdir of 12 GB; a change to Fenix alone, 5 (W26).
  Every prefix of the series, the release alone first, built in turn in 22 minutes.
- **A build of the series on the G6** (W26, patch 0007's): a page opened from another app loaded in a normal tab, and
  went to History; *Bookmark page* saved it, and Bookmarks listed it; the menu offers History and Bookmarks; places'
  database held its row, one visit and one bookmark, in the clear, with places' own 32 KiB pages and no reserved bytes,
  through obfsvfs as SQLite's default VFS; and a new process listed it in History again. Without patch 0007 it was
  killed at its first start.
- **obfsvfs's 28 tests pass** at the tip on this machine (`check-obfsvfs-host`), stage 3's tip's 23, two of W28's,
  for a damaged header and a repair stopped once its copy was whole, and three of W34's, for the change of a key.
- **The series on Firefox 162.0b3** (W34), a beta two weeks on, rebased three ways: 0008 and 0015 to resolve by hand,
  and four files of 0020 to 0028's, about 15 minutes; built against encri-api on AGP 9.5.1, Fenix's, the bindings as
  merged, obfsvfs's 28 tests and the series' 248 passing, and `check-plaintext`, `check-rekey` and the screens on the
  G6.
- **The series at encri-api `eea56ac`, contract version 4** (W35): every prefix from 0013 built, and 226 unit
  tests passed with 4 skipped, the first count on 161.0. `check-lease` passed on the G6, its owner unlocking: the
  browser in front 990 seconds on a lease of 900, renewed three times, and named in encri's notification.
- **`check-servers` on the A20** (W37), its first run on a phone with network: Mozilla's image CDN beside Remote
  Settings and the page before patch 0034, and Remote Settings and the page alone with it, passing.

## Decisions

| | Why it matters here |
|---|---|
| W2 | MPL-2.0 for every file; Exhibit A's notice on a new one |
| W8 | The package, `com.systemhalted.encriox`, which the series does not set yet |
| W9 | A series of patches on a release tag, one change to a patch; one file naming the release |
| W17 | The first usable build: what of the spikes is encriox's, and in what order |
| W21, W24, W25 | What patches 0001 to 0006 carry, and what the spike measured of them |
| W22 | Nothing in the clear at rest (point 3) |
| W26 | The series begins: the layout, and stage 3's sealing as six patches |
| W28 | The series builds again; a damaged header is damage; a stopped repair is finished; what a tag says |
| W30 | The series on 161.0, nineteen patches: a build type and package, prefs, the spikes' patches, the name |
| W32 | Patches 0020 to 0023: About and the version, a refused key, Mozilla's services off, records of pages; two checks |
| W33 | Patches 0024 and 0025: Room's databases sealed whole, no Mozilla account; 0014's service stopped after a crash |
| W34 | Patches 0026 to 0028: Firefox's strings, Mozilla's screens, a store's key changed; `follow`; the rebase measured |
| W35 | Contract version 4: 0014 renews the browser's lease while it holds the keys; `check-lease` |
| W36 | Patches 0029 and 0030: the user's logo as the icons, and the shortcuts' package; the site; the logo's licence |

## Open here

- The rest of `ROADMAP.md`'s item 6: ~~`check-servers` on a phone with network~~ (the A20, W37), the other checks, which need a harness
  or the screens (W33), the icons, from the user's logo (W36), and the first usable build, signed.
- W26's, W30's, W32's, W33's, W34's and W37's flags; W35's are confirmed.
