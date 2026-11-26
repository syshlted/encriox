---
paths:
  - "scripts/spike/**"
---

# The spikes — component brief

`scripts/spike/stage-1/`: Fenix at a Firefox release, built with Gradle against the GeckoView Mozilla published, with
the patches in `patches/` on top, and the scripts that fetch, build and measure it on the phones (W1, W4). It is a
throwaway, and nothing it builds ships. Its `README.md` says how to build it and run it. `scripts/spike/stage-2/` runs
stage 1's app with Lockstore's switches on, and checks what they cover and whether a profile opens again (W12). It
builds its own Gecko, from stage 1's checkout with `patches/` of its own on top, on the drive for large builds (W13),
in which the profile's keys are kept under a secret from the vault's key, and checks what each store does when that
key is locked (W14), which does not start without the vault (W15), and what its encryption of SQLite costs (W16).
`scripts/spike/stage-3/` builds stage 2's with application-services in Firefox's own tree, and seals places', the
logins' and autofill's databases through an obfsvfs of application-services' own, with keys from the vault's (W21),
and asks the user at start about one that does not open (W25). encriox's own series carries stage 3's sealing
(`encriox.md`, W26). This brief is level 1; full records are in `docs/decisions/`.

## Rules that hold here

- **The package is `com.systemhalted.encri.browser.spike`, on test phones alone, never published** (W1, flag 1). The
  phones are the ones holding encri's test vaults; the S24 only with its owner's word (`AGENTS.md`, *Hazards*).
- **The patches are the source.** Change them by committing on the checkout's `encriox-spike-stage-1` branch, or
  stage 2's on `encriox-spike-stage-2` over it, and writing them out again with `git format-patch` (each stage's
  `README.md`). Never edit a `.patch` by hand. A fix is a patch of its own on top, so that what each measurement ran is
  a prefix of the series.
- **Mozilla's toolchain, not the suite's.** Gradle runs on Mozilla's JDK 17 and its SDK under `~/.mozbuild`
  (`README.md`), so the suite's JDK 21 and SDK, which are encri's toolchain, are left as they are. Stage 2's mach state,
  with the clang, NDK and JDK it bootstraps and Mozilla's CI Rust, is beside its checkout on the drive for large builds
  (W13, flag 2). Both builds include `../encri-api` from source, so it is still one Gradle invocation at a time in the
  whole suite.
- **A new source file begins with Exhibit A's notice** (W2, flag 1), as Mozilla's own do.
- **A download into the vault is whole or not there.** encri saves what a writer finishes (encri-api L11), and `write`
  replaces a document whole, so the writer abandons any copy that stopped short: one that ended before the length
  the response promised, and one whose download was paused or cancelled, which ends the copy as the end of the
  response does (W4, W5). Such a download shows as what stopped it, never as failed, and *Resume* starts it from the
  start (W19).
- **The browser's key is never written over, and nothing answers "none" without it** (W6). `encriox.key` is read,
  or made where there is none and read back; one of the wrong length, two of the name, or one that does not read back
  are refused. A store of keys that cannot be read yet waits in `awaitReady()` or throws, never answers that nothing
  is stored: a key manager told its key is gone makes a new one, and what the old one sealed is wiped. Only a value
  the vault's key cannot open is answered as gone, as Fenix answers one Keystore cannot (W6, flag 2).
- **A profile's SQLite switch is set when the profile is made**, so stage 2 starts each run from `fresh-profile`, and
  going back to stage 1 does too. `check-plaintext` refuses a config whose SQLite switch disagrees with the profile.
- **A profile is checked by starting it again**, not by the marker search alone: site storage held no marker and still
  could not be read at the next start (W12). `check-lockstore` always reads back in a second process.
- **Stage 2's build encrypts every profile unless its config says otherwise** (W13, flag 1), and stage 1's scripts run
  with stage 1's config. After a round of stage 2, each phone gets a fresh profile, stage 1's APK and stage 1's config
  again (W13, flag 3).
- **A key that is there and locked is kept, never replaced** (W14). A store reads its key under whichever KEK wraps
  it; one it cannot unwrap because the KEK is locked fails its open as access denied, which no consumer takes for
  corruption. Lockstore reports a locked key and a missing one alike, so a store tells them apart by asking whether
  the key exists. Deleting a key truncates Lockstore's write-ahead log, or the key is still on disk.
