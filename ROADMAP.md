# encriox — roadmap

What is next, and in what order. Why is in `docs/decisions/`, and what happened is in `CHANGELOG.md`. When they
disagree, the decision records win.

## Severity

| | Meaning |
|---|---|
| **S1** | Data loss, a confidentiality breach, or a vault that will not open |
| **S2** | A user-visible wrong answer or failure, with no workaround |
| **S3** | Wrong under a narrow race, or an honest limit that needs disclosing |
| **S4** | Waste, cosmetics, or documentation that contradicts the code |

Severity is about the consequence if it happens, not the odds of it happening.

## Now

1. ~~**The user picks a scenario** from `docs/feasibility-study.md`, whose *Verdict* finds scenario 1, Firefox through
   encri-api, the most feasible. The pick is W1. Nothing below starts before it.~~ **Done 2026-11-13 (W1)**: scenario
   1, with MPL-2.0 for every file (W2).
2. ~~**This directory becomes a git repository**, with its siblings' conventions (`AGENTS.md`), before W1 is committed.~~
   **Done 2026-11-11**, with W as the decision prefix.

The study's *Recommended path* is the order, except that the spikes now come before the name (W1). Its reasons and
sources are there, and are not repeated here:

3. **Spike stage 1 on the phones**, under the throwaway package `com.systemhalted.encri.browser.spike` (W1, flag 1).
   Fenix against a published GeckoView, every tab private, downloads through `openWrite`. Measure download throughput
   through the pipe against MediaStore on the S9, the A20, the G6 and the S24, and confirm that nothing of Gecko's
   reaches `filesDir` or `cacheDir` in plaintext. The S24 only with its owner's word. ~~The G6~~ **Done on the G6
   2026-11-14 (W4)**: built (`scripts/spike/stage-1/`), no page in plaintext after a private session, downloads into the
   vault at about 35 MiB/s. ~~Owed: the S9, the A20 and the S24, with `check-plaintext` and `measure`.~~ **Done on the
   S9 and the A20 2026-11-15 (W5)**: no page in plaintext there either; downloads into the vault at about 57–65 MiB/s
   on the S9 and 28–35 MiB/s on the A20, a third to a half of MediaStore's speed; and a download stopped part way,
   which the vault had kept cut short, now leaves nothing. **Then W6, 2026-11-16**: a private tab's thumbnail is kept
   in memory, so a private session leaves nothing of a page on disk on all three; and the logins' and the cards' keys
   are sealed with a key of the browser's own in the vault, `encriox.key`, measured on the S9 and the A20, with the
   locked path on the G6. Owed:
   - ~~**the S24**, with `check-plaintext`, `measure`, `check-stopped` and `check-keys`, on its owner's word and once it
     has a vault again: its old one was destroyed on 2026-11-17, when its encri gave way to a debug build (the
     suite's `CHANGELOG.md`);~~ **Done on the S24 2026-11-20 (W23)**, on its owner's word: no page in plaintext after
     a private session, downloads into the vault at about 125 MiB/s, and the stopped downloads and the keys as on the
     other phones;
   - **patch 0010's locked path, on the G6**, once its owner has unlocked its vault, which the spike locked and the
     passphrase on file does not open (W5): open the gate, lock with `--ez lock true`, and open it again, which must
     ask to unlock. Typed quoted, so that its space and its `#` would reach encri, it still did not (W15), and a vault
     made again there would ask for its owner's screen lock too, so it was not wiped. Stage 2's own lock and unlock
     ran on the A20 instead (W15).
4. **Spike stage 2 before writing any of it**: GeckoView with Lockstore's prefs on, on each phone. ~~Pick the branch,
   release or ESR, before it.~~ **Release, picked 2026-11-17 (W7)**, from stage 1's Firefox 160.0. A Gecko build needs
   at least 30 GB of disk by Mozilla's guide, and ~~the machine had 63 GB free on 2026-11-13, and 42 GB on
   2026-11-15~~ **stage 2's go on `/home/coder/extra_space/encri-extraspace`, 387 GB free on 2026-11-17** (W7).
   **Lockstore is in the GeckoView Mozilla published** (W5, read in its `libxul`), so its first questions are asked
   of stage 1's build with prefs alone; ~~only a key-encryption key from the vault needs a Gecko build~~ a
   key-encryption key from the vault may not need one either (`open-questions.md`, read in the source 2026-11-17;
   unmeasured). Its rounds, on the G6, the S9 and the A20:
   - ~~**What the prefs cover**, with Lockstore's own local key: `security.storage.encryption.sqlite.enabled`,
     `browser.cache.disk.encryption.enabled` and `dom.quotaManager.encryption.enabled` on, all off by default at 160,
     on a fresh profile, and `check-plaintext <phone> normal`. Which stores still hold the marker, and does the
     profile open a second time?~~ **Done 2026-11-18 (W12)**, `scripts/spike/stage-2/check-lockstore`. The HTTP
     cache's switch works with a pref alone. Site storage's encrypts, but on the S9 and the G6 it recorded the origin
     as plaintext, so the next start could not read local storage, IndexedDB or the Cache API, every site's by
     Gecko's log. A missing flag in Gecko's QuotaManager is the cause, at 160 and on `main`, and nothing was wiped.
     SQLite's switch is locked off in `all.js`, so a pref cannot turn it on. ~~**The user's call: a Gecko build** on the
     extra drive, carrying the one-line QuotaManager fix and SQLite's switch unlocked, before the next two rounds, or
     waiting for Mozilla (item 5).~~ **A Gecko build, done 2026-11-18 (W13)**, `scripts/spike/stage-2/build`, on the
     extra drive: QuotaManager's fix, and SQLite's switch unlocked and on by default, because Gecko's launch guard
     reads the build's default and nothing else. On the G6, the S9 and the A20 all three switches work: every Gecko
     database encrypted but NSS's and Lockstore's own, the origin recorded encrypted, everything read back at the next
     start, and the marker only in Fenix's saved tabs and history and in `serviceworker.txt`. The next two rounds
     build on it.
   - ~~**A key-encryption key from the vault**: the profile's keys moved under a password key whose secret comes from
     `.encriox.key`, and locked at the vault's lock. Does the profile open a second time, and what does each store do
     when that key is locked at start or mid-session? Razing is the failure to look for.~~ **Done 2026-11-18 (W14)**,
     `scripts/spike/stage-2/check-kek`, with five more patches. Gecko asks the app at startup for a secret, an HMAC of
     the spike's key in the vault, keeps every key of the profile under it, and each store follows its key there and
     keeps a locked one. On the S9 and the A20 the profile opened again with all six stores and no key in the clear; a
     start without the secret razed nothing; a lock mid-session stopped only what needed a new key. Without the
     stores' patch, the move razed the cookie store and the HTTP cache; and Lockstore's write-ahead log kept the moved
     keys' old LocalKeys, `kek_bytes` and all, until patch 9.
   - ~~**The user's answers to W14**~~ **Done 2026-11-18 (W15)**: its flags stand; a test vault may be locked, and
     wiped; and encriox does not start without the vault. Patch 0010 brings up encri's unlock at startup while Gecko
     waits, and ends the browser if it is refused, before Gecko has opened anything of the profile
     (`scripts/spike/stage-2/check-unlock`). On the A20 a real lock of the vault locked Gecko's keys as the gate's
     `drop` had, the passphrase typed into encri's screen unlocked them, and a refused start left the profile as it
     was; on the G6 too. A lock seconds after a page wrote lost its local storage, once (*Bugs*).
   - ~~**What `obfsvfs` costs** against plain SQLite.~~ **Done 2026-11-18 (W16)**,
     `scripts/spike/stage-2/check-obfsvfs`, with patch 0011, on the G6 and the A20. In Gecko's own SQLite, twice
     plain's time where a page is read from the file, a scan or reads scattered across a table, a third more to write
     in bulk, and nothing on small commits, whose 8 KiB pages write less than plain's 32 KiB: 24 µs to decrypt a page
     on the G6, 58 on the A20. A site's IndexedDB showed no cost above its own variation. Found: the SQLite switch
     alone puts every database under the profile through obfsvfs, site storage's too. The S9 was not attached.
5. **Ask Mozilla before carrying a patch**: an embedder-supplied KEK in GeckoView, beside the OS-keystore KEK of bug
   2055641. Who asks, and where, is open. Theirs to know too: Android Components' logins and autofill stores wait on
   themselves for good once their key is lost, which the spike carries a fix for (W6, patch 0018); QuotaManager's
   `GetOrCreateTemporaryOriginDirectory` records an encrypted origin as plaintext, so that with
   `dom.quotaManager.encryption.enabled` on, the next start cannot read site storage (W12), which stage 2's patch 0001
   fixes (W13); and Gecko's launch guard reads the SQLite switch before any pref is loaded, so that a profile a pref
   encrypted is refused at its next start (W13). From W14, all measured but the last two, read in the source:
   Lockstore's stores ask for their keys under the KEK they made them under, by name, so that keys moved under a
   password KEK cannot be found, and the cookie store moves its database aside and the HTTP cache replaces its key
   (stage 2's patch 0007); Lockstore answers a locked key and a missing one with the same error; `secure_delete` leaves
   a deleted key in Lockstore's write-ahead log (patch 0009); Mozilla's own adoption of a primary password moves the
   HTTP cache's key the same way, and its prompt cannot work on GeckoView, whose `promptPassword` calls a method that
   does not exist. **Drafted 2026-11-26** (W30), each on a branch of this repository with a patch against Firefox's
   `main`, or the spike's for reference, and a draft of its bug, none filed: `upstream/quotamanager-encrypted-origin`,
   `upstream/lockstore-wal-after-secure-delete`, `upstream/lockstore-stores-after-kek-move` (~~its port to `main`
   owed~~ **ported, W34**),
   `upstream/ac-stores-wait-on-themselves` and `upstream/geckoview-prompt-password`. Each says what it owes before it
   is submitted: a test, a build of `main`, a reviewer. The embedder's KEK and the launch guard are a request for a
   feature, not a bug, and have no draft. **Tests written 2026-11-29 (W34)**, one in each draft, and passed on
   builds of `main`, desktop and Android, GeckoView's on the G6; each but the KEK move's, which tests what its fix
   adds, fails without its fix. The KEK move's draft corrected, `main` moving the HTTP cache's key alone, and the
   Android Components' draft carrying the fix of three of Mozilla's tests it breaks. Found there, not drafted: nss-rs
   loads freebl by its bare name, so on a Linux with an NSS of its own every Lockstore gtest fails (W34).
6. **The first usable build** (W17; `docs/first-usable-build.md`): encriox itself, built from this repository, signed
   with its own key and used every day on the user's phones, before anything is published. The user accepted the
   plan's seven recommendations: encriox closes at a lock; Fenix's own records of pages are sealed with the vault's
   key or kept in memory, ~~with no history and no bookmarks in the first build~~ and history, bookmarks, logins and
   cards in sealed databases (W21); Mozilla's services are off but for
   Remote Settings' lists and Safe Browsing; encriox's key comes first; its version is the Firefox release and its own
   count; a key that does not open the profile stops it; and its checks run on the S24. In order, sized as the plan
   sizes them (S, M, L), with the first two on the user's word of 2026-11-20 (W17's amendment):
   - ~~**The spikes' three bugs, before anything else** (*Bugs*, below)~~ **Done 2026-11-20**: a stopped download
     into the vault shows as stopped (W19, stage 1's patch 0020); and the browser closes at a lock (W20, stage 2's
     patch 0012), with what Gecko's shutdown writes measured, which ends S3. S1 was not seen again, and the state it
     was seen in is gone. Measured on the A20; ~~the G6 and the S9 are owed~~ **on the G6 too, 2026-11-20**, W19's
     six cases and W20's close at the vault's key dropped (`check-kek`'s step 5); the S9 is owed.
   - ~~**History and bookmarks in a sealed store**, next~~ **Decided and built in the spike 2026-11-20 (W21)**, on the
     user's word: Gecko's obfsvfs, ported into application-services' own SQLite, seals places', the logins' and
     autofill's databases with keys from the vault's, and the first usable build waits for it and carries it. Firefox's
     tree builds application-services in tree, so it is stage 3's ~~six~~ seven patches on stage 2's, in one series,
     not a fork. Measured on the A20, the S9 and the G6: the marker in no file, all four read back, a keyless open
     refused with nothing changed, and sealed places faster to write than plain. ~~Six points flagged for veto.~~ Its
     six flags stand (W22). ~~Owed here: the G6 and the S24; pages over TLS with the megazord on Gecko's NSS;
     `check-unlock` with the databases watched.~~ Pages over TLS and `check-unlock` with the databases watched, done on
     the A20 (W21). ~~Owed here: the S24.~~ **On the S24 too, 2026-11-20 (W23)**, with `check-kek`; `check-unlock`,
     which locks the vault, was not run there.
   - ~~**What a lock does to a browser Android has frozen** (W23): on Android 14 and later a cached app's process is
     frozen, and a lock reaches it only when it is unfrozen. Measure it on the S24, which needs its vault locked, so
     its owner's word and its owner there to unlock it; then whether encriox keeps itself from being frozen while it
     holds the keys, by a foreground service of its own, or closes as it goes to the background. S.~~ **Measured and
     decided 2026-11-25 (W27)**: frozen 71 s after the home screen, the S24's browser kept every key through a lock
     until it was opened, 3½ minutes later, then closed in a third of a second and kept what its page wrote. The user
     chose a foreground service while it holds the keys, and a close after five minutes in the background.
   - ~~**A foreground service while the browser holds the vault's keys, and a close after five minutes in the
     background** (W27): in the spike, on stage 3's series, measured on the S24 with `check-frozen`, a lock in the
     background closing the browser at once, then carried with the spikes' patches that are encriox's. S.~~ **Built
     and measured 2026-11-26 (W31)**, stage 3's 0019: on the S24 not frozen in the background, and closed 300 s after
     it went there, twice; on the G6 too, the page read back. Its first run found the service refused where the
     vault's key came in the background, which 0020 fixes by starting it from the first window. 0020 is built, and
     its code ran on the G6 in encriox's build (W30). ~~Owed: a tap on the notification's Lock, measured.~~ **Measured on
     the G6, 2026-11-27 (W32)**: the browser gone 1.05 s after the tap; the S24's is owed.
   - ~~**Whether a phone writes swapped memory to its storage** (W27): Samsung's RAM Plus can back swap with the
     phone's storage, and the S24 had compacted the frozen browser's memory and put 31 MB of encri's in swap. Read the
     S24's swap and zram setup; it bears on every key in memory, encri's own among them, so encri is told. S.~~
     **Read 2026-11-26 (W29)**: the S24 writes zram's idle pages back to its flash, 311 MiB in a day and a half, into
     a file under `/data/per_boot`, which is encrypted under a key that lasts one boot (inferred from its init
     scripts; the file's path needs root). Swap gives a key in memory no reader that memory did not; encri is told
     (`open-questions.md`).
   - ~~**History and bookmarks on in encriox's menus**, which W17 had off, and Fenix's history delegate set, S; and the
     stage 3 patches carried into encriox's series with the in-tree build in its mozconfig, S.~~ **Done 2026-11-23
     (W26)**, with the layout below first, which the series needed: W17's history and bookmarks off was never built,
     and Fenix records history and keeps bookmarks as it always has, measured on the G6 in a build of the series; and
     stage 3's application-services and Android Components patches are its first six, built in tree
     (`scripts/mozconfig`). Stage 3's Fenix half, the stores' keys and the prompt at start, needs `.encriox.key` and
     the unlock, and comes with the spikes' patches that are encriox's, below.
   - ~~**A key check in each sealed page, next** (W22's amendment, the user's word of 2026-11-20): in obfsvfs, a check
     derived from the database's key in each page's 4 spare reserved bytes, so that a wrong key is told from a damaged
     file, measured with a log torn by a crash and a page that does not open under the right key, on a phone. S.~~
     **Done 2026-11-21 (W24)**, stage 3's patch 0008, on the G6 and the A20 (`check-keycheck`): a key not the
     database's is refused at the open, *authorization denied*, changing nothing; a torn log opens, its last frame
     losing that commit alone and its first reading what the database holds, where before a torn first frame made the
     database an I/O error; and a damaged page is *disk I/O error*. Four points flagged for veto.
   - ~~**A prompt at start for a sealed database that does not open, next** (W22): which store it is, and the user's
     choice to delete it and start that store empty, keep it and go on without it, or, where some pages still
     open, repair it into a new sealed database with what SQLite's recovery can read; never deleted unasked, and never
     offered for deletion under a key that is not its own. With Sync off (W17), the prompt says a deleted store does not
     come back. S.~~ **Done 2026-11-22 (W25)**, stage 3's patches 0010 to 0017, on the G6 (`check-stores`), every answer
     tapped on its screen: each store's database is read through under its key at start; a damaged one is repaired,
     deleted or kept, one under another key only kept, one in the clear deleted or kept, and a kept one's store does
     not open it that session. A repair of places with a page damaged kept 3,813 rows, dropping the 100 that referred
     to the page's. Found and fixed: Keep let the store's failed open checkpoint the log into the damaged file. Five
     points flagged for veto.
   - **The repository and the build**: ~~`patches/`, `scripts/` and the file naming the Firefox release (W9), S~~
     **done 2026-11-23 (W26)**, `firefox-release`, `scripts/fetch` and `scripts/build`; ~~the series moved onto the
     newest release tag, the first measure of a rebase's cost, M; a build type of encriox's own, minified, Gecko
     optimised, without Fenix's `sharedUserId`, with a `.debug` type beside it, M;~~ **done 2026-11-26 (W30)**, Firefox
     161.0, and `com.systemhalted.encriox` with `.debug` beside it; the branding, every string and icon that names
     Firefox, M, ~~of which~~ **the names done (W30)**: ~~owed, the icons, the alternative icons, for which a design is
     the user's~~ **the icons the user's logo, 2026-12-07 (W36), and no alternatives**, and ~~the strings, most of which
     go with Mozilla's services below~~ **the strings that name Firefox as the app say encriox, in every locale,
     2026-11-29 (W34)**; ~~Gecko's prefs as the build's defaults, S~~ **done (W30)**.
   - ~~**The spikes' patches that are encriox's**, about 20 of 30, rewritten without the gate and with `.encriox.key`,
     M.~~ **Done 2026-11-26 (W30)**, as the series' patches 0009 to 0018, with closing at a lock and the foreground
     service. Owed: a run of a build of the series on the phones.
   - **What the spikes left**: ~~closing at a lock, carried from the spike's patch 0012 (W20)~~ carried (W30); ~~Fenix's
     records of pages, L~~ **the saved tabs, a collection's tabs and a closed tab's history sealed, every thumbnail,
     every icon, the downloads list and Gecko's service workers in memory, 2026-11-27 (W32)**, a page's marker in no
     file on the G6; ~~owed, five Room databases, recently closed tabs' list, collections, tab groups, pinned top
     sites and web apps' manifests~~ **eight Room databases of pages kept in memory and sealed whole, and *Listen to
     Page* off, 2026-11-28 (W33)**; ~~Mozilla's services off, M~~
     **off but Remote Settings and Safe Browsing (W32)**, **and Mozilla's screens, *Page summaries*, *Report broken
     site* and Firefox Suggest with them (W34)**,
     with `scripts/check-servers` written, ~~owed its run on a phone with network~~ **run on the A20 2026-12-07, which
     found Mozilla's image CDN, gone since patch 0034 (W37)**, and ~~Firefox accounts' and Sync's
     entry points~~ **every way to a Mozilla account closed (W33)**;
     ~~a key that does not open the profile, S~~ **done (W32)**, measured on the G6; ~~the About screen's line,
     naming the Firefox release and where the source is (W9, W18), and the version, S~~ **done (W32)**.
   - **The checks**, from the spikes' ~~`check-plaintext`~~ **`scripts/check-plaintext`, and `check-servers`, 2026-11-27
     (W32)**, **and `check-rekey` (W34)**, `check-lockstore`, `check-unlock` and `check-stopped`, run by ~~the
     script that follows each Firefox release (W9), M~~ **`scripts/follow`, written 2026-11-29 (W34), which runs by
     hand, with the signing key unlocked, as every commit is signed (W34, flag 12, confirmed 2026-12-06)**. The spikes'
     drive their gate, which W30 kept out of encriox: a harness of encriox's own in its debug build, or checks that
     drive its screens, is the user's to say (W33).
   - **The key and the registry**: ~~the user makes encriox's key on the key machine with encri's kit (encri D141)~~
     **made 2026-11-20**, `encriox-app-signing`, with a transparency key of its own, by the suite's key tool, each
     password in its store and seen by no one (the superproject's `keys/`); then ~~its entry in encri-api's registry,
     `registry/com.systemhalted.encriox.app` with a floor (W8, encri D130)~~ **its entry written 2026-11-27**, encri-api's
     L28, ~~on a branch for the user's review, then encri's pin at a commit with it~~ **merged 2026-12-08**, its three
     flags confirmed, and encri's pin moved to it, `a0bd10b` (encri's `58ef4e8`): a phone recognizes encriox from the
     first encri built there. **Its upload key made 2026-12-07** (W37), once Google Play had the app, and
     `config/release-certificates` naming all three.
   - **The first usable build**, signed, on the S9, the A20 and the S24, the S24's rounds each named to the user
     first (W17, flag 1), and used for some days. Then a signed build at every Firefox release, every two weeks.
     **A kit for it, 2026-12-07 (W37)**: `scripts/release/kit.sh` builds the APK and the Play bundle from a commit
     and packs them to be signed on the key machine. Owed: the signing there, `sign.sh --verify` here, the bundle on
     Play's internal testing track with `encriox-app-signing` given through PEPK, and the APK on the phones.
7. **A lease per app** (encri D150, encri-api L29), added 2026-12-01, first in the suite's queue. Each app unlocks
   the vault for itself, and its use keeps its lease. encriox reads its key at start and nothing after, so its lease
   would lapse after its length, 15 minutes unless it asks for longer, and the browser would close as at a lock (W20).
   ~~It must renew its lease while it holds its keys, and close when the lease reaches its longest, 12 hours. Its
   notification's *Lock* would end encriox's lease alone, not every app's (W27). The pin moves to an encri-api commit
   with version 4~~ **built 2026-12-06 (W35)**, at encri-api `eea56ac`, every prefix from 0013 built; owed, ~~all of
   it~~ ~~`scripts/check-lease` run on a phone, with the G6's owner there to unlock~~ **passed on the G6 the same
   day**, ~~and W35's four flags~~ **W35's four flags confirmed 2026-12-07**: item 7 is done.

## Before the first release

- ~~**A plan for the first usable build**, drafted 2026-11-18 in `docs/first-usable-build.md`.~~ **Accepted 2026-11-19
  (W17)**, as item 6.
- **Settle what is permanent**: ~~the product's name, which cannot contain "Firefox";~~ **named encriox
  2026-11-14 (W3)**; ~~its package, on which a grant is keyed for good (encri D120, D145);~~ **`com.systemhalted.encriox`
  2026-11-17 (W8)**; and its registry entry in encri-api, `registry/com.systemhalted.encriox.app` with a floor, without
  which a user consents again at every release (W8, encri D130), filed in item 6 once encriox's key exists (W17).
- **Following Firefox's releases** (W9): the file naming the release encriox is built on; the script that applies the
  series to the newest release tag, builds and tests, and stops at the first thing it cannot do; the About screen's
  line; and `README.md` and each release's `CHANGELOG.md` entry naming the release. ~~encriox's own version is
  open~~ Its version is the Firefox release and its own count (W17). ~~The script and the line come in item 6.~~ The
  line **done (W32)**, and the script, `scripts/follow`, **written (W34)**: rebased onto 162.0b3, a beta two weeks on,
  two of the nineteen committed patches and four files of the nine since needed resolving by hand, and the build
  needed encri-api on Fenix's AGP, 9.5.1 where the suite's is 9.4.1. Whether the suite's AGP follows Firefox's, or
  encriox builds encri-client apart, is the user's to say (W34).
- ~~**Where it is published**: GitHub releases, as the suite's open-source apps' builds are (encri D143), F-Droid, or
  Google Play, where encri is (encri D142). The user's to choose.~~ **Google Play alone, 2026-11-20 (W18)**, where
  encri is (encri D142), with each release's source on the public remote, as MPL-2.0 asks, and the Play listing and the
  About screen saying where. Two points flagged for veto: no APK on GitHub's releases, and a tag for each release.
- ~~**History and bookmarks in a sealed store**, which the first build goes without (W17)~~ **Moved into item 6,
  next after the bugs** (W17's amendment, 2026-11-20), **and built in the spike (W21)**: the first build carries them.
- ~~**A trademark search for encriox**, in the US, EU, international and Japanese registers (W3).~~ **A knock-out
  search, 2026-11-17** (`docs/trademark-search.md`): no ENCRIOX in TMview, which holds those registers' records, or in
  Trademarkia's US data; no use found; and `.com`, `.net`, `.org` and `.app` unregistered. The offices' own searches
  could not be queried. ~~Whether counsel runs a clearance search before the first public build is the user's to
  say.~~ **None, 2026-11-20** (W3's amendment): encriox keeps its name, and a cease-and-desist renames it.
- **A public remote** for this repository, before any build leaves the test phones (W2): ~~owed~~ **made by the user
  2026-11-20**, `syshlted/encriox` on GitHub, public, holding only GitHub's first commit of `LICENSE` on `main`.
  ~~This repository's history is not pushed yet~~ **Pushed 2026-11-26**, as `master` (`AGENTS.md`), beside `main`.
  ~~Owed: `master` made GitHub's default branch, and `main` deleted, whose `LICENSE` is this one byte for byte.~~
  **Done 2026-11-26**, on the user's word: `master` is the only branch there.
- **A privacy notice**, which Google Play asks of every app, and a site to hold it (W34, flags 6 and 8): **written
  2026-12-07 (W36)**, `site/`, **and published the same day**, at https://syshlted.github.io/encriox/; ~~owed, the
  onboarding's and About's links to it~~ **linked from About and the onboarding the same day (W37, patch 0031)**;
  ~~owed, `check-servers` on a phone with network before a release relies on it~~ **run on the A20 2026-12-07, which
  found a server the notice did not name, gone since (W37, patch 0034)**.
- ~~**How encriox keeps its own key**: a document in the vault, as the spike does (W6, flag 1), the same wrapped by a
  Keystore key of its own, or wrapped by encri for its package, which is a change to the contract
  (`open-questions.md`).~~ **A hidden document in the vault, `.encriox.key`, for now (W10).**
- ~~**Changing a sealed database's key**, on the user's word, where it is thought compromised (W22): every page
  written again into a new database under a key whose label carries a count, which then replaces the old. It
  protects what is written after, not what the old key already opened.~~ **Done 2026-11-29 (W34)**, patch 0028:
  Settings' *Change the keys of saved data*, for places', the logins' and autofill's databases at the next start,
  measured on the G6 (`check-rekey`). A rotation of `encriox.key` itself, which W6 never writes over, is larger and not
  planned.

## Later

- **App-level security controls**, which the user expects users to benefit from (W10), and kept on the roadmap at the
  user's word of 2026-11-20. With them, the two other ways of keeping encriox's key: wrapped by a Keystore key of its
  own, or by encri for its package (`open-questions.md`). Which controls they are is not decided.
- **Fenix's Room databases sealed page by page**, where they are sealed whole now (W33, flag 1, confirmed for now):
  the user's to take up again, far off.

## Bugs

Found by an audit of the series on 2026-11-26, read in the code and not seen on a phone, and the first by fixing
the rest. **All five fixed 2026-11-26 (W28).**

- ~~**S2 — The series has not built since 2026-11-25**: the rename changed a comment in libsqlite3-sys's `build.rs`,
  and not the file's checksum in its `.cargo-checksum.json`, and cargo refuses the crate, from patch 0004 on.~~ Fixed:
  the checksum as the file is, in 0004.
- ~~**S2 — A sealed database whose header is damaged is asked about as stored unencrypted**, and offered for deletion.
  obfsvfs's `check` takes a database for one in the clear when its first bytes do not say 8 KiB pages and 32
  reserved bytes, before it looks at its pages, every one of which carries its key's check: a byte changed in the
  header of a sealed `places.sqlite` is answered *in the clear*, and the user is offered *Delete* for their history.~~
  Fixed: *damaged* where a page carries the key's check, in 0005. It is not repaired (W28, flag 2).
- ~~**S3 — A repair stopped between its two last steps loses what the damaged database's log held**, and the next repair
  throws its copy away. `repair` deletes the damaged database's log, then moves the copy into place: stopped between,
  the copy is left whole as `.repair` and the damaged database without its log, and the next repair begins by
  deleting `.repair`.~~ Fixed: the whole copy is named `.repaired` first, and the next check or repair finishes it,
  in 0005.
- ~~**S4 — W22 says each page's GCM tag says the file is whole**; it says a page is the one sealed under the key, not
  where it belongs nor that it is the newest copy, and W21's flags do not say so: a page put back from an older copy
  of the file opens.~~ Fixed: W22 amended, and the limit recorded (W28, flag 4).
- ~~**S4 — `scripts/build` builds whatever the checkout holds**, not `patches/`: a series changed since the checkout was
  made, or a change in the checkout not written out, is built without a word.~~ Fixed: it warns.

- ~~**S1 — A lock in the 5 seconds after a page first writes local storage loses what it wrote** (W15).~~ **Not seen
  again, 2026-11-20 (W20)**: three runs with the lock at most 1.5 s after the write kept it, so the 5 seconds are not
  the cause, which is unknown. It was lost once, in a Gecko running on with its keys locked, and since patch 0012 the
  browser closes at a lock instead, keeping local storage written just before it. Closed unreproduced, flagged for
  veto.
- ~~**S3 — A lock leaves the logins' and the cards' keys in memory** until the process ends (W6, flag 3).~~ **Fixed
  2026-11-20 (W20)**, stage 2's patch 0012: the browser closes at a lock, and every process of the session that held
  pages or keys ends within 4 seconds, on the A20.
- ~~**S4 — A download into the vault that stopped shows as failed**, a cancelled one too, where Fenix's own writer
  shows it paused or cancelled (W5, flag 2). *Try again* starts it from the start.~~ **Fixed 2026-11-20 (W19)**, stage
  1's patch 0020: it shows as paused or cancelled, and *Resume* brings it whole from the start, on the A20.

Found 2026-11-27, the first three fixed (W32):

- ~~**S2 — After a stop, Android 9 starts the browser again in the background**, through the foreground service it
  takes for crashed: there the browser takes the vault's keys and closes, and is started again. W31's service from
  the first window brought it to every stop, a refused unlock's among them.~~ Fixed: the service is stopped before
  the process ends (patch 0014).
- ~~**S2 — encriox's release type ends at Adjust's start**, with no Adjust token, once a user accepts marketing
  data.~~ Fixed: Adjust is gone (patch 0022).
- ~~**S4 — The spikes' `centre` types into a field no longer on the screen**, read from the last dump's file when a
  dump fails.~~ Fixed: the file is removed before each dump.
- **S4 — The five-minute close looks like a crash**: the browser is gone from the screen and the recent apps with no
  word, and in the spike every tab with it, as its tabs are private; the S24's user took it for one on 2026-11-27, its
  log saying *browser closes: 300s in the background* and Android recording no crash. encriox keeps its tabs, sealed.
  A notification left behind, saying it closed and why, is the user's to decide (W27).

Found 2026-11-28, fixed (W33):

- ~~**S3 — A crash is followed by a second**, where the foreground service was started: Android starts it again in a
  process with no window, and ends that process when it does not go into the foreground.~~ Fixed: it goes into the
  foreground and stops (patch 0014). Read in the log, not seen again on demand.

What the records left open, the study's *Open questions* included, is in `docs/decisions/open-questions.md`.
