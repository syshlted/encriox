# W33 — Fenix's Room databases of pages are kept in memory and sealed whole, every way to a Mozilla account is closed, and the foreground service Android starts again after a crash is stopped

*2026-11-28 · built and measured on the user's word ("let's continue onto the tasks that don't require my
intervention. Commit the changes and fix new bugs as you go. Any bugs fixed that affect upstream should be also added
to new branches … so we can submit them later"): `ROADMAP.md`'s item 6, what the spikes left and Mozilla's services,
W17's decisions 2 and 3, and the bugs found on the way. On the G6 alone: the S24 is its owner's, and nothing ran on it.
**Flagged for veto on eleven points** (below), **the first confirmed the same day**, for now ("Databases as whole
images is fine for now. Perhaps we can revisit this as a far future conversation").*

#### What was built

- **Patch 0024, the rest of Fenix's records of pages** (W17's decision 2): Android Components' `SealedRoom`, in
  `support-utils`, keeps a Room database in memory, and on disk only as one image of it, its schema, rows and version,
  sealed with AES-256-GCM under a key from the vault's, an HMAC under a label of the database's own, its name
  authenticated with it: `databases/<name>.sealed`. At the open the image is put back, and Room's own migrations run on
  an image an older release wrote, in the same transaction; after each change Room reports, the whole image is sealed
  and written again, on a thread of its own, and once at each start. A database Firefox wrote in the clear is read once,
  and deleted once its image is sealed. Eight databases are built so, every one that holds pages or sites: the pinned
  top sites, the collections, the recently closed tabs, web apps' manifests, sites' permissions, the sites logins are
  never saved for, tab groups and the protection dashboard's trackers by host. The crash reporter's database, written on
  the main thread at a crash, is kept in memory, and Firefox's file of it deleted. *Listen to Page*, on by default in
  the debug build, is off in every channel: it writes a page's text, spoken, to the cache in the clear.
- **Patch 0025, Firefox accounts and Sync off** (W17's decision 3): the sign-in's screen, where every way into a
  sign-in comes, says *encriox signs in to no Mozilla account.* and closes before it is drawn; and the ways themselves
  are gone: Settings' sign-in, *Firefox Labs*, *Remote improvements*, *Rate on Google Play* and the secret menu's *Sync
  Debug*, and so Settings' search's; the menus' account and Mozilla's VPN; the tabs tray's synced tabs; the share
  sheets' devices, Fenix's own and Android 14's; the onboarding's card asking to sign in; and the rows of Autofill, the
  passwords and the bookmarks offering to sign in to sync.
- **Patch 0014's fix** (W31's service): where Android starts `EncriHoldService` again after the process that started
  it crashed, with no window and nothing to deliver, the service goes into the foreground, as Android requires, and
  stops.
- **`scripts/check-plaintext`** closes a tab, one another app opened, which Back closes, for the recently closed tabs'
  list, and lists every database of the eight and the crash reporter's, in the clear or sealed.

#### Measured (2026-11-28, the G6)

- **`SealedRoom`'s tests**, four, on this machine: an image opens under its key and its name alone; one loads back its
  schema, rows, AUTOINCREMENT's counters and version; a database in the clear at an older version is read and upgraded
  once; a sealed image is restored, and one that does not open is kept and the database starts empty. The third failed
  first, and found the first bug below.
- **`check-plaintext`, before**, on W32's build with the tab closed: the marker in
  `databases/recently_closed_tabs-wal`, the closed tab's address, and the six databases in the clear. **After: the
  marker in no file**, no database of the eight in the clear, five images sealed, those Fenix had made, and no
  `crashes`.
- **The migration**: each database in the clear restored, sealed and deleted at the first start, `top_sites` 3 rows
  and 671 bytes; at the next, each restored from its image with the same rows, each open waiting for the vault's key
  up to 4.2 s, off the main thread.
- **The ways to an account**, read from the screen's text through `uiautomator`, every page of Settings, the menus at
  home and on a page, the tabs tray, the share sheet, Autofill and the bookmarks: none left. The sign-in's deep link,
  `fenix-dev://turn_on_sync`, showed the line and closed. The passwords' row was not seen: their screen asks for the
  phone's lock first.
- **The service's fix** was not seen working: two crashes asked of the browser in the background within minutes, and
  Android did not start the service again either time. What it fixes was read in the log of the first bug's crash: the
  service started again 1 s after, in a process with no window, and ended there 8 s later, *Context.startForegroundService()
  did not then call Service.startForeground()*. With the fix, the service starts from the first window and its
  notification is up, as before.

#### Found and fixed

1. **`SealedRoom`'s first open of an image at an older version did not end**: Android's open helper closes a database
   it migrated and opens it again, which in memory is empty, so the image was loaded and migrated again without end, a
   stack overflow; at the first release that changed one of the eight's schemas, every start would have ended there.
   The migration runs in the restore's own transaction now. Found by the test, before a phone.
2. **A component's database built on the main thread ended the debug build**, StrictMode's disk read: finding the
   databases' directory reads the disk. It is found when first used, off the main thread.
3. **Room 2.8 refused the database**: it opens it by name, and an in-memory helper has none. The helper answers to the
   name.
4. **A database read from the clear before the vault's key came stayed in the clear** until its next change: the
   first write after the open waits for the key, on `SealedRoom`'s thread.
5. **S3 — A crash was followed by a second**, with the foreground service started (above); in 0014.
6. **Autofill's address sync row came back** after it was hidden, set visible again where address sync is on.
7. **`check-plaintext`'s new step** passed a URL with `&` through `adb shell`, which the phone's shell took for its own.

None is Mozilla's: each was in encriox's own code or the way it changes Fenix's, so no branch is drafted for them.

#### Flagged for veto

1. **Room's databases are sealed whole, not page by page**, as obfsvfs seals application-services' (W21): Android's
   SQLite takes no VFS of the app's. Each is small; the image is written again after each change. **Confirmed
   2026-11-28, for now**: page by page is the user's to take up again, far off (`ROADMAP.md`, *Later*).
2. **Eight are sealed**: those that hold pages or sites. The containers', the share sheet's recent apps', add-ons'
   update attempts' and Mozilla's stories' stay as Firefox writes them, and hold none.
3. **An image that does not open under the key is kept and never written over**: the database starts empty and nothing
   of that session is kept, with no question asked, unlike W25's sealed databases.
4. **A change in the second before a lock or a close can be lost**, written after Room reports it, as W32's flag 11.
5. **Each start writes each image once**, as well as after each change.
6. **The crash reporter's database is in memory**, a crash's record gone with its process, and Firefox's file of it
   deleted.
7. **Listen to Page is off in every channel**, and its toggle in the secret menu gone.
8. **The sign-in's screen says one line and closes**; the ways into it that are left, the VPN's and the summary's
   prompts among them, end there.
9. **Mozilla's VPN is gone from Settings and the menus**, as it needs a Mozilla account and is off in Gecko (W32).
10. **The tabs tray has no synced tabs' page.**
11. **The service Android starts again after a crash is in the foreground for as long as it takes to stop it**, its
    notification shown for that moment.

#### Owed

- **The passwords' sync row**, hidden as Autofill's is, through `SyncPreferenceView`, and not seen.
- **What else reaches Mozilla at the user's word**, unread: *Report broken site*, *Page summaries* and *AI controls*.
- **`check-servers` on a phone with network**, and the other checks: the spikes' drive their gate, which W30 kept out
  of encriox, so encriox's need a harness of its own in its debug build or to drive its screens; the user's to say.
