# W32 — encriox names its release and its source, stops at a key that does not open its profile, turns Mozilla's services off but its safety lists, and keeps or seals more of Fenix's records of pages

*2026-11-27 · built and measured on the user's word ("OK can we move onto steps 5 to 8? Fix any bugs and commit the
changes as you go … Try to defer things that require my interaction"): `ROADMAP.md`'s item 6, what the spikes left,
the checks and the registry entry, W17's decisions 2, 3, 5 and 6. On the G6 alone: the S24 is its owner's, and
nothing ran on its screen. **Flagged for veto on twelve points** (below).*

#### What was built

- **The About screen and the version** (W9, W17's decision 5, W18): a line naming the Firefox release encriox is built
  on, *Firefox: 161.0 (FIREFOX_161_0_RELEASE, 9c70d5d48c86)*, under the GeckoView line, and one naming where its
  source is, *Source: github.com/syshlted/encriox* and encriox's commit; and, in place of Fenix's *produced by
  Mozilla*, that encriox is built on Firefox and is not made, supported or endorsed by Mozilla, in every locale.
  `scripts/build` passes the tag, its commit and encriox's commit from `firefox-release` and the repository; a build
  given none leaves the two lines out. The release type's version name is the release's and encriox's count,
  *161.0-1*, from `firefox-release`'s new `ENCRIOX_RELEASE`; its version code stays Fenix's, from the build's hour.
  **Amended by W37**: never built. Firefox's root build's own `ext.versionName`, Gecko's version and channel, hid
  the `-PversionName` `scripts/build` passes, and every release built until patch 0033 said *161.0-release*.
- **A vault's key that does not open the profile** (W17's decision 6): Gecko tells the embedder, through a new
  `ProfileSecretDelegate.onProfileSecretRefused`, where the secret it gave does not open the profile's KEK,
  Lockstore's *wrong password* alone, before anything of the profile opens, and waits. encriox asks: *Close* leaves
  the profile as it is, for the right key to open again; *Start a new profile*, asked again with *Delete*, which says
  it cannot be undone, deletes the profile and the cache kept beside it under its keys at the next start, before Gecko
  runs, which makes a new one under the vault's key. Either way the browser stops.
- **Mozilla's services off, but Remote Settings' lists and Safe Browsing** (W17's decision 3): Glean uploads nothing,
  its pings dropped as undeliverable whatever its setting says, and starts with upload off; Nimbus has no server, and
  applies no experiment bundled with the app; no crash is offered for reporting, and none reaches Socorro; Adjust is
  gone; sponsored shortcuts, Mozilla's stories, their sponsored stories and Firefox Suggest's sponsored suggestions
  are off by default, as search suggestions are; in Gecko, the connectivity service's checks of Mozilla's
  `firefox-portal-detection.com`, the region asked of Mozilla's location service, system add-ons' updates, and IP
  protection, Mozilla's VPN, are off. Firebase's push and Sentry were already off, with no configuration or token.
- **Fenix's records of pages** (W17's decision 2): every tab's thumbnail in memory, as a private tab's was (W6), the
  least recently used first out past 16 MB, and every site's icon; the downloads list in memory, the downloads themselves being in the
  vault; the tabs saved for the next start, a collection's tabs and a closed tab's history sealed with AES-256-GCM under
  a key from the vault's, an HMAC under a label of its own, through Android Components' new `SealedStorage`, a file
  written in the clear before read once and sealed at its next write; and Gecko's list of service workers, which held
  each site's scope in `serviceworker.txt`, kept in memory, as a private window's is, by a pref of encriox's.
- **The registry entry** (W17's decision 4): encri-api's L28, on its branch `registry-encriox` for the user's
  review: `com.systemhalted.encriox` under its own key, `EB:4C:BE:30…E1:4F`, for `read write create delete`, from
  `2016198656`, the 32-bit version code of 2026-11-27's first hour.
- **Two checks of encriox's own** (`ROADMAP.md`, item 6, the checks): `scripts/check-plaintext`, from the stage 1
  spike's, and `scripts/check-servers`, which logs every host Gecko resolves and every address the app's sockets
  reach in a session, and fails at a host decision 3 does not keep.

#### Measured (2026-11-27, the G6)

- **The refusal**: with the spike's profile put in place of encriox's, Gecko refused the secret 0.3 s after it was
  given, and the question came up over the browser's home screen; *Start a new profile*, then *Delete*, stopped the
  browser, and the next start deleted the profile, `wiq…` for `dygk8n9c.default`, with a new KEK; *Close* stopped it
  and left the profile.
- **The About screen** read as above, *encriox debug*'s version *1.0.2648 (Build #1)*.
- **The notification's Lock** (W31's unmeasured): tapped in the shade, it reached the browser 0.47 s later, locked the
  vault, and the browser was gone 1.05 s after the tap, then 0.41 s after it reached it, once the service stopped at
  the close; nothing was started again.
