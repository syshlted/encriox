# W37 — encriox's first signed release: an upload key, a kit for the key machine, a bundle for one ABI, and its own privacy notice in the app

*2026-12-07 · accepted on the user's word (below). Patches 0031, the privacy notice in About and the onboarding,
0032, a bundle for the ABI Gecko is built for, and 0033, the release's version name; `scripts/release/`; the release type's bundle. **Flagged for veto on
six points** (below).*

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

#### Found and fixed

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
- **Not seen yet**: the welcome card and About's row on a phone; the G6 and the S9 have no network, and the A20 and
  bigtab01 were not reachable over adb.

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

#### Owed

- The kit signed on the key machine, `sign.sh --verify` here on what comes back, and the bundle uploaded to Play's
  internal testing track, with `encriox-app-signing` given through PEPK at the first release.
- encri-api's registry entry merged (L28), and encri's pin moved to it, so that encri recognizes encriox's
  updates (encri D130).
