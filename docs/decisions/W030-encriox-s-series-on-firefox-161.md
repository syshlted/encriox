# W30 — encriox's series moves onto Firefox 161.0, with a build type and a package of its own, its Gecko prefs as defaults, its name, and the spikes' patches that are encriox's

*2026-11-26 · built on the user's word ("OK let's try to complete what we can of the first 4 steps you outlined"):
`ROADMAP.md`'s item 6, the repository and the build, and the spikes' patches that are encriox's. **Flagged for veto
on seven points** (below).*

#### What was done

- **The newest release, 161.0** (W9, flag 1: the first measure of a rebase's cost). `firefox-release` names
  `FIREFOX_161_0_RELEASE`, `9c70d5d4…`. The clone took 11 minutes; the seven patches of 160's series applied to it
  with `git am`, unchanged, in 41 seconds, and obfsvfs's 25 host tests passed on its vendored crates.
- **A build type and a package of encriox's own** (patch 0008): Fenix's release type made encriox's,
  `com.systemhalted.encriox`, without Firefox's `sharedUserId`, its deep links under `encriox:`; the debug type
  `com.systemhalted.encriox.debug`. `scripts/build <checkout> release` builds it unsigned, for the key machine
  (encri D141); `debug` is the default.
- **Gecko's prefs as the build's defaults** (0010, 0011): SQLite encryption on in the YAML and unlocked, so that the
  launch guard and the session agree (stage 2's 0002 and 0004); Lockstore's other two switches, a private tab's media
  in memory, and no login offered from a private tab, in `geckoview-prefs.js`. No config file is read.
- **The spikes' patches that are encriox's**, rewritten without the gate and its settings, which stay in the spikes
  with the loopback server, every tab private, the benches, the key check's own database and the StrictMode that
  never kills:
  - 0009 QuotaManager recording an origin's encryption (stage 2's 0001);
  - 0012 the embedder's secret for the profile's keys, every store following it, Lockstore's log truncated (stage 2's
    0005, 0007, 0009);
  - 0013 encri-api's client from source into Fenix, minSdk 27 (stage 1's 0001, stage 2's 0003), at the commit
    `config/encri-api.pin` names; `scripts/build` passes the checkout, `ENCRI_API_DIR` or `../encri-api`, and warns
    when it is not at the pin (`scripts/ci/encri-api`, the companions');
  - 0014 the key in the vault as `.encriox.key` (W10), the unlock at start, Gecko's secret, the close at a lock, and
    the foreground service from the first window with its close after five minutes (stage 1's 0010, 0016; stage 2's
    0006, 0010, 0012; stage 3's 0019, 0020; W31);
  - 0015 the logins' and the cards' keys sealed with encriox's key, and the stores' wait on themselves fixed (stage
    1's 0015, 0017 to 0019);
  - 0016 places', the logins' and autofill's database keys, and the prompt at start (stage 3's 0004, 0013 to 0017);
  - 0017 downloads into the vault, whole or not at all (stage 1's 0003, 0008, 0020);
  - 0018 a private tab's thumbnail in memory (stage 1's 0013, 0014).
- **Its name** (0019): encriox in Fenix's app name, *encriox debug* for the debug type, and in Gecko's unofficial
  brand. Only the names.
- **Five branches for Mozilla**, `upstream/<slug>` in this repository, each a patch against Firefox's `main` or the
  spike's for reference, and a draft of its bug: QuotaManager's (0009's), Lockstore's write-ahead log (0012's),
  the stores' keys after a KEK move (0012's, its port to `main` owed), Android Components' stores waiting on
  themselves (0015's), and GeckoView's `promptPassword`, found in `main`'s source, which no patch here carries.
  Nothing is filed: who files them is the user's (`ROADMAP.md`, item 5).

#### Measured (2026-11-26 and 27, this machine and the G6)

- **Every prefix of the series built**, the release alone first, in 80 minutes; then, in minutes, 6, 4, 1, 4, 3, 3
  and 1 for the first seven, 2 for the build type, 3 for QuotaManager's fix, 7 for the YAML's change, 2 for the
  prefs, and 10 for the embedder's secret. The seven from 0013 on were at first all refused by AGP's incremental merge
  of Java resources, *Unknown file: com/sun/jna/darwin-x86-64/libjnidispatch.jnilib*, once encri-client had changed
  Fenix's classpath, though prefix 8's APK held that same file: with the merge's state removed, they built, in 3, then
  1 each, and 2 for the tip. `scripts/build` removes that state before each Gradle run. So a release's rebase cost
  41 seconds of `git am` and the builds, nothing to resolve, here: a measure of one release, not of the next.
- **The APKs**: from 0008 on `com.systemhalted.encriox.debug`, with no `sharedUserId`; at the tip labelled *encriox
  debug*. **The release type** at the tip, `scripts/build <checkout> release`, in 14 minutes, 13 of them Gradle's and
  R8's: `com.systemhalted.encriox`, labelled *encriox*, not debuggable, no `sharedUserId`, unsigned, 129 MB for
  arm64. Its version is still Fenix's, *161.0-release* and a code from the build's time, which W17's decision 5 is to
  change with the About screen's line.
- **The tip on the G6**, installed beside the spike: its first window started the foreground service before the key
  came; Gecko asked for its secret, and with the vault not open to it encri's consent asked *Allow encriox debug to
  reach your vault?*; let into the test vault's one folder, the vault opened to it and Gecko had its secret; places',
  the logins' and autofill's databases were made sealed, 8 KiB pages with 32 reserved bytes. A page loaded,
  `https://example.org/`: its address in none of the three databases or their logs, and in Fenix's saved tabs,
  `mozilla_components_session_storage_gecko.json`, which is Fenix's records of pages, still owed, and in Gecko's
  startup cache of scripts, unread.

#### Flagged for veto

1. **Fenix's release type made encriox's**, rather than a type of its own beside it: Fenix keys its version codes,
   Nimbus and its release channel on the type's name.
2. **The download writer always writes into the vault**: the spike's switch to Fenix's own writer, for its
   measurements, is gone, and so are its timings and the file's name in the log.
3. **Fenix's unused secure preferences deleted**, the logins' and cards' keys being in encriox's store.
4. **Gecko's unofficial brand renamed in place**, rather than a brand directory of encriox's own, so that the
   mozconfig, which every prefix shares, names none. **The vendor stays Mozilla** in it.
5. **Only the names branded**: the icons, the alternative icons and the strings that name Firefox or Mozilla's
   services, in every locale, are owed. The icons need a design, which is the user's; most of the strings go with
   the services W17's decision 3 turns off.
6. **The G6's encriox debug let into the test vault's one folder**, `encri import 2026-11-24`, as the spike was on the
   user's word, beside the spike's `encriox.key`.
7. **The upstream branches in this repository**, as patches and drafts, not as branches of a Firefox checkout, which
   has no remote.

#### Owed

- The rest of item 6: Fenix's records of pages, Mozilla's services off, a key that does not open the profile, the
  About screen and the version, and the checks; then the first usable build, signed, on the S9, the A20 and the S24.
- A run of the series' build through the spikes' checks, on the phones.