- **Stage 2's Gecko waits at startup for the app's answer**, on Gecko's own thread: the secret, an HMAC of the vault's
  key (W14). The app's main thread is never held, because encri-client's binding answers there. With the vault
  locked, encri's unlock comes up, and if the vault stays shut the app ends before Gecko opens anything of the
  profile (W15). Only the gate's `kek withhold` starts Gecko locked. The gate's `kek` setting is read by the next
  start, and the gate's own start may already have read the old one: set it, then stop the app, before a fresh
  profile or a measured start.
- **The browser closes at a lock** (W17, W20, patch 0012): when the vault's key is dropped, its windows go, out of
  the recent apps, and Gecko shuts down while it still holds the profile's keys, then the process ends. Nothing locks
  Gecko's keys mid-session but the gate's `--es profile lock`, which measures what a locked session does (W14).
- **A test vault whose passphrase is on file may be locked**, and wiped if it does not open again (W15, the user's
  word); `check-unlock` types the passphrase into encri's screen and never prints it. Not the G6's, which does not
  open and would need its owner's screen lock again, nor the S24's.
- **Stage 3 seals application-services' three databases, and a sealed open refuses one in the clear** (W21): stage
  1's and stage 2's builds keep places', the logins' and autofill's in the clear, so `check-sealed` deletes them first,
  and a phone going back from stage 3 has them deleted (`stage-3/README.md`). A database's key never goes into its
  name: rusqlite puts the name into the message of an open that fails, which reaches the log and the error reporter.
  obfsvfs keeps the key, and the name carries a handle.
- **A sealed page that does not open is an I/O error, never a corrupt database** (W21): places and autofill delete a
  database SQLite finds corrupt, which is W14's rule broken by another road. **A key not the database's is refused at
  the open**, `SQLITE_AUTH`, *authorization denied*, told by the check of its key each page carries, and never taken
  for damage; under its own key a torn frame ends the log, and a damaged page is *disk I/O error* (W24).
- **A sealed database that does not open is the user's to repair, delete or keep, asked at start** (W25): each
  store's key waits for its database to be read through, and a store the user kept is refused its key that session,
  as a failed open of its own would be, so that nothing opens it: a failed open's close checkpoints its log into the
  damaged file. One under another key is never offered for deletion. Nothing is deleted unasked.
- **Measure from the phone's own loopback**, never over Wi-Fi: the A20's link ran at 0.4 MB/s (W4, *Rejected*).
- **A script fails loudly.** A step that did not happen stops the run with a message; it never leaves a line out of
  the results or carries on under the wrong label.

## Traps already paid for

- The debug build died of StrictMode violations on the G6, in LG's framework and in Android Components, before any of
  the spike's code ran. A debug build logs them and is never killed (patches 0004, 0006; W4, flag 2).
- `InetAddress.getLoopbackAddress()` is `::1` on Android, so Gecko was refused at `127.0.0.1` (patch 0005).
- The control run of `check-plaintext` found nothing at first: the page was cacheable, so a run loaded the first run's
  marker, and ten seconds after going home a normal session's stores were not on disk yet (W4).
- `am start -W` waits forever on the gate, which finishes without drawing.
- Under `set -u`, dash stops an `EXIT` trap at an unset variable, and nothing after it runs: `check-plaintext` left
  its temporary directory and its `adb reverse` behind whenever it ended before its server started (2026-11-15).
- A pause or a cancel ends Android Components' copy loop just as the end of the response does, and the writer sees
  only that the block returned. Where the response gave no length, a stopped download was saved into the vault cut
  short; and *Try again* from the notification asked for the rest, which the vault cannot take (W5, patch 0008).
- **Android Components marks failed any download whose writer throws**, over the paused or cancelled the user asked
  for, and *Resume* fails where `Download/` has no partial file, which the vault's writer never leaves (W19, patch
  0020).
- An exception uncaught on one of the loopback server's threads kills the app. A download paused or cancelled closes
  its end of the socket, which the server's write throws on (W5, patch 0007).
- A setting saved with `apply()` is lost if the app is stopped a moment later. The gate's private setting was, on the
  S9, so the control session ran privately and found nothing (W5, patch 0012).
