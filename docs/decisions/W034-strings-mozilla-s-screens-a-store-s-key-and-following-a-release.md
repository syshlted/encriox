# W34 — The strings that name Firefox as the app say encriox, Mozilla's screens go, a sealed store's key is changed at the user's word, and a script follows each release

*2026-11-29 · built and measured on the user's word ("OK let's try to finish 1 through 6. Fix any bugs in the session.
Commit the changes as you go."), the six tasks of W33's list that need no one present: the commits, Firefox's strings,
the script that follows each release, what else reaches Mozilla, changing a sealed database's key (W22), and the Mozilla
drafts; then the series on Firefox 162.0b3 ("Let's build against the new version as well. How difficult is it to fold
upstream updates into encriox? Can it be scripted?"). On the G6 alone. Committed 2026-11-30, with W32's and W33's,
once the key was at hand ("gpg key is unlocked if you need to sign the commits."). **Flagged for veto on twelve points**
(below), **7, 11 and 12 confirmed 2026-12-06, and 6, 8 and 9 answered by W36**.*

#### What was built

- **Patch 0026, the strings that name Firefox as the app** (`ROADMAP.md`, item 6, the branding): the trust panel's
  "%s is on guard", the onboarding's notifications card, the search settings' heading, and the default-browser card and
  notification Fenix's own messages bring say encriox, in every locale, French's, Catalan's and Hungarian's with the
  article a name beginning with a vowel takes. A translation that inflects the name, Polish's *Firefoksem*, or writes it
  in another script, is removed for those strings, and English shown: 406 translations changed, 22 removed. The heading
  *Address bar - Firefox Suggest* is the address bar's alone, in 90 locales. The hundreds of strings left that name
  Firefox belong to screens no one reaches in encriox, the account's, Labs', the studies', or to none.
- **Patch 0027, Mozilla's screens, and what reaches Mozilla at the user's word** (W17's decision 3): *Page summaries*,
  which sends a page's text to Mozilla's language model service, off in every channel and its secret toggle gone, as
  *Listen to Page* is (W33); *Report broken site*, which sends ~~the page's address to webcompat.com~~ Mozilla a report
  of the page (amended by W36), gone from the menu; Settings' *Data collection*, telemetry, studies and marketing data,
  none of which reaches Mozilla (W32), gone, and from Settings' search; the onboarding's first card, Mozilla's terms of
  use and privacy notice, with a line saying Firefox sends Mozilla data, and its card asking for marketing data, gone; a
  tab's crash page's box to send Mozilla the report; the notification channel for tabs sent from other Firefox devices;
  and the About screen's links to Firefox's release notes, its support, Mozilla's privacy notice and Firefox's rights;
  and Firefox Suggest, in every channel (below). *AI controls* stays: it is the switches that block the rest, kept in
  the app.
- **Patch 0028, a sealed store's key changed at the user's word** (W22, decision 2): Settings' *Change the keys of saved
  data* asks, and closes the browser; at the next start, before each store opens it, places', the logins' and
  autofill's databases are each written again, every page, under the key of their next count, `encriox places 1
  database` after `encriox places database`, and the user is told of each. obfsvfs's `rekey` copies the database with
  SQLite's backup into a file sealed under the new key, synced, which takes its place as a repair's copy does (W28), so
  that a change stopped part way is finished at the next check or was never begun; a check that finds the database
  under another key tries its next count's once, for a change stopped once the new file was in place and before its
  count was kept. One that fails leaves the database as it was, and says so.
- **Patch 0025's fix** (W33): Settings' search found *Firefox Labs*, hidden since W33.
- **`scripts/follow`** (W9, decision 3): the newest release tag, or the one `-t` names; the series applied on the
  release it was written for, then rebased onto the new one, git merging each patch three ways; the new one named in
  `firefox-release` and the series written out into `patches/`; built and tested, the debug build installed on each
  phone named and `check-plaintext` run there. It stops at the first thing it cannot do, and takes its directory up
  again where it stopped. **`scripts/test-follow`** tests it on a repository of its own, a release whose change is one
  line from a patch's and one that conflicts with it: passed, 2026-11-30, and failed against a `follow` that names no
  release. **`scripts/build test`** runs the series' unit tests and reads their results.
  **`scripts/check-rekey`**, encriox's own check of patch 0028 on a phone. The spike's `bindings` takes `OBJDIR`, as
  encriox's series builds into `obj-encriox`.
- **The Mozilla drafts** (`ROADMAP.md`, item 5): `upstream/lockstore-stores-after-kek-move` ported to `main` with
  gtests; a test for each of `upstream/quotamanager-encrypted-origin` (a gtest),
  `upstream/lockstore-wal-after-secure-delete` (a Rust test), `upstream/ac-stores-wait-on-themselves` (Android
  Components' unit tests) and `upstream/geckoview-prompt-password` (a GeckoView device test).

#### Measured (2026-11-29)

- **obfsvfs's tests, 28**, on this machine (`check-obfsvfs-host`): the 25 before, and the key change's three: every
  page written again under the new key, none the same as before, the log's rows with them; a change under another key
  or of a damaged database refused, nothing changed; and one stopped once its copy was whole finished at the next check.
  The first two failed first, and found the first bug below.
- **On the G6**, the debug build: `check-plaintext` passed, the page's marker in no file and five Room images sealed;
  `check-rekey` passed twice: Settings' change asked, the browser closed in under a second, and at the next start each
  of the three databases checked under its count's key, written again under the next's, every file's digest changed,
  each store's count one more, the user told of each, the page still in History, and the start after changing nothing.
  The second run changed keys the first had made. Every page of Settings, the search settings, About and a page's menu
  and its *More* read through `uiautomator`: no line names Firefox or Mozilla but About's own, *Report broken site*,
  *Summarize page*, *Data collection* and Suggest's rows gone, About's links to Mozilla gone and its licences kept. The
  onboarding was not seen: it shows at a first start alone, and the G6's profile was kept.
- **The next release, on Firefox 162.0b3**, a beta two weeks on, the first measure of W9's flag 1. With `follow -t`,
  the clone in about 20 minutes, then the first patch's commit refused, as the checkout's commits are signed and no key
  was at hand (flag 12). Applied with `git apply`, 4 of the 19 committed patches stopped at a hunk each, 0008, 0012,
  0014 and 0015; merged three ways from 161.0, as `follow` now rebases, 2 did: 0008, whose release manifest 162 had
  changed and encriox deletes, and 0015, whose block of Fenix's key preferences 162 had rewritten and encriox deletes.
  W32's to W34's nine patches, merged as one, conflicted in 4 of their 169 files: Fenix's old main menu, which 162
  deletes, encriox's change to it with it; the new menu's two configurations, where 162 names each section, and the
  one left holding Settings alone loses its name, *Accounts and settings*, which a screen reader reads before it; and
  the account settings, where 162 adds a sign-in promo for a Mozilla account, on in the debug build, which encriox
  hides too. The six took about 15 minutes of a person's; nothing else in 162 names Firefox in a string of its own. In
  162 Fenix keeps in the clear, on every channel, what `SecureAbove22Preferences` encrypted, migrating it; encriox seals
  it (patch 0015). Gecko built in 75 minutes, mach's state and toolchains 162's own; then Gradle refused Fenix,
  encri-api's AGP 9.4.1 beside Fenix's 9.5.1 (*Found, not fixed*). Against a copy of encri-api at the pin with AGP
  9.5.1, Fenix built in 7 minutes; the bindings came out of the megazord as merged; obfsvfs's 28 tests and the series'
  248 unit tests passed; and on the G6, over 161's profile and its History, `check-plaintext` passed, `check-rekey`
  passed once its read of History was fixed (below), and no screen read names Firefox or Mozilla but About's own.
- **The drafts on `main`**, a desktop build at `bb52b0d272` with every draft: QuotaManager's gtest and the KEK move's
  four pass, with Lockstore's own 62, and lockstore_rs's 161 Rust tests, the WAL draft's among them. Without its fix,
  QuotaManager's fails, the origin read back as plaintext, and the WAL draft's, the `-wal` holding the value; the KEK
  move's call what its fix adds, and the first of them asks for the key as the cache did, and finds it gone. On an
  artifact build of `main` for Android, the Android Components' three pass, with their classes' 28 others, and fail
  without the fix, each storage waiting on itself; GeckoView's passes on the G6, and fails without its fix,
  *this._promptUsernameAndPassword is not a function*. Every draft's test fails without its fix but the KEK move's.

#### Found and fixed

1. **`VACUUM INTO` cannot write a database obfsvfs seals**: obfsvfs shows SQLite a new, empty file as a sealed
   database's header, its page size and reserved bytes, which SQLite then takes as fixed, and refuses `VACUUM`'s own
   setting of them, as *out of memory*. SQLite's backup copies into it page for page instead. Found by the tests.
2. **A change to a component's UDL fails Fenix's build** until its Kotlin bindings, checked into Firefox's tree, are
   generated again: the spike's `bindings` does it, and takes encriox's objdir now. A trap paid for again (brief).
3. **Settings' search found Firefox Labs**, hidden in Settings since W33 (patch 0025).
4. **`follow` said the series did not apply** where its first commit had failed for want of the signing key: it says
   that `fetch` stopped, and where to look.
5. **Firefox Suggest is on in the debug build and Nightly**, and its online suggestions ask Mozilla's Merino with what
   is typed, which W32 left: off in every channel (patch 0027), with the search settings' *Suggestions from Mozilla*.
   Found reading the screen.
6. **The search settings offered to search synced tabs**, of which there are none (patch 0027).
7. **`check-rekey` failed a change that had worked**, then a start that had worked: the G6's log buffer, full, loses
   the busiest app's lines first, the browser's, *chatty … expire 503 lines*. It reads the counts the browser kept, and
   empties the buffer before each start (brief).
8. **`follow` again did nothing after a stop**: it named the new release in `firefox-release` before fetching, so a
   second run found it named, and stopped as though done. It names it once the series is rebased, and takes its
   directory up where it stopped. Found reading it again, and tested by `test-follow`.
9. **`follow` applied the series to the new release with `git am`**, which stops at each hunk whose context moved: it
   applies it to the old one, where it applies as it is, and rebases it, 2 of 19 patches stopping on 162.0b3, not 4.
10. **`check-rekey` failed a change that had worked, on 162**: uiautomator found no window for seconds while History
    drew, *null root node*, and the check read it once. It tries again, as its other reads do.
11. **`test-follow` passed whatever failed**: each check was `condition && ok`, which `set -e` lets fail unseen, and the
    run still ended *all passed*. Each fails the test now. Found before its first run.

None is Mozilla's, so no branch is drafted for them.

#### Found, not fixed

- **On Linux with an NSS of its own, every Lockstore gtest fails**, Mozilla's as the drafts': nss-rs, under Gecko,
  loads freebl by its bare name before NSS is up, finds the system's, 3.110 on this machine's Debian 13 where the
  tree's is 3.134, and softoken fails to start. With the tree's `dist/bin` first in `LD_LIBRARY_PATH`, they pass.
  Mozilla's, in nss-rs, and not encriox's, Android having no NSS of its own. Whether it reaches a shipped Firefox,
  where NSS is mostly up first, was not looked into, so nothing is drafted (`ROADMAP.md`, item 5).
- **encri-api's AGP must be Fenix's**: patch 0013 builds encri-api inside Fenix's Gradle build, and AGP refuses two of
  its versions in one build. 162's Fenix has 9.5.1 and the suite 9.4.1, encri's: encriox cannot move to 162 until the
  suite's AGP follows Firefox's, which raises it every few releases, or encriox builds encri-client in a Gradle run of
  its own, with encri-api's toolchain, for Fenix to take as a library, or encri-api takes the version of a build that
  includes it. The user's to say; encri-api at the pin builds on 9.5.1, and encriox reached the vault through it.

#### Flagged for veto

1. **All three stores' keys change at once**, at the next start, the browser closing at the user's word: no store's
   alone, and none while it is open. The tabs' and the eight Room databases' sealed images keep theirs (W32, W33):
   W22 asked it of the sealed databases.
2. **Each store's count is kept in the app's preferences in the clear**, `encriox_stores.xml`: it says how many times
   the keys were changed, and nothing of them.
3. **A change that fails is not tried again** until the user asks again; the database is as it was, under its old key.
4. **What the old key opened stays readable under it**, a copy of the old file, or the flash's blocks of it, as W22
   says: the change protects what is written after.
5. **A translation that writes Firefox otherwise falls back to English** for those strings, 22 of 428.
6. **The onboarding has no terms or privacy notice**, Mozilla's being gone and encriox having none of its own yet.
   **Answered 2026-12-07 (W36)**: a notice of encriox's own, on its site; linking it from the app is owed.
7. **Data collection is gone**: telemetry cannot be turned on, as nothing would reach Mozilla anyway (W32).
   **Confirmed 2026-12-06** ("Leave telemetry disabled."): the user wants no analytics from encriox, Google Play's
   counts of installs aside.
8. **The About screen links nowhere for support or privacy**, Mozilla's pages gone, encriox's not yet written.
   **Answered 2026-12-07 (W36)**: its site's notice and GitHub's issues; linking them from the app is owed.
9. **Report broken site is gone**, webcompat.com being a third party at the user's word. **Answered 2026-12-07
   (W36)**: it stays gone, its report being Mozilla's telemetry, which encriox sends nowhere (flagged there).
10. **AI controls stays**, the switches being local; **Google Lens stays as Fenix has it**, on in the debug build
    alone, sending an image to Google at the user's word.
11. **about:support names the app Fennec**, the build's base name, which changing may move the profile; untouched.
    **Confirmed 2026-12-06** ("Leave it as 'fennec' because that's how it should report its compatibility.").
12. **`follow` needs the signing key at hand**, as the checkout's commits are signed: whether those commits, which
    never leave the machine as commits, need it is the user's to say. Until then it runs by hand. **Confirmed
    2026-12-06**: every commit is signed, in any repository, published or not ("I want to sign all commits, even if
    the repositories are internal-only or not."), so `follow` runs by hand, with the key unlocked.

#### Owed

- `follow` run through on the next release; encri-api's AGP (above).
- Fenix's own unit tests these patches change the answers of, `SettingsSearchProviderRegistrationTest` among them, are
  not the series' and were not run.
- The icons.

<!-- amendments: generated by scripts/docs/decision-index.py; do not edit -->

## Amended since, as recorded in `amendments.md`

- **W34's account of Report broken site** (2026-12-07, W36): it sends Mozilla Glean's `broken-site-report` ping,
  the page's address, the user's description, the browser's add-ons and tracking protection's state among it, and
  only its *Send more info* opens webcompat.com, whose form files a public issue on GitHub. W34 said it sent the
  page's address to webcompat.com.

<!-- /amendments -->
