# W37 — encriox's first signed release: an upload key, a kit for the key machine, a bundle for one ABI, and its own privacy notice in the app

*2026-12-07 · accepted on the user's word (below). Patches 0031, the privacy notice in About and the onboarding,
0032, a bundle for the ABI Gecko is built for, 0033, the release's version name, 0034, no icon from Mozilla's
image CDN, and 0035, Nimbus's features generated again when an included file changes; `scripts/release/`; the release type's bundle; `ENCRIOX_TARGET`. **Flagged for veto on seven points**
(below).*

#### What the user decided

- **Google Play has the app**: "I created com.systemhalted.encriox on google play. It's ready when encriox has a signed
  bundle." Published there alone, as W18 has it.
- **Play signs with encriox's own app signing key**, given to it through PEPK at the first release ("Not yet; I'll use
  PEPK"), the certificate encri-api's registry entry names (encri-api L28).
- **An upload key made here, and a kit signed on the key machine** ("Make it here, kit for key machine"), as encri's
  releases are (encri D141).
- **The privacy notice linked from the app**: "Let's add the privacy notice link to encriox's onboarding and about
  screen." W34's flags 6 and 8 said both had none; W36 published encriox's own.

#### What was settled

1. **`encriox-upload`**, made by the suite's key tool on 2026-12-07, RSA 4096, its password random and in the store
   alone, its keystore encrypted by git-crypt (the superproject's `keys/`). **`config/release-certificates`** names
   encriox's three certificates, which `keys.sh projects` holds to the inventory.
2. **`scripts/build`'s release builds the APK and the bundle in one Gradle run**, so both carry one version code: Fenix's
   codes come from the build's hour, and two runs an hour apart would differ. With a bundle in the run Fenix makes one
   APK, not one per ABI.
3. **Patch 0032 keeps both to the ABI Gecko is built for**, `arm64-v8a` (`scripts/mozconfig`), through `ndk.abiFilters`
   in a run that builds a bundle. Without it the bundle carries a dependency's libraries for every ABI, JNA's among
   them, and Play would offer encriox to a 32-bit or x86 phone, which would install it without Gecko.
4. **`scripts/release/kit.sh <firefox checkout>`** builds the release from a commit with nothing uncommitted beside it,
   refuses a build `scripts/build` warned about (a checkout that is not `patches/`, an encri-api not at its pin),
   reads the package and the version from the bundle's own manifest, and packs the kit Encri Images' does: the unsigned
   APK and bundle with their `SHA256SUMS` and `provenance.txt`, `sign.sh` and `compare-builds.py`, apksigner from
   build-tools 36.0.0 held to its SHA-256, bundletool, the certificates expected, a README and `KIT-SHA256SUMS`, then
   rehearses it with throwaway keys before keeping it. **`sign.sh` and `compare-builds.py` are Encri Images'**,
   which are encri's for an app's own three keys, with encriox's names and MPL-2.0's notice.
5. **bundletool is Google's `bundletool-all` 1.18.3**, the jar the build itself uses, held to its SHA-256 in `kit.sh`,
   where the companions take bundletool's jars from AGP's classpath, pinned by their Gradle verification metadata,
   which Firefox's tree does not keep in that form.
6. **Patch 0031, the privacy notice**: About lists *Privacy notice* again, beside the crashes, opening
   https://syshlted.github.io/encriox/privacy/ in a tab; and the onboarding's first card, which W34 turned off with
   Mozilla's terms, is encriox's welcome: *Welcome to encriox*, Fenix's subtitle, and one line, *encriox collects
   nothing about you. Its Privacy Notice says what it connects to, and why.*, whose link opens encriox's notice
   whatever URL a card is given. Mozilla's terms and its data choices do not come back: a line with no text is left
   out. The card shows encriox's logo, `ic_firefox` since patch 0029, not Fenix's artwork.
7. **Patch 0033, the release's version name**, *161.0-1*, the Firefox release and encriox's count (W17's decision 5),
   as W32 had it and never built (below).
8. **Patch 0034, no icon from Mozilla's image CDN** (below): the Merino manifest Fenix ships, 2,084 popular sites, is
   read without the icon it names for each, all of them on `prod-images.merino.prod.webservices.mozgcp.net`. The icons
   component and the home's popular sites asked for them; a site's icon comes from the site once it is visited, and a
   popular site the home suggests shows a generated one. The manifest itself stays, its sites, titles and ranks.
9. **Patch 0035, Nimbus's features task reads the FML files beside its manifest**, which the manifest includes and
   the generator reads, and Gradle did not: patch 0031's card never reached the app (below).
10. **The release runs Gradle in a daemon of its own, configured afresh**, so that its version code is its own hour's
    (below).
11. **`ENCRIOX_TARGET` builds a debug build for another ABI**, `x86_64-linux-android` for Waydroid on bigtab01, in an
   objdir of its own, `obj-encriox-<target>`, beside arm64's. `kit.sh` unsets it: the release is arm64's (flag 2).

#### Found and fixed

- **The release showed Mozilla's terms card**, on the A20, the 09d692e kit's APK signed with this machine's debug key:
  *Welcome to Firefox*, the Firefox Terms of Use, Firefox's privacy notice, and that Firefox sends Mozilla diagnostic
  and interaction data, under encriox's logo. Patch 0031 had turned the card on again for encriox's text, which is in
  `onboarding.fml.yaml`; the Nimbus plugin's task took `nimbus.fml.yaml`, which includes it, as its one input of the
  app's own, so the task stayed up to date and Fenix's generated card, from 2026-11-26, was built in, in debug and
  release alike. A debug build shows no onboarding, and the debug build's tests ran the card's handler, not its text
  (patch 0035). The kits from 8c310bf and 09d692e hold it, and neither is signed.
- **Two releases from one Gradle daemon carry one version code**: Fenix reads the hour once in a daemon's life, a
  `lazy` value, and the 09d692e kit, built at 22:14, said 19:00, the hour of the daemon's first release, as the 8c310bf
  kit had. Play takes a version code once (`scripts/build`).
- **encriox fetched site icons from Mozilla**, `prod-images.merino.prod.webservices.mozgcp.net`: `check-servers`'
  first run on a phone with network, the A20's, failed on it. Android Components' icons component takes each popular
  site's icon from the Merino manifest's URL before the site's own, and its home suggests popular sites
  with those icons. W32 turned Mozilla's services off and W34 its screens; this asks nothing of Merino's service, and
  so neither found it, and the privacy notice (W36), which lists what encriox contacts, did not name it (patch
  0034).
- **Gradle keeps the objdir mach named**, in the checkout's `.gradle/mach-environment-cache`, keyed on the mozconfig's
  text, which is one for every `ENCRIOX_TARGET`: an arm64 build after an x86_64 one went to the x86_64 objdir, and
  failed there, *`nimbus-fml` binary not found*. `scripts/build` removes the cache before each build.
- **Every release said *161.0-release***, not W32's *161.0-1*: Firefox's root `build.gradle` sets each project's
  `ext.versionName` to Gecko's version and channel, and Fenix's `Config.releaseVersionName` reads that before the
  `-PversionName` `scripts/build` passes. Fenix's release takes the start parameter's (patch 0033; W32 amended).

#### Measured (2026-12-07)

- **The debug build with patch 0031** in 5 minutes 22 seconds, and Fenix's tests of the card's handler, 4, passing,
  the privacy notice's asking for encriox's URL whatever the card gives.
- **The release, APK and bundle in one run**, with 0032 in 8 minutes 43 seconds, then with 0033 in 9 minutes 3: one
  APK of 248,677,179 bytes, its native libraries stored, and a bundle of 133,950,419, each with `arm64-v8a`'s
  libraries alone; `com.systemhalted.encriox`, *161.0-1*, version code 2016200735, above L28's floor, minSdk 27,
  targetSdk 37. With 0032 alone it said *161.0-release*.
- **`check-servers` on the A20**, its first run on a phone with network, with patch 0031's debug build: Remote
  Settings' `content-signature-2.cdn.mozilla.net`, the page, and `prod-images.merino.prod.webservices.mozgcp.net`,
  which failed it, its sockets reaching two addresses; with patch 0034, Remote Settings and the page alone, one
  address, and it passed. It had started the browser behind the A20's lock screen, asleep, and waited for a secret
  that never came: it wakes the phone first since.
- **The other checks on the A20**, with patch 0034's debug build: `check-plaintext` passed, the page's marker in no
  file, no icon or thumbnail on disk, and Fenix's five Room databases sealed; `check-lease` passed, the browser in
  front 990 seconds on a lease of 900, renewed three times, and named in encri's notification; `check-rekey` passed
  once it scrolled in the A20's own measure, its three stores sealed again under their next keys, History keeping the
  page, and the start after changing nothing. Its swipe had begun below the A20's screen, at the G6's points, and a
  row not yet laid out was tapped at its corner, [0,0].
- **About's *Privacy notice*** on the A20, below *Crashes*, opening https://syshlted.github.io/encriox/privacy/ in a
  tab.
- **The debug build with patch 0034** in 52 minutes, most of Gecko compiled again after the run that had gone to the
  x86_64 objdir; the manifest's tests, 10, passing, the one Fenix had for an icon asking for none.
- **The release with patch 0035**, from `afb1097`, the kit's, in 17 minutes: an APK of 248,642,267 bytes and a bundle
  of 133,934,313, version code 2016200767, whose hour is 23:00, the build's, where 0034's kit built at 22:14 said
  19:00. Its APK, signed with this machine's debug key and installed on the A20, then removed: encri's unlock and
  consent for `com.systemhalted.encriox`, then the welcome card, *Welcome to encriox*, Fenix's subtitle, *encriox
  collects nothing about you. Its Privacy Notice says what it connects to, and why.*, and *Continue*; its link opened
  encriox's notice in a custom tab.
- **The x86_64 debug build** for Waydroid, in 55 minutes, an objdir of its own beside arm64's, its APK of 180,866,108
  bytes installed on bigtab01's Waydroid; its start there went no further than encri's unlock, as YouTube was playing
  in front, and the checks wait for the tablet to be free. Waydroid refuses `run-as`, so `check-plaintext` and
  `check-rekey` cannot read the browser's files there, and its encri, 0.1.0 of 2026-12-02, is older than encri's
  leases (encri D150, 2026-12-05), which `check-lease` needs.
- **The S9 and Waydroid**, with the tip's debug builds, arm64's and x86_64's, each vault unlocked by its owner: the
  passphrases on file opened neither, and the checks typed nothing, `PASSPHRASES` empty, waiting five minutes for the
  owner. On the S9 `check-plaintext`, `check-servers` and `check-rekey` passed; on Waydroid `check-servers`. Each
  reached Remote Settings' three hosts, `content-signature-2.cdn.mozilla.net`,
  `firefox-settings-attachments.cdn.mozilla.net` and `firefox.settings.services.mozilla.com`, and the page, and nothing
  else. `check-lease` could not run on the S9, whose encri is 0.1.0, older than leases, and signed for release. On
  Waydroid it passed on 2026-12-08, once its encri was replaced, its data kept, by encri's debug build of 2026-12-05,
  which has leases: the browser in front 990 seconds on a lease of 900, renewed three times, and named in encri's
  notification, *Open to encriox debug*. The 0.1.0 encri asked its consent again for the browser it had let in, as it
  does for an app updated or reinstalled; the A20's, newer, did not. On Waydroid, Back after the passphrase closed
  encri, and Keepass2Android's autofill suggestion stood over encri's window in uiautomator's dump, so a check typing
  the passphrase there fails.
- **What the app's screens say of Firefox and Mozilla**, on the A20, the tip's debug build: the home screen, the menu,
  its *More* and *Extensions*, History, Bookmarks, Downloads, Settings' top level, About, a custom tab and its menu read
  through uiautomator, and nothing names Firefox or Mozilla but About's two lines, *encriox debug is built on Firefox,
  Mozilla's browser. It is not made, supported or endorsed by Mozilla.* and the release it is built on. The custom
  tab's menu says *Open in encriox debug* and *Powered by encriox debug*.

#### Rejected

- **Reproducing the build twice**, as encri and its companions do (encri D116): two full builds of Gecko, 80 minutes
  each on this machine, and Firefox's build is not known to come out the same twice. The kit holds the signed files to
  the one build instead, as the companions' do to theirs.
- **Bringing back Fenix's terms card as it was**: its text is Mozilla's terms, Mozilla's privacy notice, and that
  Firefox sends Mozilla data, none of which is encriox's (W34).
- **A bundle with every ABI**, which needs a Gecko built for each and a GeckoView made of them, as Mozilla's own
  builds do: three Gecko builds where one is made.

#### Flagged for veto

1. **The release is built once, not reproduced** (Rejected, above): `provenance.txt` says so, and `sign.sh` asks for
   that line where the companions' ask that two builds came out the same.
2. **The bundle is for `arm64-v8a` alone**, so Play offers encriox to 64-bit ARM phones only: every phone of the
   suite's, the S9, the A20, the G6 and the S24, and no x86 tablet, Waydroid's included.
3. **The release's APK is one, `arm64-v8a`, not one per ABI**: the others had no Gecko in them.
4. **The welcome's title and its line are English in every locale**, `translatable="false"`, where its subtitle and
   button are Fenix's, translated.
5. **The welcome's *Continue* is the terms card's**: it records, in Fenix's settings, that the terms were accepted, and
   starts Glean, which encriox's sends nothing from (W32). Glean started after the onboarding before.
6. **The kit's bundletool is the build's single jar**, pinned in `kit.sh`, not each jar of AGP's classpath.
7. **The home's popular sites stay, with a generated icon each** (patch 0034), where taking them out was the other
   way: the list is in the app, and a site in it is asked for nothing until the user opens it.

#### Owed

- The kit from `afb1097`, `encriox-161.0-1-afb1097af175`, signed on the key machine, `sign.sh --verify` here on what comes back, and the bundle uploaded to Play's
  internal testing track, with `encriox-app-signing` given through PEPK at the first release.
- encri-api's registry entry merged (L28), and encri's pin moved to it, so that encri recognizes encriox's
  updates (encri D130).