- A session outlives a lock: a held one is asked before it is trusted (W5, patch 0010).
- Android Components' logins and autofill stores waited on themselves for good once their key was lost, or new over an
  existing logins database: recovery went through `getStorage()`, which awaits the deferred that was recovering. The
  S9's old canaries set it off when the keys moved to the vault's (W6, patch 0018).
- `am start -W` waits for good while the screen is off behind the lock screen: `check-plaintext` did on the A20 (W6).
  Its lock screen is not secure, so `input keyevent KEYCODE_WAKEUP` then `wm dismiss-keyguard` wakes it.
- SharedPreferences' XML writes `"` as `&quot;`, so a search for a key in the clear looks for both (`check-keys`).
- **Fenix warms its four stores up at every start**, the gate's too, each opening its database under its own key, and
  an open after the app was stopped rebuilds a log's index, `-shm`. A check that a refused open changed nothing
  compares the databases and their logs, not their indexes (W24).
- **A places writer's own `close()` does nothing while its `PlacesApi` is open**: close the API, then the writer, and
  SQLite's last close checkpoints the log into the database and deletes it (W24).
- **Cargo takes a vendored crate as it was built last, by its version alone**: a patch to libsqlite3-sys's build
  script, for `sqlite_dbpage`, reached neither the host's build nor the objdir's until the crate's build was removed,
  and every repair failed, *no such table: sqlite_dbpage* (W25). `check-obfsvfs-host` removes its own each run;
  `stage-3/README.md` says how for an objdir.
- **libsqlite3-sys turns foreign keys on by default**, and SQLite's recovery turns them off inside its transaction,
  where the pragma does nothing: its copy of places failed, *FOREIGN KEY constraint failed*. The repair turns them
  off first (W25).
- **A tap on a question while its window comes up is lost**, and a check that taps again may hit the next question's
  button where the last one's was: on the G6, Delete. The prompt's buttons take no tap for its first second, and
  `check-stores` taps again only while no answer is logged and the same question is shown (W25).
- **A uiautomator dump that fails leaves the last one's file**, which reads as the screen now: `check-stores` read a
  question from a process it had stopped. Delete the file before each dump.
- **Damage to a frame of a log is read as a tear** (W24, flag 4): the log ends there, and every commit after it is
  lost. Places' page 1 is in most commits' frames, so damage to it in the log lost the log; a check that damages a
  page deep in a database picks one with no copy in its log (`check-stores`).
- **Never lock a vault you cannot open again.** The G6's, locked to measure patch 0010, refused the passphrase on file
  though the keys typed were the file's; it waits for its owner. The A20's is passphrase-only (W5).
- LG's framework logs every key event on the G6, so a passphrase typed there over adb is in its log until `logcat -c`.
- **Lockstore's SQLite switch is locked off** at 160 (`all.js`), and a default pref from the config cannot change it.
  Nothing says so: the switch is simply off (W12).
- Gecko refuses a profile whose SQLite encryption disagrees with the switch, and on Android only logs "Profile
  encryption state does not match launching build." and stops: the page never draws.
- QuotaManager can record an encrypted origin as plaintext, flags `0x7` in its `.metadata-v2` where `0x10` is the
  encrypted bit, and then cannot read its site storage at the next start, nor any site's (W12). `check-lockstore`
  prints each origin's flags. Stage 2's patch 0001 fixes it (W13). A persistent origin, such as `chrome`, is always
  recorded plaintext: QuotaManager encrypts best-effort origins only.
- **Gecko's launch guard reads the SQLite switch before any pref is loaded**, in `XRE_mainStartup`, before XPCOM: it
  sees the build's default and nothing else. With the switch unlocked and turned on by the config, the gate's start
  encrypted the S9's profile and the marker page's start was refused (W13). Stage 2's patch 0004 turns it on by
  default.
- Fenix's own Gradle build never takes a local GeckoView: `:geckoview` is a project only of the checkout's root build,
  so stage 2 builds `fenix:assembleDebug` there (W13, patch 0003).
- Configure bootstraps Rust only in Mozilla's automation, and the machine has none: "Rust compiler not found". Stage
  2's `build` fetches Mozilla's `linux64-rust-android` (W13). Configure also bootstraps its own JDK into mach's state
  and uses it, whatever `JAVA_HOME` says.