- **Mozilla's services**: Glean started with upload off and the browser opened as before. Which servers a session
  reaches is **not measured**: the G6 has no network, and `check-servers` refuses a phone with none, as Fenix's own
  fetches wait for one.
- **`check-plaintext`**, before: the marker in the saved tabs, `mozilla_components_session_storage_gecko.json`, and
  in Gecko's `serviceworker.txt`, and nowhere else; 9 thumbnails of normal tabs and the downloads database on disk.
  After: **the marker in no file**, no thumbnail, no icon and no downloads database on disk; the saved tabs file begins
  *encriox sealed 1*, and a new process restored its 9 tabs from it.

#### Found and fixed

- **The foreground service started the browser again after it stopped** (W31's): on the G6, Android 9 took a process
  ended with `EncriHoldService` started for a crash and started the service again, for all its `START_NOT_STICKY`, and
  the browser with it, in the background, where it took the vault's keys and closed, and was started again. It came
  with W31's service from the first window, before a stop at a refused unlock; at a close, Gecko's shutdown can end
  the process before encriox does, and Android scheduled the same restart there. The service is stopped before the
  process ends now, at a stop and as a close begins (patch 0014). The S24, on Android 17, did not start it again.
- **encriox's release type would end at Adjust's start**: with no Adjust token, Fenix's release channel throws
  *No adjust token defined for release build*, once a user accepts marketing data. Adjust is gone (patch 0022).
- **The spikes' `centre` found a field that was no longer on the screen** in the last dump's file, where a dump over
  the browser's own window failed, and would have typed a passphrase into it: the file is removed before each dump.
- **A crash reporter given no service ends the app at its start**, Android Components' `require`: Glean's crash
  service stays, through Glean, which sends nothing. Found on the G6 before it was committed.

#### Flagged for veto

1. **The release count is `firefox-release`'s**, `ENCRIOX_RELEASE`, back to 1 at each new tag, beside the tag it
   counts on.
2. **The About screen's source line names encriox's repository and commit**, not the Firefox checkout's, whose
   source is the patches and the tag.
3. **A new profile is made at the next start**, not at once, so that nothing deletes a profile Gecko holds.
4. **Only Lockstore's *wrong password* offers a new profile**: another failure to open the KEK leaves it locked, as
   W14 measured, and the browser goes on with its stores refused.
5. **Telemetry's setting stays in the menus**: switched on, Glean records again on the phone and still sends nothing.
6. **No crash is recorded or offered for reporting at all**, Mozilla's or anyone's: a crash is read in the phone's log.
7. **Mozilla's tracking protection lists, `shavar.services.mozilla.com`, are kept as Safe Browsing**, whose protocol
   they come through.
8. **System add-ons' updates are off**, as experiments are: Mozilla's update server could change the browser's code.
   A user's own add-ons are still updated from addons.mozilla.org.
9. **Thumbnails go with the process**: after a start, the tabs tray shows none until each tab is shown.
10. **The downloads list goes with the process**; the downloads stay in the vault.
11. **A save of the tabs with the vault's key not held writes nothing**, rather than writing in the clear: what
    changed in the seconds between a lock and the close is lost.
12. **Service workers are registered again at each start**, by each site as it is visited. Push, which needs them, is
    off with Firebase.

#### Owed

- **`check-servers` on a phone with network**: the G6 on Wi-Fi, or the S24 with its owner's word.
- **The rest of Fenix's records of pages**, each a Room database in the clear: recently closed tabs' list, collections,
  tab groups, pinned top sites and web apps' manifests.
- **Firefox accounts and Sync**, and the menus' *Remote improvements*, *Firefox Labs* and *Rate on Google Play*: what
  reaches Mozilla only at the user's word is off by default, and its entry points are owed.
- **The other checks**, `check-lockstore`, `check-unlock` and `check-stopped`, and the script that follows each
  release.
- **encri's pin**, at a commit of encri-api's with L28, which is encri's; and the user's review of L28.
- **Fenix's version codes run out** at 2^17 hours from 2014-12-28, and Fenix's build refuses to make one from
  2028-12-09; Mozilla's own builds meet it first.

<!-- amendments: generated by scripts/docs/decision-index.py; do not edit -->

## Amended since, as recorded in `amendments.md`

- **W32's version name, *161.0-1*** (2026-12-07, W37): never built. Firefox's root build sets every project's
  `ext.versionName` to Gecko's version and channel, which hid `scripts/build`'s `-PversionName`, so each release said
  *161.0-release*; patch 0033 takes the one given on the command line.

<!-- /amendments -->