- mach keeps the build ID across incremental builds, so `compatibility.ini`'s `LastVersion` tells stage 2's Gecko from
  the published one, not one of stage 2's builds from another. An incremental package grew the APK from 170 MB to
  239 MB, with the same `libxul.so`.
- Copying the whole profile off the A20 over Wi-Fi took more than ten minutes, so `check-lockstore` reads each file's
  first 24 bytes on the phone. The G6's toybox `dd` refuses `conv=notrunc`, so a byte is changed by writing the whole
  file through `run-as … sh -c 'cat > …'`.
- **Lockstore's stores asked for their keys under the KEK they made them under, by name** (W14). Moved under the
  profile's password KEK, they could not be found: every SQLite open failed, the cookie store moved `cookies.sqlite`
  aside as corrupt, and the HTTP cache deleted its key and made one again under a LocalKey. Stage 2's patch 0007.
- **The cookie store moves its database aside for any open failure** but `NS_ERROR_FILE_ACCESS_DENIED` and a full
  disk, and Lockstore's `NS_ERROR_NOT_AVAILABLE` reaches it as `NS_ERROR_FAILURE`. The HTTP cache, with no key, would
  truncate an entry it reads and its index rebuild deletes one: a locked session leaves the disk cache alone (W14).
- **A deleted LocalKey stayed in `lockstore.keys.sqlite-wal`**, `kek_bytes` and all, 83 copies on the S9, though the
  database held none: SQLite's log keeps each page as it was written (W14, patch 0009). `check-kek` scans both files.
- **A start of the gate starts Gecko**, which asks for the secret before the gate has set `kek`. On the A20 it also met
  the profile stage 1's build had left, which Gecko's launch guard refused, and Fenix died of the shut-down runtime: a
  fresh profile comes before the first start (W14).
- A GeckoResult answers on the thread that asked, and a thread with no Looper cannot ask: the app follows the vault's
  key on the main thread (patch 0006).
- encri's screens refuse a screenshot, which comes back empty; `uiautomator dump` reads them. On the G6 a tap meant
  for encri's passphrase button reached *Unlock with fingerprint or screen lock*, which brought up the owner's
  pattern: Back out of it (W15).
- `monkey -p <package>` starts any of the app's launcher entries, and the debug build has two: it started
  LeakCanary's. `check-unlock` starts `.App`, the browser's own (W15).
- The A20's keyguard came back between two steps, and a page behind it never opened: `wake` retries until it has gone
  (W15).
- A URL with `&` given to `adb shell am start -d` is cut at the `&` by the phone's shell, which runs the rest as a
  command: quote it again (2026-11-18).
- `Cu.now()` is gone at 160: a module of Gecko's times itself with `ChromeUtils.now()` (patch 0011).
- **The SQLite switch alone puts every database under the profile through obfsvfs**, a site's IndexedDB, local
  storage and Cache API too, with QuotaManager's switch off and the origin recorded plaintext. Comparing QuotaManager's
  switch on and off compared obfsvfs with obfsvfs; a plain side needs a build whose SQLite default is off (W16).
- mozStorage opens every database with `synchronous = OFF` on Android; each store sets its own (W16).
- **Local storage flushes a page's writes 5 seconds later**, and an origin's first flush makes its database (W15).
  ~~Whose key cannot be made while the profile's KEK is locked: a lock in between lost them.~~ Not so (W20): three
  runs with the lock at most 1.5 s after the write kept them, and the flush under locked keys made the database.
- **A page that writes every store sets its origin up before local storage flushes**: IndexedDB and the Cache API make
  the origin's directory and key when the page writes. `stage-1/site/ls.html`, served at `/ls`, writes local storage
  alone (W20).
- **Samsung's process manager kills encri in the background on the A20**, which locks the vault, and the browser then
  closes (W20): four times in eleven minutes, the phone's memory reported low, while the browser sat at the home
  screen. `adb logcat -b events` names it: `am_kill … com.systemhalted.encri … Chimera`. A settle keeps the browser in
  front, so that encri stays bound to a foreground app.
- **The A20 starts the browser again by itself** a few seconds after it closes: Samsung's predictive launch
  (`Start proc … for mllaunch`) and WorkManager's scheduled jobs. Such a start waits at the locked vault before Gecko
  opens anything (W15), so a check follows the session's processes by id, not the package's (W20).
- **Gecko's crash helper outlives the browser** by 16 to 43 seconds after a close, and the system restarts it for a
  new start. It holds no page and no key (W20).
- **mach hides a build's output from an agent**: it sees `CLAUDECODE` and prints warnings and errors alone, so a
  failed Gradle step shows as `recurse_android-archive-geckoview` and nothing more. The whole output is in the objdir's
  `.mozbuild/logs/build/build_log_*.log` (W21).
- **application-services' Kotlin bindings are checked into Firefox's tree**, under
  `toolkit/components/uniffi-bindgen-gecko-js/android/components/`, and not generated by the build: a UDL change fails
  Gradle at the component's `compileReleaseKotlin`, after mach has built the megazord. `stage-3/bindings` generates
  them from that megazord with Mozilla's own bindgen (W21).
- **The app's directory reaches SQLite under two names**, `/data/user/0/…` from the logins' store and `/data/data/…`
  from places', which canonicalizes its path: a key looked up by path would miss (W21).
- **SQLite deletes a database's log at an open when the database's own file is empty**, whatever the key (W21).
- **Android 9 opens a new database in its compatibility WAL**, through its own `SQLiteDatabase`, and the header is
  written with the default 4 KiB pages before any pragma: the G6's bench made its `plain-8k` so. Out of WAL, a vacuum
  sets the page size (W21, stage 3's patch 0007).
- **`adb exec-out` has one stream**: tar's errors went into the archive, its exit status was lost, and a copy of the
  app's data cut short when WorkManager started the app on the S24 read as one with no marker in it. The checks copy
  through `stage-1/copy-data`, `adb shell -T`, which fails a copy that did not finish (W23).
- **Android 14 and later freeze a cached app's process**: the gate finishes at once, and the S24's bench stopped in
  its first run with nothing said. `bench-places` keeps the process unfrozen with `am unfreeze --sticky`, which
  changes no setting, and fails if it finds it frozen (W23). A lock may reach a frozen browser only once it is
  unfrozen: `stage-2/check-frozen` measured it on the S24 (W27), its keys kept through the lock until it was opened.
- **This machine's `awk` is mawk, which holds back what it reads from a pipe**: a filter following `adb logcat`
  through it saw a gate's answer late or never. `check-frozen` follows the log through `grep --line-buffered`.
- **Android 17 renames `dumpsys` fields**: the activity in front is `topResumedActivity`, not `mResumedActivity`,
  and a recent task's activity `mActivityComponent`, not `realActivity`. A check grepping the old names finds
  nothing there, and reads it as the browser not in front, or not in the recent apps.
- **Anything over the browser sends it to the background**: on the S24, an alarm's screen came up during
  `check-frozen`'s minute in front, and Android froze the browser before the home screen did. `check-frozen` requires
  the browser in front first.
- **With stage 3, the app's own start asks for the vault's key before the gate does**, for its databases' keys, and
  the gate then logs `key held` in a new process. `check-keys` looks for a key read in the process instead (W23).
- **The A20's vault locks while a long bench runs**, as Samsung's process manager kills encri in the background:
  check that the vault is open before a check that needs it. The S24's did too, twice, once at `lmkd`'s end of encri
  frozen in the background (W27).
- **Fenix asks to be the default browser** after 4 cold starts, through Android's role dialog over its page, at most 3
  times, 14 days apart (Nimbus's `default-browser-prompt`): a fresh profile's starts reach 4, and the dialog sends the
  browser to the background. On the owner's phone, the owner cancels it (W27).
- **Android refuses a foreground service started from the background**, `ForegroundServiceStartNotAllowedException`:
  stage 3's 0019 started its service when the vault's key came, which can be while encri's unlock is in front or
  before a gate's window, and on the S24 it was refused. 0020 starts it from the first window (W31).
- **The spike is "Firefox Fenix" in the recent apps**, Fenix's debug build's name: its owner closed it there taking
  it for another browser, mid-check (W31).
- **The phone's grep takes no `\|`**: a count through `adb shell` with one came back 0 (W31).
- **Under zsh, `$adb` holding `adb -s <serial>` is one word**, and the command is not found: a loop waiting on it
  waits for good. Scripts run under `sh`; at the prompt, write `${=adb}`.
- **The spike's private setting outlives a script**: `check-plaintext normal` leaves it off, and `check-unlock`
  relied on that, so with it on again every page was private, and nothing read back. `check-unlock` sets it off
  itself, and on at its end (W21).
- **A running shell script read from a file that is rewritten** goes on from its old offset in the new text: edit a
  script only once nothing runs it.
- After an install of the 239 MB APK, the A20 answered slowly for some minutes: the vault in 9.7 s, near the app's 10 s
  limit, and a page did not open in two minutes, where the run before had taken 1.8 s and opened every page (W14).

## Measured, not assumed

- **A private session left no page's marker on disk** on the G6 (W4), the S9 and the A20 (W5), where a normal one left
  it in 10, 9 and 11 files. A private tab's full-screen JPEG stayed in
  `no_backup/mozac_browser_thumbnails/private_thumbnails/` until the next start, on all three, until patch 0013 kept
  it in memory: none on disk since, on all three (W6).
- **The logins' and the cards' keys are sealed with the vault's key** (`check-keys`, W6): no marker and no key in the
  clear on the S9 and the A20, and logins asked for before the vault was open arrived after its key, 0.4 s later on the
  S9 and 1.8 s on the A20. On the G6, with its vault locked, they waited more than a minute and nothing was written.
- **64 MiB into the vault through Gecko**: 1.73–1.83 s on the G6, 0.99–1.13 s on the S9 and 1.84–2.29 s on the A20,
  against 0.56–0.73 s, 0.37–0.43 s and 0.76–1.35 s through Fenix's own writer (W4, W5). The vault's copy is as fast
  through Gecko as from memory on each, so encri's pipe sets the pace.
- **A download stopped part way leaves nothing in the vault, and *Try again* brings it whole**, with a length and
  without, on the G6, the S9 and the A20 (`check-stopped`, W5). **Since patch 0020 it shows as paused or cancelled,
  and *Resume* brings it whole**, with a length and without, on the A20; patch 0019's build showed each as failed
  (W19).
- A clean build took about 8 minutes after the artifact build's 6; a change to Fenix, about 10 seconds (W4). It costs
  about 20 GB of disk: the checkout, the objdir, `~/.gradle` and `~/.mozbuild` (W4's table).
- **GeckoView reads an explicit `configFilePath` whether or not the app is debuggable**: `GeckoRuntime` checks
  debuggability only to pick the default under `/data/local/tmp` (read in `GeckoRuntime.java` at Firefox 160,
  2026-11-15). Not measured in a release build.
- **Lockstore is in the published GeckoView 160**: its three prefs, `LockstoreStorageKeyProvider` and the obfuscating
  VFS are in the arm64 `libxul` (W5). With the switches on, a normal session's marker was in 4 or 5 files, not 9 to
  11: Fenix's saved tabs and history, the cookies' WAL and `serviceworker.txt` (W12). The HTTP cache's switch held,
  and its entries came back after a restart, on all three. Site storage's encrypted, and on the S9 and the G6 its
  origin was recorded as plaintext, flags `0x7`, so the next start could not read it; the A20's was recorded `0x13`
  and read back. The G6's flags set to `0x17` by hand read back all six stores. SQLite's switch took no effect.
- **With stage 2's Gecko all three switches work** on the G6, the S9 and the A20 (W13): every database in Gecko's
  profile encrypted but NSS's `cert9.db` and `key4.db` and Lockstore's `lockstore.keys.sqlite`; the test origin
  recorded `0x17`, `0x17` and `0x13`; all six stores read back at the next start; and the marker in 4 files, Fenix's
  saved tabs, its history and the history's WAL, and `serviceworker.txt`.
- **The vault's key keeps the profile's keys** with stage 2's patches 5 to 9 (W14), on the S9 and the A20: the profile
  opened again with all six stores and no key under a LocalKey; started without the secret, it read only the service
  worker, kept every file and key, and read all six back at the next start with it; locked mid-session, a new origin's
  cookie and HTTP cache entry were written and kept, and its site storage failed; the vault's key dropped and read again
  locked and unlocked Gecko's keys through the app. A profile made without the secret was moved under it at the next
  start, in 326–396 ms on the S9 and 757 ms on the A20, leaving no LocalKey in Lockstore's database or its log. Gecko
  waited for the vault's answer 0.64–0.71 s on the S9 and 1.7–1.8 s on the A20, and the PBKDF2 unlock took 250–270 ms
  and 530–630 ms. On the G6, its vault locked, the app knew so after 1.9 s and the profile was made in the clear.
- **A start with the vault locked brings up encri's unlock, and a refusal ends the browser** (W15): on the A20, the
  unlock came up before Gecko opened anything of the profile, and only its startup caches and an empty
  `.startup-incomplete` changed while it waited; a wrong passphrase left encri's screen up, and Back ended the browser,
  out of the recent apps, with the profile as it was; on the G6 too. A real lock of the A20's vault locked Gecko's
  keys as the gate's `drop` had, and the passphrase typed into encri's screen unlocked them.
- **What obfsvfs costs** (W16), against plain SQLite in Gecko's own, 50,000 rows and five rounds: twice plain's time
  for a scan or reads scattered over a table, which miss mozStorage's 2 MiB cache, on the G6 and the A20; 1.3 to 1.4
  times for a bulk insert or an index; nothing for small commits. A page took 24 µs to decrypt on the G6 and 58 µs on
  the A20. A site's IndexedDB, plain against obfsvfs on builds differing in the SQLite default alone, showed no
  difference above rounds that spread two- to threefold.
- **The browser closes at a lock** (W20, patch 0012), on the A20: the app's, the content and the GPU processes gone in
  2.2–3.8 s, in three locks, out of the recent apps, and local storage written 1.9 s before the lock read back; patch
  0011's build left 6 or 7 processes running 30 s after each of six locks. Gecko ends the process itself at its fast
  shutdown's last stage, 0.9 s after the lock when watched. What the close wrote, within 2 seconds: the cookies', the
  Cache API's and Lockstore's write-ahead logs checkpointed and emptied, QuotaManager's `storage.sqlite` and the
  origins' `.metadata-v2`, and Gecko's shutdown records and caches.
- **History, bookmarks, logins and cards sealed** (W21, stage 3), on the A20 and the S9: with the three databases in
  the clear, the marker was in `places.sqlite`, its log, `logins2.sqlite` and autofill's log; sealed, in no file of the
  app's, every database and log with 8 KiB pages and 32 reserved bytes; the four read back in a new process; each
  database opened without its key refused, with no file changed; logins asked for before the vault was open came
  after its key, 3.6 s on the A20 and 0.4 s on the S9. A page loaded in a tab wrote places, and left the marker in
  two files, saved tabs and `serviceworker.txt`, where stage 2 left it in four. The cipher costs 4% (A20) and 10% (S9)
  of a visit's write and nothing to read; with its 8 KiB pages, sealed places writes a third (A20) and a sixth (S9)
  faster than places' own 32 KiB, in half the disk. A page over TLS loaded with the megazord on Gecko's NSS. On the
  G6 and the S24 the same (W21, W23); the cipher costs 5% on the G6.
- **The key check** (W24, patch 0008), on the G6 and the A20: every page of the stores' three databases and their logs
  carrying one check, each its own; each opened under another's key refused, *authorization denied*, no database or
  log changed; the gate's sealed places database with its log's last frame torn losing that commit alone, with its
  first frame torn reading what the database held, and with page 1 or every other page damaged failing as *disk I/O
  error*, unchanged.
- **A sealed database that does not open is asked about at start** (W25), on the G6, every answer tapped on its screen:
  the check of the three at start took 12, 3 and 4 ms for places' 1.8 MB with its log, the logins' 98 KB and autofill's
  189 KB, read again in a process, and places at 6.8 MB 76–118 ms so, 392–628 ms first in a new process; places' page 1
  damaged was asked about, kept with no file changed, asked again at the next start, and not repaired, as it was; a page
  deep in places damaged was repaired, 3,813 rows in 18 tables kept, 1 page unreadable and 100 rows that referred to it
  dropped, and the database opened and took new rows; the logins' page 1 damaged was deleted and their store started
  again empty; autofill under the logins' key was offered no deletion, and left as it was; the three in the clear were
  each asked about, and deleted.
- **Stage 3's first build took 72 minutes** with mach, Gecko and the megazord, and 9 more for Gradle; a change to
  obfsvfs, 6; to the spike's Fenix, under 2 (W21).
- **Stage 2's first Gecko build took 76 minutes**, 69 of them `mach build` at 86% of 8 cores, and a change to one pref
  8½. Its objdir holds 11 GB and its mach state 6.6 GB, on the drive for large builds; the checkout's clone took 14
  minutes, for 5.9 GB (W13).
- **The foreground service keeps the browser from being frozen, and it closes after five minutes** (W31, stage 3's
  0019, `check-frozen hold`): on the S24 none of its processes frozen in five minutes in the background, and the
  close 300.05 s and 300.01 s after it went there, every process of the session but Gecko's crash helper gone in
  0.35 s; on the G6 300.01 s, and the page's six stores read back. Its Lock button is unmeasured.
- **A browser Android has frozen keeps its keys through a lock** (W27, `check-frozen`): on the S24, frozen 71 s after
  the home screen, it said nothing for 3½ minutes after encri's end locked the vault, every process there; opened, it
  was unfrozen in 0.09 s, closed at 0.33 s, gone by 1.1 s, and its page's six stores read back.

## Decisions

| | Why it matters here |
|---|---|
| W1 | Stage 1 first, against a published GeckoView; the throwaway package (flag 1) |
| W2 | MPL-2.0 for every file; Exhibit A's notice on a new one (flag 1) |
| W4 | What the spike measured on the G6, and what stage 1 has to do that it found |
| W5 | A stopped download into the vault, and what the A20 and the S9 measured |
| W6 | The browser's own key in the vault, sealing the logins' and the cards' keys; private thumbnails in memory |
| W12 | Stage 2's first round: what Lockstore's switches do at 160, and a fresh profile for each run (flag 1) |
| W13 | Stage 2's own Gecko: QuotaManager fixed, SQLite on by default, its toolchain, and the phones back on stage 1 |
| W14 | Stage 2's second round: the profile's keys under the vault's key, the stores following it, and what a lock does |
| W15 | No start without the vault: encri's unlock at startup, a refusal ends the browser; a real lock measured |
| W16 | Stage 2's third round: what obfsvfs costs against plain SQLite, in Gecko's SQLite and in a site's IndexedDB |
| W17 | encriox's first usable build: about 20 of the spikes' 30 patches are its own; it closes at a lock |
| W19 | A stopped download into the vault shows as paused or cancelled, and *Resume* brings it whole (patch 0020) |
| W20 | The browser closes at a lock: Gecko writes what it holds, and the session's processes end (patch 0012) |
| W21 | Stage 3: places', the logins' and autofill's databases sealed through an obfsvfs of application-services' own |
| W22 | W21's flags stand; a key check in each sealed page, next, and a prompt to delete or repair one that will not open |
| W23 | Stages 1 and 3 on the S24; a copy of the app's data cut short fails its check (`copy-data`) |
| W24 | A check of its key in each sealed page: a wrong key refused, a damaged page damage, a torn log ended |
| W25 | A sealed database that does not open is asked about at start: repaired, deleted or kept, never unasked |
| W27 | A frozen browser keeps its keys through a lock until opened: a foreground service, and a close after 5 minutes |
| W31 | The foreground service measured: not frozen, closed after five minutes; started from the first window since 0020 |
| encri-api L11, L12 | `write` saves only a finished writer; a writer's failure is told encri's reason |
| encri D120, D145 | A grant is keyed on the package for good |

## Open here

- Which of the spikes' patches become encriox's, in its first usable build (W17; `ROADMAP.md`, item 6), where encriox
  closes at a lock and its prefs are its own Gecko's defaults.
- The S9's private and sealed results, on copies nobody checked, until it is attached again (W23, flag 1).
- W6's first two flags: the key as a document in the vault, and an unopenable key taken as lost. Its third ended
  with W20.
- Patch 0010's locked path on the G6, which locks its vault, so with its owner there to unlock it (`ROADMAP.md`).
- W13's three flags, W15's four and W16's three.
- W17's three flags, and W20's three: the 10 seconds, the crash helper, and S1 closed unreproduced.
- W22's three flags, W23's two, W24's four, W25's five and W27's five; the foreground service and the close after five
  minutes in the background W27 decided, and whether the S24 writes swapped memory to its storage (`ROADMAP.md`).

## Read next

- `scripts/spike/stage-1/README.md`; `docs/feasibility-study.md`, *Scenario 1*.
- Full records: `docs/decisions/INDEX.md`; `../encri-api/docs/decisions/L011-*.md` and `L012-*.md`.
